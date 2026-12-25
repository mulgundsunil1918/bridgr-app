import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bridgr/cloud/cloud.dart';
import 'package:bridgr/domain/models.dart';

const project = 'demo-bridgr';
const _root = 'projects/$project/databases/(default)/documents';
const _store = 'http://127.0.0.1:8080/v1/$_root';
const _auth =
    'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts';

Future<bool> emulatorsUp() async {
  try {
    for (final p in [8080, 9099]) {
      (await Socket.connect('127.0.0.1', p)).destroy();
    }
    return true;
  } catch (_) {
    return false;
  }
}

Future<void> wipe() async {
  final h = HttpClient();
  for (final u in [
    'http://127.0.0.1:8080/emulator/v1/$_root',
    'http://127.0.0.1:9099/emulator/v1/projects/$project/accounts',
  ]) {
    final r = await h.deleteUrl(Uri.parse(u));
    r.headers.set('Authorization', 'Bearer owner');
    await (await r.close()).drain<void>();
  }
  h.close();
}

/// One device. Talks to the same emulators and rules as the real app.
class Rest implements Cloud {
  Rest([this._token]);

  /// Passes every rule: stands in for the Firebase console.
  Rest.owner() : _token = 'owner';

  final _http = HttpClient();
  final _changed = StreamController<void>.broadcast();
  final _watches = <_Watch>{};
  String? _token;
  @override
  String? uid, email;
  @override
  Stream<void> get changed => _changed.stream;

  Future<dynamic> _post(String url, Object body) async {
    final r = await _http.postUrl(Uri.parse(url));
    r.headers.contentType = ContentType.json;
    // The sign-in server takes its token in the body.
    if (_token != null && !url.startsWith(_auth))
      r.headers.set('Authorization', 'Bearer $_token');
    r.add(utf8.encode(jsonEncode(body)));
    final a = await r.close();
    final t = await utf8.decodeStream(a);
    if (a.statusCode != 200) {
      lastRefusal = t;
      final e = jsonDecode(t);
      final x = (e is List ? e.first : e)['error'];
      throw Trouble.of(
        (x['status'] as String?) ?? (x['message'] as String).split(' ').first,
      );
    }
    return jsonDecode(t);
  }

  /// The server's own words, for a failing test.
  String lastRefusal = '';

  Future<void> _enter(String how, String email, String password) async {
    final r = await _post('$_auth:$how?key=x', {
      'email': email,
      'password': password,
      'returnSecureToken': true,
    });
    _token = r['idToken'];
    uid = r['localId'];
    this.email = email;
    _changed.add(null);
  }

  @override
  Future<void> signUp(String e, String p) => _enter('signUp', e, p);
  @override
  Future<void> signIn(String e, String p) => _enter('signInWithPassword', e, p);
  @override
  Future<void> signOut() async {
    _token = uid = email = null;
    _changed.add(null);
  }

  @override
  Future<void> sendReset(String email) => _post('$_auth:sendOobCode?key=x', {
    'requestType': 'PASSWORD_RESET',
    'email': email,
  });
  @override
  bool verified = false;
  @override
  Future<void> sendVerify() => _post('$_auth:sendOobCode?key=x', {
    'requestType': 'VERIFY_EMAIL',
    'idToken': _token,
  });
  @override
  Future<void> refresh() async {
    final r = await _post('$_auth:lookup?key=x', {'idToken': _token});
    verified = r['users'][0]['emailVerified'] ?? false;
  }

  @override
  Future<void> changePassword(String old, String fresh) async {
    await _enter('signInWithPassword', email!, old);
    final r = await _post('$_auth:update?key=x', {
      'idToken': _token,
      'password': fresh,
      'returnSecureToken': true,
    });
    _token = r['idToken'] ?? _token;
  }

  @override
  Future<void> deleteAccount(String password) async {
    await _enter('signInWithPassword', email!, password);
    await _post('$_auth:delete?key=x', {'idToken': _token});
    await signOut();
  }

  // ── Values ───────────────────────────────────────────────────────────────
  static Object _enc(Object? v) => switch (v) {
    null => {'nullValue': null},
    bool() => {'booleanValue': v},
    int() => {'integerValue': '$v'},
    double() => {'doubleValue': v},
    String() => {'stringValue': v},
    DateTime() => {'timestampValue': v.toUtc().toIso8601String()},
    List() => {
      'arrayValue': {
        'values': [for (final x in v) _enc(x)],
      },
    },
    Map() => {
      'mapValue': {'fields': _fields(v)},
    },
    _ => throw ArgumentError('$v'),
  };
  static Json _fields(Map m) => {
    for (final e in m.entries) e.key as String: _enc(e.value),
  };
  static Object? _dec(dynamic v) {
    final MapEntry(:String key, :value) =
        (v as Map<String, dynamic>).entries.first;
    return switch (key) {
      'nullValue' => null,
      'integerValue' => int.parse(value),
      'arrayValue' => [for (final x in (value['values'] ?? [])) _dec(x)],
      'mapValue' => _plain(value['fields'] ?? <String, dynamic>{}),
      'timestampValue' => DateTime.parse(value).toLocal(),
      _ => value,
    };
  }

  static Json _plain(Map m) => {
    for (final e in m.entries) e.key as String: _dec(e.value),
  };
  static String _path(String name) => name.split('/documents/').last;

  // ── Reading ──────────────────────────────────────────────────────────────
  Future<Map<String, Json>> _batchGet(List<String> paths) async {
    final r = await _post('$_store:batchGet', {
      'documents': [for (final p in paths) '$_root/$p'],
    });
    return {
      for (final x in r)
        if (x['found'] != null)
          _path(x['found']['name']): _plain(x['found']['fields'] ?? {}),
    };
  }

