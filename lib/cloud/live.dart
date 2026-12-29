import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import '../domain/models.dart';
import '../domain/nudge.dart';
import '../domain/store.dart';
import '../domain/team.dart';
import 'cloud.dart';

/// The marketplace for signed-in people. Screens and business rules are the
/// ones in [Store]; this class keeps that data the same on every device.
///
/// Reading: each kind of document has a live channel. Whatever arrives is
/// turned back into the plain lists the screens already use.
///
/// Writing: a rule in [Store] changes those lists. [change] then works out
/// which documents differ from what the server last said, and sends only
/// those, all or nothing. If the server refuses, the lists go back.
class LiveStore extends Store {
  LiveStore(this.cloud, {super.prefs, super.clock}) {
    final l = jsonDecode(prefs?.getString(_lookKey) ?? '{}') as Map;
    lang = l['lang'] ?? 'en';
    readLook(l);
    nudging = nudgingOf(l['nudging']);
    closed = {...((l['closed'] as List?) ?? []).cast<String>()};
    brands = {...((l['brands'] as Map?) ?? {}).cast<String, String>()};
    picks = {...((l['picks'] as Map?) ?? {}).cast<String, String>()};
    _remembered = l['member'] ?? '';
    _account = cloud.changed.listen((_) => _sync());
    if (cloud case final Reach r) r.away.addListener(notifyListeners);
    _sync();
  }

  @override
  bool get offline => switch (cloud) {
    final Reach r => uid != '' && r.away.value,
    _ => false,
  };

  /// Asks the server for everything again.
  void retry() {
    _closeAll();
    _sync();
    notifyListeners();
  }

  static const _lookKey = 'bridgr.look';
  final Cloud cloud;
  late final StreamSubscription<void> _account;
  String _remembered = '';

  @override
  bool get live => true;
  @override
  bool get settledIn => role != Role.none || cloud.uid == null;

  String get uid => cloud.uid ?? '';
  String get pid => 'p_$uid';

  /// True once we know which workspaces this account has.
  bool ready = false;

  /// The family this account belongs to, if any.
  String? ownFamily;
  bool ownPractice = false, onTeam = false;

  /// Whose certificates are open on the team side.
  String _papersOf = '';

  /// Go straight in when there is only one workspace, but not right after
  /// someone chose to leave it.
  bool autoOpen = true;

  /// The page asked for before the account had loaded.
  String? wanted;
  bool get opening => _going != Role.none && role == Role.none;

  /// Adults who can open this family, by account. The first one set it up.
  Map<String, String> adults = {};
  bool get isFirstAdult => adults.isNotEmpty && adults.keys.first == uid;

  final _rand = math.Random.secure();
  String _random(
    int n, [
    String from = 'abcdefghijklmnopqrstuvwxyz0123456789',
  ]) => List.generate(n, (_) => from[_rand.nextInt(from.length)]).join();

  @override
  String newId(String p) => p == 'd' ? pid : '$p${_random(18)}';

  /// Runs before signing out, while the account may still change its own data.
  Future<void> Function()? leaving;

  /// Where the server sends news, when this phone asked for it.
  Future<void> addPhone(String id, String token) => cloud.commit([
    Put('users/$uid/phones/$id', {'t': token, 'at': const Stamp()}),
  ]);
  Future<void> dropPhone(String id) =>
      cloud.commit([Drop('users/$uid/phones/$id')]);

  // ── Channels ─────────────────────────────────────────────────────────────
  final _on = <String, _Channel>{};
  final _refused = <String>{};
  Role _going = Role.none;
  bool _creating = false;
  String _for = '';

  List<Find> _wanted() {
    if (cloud.uid == null) return const [];
    final f = ownFamily;
    final team = {for (final d in _docsAt('visits')) d['c']}.contains(pid);
    return [
      Find.one('users/$uid'),
      Find.one('admins/$uid'),
      Find.one('providers/$pid'),
      const Find.one('config/app'),
      if (_going != Role.none) ...[
        const Find.one('config/rates'),
        const Find('notices'),
        const Find('products'),
        const Find('busy'),
        if (_going != Role.ops) ...[
          const Find('providers', {'seen': true}),
          const Find('reviews', {'hidden': false}),
          Find('tickets', {'uid': uid}),
          Find('reports', {'uid': uid}),
        ],
      ],
      if (_going == Role.family && f != null && !_creating) ...[
        Find.one('families/$f'),
        Find.one('stopped/$f'),
        Find('families/$f/members'),
        Find('families/$f/diary'),
        Find('families/$f/keeps'),
        Find('families/$f/reminders'),
        Find('families/$f/care'),
        for (final c in [
          'bookings', 'visits', 'orders', 'grants', 'messages', //
          'referrals', 'links',
        ])
          Find(c, {'f': f}),
        Find('alerts', {'to': 'f:$f'}),
        for (final m in _docsAt('families/$f/members'))
          if (_told('families/$f/members/${m['id']}') != null) ...[
            Find('families/$f/members/${m['id']}/records'),
            Find('families/$f/members/${m['id']}/measures'),
          ],
      ],
      if (_going == Role.provider) ...[
        for (final c in ['bookings', 'visits']) ...[
          Find(c, {'p': pid}),
          Find(c, {'c': pid}),
        ],
        for (final c in ['links', 'grants', 'messages']) Find(c, {'p': pid}),
        Find('referrals', {'from': pid}),
        Find('orders', {'s': pid}),
        Find('alerts', {'to': 'p:$pid'}),
        Find('bills', {'p': pid}),
        Find('providers/$pid/papers'),
        for (final g in _docsAt('grants'))
          if (!DateTime.parse(g['u']).isBefore(day(now))) ...[
            Find.one('families/${g['f']}/members/${g['m']}'),
            Find('families/${g['f']}/members/${g['m']}/records'),
            Find('families/${g['f']}/members/${g['m']}/measures'),
          ],
        if (team) const Find('providers', {'seen': true}),
      ],
      if (_going == Role.ops) ..._forStaff(),
    ];
  }

  /// Each colleague loads only what their role may open.
  List<Find> _forStaff() {
    final d = _doc('admins/$uid');
    if (d == null) return const [];
    final me = Staff.of({...d, 'id': uid});
    String ago(int days) => dayKey(addDays(day(now), -days));
    final reach = Area.values.where(
      (a) => me.isOwner || me.role == TeamRole.viewer || me.can(a),
    );
    return [
      const Find('admins'),
      const Find('squads'),
      const Find('providers'),
      Find('alerts', const {'to': 'ops'}),
      Find('alerts', {'to': 's:$uid'}),
      Find('reviews', const {}, ('at', ago(365))),
      if (me.sees(Area.bookings))
        Find('bookings', const {}, ('start', ago(125))),
      if (me.sees(Area.shop)) Find('orders', const {}, ('at', ago(125))),
      if (me.sees(Area.bookings) || me.sees(Area.shop)) ...[
        const Find('people'),
        const Find('stopped'),
      ],
      if (me.sees(Area.support)) Find('tickets', const {}, ('at', ago(365))),
      if (me.sees(Area.onboard)) const Find('leads'),
      if (me.sees(Area.money)) const Find('bills'),
      if (me.sees(Area.team)) ...[
        Find('log', const {}, ('at', ago(60))),
        const Find('staff_invites'),
      ],
      for (final a in reach) ...[
        Find('cases', {'area': a.name}),
        if (a == Area.money || a == Area.safety)
          Find('reports', {'area': a.name}),
      ],
      if (me.sees(Area.onboard) && _papersOf != '')
        Find('providers/$_papersOf/papers'),
    ];
  }

