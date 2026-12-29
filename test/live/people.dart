import 'package:bridgr/cloud/cloud.dart';
import 'package:bridgr/cloud/live.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'rest.dart';

/// Runs [body] against the emulators. Without them it is skipped, and says so.
void live(String name, Future<void> Function() body) => test(name, () async {
  if (!await emulatorsUp()) {
    markTestSkipped('Emulators are not running: see server/README.md');
    return;
  }
  await wipe();
  _all.clear();
  await Rest.owner().commit([
    const Put('config/rates', {
      'visit': 10,
      'home': 15,
      'test': 12,
      'shop': 12,
    }),
  ]);
  try {
    await body();
  } finally {
    for (final p in _all) {
      p.s.dispose();
      p.net.close();
    }
  }
}, timeout: const Timeout(Duration(seconds: 60)));

final _all = <Person>[];

/// One signed-in person on one device.
class Person {
  Person(this.net, this.s);
  final Rest net;
  final LiveStore s;

  static Future<Person> open(String name, {bool isNew = true}) async {
    final net = Rest();
    final p = Person(net, LiveStore(net));
    _all.add(p);
    await (isNew ? net.signUp : net.signIn)(
      '$name@example.test',
      'pass-$name-1',
    );
    await p.until(() => p.s.ready, 'signed in');
    return p;
  }

  Future<void> until(bool Function() ok, String what) async {
    // Twenty seconds: a large photo can take ten on a busy test machine.
    for (var i = 0; i < 250; i++) {
      if (ok()) return;
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
    fail('Waited too long: $what. ${s.problem} ${net.lastRefusal}');
  }

  /// Everything sent was accepted.
  Future<void> fine() async {
    await s.settled;
    expect(s.problem, '', reason: net.lastRefusal);
  }
}

Future<Person> family(String name, {String kid = 'Aarav'}) async {
  final p = await Person.open(name), s = p.s;
  final f = Family(
    id: s.newId('f'),
    name: '$name Rao',
    phone: '9000000000',
    city: 'Mysuru',
    members: [
      Member(
        id: s.newId('m'),
        name: name,
        role: MemberRole.mother,
        edd: addDays(s.now, 100),
      ),
      Member(
        id: s.newId('m'),
        name: kid,
        role: MemberRole.child,
        dob: addDays(s.now, -500),
        allergies: 'Peanut',
      ),
    ],
  );
  s.families.add(f);
  s.enterFamily(f.id);
  await p.fine();
  await p.until(() => s.adults.isNotEmpty && s.families.length == 1, 'family');
  return p;
}

Future<Person> provider(
  String name, {
  ProviderKind kind = ProviderKind.person,
  String specialty = 'paed',
  String? clinic,
}) async {
  final p = await Person.open(name), s = p.s;
  final x = Provider(
    id: s.newId('d'),
    name: 'Dr. $name',
    kind: kind,
    specialty: specialty,
    city: 'Mysuru',
    area: 'Gokulam',
    qualification: 'MBBS, MD',
    registration: 'KMC 1',
    services: [
      Service(id: s.newId('s'), name: 'Child check', price: 500),
      Service(
        id: s.newId('s'),
        name: 'Home visit',
        price: 900,
        mode: Mode.home,
      ),
    ],
    hours: {
      for (var d = 1; d <= 7; d++) d: [600, 1200],
    },
  );
  s.providers.add(x);
  s.submit(x);
  s.enterProvider(x.id);
  await p.fine();
  await p.until(() => s.role == Role.provider && s.me.id == s.pid, 'practice');
  return p;
}

/// Someone on the Bridgr team. Only the owner console can make one.
Future<Person> team() async {
  final p = await Person.open('ops');
  await Rest.owner().commit([
    Put('admins/${p.s.uid}', const {'name': 'Ops'}),
  ]);
  await p.until(() => p.s.onTeam, 'on the team');
  p.s.enterOps();
  await p.until(() => p.s.role == Role.ops, 'team workspace');
  return p;
}

Future<void> approve(Person ops, Person pro) async {
  await ops.until(
    () => ops.s.provider(pro.s.pid)?.status == Verification.submitted,
    'request to verify',
  );
  ops.s.verify(ops.s.provider(pro.s.pid)!, Verification.live);
  await ops.fine();
  await pro.until(() => pro.s.me.isLive, 'approval');
}

Future<Booking?> bookTomorrow(
  Person fam,
  Person pro, {
  int nth = 0,
  String? member,
  bool share = false,
  String? plan,
  DateTime? at,
}) async {
  final s = fam.s;
  await fam.until(() => s.provider(s_(pro))?.isLive == true, 'listing');
  final p = s.provider(s_(pro))!;
  return s.book(
    p: p,
    services: [p.services.first],
    start: at ?? s.slots(p, addDays(s.now, 1), p.services.first.minutes)[nth],
    forMember: member ?? s.family.children.first.id,
    reason: 'Cough for three days',
    share: share,
    planItem: plan,
  );
}

String s_(Person p) => p.s.pid;