  @override
  Future<Map<String, Json>> find(Find q) async {
    if (q.one) return _batchGet([q.path]);
    final cut = q.path.lastIndexOf('/');
    final parent = cut < 0 ? '' : '/${q.path.substring(0, cut)}';
    final w = [
      for (final e in q.where.entries)
        {
          'fieldFilter': {
            'field': {'fieldPath': e.key},
            'op': 'EQUAL',
            'value': _enc(e.value),
          },
        },
      if (q.since case (final f, final v))
        {
          'fieldFilter': {
            'field': {'fieldPath': f},
            'op': 'GREATER_THAN_OR_EQUAL',
            'value': _enc(v),
          },
        },
    ];
    final r = await _post('$_store$parent:runQuery', {
      'structuredQuery': {
        'from': [
          {'collectionId': q.path.substring(cut + 1)},
        ],
        if (w.isNotEmpty)
          'where': {
            'compositeFilter': {'op': 'AND', 'filters': w},
          },
      },
    });
    return {
      for (final x in r)
        if (x['document'] != null)
          _path(x['document']['name']): _plain(x['document']['fields'] ?? {}),
    };
  }

  @override
  Stream<Map<String, Json>> watch(Find q) {
    late final _Watch w;
    final c = StreamController<Map<String, Json>>(
      onCancel: () {
        w.stop();
        _watches.remove(w);
      },
    );
    w = _Watch(this, q, c);
    _watches.add(w);
    w.tick();
    return c.stream;
  }

  // ── Writing ──────────────────────────────────────────────────────────────
  static Json _write(Write w) {
    final name = '$_root/${w.path}';
    switch (w) {
      case Drop():
        return {'delete': name};
      case Put(:final data):
        return {
          'update': {
            'name': name,
            'fields': _fields({...data}..removeWhere((_, v) => v is Stamp)),
          },
          if (data.values.any((v) => v is Stamp))
            'updateTransforms': [
              for (final e in data.entries)
                if (e.value is Stamp)
                  {'fieldPath': e.key, 'setToServerValue': 'REQUEST_TIME'},
            ],
        };
      case Patch(:final fields):
        final set = <String, dynamic>{}, mask = <String>[], move = <Json>[];
        fields.forEach((k, v) {
          final p = k.map((x) => '`$x`').join('.');
          if (v is Plus) {
            move.add({
              'fieldPath': p,
              'increment': {'integerValue': '${v.n}'},
            });
          } else if (v is Append) {
            move.add({
              'fieldPath': p,
              'appendMissingElements': {
                'values': [_enc(v.value)],
              },
            });
          } else {
            mask.add(p);
            if (v is Gone) return;
            var at = set;
            for (final x in k.take(k.length - 1)) {
              at = at.putIfAbsent(x, () => <String, dynamic>{});
            }
            at[k.last] = v;
          }
        });
        return {
          'update': {'name': name, 'fields': _fields(set)},
          'updateMask': {'fieldPaths': mask},
          if (move.isNotEmpty) 'updateTransforms': move,
          'currentDocument': {'exists': true},
        };
    }
  }

  // The real client keeps writes in order, so this one does too.
  Future<void> _line = Future.value();
  int _saving = 0, _saves = 0;
  Future<void> _queue(Future<void> Function() f) {
    _saving++;
    final x = _line.then((_) => f()).whenComplete(() {
      _saving--;
      _saves++;
    });
    _line = x.catchError((_) {});
    return x;
  }

  @override
  Future<void> commit(List<Write> w) => _queue(
    () => _post('$_store:commit', {
      'writes': [for (final x in w) _write(x)],
    }),
  );

  /// Like the real client: reads without a lock, and the commit only counts
  /// if what was read is still the same.
  @override
  Future<void> transact(
    List<String> reads,
    List<Write> Function(Map<String, Json?>) build,
  ) => _queue(() async {
    for (var i = 0; ; i++) {
      final r = await _post('$_store:batchGet', {
        'documents': [for (final p in reads) '$_root/$p'],
      });
      final found = <String, Json?>{}, when = <String, String>{};
      for (final x in r) {
        final d = x['found'];
        if (d == null) continue;
        found[_path(d['name'])] = _plain(d['fields'] ?? {});
        when[_path(d['name'])] = d['updateTime'];
      }
      final writes = [
        for (final x in build(found))
          {
            ..._write(x),
            if (reads.contains(x.path))
              'currentDocument': when[x.path] == null
                  ? {'exists': false}
                  : {'updateTime': when[x.path]},
          },
      ];
      try {
        await _post('$_store:commit', {'writes': writes});
        return;
      } on Trouble {
        if (i > 3 || !lastRefusal.contains('FAILED_PRECONDITION')) rethrow;
      }
    }
  });

  void close() {
    for (final w in _watches) {
      w.stop();
    }
    _http.close(force: true);
  }
}

class _Watch {
  _Watch(this.on, this.q, this.out);
  final Rest on;
  final Find q;
  final StreamController<Map<String, Json>> out;
  String? _last;
  bool _over = false;
  Future<void> tick() async {
    while (!_over) {
      try {
        final saves = on._saves;
        final d = await on.find(q);
        final t = '$d';
        if (_over) return;
        // The real client never shows data from before its own saves, so an
        // answer that a save has overtaken is asked for again.
        if (on._saving == 0 && on._saves == saves) {
          if (t != _last) out.add(d);
          _last = t;
        }
      } catch (e) {
        if (_over) return;
        out.addError(e);
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 120));
    }
  }

  void stop() => _over = true;
}