  /// Everything known directly under a collection, from every channel.
  Iterable<Json> _docsAt(String collection) =>
      _pathsAt(collection).map((e) => e.value);
  Iterable<MapEntry<String, Json>> _pathsAt(String collection) sync* {
    final seen = <String>{};
    for (final e in _unseen.entries) {
      if (e.key.lastIndexOf('/') != collection.length ||
          !e.key.startsWith(collection)) {
        continue;
      }
      seen.add(e.key);
      if (e.value.doc != null) yield MapEntry(e.key, e.value.doc!);
    }
    for (final c in _on.values) {
      for (final e in c.docs.entries) {
        final cut = e.key.lastIndexOf('/');
        if (cut == collection.length &&
            e.key.startsWith(collection) &&
            seen.add(e.key)) {
          yield e;
        }
      }
    }
  }

  Json? _doc(String path) {
    final u = _unseen[path];
    return u == null ? _told(path) : u.doc;
  }

  /// What the server last told us, without our own changes on top.
  Json? _told(String path) {
    for (final c in _on.values) {
      final d = c.docs[path];
      if (d != null) return d;
    }
    return null;
  }

  /// Our own changes that no channel has shown yet. They lie on top of what
  /// arrives, so older news never undoes what was just tapped.
  final _unseen = <String, _Unseen>{};

  Map<String, _Unseen> _cover(List<Write> w) {
    final mine = <String, _Unseen>{};
    for (final x in w) {
      mine[x.path] = _Unseen(_told(x.path), after(_doc(x.path), x));
    }
    _unseen.addAll(mine);
    return mine;
  }

  /// Lifts each saved change once a channel shows it. Some never will, such as
  /// an alert to someone else, so those go after a few seconds.
  void _lift() => _unseen.removeWhere(
    (k, u) =>
        u.saved != null &&
        (!same(_told(k), u.before) || u.saved!.elapsed.inSeconds >= 3),
  );

  /// Opens and closes channels. True when something was closed.
  bool _sync() {
    var closed = false;
    if (_for != uid) {
      // Someone else, or no one: nothing of the last person may remain.
      _closeAll();
      _for = uid;
      _going = Role.none;
      ready = false;
      autoOpen = true;
      _apply();
    }
    final want = {for (final q in _wanted()) q.key: q};
    for (final k in _on.keys.toList()) {
      if (want.containsKey(k)) continue;
      _on.remove(k)!.sub?.cancel();
      closed = true;
    }
    _refused.removeWhere((k) => !want.containsKey(k));
    for (final e in want.entries) {
      if (_on.containsKey(e.key) || _refused.contains(e.key)) continue;
      final c = _on[e.key] = _Channel();
      c.sub = cloud.watch(e.value).listen((d) {
        c
          ..docs = d
          ..loaded = true;
        _applySoon();
      }, onError: (Object x) => _refuse(e.key, e.value));
    }
    return closed;
  }

  void _closeAll() {
    for (final c in _on.values) {
      c.sub?.cancel();
    }
    _on.clear();
    _unseen.clear();
    _refused.clear();
  }

  void _refuse(String key, Find q) {
    _on.remove(key)?.sub?.cancel();
    _refused.add(key);
    if (q.path == 'families/$ownFamily') {
      // Another adult removed us, or the family was erased.
      ownFamily = null;
      _going = Role.none;
      problem = 'You no longer have access to this family.';
      unawaited(
        cloud
            .commit([
              Put('users/$uid', const {'family': null}),
            ])
            .catchError((_) {}),
      );
      _on['users/$uid?']?.docs = {};
    }
    _applySoon();
  }

  Timer? _t;
  void _applySoon() => _t ??= Timer(const Duration(milliseconds: 15), () {
    _t = null;
    _apply();
    // What a closed channel showed must go at once, not at the next update.
    if (_sync()) _apply();
  });

  // ── From documents to lists ──────────────────────────────────────────────
  final _seen = <String>{};
  final _links = <String>{};

  /// Facts frozen on a booking that the plain model does not carry.
  final _frozen = <String, Json>{};

  /// Keeps the object a screen may be holding when nothing about it changed.
  static List<X> _keep<X>(
    List<X> old,
    Iterable<X> fresh,
    String Function(X) id,
    Json Function(X) json,
  ) {
    final by = {for (final x in old) id(x): x};
    return [
      for (final x in fresh)
        if (by[id(x)] case final X o when same(json(o), json(x))) o else x,
    ];
  }

  /// Skips a document that makes no sense, so nothing one person writes can
  /// stop another person's app.
  static List<X> _read<X>(Iterable<Json> docs, X Function(Json) of) {
    final out = <X>[];
    for (final d in docs) {
      try {
        out.add(of(d));
      } catch (_) {}
    }
    return out;
  }

