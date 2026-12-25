// News reaches the right phones, says nothing private, and stops when asked.
// The functions run in the emulator and write to `sent` instead of sending.
import 'dart:async';
import 'dart:io';

import 'package:bridgr/app/push.dart';
import 'package:bridgr/cloud/cloud.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/team.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'people.dart';
import 'rules_test.dart' show blind, no, owner;
import 'team_test.dart' show hire;

class FakeBell implements Bell {
  FakeBell(this.fid, {this.allow = true});
  final String fid;
  final bool allow;
  bool given = false;
  final taps = StreamController<String>.broadcast();
  @override
  Future<bool> ask() async => allow;
  @override
  Future<String?> address() async {
    given = true;
    return fid;
  }

  @override
  Stream<String> get moved => const Stream.empty();
  @override
  Future<void> forget() async => given = false;
  @override
  Stream<String> get tapped => taps.stream;
  @override
  Future<String?> first() async => null;
}

Future<List<Json>> sent() async =>
    (await owner.find(const Find('sent'))).values.toList();

Future<Push> phone(Person p, FakeBell bell) async {
  SharedPreferences.setMockInitialValues({});
  return Push(await SharedPreferences.getInstance(), p.s, bell);
}

Future<List<Json>> waitFor(int n) async {
  var x = <Json>[];
  for (var i = 0; i < 200; i++) {
    x = await sent();
    if (x.length >= n) return x;
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  fail('Only ${x.length} of $n pushes: $x');
}

Future<bool> functionsUp() async {
  try {
    (await Socket.connect('127.0.0.1', 5001)).destroy();
    return true;
  } catch (_) {
    return false;
  }
}

void main() {
  live('a phone is added, kept private, and removed on signing out', () async {
    final fam = await family('Kavya'), other = await family('Nisha');
    final no1 = FakeBell('x', allow: false);
    expect(await (await phone(other, no1)).set(true), isFalse);
    expect(await other.net.find(Find('users/${other.s.uid}/phones')), isEmpty);

    final bell = FakeBell('kavya-phone'), push = await phone(fam, bell);
    expect((push.possible, push.on), (true, false));
    expect(await push.set(true), isTrue);
    expect(push.on, isTrue);
    final mine = Find('users/${fam.s.uid}/phones');
    expect((await fam.net.find(mine)).values.single['t'], 'kavya-phone');
    await blind(other, 'someone’s phone', mine);
    await no(other, 'send their news to my phone', [
      Put('users/${fam.s.uid}/phones/q', const {'t': 'me', 'at': Stamp()}),
    ]);
    await no(fam, 'touch the server’s own count', [
      Put('pushes/${fam.s.uid}', const {'n': 0}),
    ]);

    final uid = fam.s.uid;
    expect(await fam.s.signOut(), isTrue);
    expect((push.on, bell.given), (false, false));
    expect(await owner.find(Find('users/$uid/phones')), isEmpty);
  });

  live('news goes to the right phones and names nobody', () async {
    if (!await functionsUp()) {
      markTestSkipped('The functions emulator is not running');
      return;
    }
    final boss = await team(), asha = await provider('Asha');
    await approve(boss, asha);
    final fam = await family('Kavya'), other = await family('Nisha');
    final desk = await hire(boss, 'desk', TeamRole.desk);
    final help = await hire(boss, 'help', TeamRole.support);
    for (final p in [fam, other, asha, desk, help]) {
      await p.s.addPhone(
        'a',
        'phone-${p.net.email!.split('@').first.toLowerCase()}',
      );
    }
    await asha.s.addPhone('old', 'gone-1');

    final b = (await bookTomorrow(fam, asha))!;
    var x = await waitFor(1);
    expect(x.single['fid'], 'phone-asha');
    expect(x.single['route'], '/p/booking/${b.id}');
    expect(x.single['body'], 'There is news about a visit.');

    await asha.until(() => asha.s.bookings.isNotEmpty, 'request');
    asha.s.accept(asha.s.booking(b.id)!);
    await asha.fine();
    x = await waitFor(2);
    expect(x.where((j) => j['fid'] == 'phone-kavya').length, 1);

    // A message has no alert of its own, but still rings.
    fam.s.send(fam.s.familyId, asha.s.pid, 'My HIV report', fromFamily: true);
    await fam.fine();
    x = await waitFor(3);
    final m = x.singleWhere((j) => j['kind'] == 'message');
    expect((m['fid'], m['body']), ('phone-asha', 'You have a new message.'));

    // A question goes to the colleague who answers questions.
    fam.s.ask('Where is my report?', 'A booking');
    await fam.fine();
    x = await waitFor(4);
    expect(x.singleWhere((j) => j['kind'] == 'question')['fid'], 'phone-help');

    // Nothing private left the server, and a dead phone was forgotten.
    expect('$x', isNot(contains('HIV')));
    expect('$x', isNot(contains('Kavya')));
    expect('$x', isNot(contains('phone-nisha')));
    final left = await owner.find(Find('users/${asha.s.uid}/phones'));
    expect(left.values.map((j) => j['t']), ['phone-asha']);
  });
}
