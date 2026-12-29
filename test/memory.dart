import 'dart:async';

import 'package:bridgr/cloud/cloud.dart';
import 'package:bridgr/domain/models.dart';

/// A stand-in server for screen tests: same documents, no access rules.
/// The rules themselves are tested in test/live.
class Memory {
  final docs = <String, Json>{};
  final users = <String, String>{};
  final _moved = StreamController<void>.broadcast(sync: true);
}

class Client implements Cloud {
  Client(this.on);
  final Memory on;
  final _changed = StreamController<void>.broadcast(sync: true);
  @override
  String? uid, email;
  @override
  Stream<void> get changed => _changed.stream;

  void _in(String e) {
    email = e;
    uid = 'u${on.users.keys.toList().indexOf(e)}';
    _changed.add(null);
  }

  @override
  Future<void> signUp(String e, String p) async {
    if (on.users.containsKey(e)) throw Trouble.of('EMAIL_EXISTS');
    on.users[e] = p;
    _in(e);
  }

  @override
  Future<void> signIn(String e, String p) async {
    if (on.users[e] != p) throw Trouble.of('INVALID_PASSWORD');
    _in(e);
  }

  @override
  Future<void> signOut() async {
    uid = email = null;
    _changed.add(null);
  }

  @override
  Future<void> sendReset(String email) async {}
  @override
  bool verified = false;
  @override
  Future<void> sendVerify() async {}
  @override
  Future<void> refresh() async => verified = true;
  @override
  Future<void> changePassword(String old, String fresh) async =>
      signIn(email!, old);
  @override
  Future<void> deleteAccount(String password) async {
    on.users.remove(email);
    await signOut();
  }

  Map<String, Json> _now(Find q) => {
    for (final e in on.docs.entries)
      if (q.one
          ? e.key == q.path
          : e.key.startsWith('${q.path}/') &&
                !e.key.substring(q.path.length + 1).contains('/') &&
                q.where.entries.every((w) => e.value[w.key] == w.value))
        e.key: Map.of(e.value),
  };

  @override
  Future<Map<String, Json>> find(Find q) async => _now(q);

  /// News about this collection arrives only after [arrive].
  String? late;
  void arrive() {
    late = null;
    on._moved.add(null);
  }

  @override
  Stream<Map<String, Json>> watch(Find q) {
    late final StreamController<Map<String, Json>> c;
    StreamSubscription<void>? s;
    var first = true;
    c = StreamController(
      onListen: () async {
        s = on._moved.stream.listen(
          (_) => first || q.path == late ? null : c.add(_now(q)),
        );
        // A real server takes a moment, and not every answer comes together.
        await Future<void>.delayed(
          Duration(milliseconds: 5 + q.key.hashCode % 90),
        );
        first = false;
        if (!c.isClosed) c.add(_now(q));
      },
      onCancel: () => s?.cancel(),
    );
    return c.stream;
  }

  void _write(List<Write> w) {
    for (final x in w) {
      switch (x) {
        case Put(:final data):
          on.docs[x.path] = {
            for (final e in data.entries)
              e.key: e.value is Stamp ? DateTime.now() : e.value,
          };
        case Drop():
          on.docs.remove(x.path);
        case Patch(:final fields):
          final d = on.docs[x.path];
          if (d == null) throw Trouble.of('NOT_FOUND');
          fields.forEach((k, v) {
            var at = d;
            for (final p in k.take(k.length - 1)) {
              at = at[p] = Map<String, dynamic>.from(at[p] ?? {});
            }
            final old = at[k.last];
            v is Gone
                ? at.remove(k.last)
                : at[k.last] = switch (v) {
                    Plus(:final n) => (old as int) + n,
                    Append(:final value) => [...(old as List), value],
                    _ => v,
                  };
          });
      }
    }
    on._moved.add(null);
  }

  /// When set, the server answers only after this completes.
  Future<void>? gate;
  @override
  Future<void> commit(List<Write> writes) async {
    if (gate != null) await gate;
    _write(writes);
  }

  @override
  Future<void> transact(
    List<String> reads,
    List<Write> Function(Map<String, Json?>) build,
  ) async => _write(build({for (final p in reads) p: on.docs[p]}));
}