  void _apply() {
    _lift();
    final me = _doc('users/$uid');
    if (_on['users/$uid?']?.loaded == true && !_creating) {
      ownFamily = me?['family'];
    }
    onTeam = switch (_doc('admins/$uid')) {
      null => false,
      final d => d['active'] != false,
    };
    ownPractice = _doc('providers/$pid') != null;
    ready =
        cloud.uid != null &&
        [
          'users/$uid?',
          'admins/$uid?',
          'providers/$pid?',
        ].every((k) => _on[k]?.loaded == true || _refused.contains(k));

    final provs = {for (final d in _pathsAt('providers')) d.key: d.value};
    _seen
      ..clear()
      ..addAll([
        for (final d in provs.values)
          if (d['seen'] == true) d['id'] as String,
      ]);
    providers = _keep(
      providers,
      _read(provs.values, Provider.of),
      (x) => x.id,
      (x) => x.toJson(),
    );
    rates = {
      'visit': 10, 'home': 15, 'test': 12, 'shop': 12, //
      ...?_doc('config/rates')?.cast<String, int>(),
    };
    taken
      ..clear()
      ..addAll({
        for (final d in _pathsAt('busy'))
          d.key.split('/').last: {
            for (final e in d.value.entries)
              if (e.value is List && RegExp(r'^d\d{8}$').hasMatch(e.key))
                '${e.key.substring(1, 5)}-${e.key.substring(5, 7)}-${e.key.substring(7)}':
                    {...(e.value as List).cast<int>()},
          },
      });

    _frozen.clear();
    final visits = {for (final d in _pathsAt('visits')) d.key: d.value};
    Json frozen(String id, Json b) {
      final v = visits['visits/$id'] ?? const {};
      _frozen[id] = {
        'c': b['c'],
        'who': v['who'],
        'kid': v['kid'],
        'tel': v['tel'],
      };
      return v;
    }

    // A booking and its visit arrive separately. Until the visit is here nobody
    // knows who it is for, and a report written then would have no home.
    final apart =
        _going == Role.ops || _refused.any((k) => k.startsWith('visits'));
    bool whole(Json d) =>
        apart ||
        !_open3.contains(d['status']) ||
        visits.containsKey('visits/${d['id']}');

    bookings = _keep(
      bookings,
      _read(
        _docsAt('bookings').where(whole),
        (d) =>
            Booking.of({'m': '', ...d, ...frozen(d['id'], d), 'id': d['id']}),
      ),
      (x) => x.id,
      (x) => x.toJson(),
    );
    orders = _keep(
      orders,
      _read(_docsAt('orders'), Order.of),
      (x) => x.id,
      (x) => x.toJson(),
    );
    products = _keep(
      products,
      _read(_docsAt('products'), Product.of),
      (x) => x.id,
      (x) => x.toJson(),
    );
    grants = _keep(
      grants,
      _read(_docsAt('grants'), Grant.of),
      _grantId,
      (x) => x.toJson(),
    );
    messages = _keep(
      messages,
      _read(_docsAt('messages'), (j) => Message.of(j)..id = j['id']),
      (x) => x.id,
      (x) => x.toJson(),
    );
    referrals = _keep(
      referrals,
      _read(_docsAt('referrals'), Referral.of),
      (x) => x.id,
      (x) => x.toJson(),
    );
    reviews = _keep(
      reviews,
      _read(_docsAt('reviews'), Review.of),
      (x) => x.id,
      (x) => x.toJson(),
    )..sort((a, b) => b.at.compareTo(a.at));
    alerts = _keep(
      alerts,
      _read(_docsAt('alerts'), (j) => Alert.of(j)..id = j['id']),
      (x) => x.id,
      (x) => x.toJson(),
    )..sort((a, b) => b.at.compareTo(a.at));
    tickets = _keep(
      tickets,
      _read(_docsAt('tickets'), Ticket.of),
      (x) => x.id,
      (x) => x.toJson(),
    )..sort((a, b) => b.at.compareTo(a.at));

    _applyTeam();
    if (!_creating && !_starting) _applyFamilies(visits.values);
    _open();
    _base = _docs();
    notifyListeners();
  }

  void _applyTeam() {
    List<X> list<X>(
      List<X> old,
      String at,
      X Function(Json) of,
      String Function(X) id,
      Json Function(X) json,
    ) => _keep(old, _read(_docsAt(at), of), id, json);

    staffId = _going == Role.ops ? uid : '';
    staff = _keep(
      staff,
      _read([
        for (final e in _pathsAt('admins'))
          {...e.value, 'id': e.key.split('/').last},
      ], Staff.of),
      (x) => x.id,
      (x) => x.toJson(),
    )..sort((a, b) => a.name.compareTo(b.name));
    staffInvites = list(
      staffInvites,
      'staff_invites',
      StaffInvite.of,
      (x) => x.code,
      (x) => x.toJson(),
    );
    squads = list(squads, 'squads', Squad.of, (x) => x.id, (x) => x.toJson());
    cases = list(cases, 'cases', Case.of, (x) => x.id, (x) => x.toJson());
    log = list(log, 'log', LogLine.of, (x) => x.id, (x) => x.toJson())
      ..sort((a, b) => b.at.compareTo(a.at));
    leads = list(leads, 'leads', Lead.of, (x) => x.id, (x) => x.toJson());
    reports = list(
      reports,
      'reports',
      Report.of,
      (x) => x.id,
      (x) => x.toJson(),
    )..sort((a, b) => b.at.compareTo(a.at));
    bills = list(bills, 'bills', Bill.of, (x) => x.id, (x) => x.toJson());
    notices = list(
      notices,
      'notices',
      Notice.of,
      (x) => x.id,
      (x) => x.toJson(),
    )..sort((a, b) => b.at.compareTo(a.at));
    stops = list(stops, 'stopped', Stop.of, (x) => x.id, (x) => x.toJson());
    papers = [
      for (final p in {pid, _papersOf})
        ..._read(_docsAt('providers/$p/papers'), Paper.of),
    ];
    config = AppConfig.of(_doc('config/app') ?? {});
    blocks = {
      for (final e in _pathsAt('links')) ...[
        if (e.value['stopF'] == true) '${e.key.split('/').last}_f',
        if (e.value['stopP'] == true) '${e.key.split('/').last}_p',
      ],
    };
  }

  @override
  List<Contact> get contacts =>
      role == Role.ops ? _read(_docsAt('people'), Contact.of) : super.contacts;

  @override
  void openPapers(String providerId) {
    if (_papersOf == providerId) return;
    _papersOf = providerId;
    _sync();
  }

  void _applyFamilies(Iterable<Json> visits) {
    final f = ownFamily;
    final fresh = <Family>[];
    final recs = <Json>[], meas = <Json>[];
    _links.clear();
    adults = {};
    void of(String f, String m) {
      recs.addAll(_docsAt('families/$f/members/$m/records'));
      meas.addAll(_docsAt('families/$f/members/$m/measures'));
    }

    if (_going == Role.family && f != null) {
      final d = _doc('families/$f');
      _links.addAll(_docsAt('links').map((l) => l['p'] as String));
      if (d != null) {
        final names = Map<String, dynamic>.from(d['names'] ?? {});
        adults = {
          for (final u in (d['uids'] as List).cast<String>())
            u: names[u] as String? ?? 'Adult',
        };
        final members =
            _read(_docsAt('families/$f/members'), Member.of).toList()
              ..sort((a, b) {
                if (a.isChild != b.isChild) return a.isChild ? 1 : -1;
                return (b.dob ?? DateTime(1900)).compareTo(
                  a.dob ?? DateTime(1900),
                );
              });
        fresh.add(Family.of({...d, 'id': f})..members.addAll(members));
        for (final m in members) {
          of(f, m.id);
        }
      }
      final care = _docsAt('families/$f/care').toList();
      meas.addAll(care.where((x) => privateKinds.contains(x['k'])));
      final state = _doc('families/$f/care/state');
      carts = {f: Map<String, int>.from(state?['cart'] ?? {})};
      reached = {...((state?['reached'] as List?) ?? []).cast<String>()};
      diary = _keep(
        diary,
        _read(_docsAt('families/$f/diary'), DiaryEntry.of),
        (x) => x.id,
        (x) => x.toJson(),
      );
      keeps = _keep(
        keeps,
        _read(_docsAt('families/$f/keeps'), Keep.of),
        (x) => x.id,
        (x) => x.toJson(),
      );
      reminders = _keep(
        reminders,
        _read(_docsAt('families/$f/reminders'), Reminder.of),
        (x) => x.id,
        (x) => x.toJson(),
      );
    } else {
      carts = {};
      reached = {};
      diary = [];
      keeps = [];
      reminders = [];
      if (_going == Role.provider) {
        final by = <String, Family>{};
        for (final l in _docsAt('links')) {
          by[l['f']] = Family(
            id: l['f'],
            name: l['fam'],
            phone: '',
            city: l['city'] ?? '',
            state: l['state'],
            governmentSchedule: l['gov'] ?? false,
          );
        }
        for (final v in visits) {
          final String id = v['f'], m = v['m'];
          final fam = by[id] ??= Family(
            id: id,
            name: 'Family of ${v['who']}',
            phone: '',
            city: '',
          );
          if (fam.phone == '') fam.phone = v['tel'] ?? '';
          if (fam.member(m) != null) continue;
          final shared = _doc('families/$id/members/$m');
          fam.members.add(
            shared != null
                ? Member.of(shared)
                : Member(
                    id: m,
                    name: v['who'] ?? '',
                    role: v['kid'] == true
                        ? MemberRole.child
                        : MemberRole.mother,
                  ),
          );
          of(id, m);
        }
        fresh.addAll(by.values);
      }
    }
    families = _keep(families, fresh, (x) => x.id, (x) => x.toJson());
    _home
      ..clear()
      ..addAll({
        for (final x in families)
          for (final m in x.members) m.id: x.id,
      });
    records = _keep(
      records,
      _read(recs, HealthRecord.of),
      (x) => x.id,
      (x) => x.toJson(),
    );
    measures = _keep(
      measures,
      _read(meas, (j) => Measure.of(j)..id = j['id']),
      (x) => x.id,
      (x) => x.toJson(),
    );
  }

  final _home = <String, String>{};

  /// A new family is on screen already; its channels have not answered yet.
  bool get _starting =>
      role == Role.family &&
      ownFamily != null &&
      [
        'families/$ownFamily?',
        'families/$ownFamily/members?',
      ].any((k) => _on[k]?.loaded != true && !_refused.contains(k));

  /// Opens the workspace once its data is here, and closes it if it is gone.
  void _open() {
    if (_creating) return;
    final loaded = _on.entries.every(
      (e) => e.value.loaded || e.key.contains('/members/'),
    );
    final there = switch (_going) {
      Role.family => families.isNotEmpty,
      Role.provider => providers.any((p) => p.id == pid),
      Role.ops => onTeam,
      Role.none => false,
    };
    if (role != Role.none) {
      if (_starting) return;
      if (role == Role.provider && _on['providers/$pid?']?.loaded != true) {
        return;
      }
      if (!there) role = Role.none;
      if (role == Role.family) familyId = ownFamily ?? '';
      return;
    }
    if (!loaded || !there) return;
    role = _going;
    familyId = _going == Role.family ? ownFamily! : '';
    providerId = _going == Role.provider ? pid : '';
    if (_going == Role.family) {
      final m = family.members;
      memberId = family.member(_remembered) != null
          ? _remembered
          : (m.isEmpty ? '' : m.first.id);
    }
    scheduleMicrotask(_tidy);
  }

  /// Old alerts and past busy days are of no use to anyone.
  void _tidy() {
    final old = addDays(day(now), -60);
    final w = <Write>[
      for (final a in alerts)
        if (a.at.isBefore(old) && a.id != '') Drop('alerts/${a.id}'),
      if (_going == Role.provider && _doc('busy/$pid') != null)
        for (final k in taken[pid]!.keys)
          if (k.compareTo(dayKey(now)) < 0)
            Patch('busy/$pid', {
              ['d${k.replaceAll('-', '')}']: const Gone(),
            }),
    ];
    if (w.isNotEmpty) {
      unawaited(cloud.commit(w.take(200).toList()).catchError((_) {}));
    }
  }

  // ── From lists to documents ──────────────────────────────────────────────
  Map<String, Json> _base = {};

  static String _grantId(Grant g) =>
      '${g.familyId}_${g.memberId}_${g.providerId}';
  static String _dayField(DateTime d) => 'd${dayKey(d).replaceAll('-', '')}';

  Map<String, Json> _docs() {
    final d = <String, Json>{};
    for (final f in families) {
      final at = 'families/${f.id}';
      if (role == Role.family) {
        d[at] = {
          'id': f.id, 'name': f.name, 'phone': f.phone, //
          'city': f.city, 'state': f.state,
          'address': f.address, 'gov': f.governmentSchedule,
          'saved': f.saved.toList(),
        };
        d['$at/care/state'] = {
          'cart': {...?carts[f.id]},
          'reached': reached.toList(),
        };
        for (final p in _links) {
          d['links/${f.id}_$p'] = {
            'f': f.id, 'p': p, 'fam': f.name, //
            'city': f.city, 'state': f.state,
            'gov': f.governmentSchedule,
            'stopF': blocks.contains('${f.id}_${p}_f'),
          };
        }
        d['people/${f.id}'] = Contact(
          f.id,
          f.name,
          f.city,
          f.state,
          f.phone,
        ).toJson();
      }
      for (final m in f.members) {
        d['$at/members/${m.id}'] = m.toJson();
        _home[m.id] = f.id;
      }
    }
    for (final r in records) {
      final f = _home[r.memberId];
      if (f != null) {
        d['families/$f/members/${r.memberId}/records/${r.id}'] = r.toJson();
      }
    }
    for (final x in measures) {
      final f = _home[x.memberId];
      if (f == null) continue;
      if (x.id == '') x.id = newId('w');
      // Her mood and her periods are never part of what a provider can open.
      final at = privateKinds.contains(x.kind)
          ? 'families/$f/care/${x.kind}_${x.id}'
          : 'families/$f/members/${x.memberId}/measures/${x.id}';
      d[at] = {...x.toJson(), 'id': x.id};
    }
    if (role == Role.family) {
      for (final x in diary) {
        d['families/$familyId/diary/${x.id}'] = x.toJson();
      }
      for (final x in keeps) {
        d['families/$familyId/keeps/${x.id}'] = x.toJson();
      }
      for (final x in reminders) {
        d['families/$familyId/reminders/${x.id}'] = x.toJson();
      }
    }
    for (final g in grants) {
      d['grants/${_grantId(g)}'] = {
        ...g.toJson(),
        'ut': addDays(day(g.until), 1),
      };
    }
    for (final p in providers) {
      d['providers/${p.id}'] = {
        ...p.toJson(),
        'prices': {for (final s in p.services) s.id: s.price},
        'seen': _seen.contains(p.id),
      };
    }
    for (final b in bookings) {
      final z = _frozen[b.id] ??= {
        'c': provider(b.providerId)?.clinicId,
        'who': familyBy(b.familyId)?.member(b.memberId)?.name ?? '',
        'kid': familyBy(b.familyId)?.member(b.memberId)?.isChild ?? false,
        'tel': familyBy(b.familyId)?.phone ?? '',
      };
      final j = b.toJson();
      d['bookings/${b.id}'] = {
        for (final k in const [
          'id', 'f', 'p', 'lines', 'start', 'min', 'mode', 'at', //
          'status', 'pay', 'paid', 'refunded', 'told', 'owed', 'back', 'pct',
        ])
          k: j[k],
        'c': z['c'],
        'day': _dayField(b.start),
        'cells': Store.cellsOf(b.start, b.minutes).toList(),
      };
      d['visits/${b.id}'] = {
        for (final k in const [
          'f', 'p', 'm', 'address', 'reason', 'planItem', 'note', //
          'followUp', 'link',
        ])
          k: j[k],
        ...z,
      };
    }
    for (final o in orders) {
      d['orders/${o.id}'] = {
        ...o.toJson(),
        'qty': {for (final l in o.lines) l.ref: l.qty},
        'prices': {for (final l in o.lines) l.ref: l.price},
      };
    }
    for (final p in products) {
      d['products/${p.id}'] = p.toJson();
    }
    for (final r in reviews) {
      d['reviews/${r.id}'] = r.toJson();
    }
    for (final m in messages) {
      if (m.id == '') m.id = newId('n');
      d['messages/${m.id}'] = {...m.toJson(), 'id': m.id};
    }
    for (final r in referrals) {
      d['referrals/${r.id}'] = r.toJson();
    }
    for (final a in alerts) {
      if (a.id == '') a.id = newId('a');
      d['alerts/${a.id}'] = {...a.toJson(), 'id': a.id};
    }
    for (final t in tickets) {
      d['tickets/${t.id}'] = t.toJson();
    }
    d['config/rates'] = {...rates};
    d['config/app'] = config.toJson();
    if (role == Role.provider) {
      for (final e in _pathsAt('links')) {
        d[e.key] = {'stopP': blocks.contains('${e.key.split('/').last}_p')};
      }
    }
    for (final x in papers) {
      d['providers/${x.providerId}/papers/${x.id}'] = x.toJson();
    }
    for (final x in staff) {
      d['admins/${x.id}'] = x.toJson();
    }
    for (final x in squads) {
      d['squads/${x.id}'] = x.toJson();
    }
    for (final x in cases) {
      d['cases/${x.id}'] = x.toJson();
    }
    for (final x in log) {
      d['log/${x.id}'] = x.toJson();
    }
    for (final x in leads) {
      d['leads/${x.id}'] = x.toJson();
    }
    for (final x in reports) {
      d['reports/${x.id}'] = x.toJson();
    }
    for (final x in bills) {
      d['bills/${x.id}'] = x.toJson();
    }
    for (final x in notices) {
      d['notices/${x.id}'] = x.toJson();
    }
    for (final x in stops) {
      d['stopped/${x.id}'] = x.toJson();
    }
    return d;
  }

  static final _erasable = RegExp(
    r'^(families/[^/]+/(members|diary|keeps|reminders|care/(mood|period|cycle|sign|water|strip|loss)_)|grants/|products/|notices/|stopped/|squads/|leads/|providers/[^/]+/papers/)',
  );

  List<Write> _diff(Map<String, Json> was, Map<String, Json> now) {
    final out = <Write>[];
    // The order that explains a change in stock, and the provider who speaks
    // in an alert to a family.
    final fresh = [
      for (final e in now.entries)
        if (!identical(was[e.key], e.value) && !same(was[e.key], e.value)) e,
    ];
    String order(String product) =>
        [
          for (final e in fresh)
            if (e.key.startsWith('orders/') &&
                (e.value['qty'] as Map).containsKey(product))
              e.value['id'] as String,
        ].firstOrNull ??
        '';
    String voice(String f) =>
        [
          for (final e in fresh)
            if (e.value['f'] == f)
              if (e.key.startsWith('bookings/'))
                e.value['p'] as String
              else if (e.key.startsWith('referrals/'))
                e.value['from'] as String,
        ].firstOrNull ??
        pid;

    for (final e in fresh) {
      final path = e.key, j = e.value, old = was[path];
      final part = path.split('/');
      if (path.endsWith('/care/state') || path.startsWith('config/')) {
        out.add(Put(path, j));
      } else if (old == null &&
          part.first == 'links' &&
          role == Role.provider) {
        // The link itself is the family's; it reached us a moment ago.
        if (j['stopP'] == true) {
          out.add(
            Patch(path, const {
              ['stopP']: true,
            }),
          );
        }
      } else if (old == null) {
        final to = part.first == 'alerts' ? (j['to'] as String) : '';
        out.add(
          Put(path, {
            ...j,
            if (part.first == 'families' && part.length == 2) ...{
              'uids': [uid],
              'names': {uid: j['name']},
              'code': '',
            },
            if (part.first == 'tickets' || part.first == 'reports') 'uid': uid,
            if (part.first == 'log') 'ut': const Stamp(),
            if (part.first == 'products') 'by': '',
            if (to.startsWith('p:')) ...{
              'p': to.substring(2),
              'f': ownFamily ?? '',
            },
            if (to.startsWith('f:')) ...{
              'f': to.substring(2),
              'p': voice(to.substring(2)),
            },
            if (part.contains('records') && part.last.startsWith('r_'))
              'b': part.last.substring(2),
          }),
        );
      } else {
        final f = <List<String>, Object?>{};
        for (final k in {...old.keys, ...j.keys}) {
          final a = old[k], b = j[k];
          if (same(a, b)) continue;
          if (k == 'done') {
            for (final i in {...(a as Map).keys, ...(b as Map).keys}) {
              if (!same(a[i], b[i])) {
                f[[k, i as String]] = b.containsKey(i) ? b[i] : const Gone();
              }
            }
          } else if (part.first == 'products' &&
              k == 'stock' &&
              role == Role.family) {
            f[[k]] = Plus((b as int) - (a as int));
            f[const ['by']] = order(part.last);
          } else {
            f[[k]] = b;
          }
        }
        if (part.first == 'families' &&
            part.length == 4 &&
            role == Role.provider) {
          for (final x in fresh) {
            if (x.key.startsWith('visits/') && x.value['m'] == part.last) {
              f[const ['via']] = x.key.split('/').last;
            }
          }
          // Only the care-plan step can be ticked from this side.
          if (f.length < 2) continue;
        }
        out.add(Patch(path, f));
      }
    }
    for (final k in was.keys) {
      if (!now.containsKey(k) && _erasable.hasMatch(k)) out.add(Drop(k));
    }
    return out;
  }

  // ── Sending ──────────────────────────────────────────────────────────────
  Future<bool> _last = Future.value(true);
  final _flying = <Future<bool>>{};

  /// Completes when everything sent so far has been answered.
  Future<void> get settled async {
    while (_flying.isNotEmpty) {
      await Future.wait(_flying.toList());
    }
  }

  @override
  void change([void Function()? f]) {
    f?.call();
    if (role == Role.family) {
      _links.addAll([
        for (final b in bookings) ...[
          b.providerId,
          ?provider(b.providerId)?.clinicId,
        ],
        for (final o in orders) o.sellerId,
        for (final m in messages) m.providerId,
        for (final x in blocks)
          if (x.startsWith('${familyId}_') && x.endsWith('_f'))
            x.substring(familyId.length + 1, x.length - 2),
      ]);
    }
    final now = _docs(), was = _base;
    final w = _diff(was, now);
    _base = now;
    if (w.isNotEmpty) {
      late final Future<bool> x;
      x = _send(w, was, now).whenComplete(() => _flying.remove(x));
      _flying.add(x);
      _last = x;
    }
    notifyListeners();
    unawaited(save());
  }

  @override
  Future<void> save() async {
    await prefs?.setString(
      _lookKey,
      jsonEncode({
        'lang': lang,
        'shade': shade,
        'textSize': textSize,
        'nudging': [for (final x in nudging) x.name],
        'closed': closed.toList(),
        'brands': brands,
        'picks': picks,
        'member': memberId == '' ? _remembered : memberId,
      }),
    );
  }

  /// Bookings and orders one account can make in 24 hours. The access rules
  /// enforce the same number.
  static const mostPerDay = 10;

  /// Adds one to this account's count, or says no when it is used up.
  Write _count(Json? c, String id) {
    final at = 'limits/$uid';
    final from = switch (c?['t']) {
      final DateTime d => d,
      final Object x => (x as dynamic).toDate() as DateTime,
      null => null,
    };
    if (from == null ||
        from.isBefore(DateTime.now().subtract(const Duration(days: 1)))) {
      return Put(at, {'t': const Stamp(), 'n': 1, 'last': id});
    }
    final n = (c!['n'] as int) + 1;
    if (n > mostPerDay) {
      throw const Trouble(
        'You have made $mostPerDay bookings and orders in one day, which is the most Bridgr allows. Try again tomorrow. If it cannot wait, call 108 or go in.',
      );
    }
    return Patch(at, {
      const ['n']: n,
      const ['last']: id,
    });
  }

  static const _times = {'status', 'start', 'day', 'cells'};
  static const _open3 = {'requested', 'confirmed', 'started'};

  Future<bool> _send(
    List<Write> w,
    Map<String, Json> was,
    Map<String, Json> now,
  ) async {
    // A booking that takes or frees time also changes the provider's busy
    // page, in the same step, so two families can never hold one slot.
    final b = [
      for (final x in w)
        // Money alone changes no times.
        if (x.path.startsWith('bookings/') &&
            (x is! Patch || x.fields.keys.any((k) => _times.contains(k.first))))
          x.path,
    ].firstOrNull;
    final mine = _cover(w);
    // Something new is counted, in the same step, so nobody can flood a
    // provider with requests.
    final o = [
      for (final x in w)
        if (x is Put && x.path.startsWith('orders/')) x.path.split('/').last,
    ].firstOrNull;
    final limit = 'limits/$uid';
    Future<void> go(List<Write> w) => b != null
        ? _withBusy(w, b, was[b], now[b]!)
        : (o == null
              ? cloud.commit(w)
              : cloud.transact([
                  limit,
                ], (found) => [...w, _count(found[limit], o)]));
    try {
      try {
        await go(w);
      } on Trouble catch (e) {
        final rest = w
            .where(
              (x) =>
                  !(x is Patch && RegExp(r'/members/[^/]+$').hasMatch(x.path)),
            )
            .toList();
        // The family may have removed this person since. The visit still counts.
        if (!e.denied || role != Role.provider || rest.length == w.length) {
          rethrow;
        }
        await go(rest);
      }
      for (final u in mine.values) {
        u.saved = Stopwatch()..start();
      }
      _applySoon();
      return true;
    } on Trouble catch (e) {
      _unseen.removeWhere((k, u) => identical(mine[k], u));
      problem = e.words;
      _apply();
      return false;
    }
  }

  Future<void> _withBusy(List<Write> w, String at, Json? old, Json b) async {
    final busy = 'busy/${b['p']}', limit = 'limits/$uid';
    const taken = Trouble(
      'Someone just took that time. Please choose another.',
      denied: true,
    );
    for (var tries = 0; ; tries++) {
      Json? has;
      try {
        return await cloud.transact([busy, if (old == null) limit], (found) {
          has = found[busy];
          final days = <String, Set<int>>{};
          Set<int> on(String k) =>
              days[k] ??= {...((has?[k] as List?) ?? []).cast<int>()};
          if (old != null && _open3.contains(old['status'])) {
            on(old['day']).removeAll(old['cells']);
          }
          final cells = (b['cells'] as List).cast<int>();
          if (_open3.contains(b['status'])) {
            if (cells.any(on(b['day']).contains)) throw taken;
            on(b['day']).addAll(cells);
          }
          final data = {
            for (final e in days.entries) e.key: e.value.toList()..sort(),
            'last': at.split('/').last,
          };
          return [
            ...w,
            if (old == null) _count(found[limit], at.split('/').last),
            if (has == null)
              Put(busy, data)
            else
              Patch(busy, {
                for (final e in data.entries) [e.key]: e.value,
              }),
          ];
        });
      } on Trouble catch (e) {
        if (!e.denied || identical(e, taken) || tries == 4) rethrow;
        // Refused because another booking arrived in between? Then try again:
        // it may be a different time on the same day.
        final fresh = (await cloud.find(Find.one(busy))).values.firstOrNull;
        if (same(fresh, has)) rethrow;
      }
    }
  }

  // ── Rules that need the server's answer ──────────────────────────────────
  /// A sheet may hold a booking from before the last update.
  Booking _now(Booking b) => booking(b.id) ?? b;

  @override
  Future<Booking?> book({
    required Provider p,
    required List<Service> services,
    required DateTime start,
    required String forMember,
    PayWith pay = PayWith.atVisit,
    String reason = '',
    String address = '',
    String? planItem,
    bool share = false,
  }) async {
    final b = await super.book(
      p: p,
      services: services,
      start: start,
      forMember: forMember,
      pay: PayWith.atVisit,
      reason: reason,
      address: address,
      planItem: planItem,
      share: share,
    );
    return b != null && await _last ? b : null;
  }

  @override
  Future<bool> move(Booking b, DateTime to, {required bool byFamily}) async =>
      await super.move(_now(b), to, byFamily: byFamily) && await _last;

  @override
  void accept(Booking b) => super.accept(_now(b));
  @override
  void decline(Booking b, String why) => super.decline(_now(b), why);
  @override
  void cancel(Booking b, {required bool byFamily}) =>
      super.cancel(_now(b), byFamily: byFamily);
  @override
  void sayPaid(Booking b) => super.sayPaid(_now(b));
  @override
  void gotMoney(Booking b) => super.gotMoney(_now(b));
  @override
  void noMoney(Booking b) => super.noMoney(_now(b));
  @override
  void sentBack(Booking b) => super.sentBack(_now(b));
  @override
  void setLink(Booking b, String link) => super.setLink(_now(b), link);
  @override
  void begin(Booking b) => super.begin(_now(b));
  @override
  void missed(Booking b) => super.missed(_now(b));
  @override
  void complete(
    Booking b, {
    required String note,
    DateTime? followUp,
    String? image,
  }) {
    final x = _now(b);
    // Never finish a visit whose report could not be saved.
    if (_home[x.memberId] == null) {
      problem = 'This visit is still loading. Please try again in a moment.';
      notifyListeners();
      return;
    }
    super.complete(x, note: note, followUp: followUp, image: image);
  }

  static const mostLines = 6;

  /// One order per seller, each sent on its own, so one seller running out
  /// does not stop the others.
  @override
  Future<List<Order>> checkout(String address, PayWith pay) async {
    final by = <String, Map<String, int>>{};
    cart.forEach((id, q) {
      final p = product(id);
      if (p != null) (by[p.sellerId] ??= {})[id] = q;
    });
    if (by.values.any((x) => x.length > mostLines)) {
      problem =
          'Order up to $mostLines different things from one seller at a time.';
      notifyListeners();
      return [];
    }
    final made = <Order>[];
    for (final seller in by.keys) {
      final rest = {...cart}..removeWhere((k, _) => by[seller]!.containsKey(k));
      carts[familyId] = {...by[seller]!};
      final o = await super.checkout(address, PayWith.atVisit);
      if (!await _last) break;
      made.addAll(o);
      if (rest.isNotEmpty) change(() => carts[familyId] = rest);
    }
    return made;
  }

  @override
  void verify(Provider p, Verification to, [String note = '']) {
    if (to == Verification.live) _seen.add(p.id);
    super.verify(p, to, note);
  }

  // ── Workspaces ───────────────────────────────────────────────────────────
  void go(Role r) {
    _going = r;
    role = Role.none;
    _apply();
    _sync();
  }

  /// Opens the side a page belongs to, for news tapped outside the app.
  Future<bool> sideOf(String route) async {
    final r = switch (route.split('/').elementAtOrNull(1)) {
      'f' => Role.family,
      'p' => Role.provider,
      'o' => Role.ops,
      _ => Role.none,
    };
    for (var i = 0; i < 100 && !ready; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    final mine = switch (r) {
      Role.family => ownFamily != null,
      Role.provider => ownPractice,
      Role.ops => onTeam,
      _ => false,
    };
    if (!mine) return false;
    try {
      await _become(r);
      return true;
    } on Trouble {
      return false;
    }
  }

  @override
  void enterFamily(String id) {
    if (id == ownFamily) return go(Role.family);
    _creating = true;
    _going = role = Role.family;
    ownFamily = familyId = id;
    memberId = family.members.isEmpty ? '' : family.members.first.id;
    unawaited(_create(id));
  }

  Future<void> _create(String id) async {
    final now = _docs(), was = _base;
    final w = [
      Put('users/$uid', {'family': id}),
      ..._diff(was, now),
    ];
    _base = now;
    notifyListeners();
    final x = _send(w, was, now);
    _flying.add(x);
    final ok = await x;
    _flying.remove(x);
    _creating = false;
    if (!ok) {
      ownFamily = null;
      _going = role = Role.none;
      _apply();
    }
    _sync();
  }

  @override
  void enterProvider(String id) {
    if (id != pid) return;
    _going = role = Role.provider;
    providerId = pid;
    ownPractice = true;
    notifyListeners();
    _sync();
  }

  @override
  void enterOps() => go(Role.ops);

  @override
  void leave() {
    autoOpen = false;
    _going = role = Role.none;
    _sync();
    _apply();
  }

  // ── Family adults ────────────────────────────────────────────────────────
  @override
  void clearAlerts(List<Alert> list) {
    super.clearAlerts(list);
    final gone = [
      for (final a in list)
        if (a.id != '') Drop('alerts/${a.id}'),
    ];
    _try(() async {
      for (var i = 0; i < gone.length; i += 200) {
        await cloud.commit(gone.skip(i).take(200).toList());
      }
    });
  }

  Future<bool> _try(Future<void> Function() f) async {
    try {
      await f();
      return true;
    } on Trouble catch (e) {
      problem = e.words;
      notifyListeners();
      return false;
    }
  }

  /// A code another adult can use once, within a week. No I, L, O, 0 or 1.
  Future<String?> invite() async {
    final code = _random(12, 'ABCDEFGHJKMNPQRSTUVWXYZ23456789');
    final ok = await _try(
      () => cloud.commit([
        Put('invites/$code', {
          'f': ownFamily,
          'ut': now.add(const Duration(days: 7)),
        }),
      ]),
    );
    return ok
        ? '${code.substring(0, 4)}-${code.substring(4, 8)}-${code.substring(8)}'
        : null;
  }

  Future<bool> join(String typed, String name) => _try(() async {
    final code = typed.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');
    const no = Trouble(
      'This code is not right, or it has been used or run out. Ask for a new one.',
    );
    if (code.length < 10) throw no;
    final i = (await cloud.find(Find.one('invites/$code'))).values.firstOrNull;
    if (i == null) throw no;
    final String f = i['f'];
    try {
      await cloud.commit([
        Patch('families/$f', {
          const ['uids']: Append(uid),
          ['names', uid]: name.trim(),
          const ['code']: code,
        }),
        Drop('invites/$code'),
        Put('users/$uid', {'family': f}),
      ]);
    } on Trouble catch (e) {
      throw e.denied ? no : e;
    }
    ownFamily = f;
    go(Role.family);
  });

  /// The first adult can remove others; anyone can leave.
  Future<bool> removeAdult(String who) => _try(() async {
    await cloud.commit([
      Patch('families/$ownFamily', {
        const ['uids']: [
          for (final u in adults.keys)
            if (u != who) u,
        ],
        ['names', who]: const Gone(),
      }),
      if (who == uid) Put('users/$uid', const {'family': null}),
    ]);
    if (who == uid) {
      ownFamily = null;
      leave();
    }
  });

  // ── The Bridgr team ──────────────────────────────────────────────────────
  @override
  Future<StaffInvite?> inviteStaff(
    String name,
    TeamRole role,
    Set<Area> areas,
    Set<String> squads,
  ) async {
    final x = StaffInvite(
      _random(12, 'ABCDEFGHJKMNPQRSTUVWXYZ23456789'),
      name,
      role,
      areas,
      squads,
      addDays(day(now), 7),
    );
    final ok = await _try(
      () => cloud.commit([
        Put('staff_invites/${x.code}', {...x.toJson(), 'ut': x.until}),
      ]),
    );
    return ok ? x : null;
  }

  @override
  Future<void> dropInvite(StaffInvite x) =>
      _try(() => cloud.commit([Drop('staff_invites/${x.code}')]));

  /// Uses a colleague's code. The role was decided when it was made.
  Future<bool> joinStaff(String typed, String name) => _try(() async {
    final code = typed.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');
    const no = Trouble(
      'This code is not right, or it has been used or run out. Ask for a new one.',
    );
    if (code.length < 10) throw no;
    final i = (await cloud.find(
      Find.one('staff_invites/$code'),
    )).values.firstOrNull;
    if (i == null) throw no;
    try {
      await cloud.commit([
        Put('admins/$uid', {
          ...Staff(
            id: uid,
            name: name.trim(),
            email: email,
            since: now,
          ).toJson(),
          'role': i['role'],
          'areas': i['areas'],
          'squads': i['squads'],
          'code': code,
        }),
        Drop('staff_invites/$code'),
      ]);
    } on Trouble catch (e) {
      throw e.denied ? no : e;
    }
    onTeam = true;
    go(Role.ops);
  });
  String get email => cloud.email ?? '';

  // ── Leaving Bridgr ───────────────────────────────────────────────────────
  Future<bool> signOut() => _try(() async {
    await settled.timeout(const Duration(seconds: 5), onTimeout: () {});
    await leaving?.call();
    _going = role = Role.none;
    _closeAll();
    _for = '-';
    await cloud.signOut();
    _sync();
  });

  /// Deletes the family's health data and the sign-in. Providers keep their
  /// own notes of visits that took place, as clinics must.
  Future<bool> eraseAccount(String password) => _try(() async {
    // Checks the password before anything is deleted.
    await cloud.signIn(cloud.email!, password);
    final f = ownFamily;
    if (f != null) {
      final d = (await cloud.find(Find.one('families/$f'))).values.firstOrNull;
      final first = (d?['uids'] as List?)?.firstOrNull == uid;
      if (d != null && !first) {
        adults = {for (final u in (d['uids'] as List).cast<String>()) u: ''};
        await cloud.commit([
          Patch('families/$f', {
            const ['uids']: [
              for (final u in adults.keys)
                if (u != uid) u,
            ],
            ['names', uid]: const Gone(),
          }),
          Put('users/$uid', const {'family': null}),
        ]);
      } else if (d != null) {
        await _become(Role.family);
        for (final b in bookings.where((b) => b.status.isOpen).toList()) {
          if (b.status == BookingStatus.started) continue;
          cancel(b, byFamily: true);
          await settled;
        }
        for (final o in orders.where(canCancel).toList()) {
          cancelOrder(o);
          await settled;
        }
        final all = <String>[];
        for (final m in (await cloud.find(Find('families/$f/members'))).keys) {
          for (final c in ['records', 'measures']) {
            all.addAll((await cloud.find(Find('$m/$c'))).keys);
          }
          all.add(m);
        }
        for (final c in ['diary', 'keeps', 'reminders', 'care']) {
          all.addAll((await cloud.find(Find('families/$f/$c'))).keys);
        }
        for (final c in ['grants', 'messages', 'referrals', 'links']) {
          all.addAll((await cloud.find(Find(c, {'f': f}))).keys);
        }
        all.addAll((await cloud.find(Find('alerts', {'to': 'f:$f'}))).keys);
        for (var i = 0; i < all.length; i += 200) {
          await cloud.commit([for (final p in all.skip(i).take(200)) Drop(p)]);
        }
        await cloud.commit([
          Drop('people/$f'),
          Drop('families/$f'),
          Put('users/$uid', const {'family': null}),
        ]);
      }
    }
    if (ownPractice) {
      await _become(Role.provider);
      for (final b in bookings.where((b) => b.status.isOpen).toList()) {
        if (b.providerId != pid) continue;
        cancel(b, byFamily: false);
        await settled;
      }
      final p = provider(pid);
      if (p != null) {
        change(() {
          p
            ..status = Verification.paused
            ..reviewNote = ''
            ..phone = ''
            ..about = ''
            ..hours.clear();
        });
        await settled;
      }
      final a = await cloud.find(Find('alerts', {'to': 'p:$pid'}));
      if (a.isNotEmpty) {
        await cloud.commit([for (final p in a.keys.take(400)) Drop(p)]);
      }
      final x = await cloud.find(Find('providers/$pid/papers'));
      await cloud.commit([for (final p in x.keys) Drop(p)]);
    }
    // An owner stays on the list, so the team is never left without one.
    final work = (await cloud.find(Find.one('admins/$uid'))).values.firstOrNull;
    if (work != null && (work['role'] ?? 'owner') != 'owner') {
      await cloud.commit([Drop('admins/$uid')]);
    }
    final t = {
      ...await cloud.find(Find('tickets', {'uid': uid})),
      ...await cloud.find(Find('users/$uid/phones')),
    };
    await cloud.commit([for (final p in t.keys) Drop(p), Drop('users/$uid')]);
    _going = role = Role.none;
    _closeAll();
    _for = '-';
    await cloud.deleteAccount(password);
    _sync();
  });

  Future<void> _become(Role r) async {
    if (role == r) return;
    go(r);
    for (var i = 0; i < 100 && role != r; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    if (role != r) throw Trouble.of('unavailable');
  }

  @override
  void dispose() {
    _t?.cancel();
    _account.cancel();
    _closeAll();
    super.dispose();
  }
}

class _Channel {
  StreamSubscription<void>? sub;
  Map<String, Json> docs = {};
  bool loaded = false;
}

class _Unseen {
  _Unseen(this.before, this.doc);

  /// The document before our change, and with it. Null is no document.
  final Json? before, doc;

  /// Runs from the moment the server accepted it.
  Stopwatch? saved;
}

/// The document a write leaves behind.
Json? after(Json? old, Write w) {
  switch (w) {
    case Drop():
      return null;
    case Put(:final data):
      return data;
    case Patch(:final fields):
      if (old == null) return null;
      final d = {...old};
      fields.forEach((path, v) {
        var at = d;
        for (final k in path.take(path.length - 1)) {
          at = at[k] = {...?(at[k] as Map?)?.cast<String, dynamic>()};
        }
        final k = path.last;
        if (v is Gone) {
          at.remove(k);
        } else {
          at[k] = switch (v) {
            Plus(:final n) => ((at[k] as int?) ?? 0) + n,
            Append(:final value) => [...?(at[k] as List?), value],
            _ => v,
          };
        }
      });
      return d;
  }
}

bool same(Object? a, Object? b) {
  if (identical(a, b) || a == b) return true;
  if (a is Map && b is Map) {
    return a.length == b.length &&
        a.keys.every((k) => b.containsKey(k) && same(a[k], b[k]));
  }
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!same(a[i], b[i])) return false;
    }
    return true;
  }
  return false;
}
