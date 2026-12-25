// The Bridgr team: each role can do its own work and nothing else, whether it
// uses the app or talks to the server directly.
import 'package:bridgr/cloud/cloud.dart';
import 'package:bridgr/domain/desk.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/domain/team.dart';
import 'package:flutter_test/flutter_test.dart';

import 'people.dart';
import 'rules_test.dart' show no, yes, blind, doc, owner;

/// Joins with a code the owner made, the way a real colleague would.
Future<Person> hire(Person boss, String name, TeamRole role) async {
  final code = await boss.s.inviteStaff(name, role, role.areas, {});
  expect(code, isNotNull, reason: boss.net.lastRefusal);
  final p = await Person.open(name);
  expect(
    await p.s.joinStaff(code!.spaced, name),
    isTrue,
    reason: p.net.lastRefusal,
  );
  await p.until(() => p.s.role == Role.ops, 'team workspace');
  await p.until(() => p.s.self.name == name, 'own badge');
  return p;
}

void main() {
  live('each role reads and changes only its own area', () async {
    final boss = await team(), asha = await provider('Asha');
    final fam = await family('Kavya');
    final onboard = await hire(boss, 'onb', TeamRole.onboarding);
    final desk = await hire(boss, 'desk', TeamRole.desk);
    final money = await hire(boss, 'pay', TeamRole.payments);
    final help = await hire(boss, 'help', TeamRole.support);
    final safe = await hire(boss, 'safe', TeamRole.safety);
    final look = await hire(boss, 'look', TeamRole.viewer);
    final f = fam.s.familyId, pid = asha.s.pid;

    // Onboarding approves; nobody else on this list can.
    await onboard.until(
      () => onboard.s.provider(pid)?.status == Verification.submitted,
      'listing to check',
    );
    for (final who in [desk, money, help, safe, look]) {
      await no(who, 'approve a provider', [
        Patch('providers/$pid', const {
          ['status']: 'live',
          ['seen']: true,
        }),
      ]);
    }
    onboard.s.check(onboard.s.provider(pid)!, Verification.live);
    await onboard.fine();
    await asha.until(() => asha.s.me.isLive, 'approval');

    final b = (await bookTomorrow(fam, asha))!;
    // Reading.
    final every = [onboard, desk, money, help, safe, look];
    Future<void> only(String what, Find q, List<Person> ok) async {
      for (final who in every) {
        ok.contains(who) ? await who.net.find(q) : await blind(who, what, q);
      }
    }

    await only('bookings', const Find('bookings'), [
      desk, money, help, safe, look, //
    ]);
    await only('orders', const Find('orders'), [desk, money, help, look]);
    await only('questions', const Find('tickets'), [help, look]);
    await only('bills', const Find('bills'), [money, look]);
    await only('leads', const Find('leads'), [onboard, look]);
    await only('the log', const Find('log'), [look]);
    await only('invitations', const Find('staff_invites'), [look]);
    await only('phone numbers', const Find('people'), [
      desk, money, help, safe, look, //
    ]);
    // Nobody at Bridgr opens health details, not even an owner.
    for (final who in [boss, ...every]) {
      for (final q in [
        Find.one('visits/${b.id}'),
        Find.one('families/$f'),
        Find('families/$f/members'),
        Find('families/$f/care'),
        Find('messages', {'f': f}),
      ]) {
        await blind(who, q.key, q);
      }
    }

    // The desk moves and confirms; others cannot.
    for (final who in [onboard, money, help, safe, look]) {
      await no(who, 'confirm a booking', [
        Patch('bookings/${b.id}', const {
          ['status']: 'confirmed',
        }),
      ]);
    }
    await desk.until(() => desk.s.booking(b.id) != null, 'the booking');
    desk.s.deskConfirm(desk.s.booking(b.id)!);
    await desk.fine();
    final p = desk.s.provider(pid)!, d = desk.s.booking(b.id)!;
    final later = desk.s.slots(
      p,
      addDays(desk.s.now, 1),
      d.minutes,
      moving: d.id,
    );
    expect(await desk.s.deskMove(d, later[3]), isTrue);
    await desk.fine();
    await no(desk, 'say money arrived', [
      Patch('bookings/${b.id}', const {
        ['paid']: true,
      }),
    ]);
    await no(desk, 'agree a refund', [
      Patch('bookings/${b.id}', const {
        ['owed']: true,
      }),
    ]);
    await fam.until(
      () => fam.s.booking(b.id)?.start == later[3],
      'the family sees the new time',
    );

    final c = (await bookTomorrow(fam, asha, nth: 8))!;
    await desk.until(() => desk.s.booking(c.id) != null, 'another booking');
    desk.s.deskCancel(desk.s.booking(c.id)!, 'The clinic is closed.');
    await desk.fine();

    // A viewer changes nothing.
    await no(look, 'write a task', [
      const Put('cases/task_x', {
        'id': 'task_x', 'area': 'money', 'title': 'x', 'notes': [], //
      }),
    ]);
    // Only payments touch rates; only notices touch the switches.
    const r = {'visit': 0, 'home': 0, 'test': 0, 'shop': 0};
    for (final who in [onboard, desk, help, safe, look]) {
      await no(who, 'change the rates', [const Put('config/rates', r)]);
    }
    money.s.setRate('visit', 9);
    await money.fine();
    for (final who in every) {
      await no(who, 'switch the app off', [
        Put('config/app', AppConfig(bookings: false).toJson()),
      ]);
    }
    boss.s.configure((x) => x.bookings = false, 'Stopped bookings');
    await boss.fine();
    await fam.until(() => !fam.s.config.bookings, 'the switch');
  });

  live('nobody gives themselves or others more than they have', () async {
    final boss = await team();
    final lead = await hire(boss, 'lead', TeamRole.manager);
    final help = await hire(boss, 'help', TeamRole.support);
    final x = await family('Stranger');
    final me = help.s.uid, chief = boss.s.uid;

    await no(x, 'join the team with no code', [
      Put('admins/${x.s.uid}', const {
        'name': 'X', 'role': 'owner', 'areas': [], 'squads': [], //
        'active': true, 'code': 'AAAABBBBCCCC',
      }),
    ]);
    await blind(x, 'the team', const Find('admins'));
    await no(help, 'make myself an owner', [
      Patch('admins/$me', const {
        ['role']: 'owner',
      }),
    ]);
    await no(help, 'give myself payments', [
      Patch('admins/$me', const {
        ['areas']: ['support', 'money'],
      }),
    ]);
    await no(help, 'invite someone', [
      Put('staff_invites/AAAABBBBCCCC', {
        'role': 'support', 'areas': const ['support'], 'squads': const [], //
        'ut': DateTime.now().add(const Duration(days: 1)),
      }),
    ]);
    await no(lead, 'change an owner', [
      Patch('admins/$chief', const {
        ['active']: false,
      }),
    ]);
    await no(lead, 'make an owner', [
      Patch('admins/$me', const {
        ['role']: 'owner',
      }),
    ]);
    // A manager runs the rest of the team.
    await lead.until(() => lead.s.colleague(me) != null, 'the team');
    lead.s.setRole(lead.s.colleague(me)!, TeamRole.desk, TeamRole.desk.areas);
    await lead.fine();
    await help.until(() => help.s.self.role == TeamRole.desk, 'the new role');
    // Someone let go loses everything at once.
    lead.s.setActive(lead.s.colleague(me)!, false);
    await lead.fine();
    await help.until(() => help.s.role == Role.none, 'sent out');
    await blind(help, 'bookings', const Find('bookings'));
    await no(help, 'let myself back in', [
      Patch('admins/$me', const {
        ['active']: true,
      }),
    ]);
    // A code works once, and carries the role it was made with.
    final code = (await boss.s.inviteStaff('N', TeamRole.viewer, {}, {}))!;
    final n = await Person.open('n');
    await no(n, 'use a code for another role', [
      Put('admins/${n.s.uid}', {
        'name': 'N', 'role': 'manager', 'areas': const [], //
        'squads': const [], 'active': true, 'code': code.code,
      }),
      Drop('staff_invites/${code.code}'),
    ]);
    expect(await n.s.joinStaff(code.code, 'N'), isTrue);
    final m = await Person.open('m');
    expect(await m.s.joinStaff(code.code, 'M'), isFalse);
    // The log cannot be rewritten, or written for someone else.
    await boss.until(() => boss.s.log.isNotEmpty, 'the log');
    final line = boss.s.log.first;
    await no(boss, 'change the log', [
      Patch('log/${line.id}', const {
        ['what']: 'Nothing',
      }),
    ]);
    await no(boss, 'delete from the log', [Drop('log/${line.id}')]);
    expect(line.by, isNot(boss.s.uid));
    await no(boss, 'write in someone else’s name', [
      Put('log/x', {...line.toJson(), 'ut': const Stamp()}),
    ]);
  });

  live('a refund goes from the family to the team to the provider', () async {
    final boss = await team(), asha = await provider('Asha');
    final fam = await family('Kavya');
    await approve(boss, asha);
    final pay = await hire(boss, 'pay', TeamRole.payments);
    final b = (await bookTomorrow(fam, asha))!;
    await asha.until(() => asha.s.booking(b.id) != null, 'request');
    asha.s.accept(asha.s.booking(b.id)!);
    await asha.fine();
    asha.s.begin(asha.s.booking(b.id)!);
    await asha.fine();
    asha.s.complete(asha.s.booking(b.id)!, note: 'Well');
    await asha.fine();
    await fam.until(
      () => fam.s.booking(b.id)!.status == BookingStatus.completed,
      'finished',
    );
    await no(fam, 'refund myself', [
      Patch('bookings/${b.id}', const {
        ['owed']: true,
      }),
    ]);
    fam.s.tellUs(
      about: 'b:${b.id}',
      aboutName: 'Child check',
      why: 'The visit was cut short',
      area: Area.money,
    );
    await fam.fine();
    await pay.until(() => pay.s.reports.isNotEmpty, 'the request');
    await pay.until(() => pay.s.booking(b.id)?.paid == true, 'the booking');
    pay.s.approveRefund(pay.s.booking(b.id)!, 200, 'Agreed.');
    await pay.fine();
    await asha.until(() => asha.s.booking(b.id)!.owed, 'told to pay back');
    expect(asha.s.booking(b.id)!.refund, 200);
    expect(asha.s.booking(b.id)!.commission, 30, reason: '10% of what is kept');
    asha.s.sentBack(asha.s.booking(b.id)!);
    await asha.fine();
    await fam.until(() => fam.s.booking(b.id)!.refunded, 'money back');
    pay.s.closeReport(pay.s.reports.single, 'Half was agreed.');
    await pay.fine();
    await fam.until(() => !fam.s.reports.single.open, 'the answer');

    // A month's bill, from made to settled.
    final month = DateTime(b.start.year, b.start.month);
    await pay.until(() => pay.s.booking(b.id)!.refunded, 'settled');
    pay.s.makeBills(month);
    await pay.fine();
    final id = Desk.billId(asha.s.pid, month);
    await asha.until(() => asha.s.bill(id) != null, 'bill');
    expect(asha.s.bill(id)!.owes, 30);
    await no(asha, 'settle my own bill', [
      Patch('bills/$id', const {
        ['state']: 'paid',
      }),
    ]);
    await no(asha, 'lower my own bill', [
      Patch('bills/$id', const {
        ['fee']: 1,
      }),
    ]);
    await blind(fam, 'a bill', Find.one('bills/$id'));
    asha.s.sayBillPaid(asha.s.bill(id)!, 'UPI 1234');
    await asha.fine();
    await pay.until(() => pay.s.bill(id)!.state == BillState.said, 'says paid');
    pay.s.setBill(pay.s.bill(id)!, BillState.paid);
    await pay.fine();
    await asha.until(() => asha.s.bill(id)!.state == BillState.paid, 'done');
  });

  live('reports, holds and blocks are kept by the server', () async {
    final boss = await team(), asha = await provider('Asha');
    final fam = await family('Kavya'), other = await family('Other');
    await approve(boss, asha);
    final safe = await hire(boss, 'safe', TeamRole.safety);
    final f = fam.s.familyId, pid = asha.s.pid;
    final b = (await bookTomorrow(fam, asha))!;
    fam.s.send(f, pid, 'Hello', fromFamily: true);
    await fam.fine();

    // Certificates reach only the people who check them.
    asha.s.change(
      () => asha.s.papers = [
        ...asha.s.papers,
        Paper('w1', pid, Paper.kinds.first, 'aGk=', asha.s.now),
      ],
    );
    await asha.fine();
    boss.s.openPapers(pid);
    await boss.until(() => boss.s.papers.length == 1, 'certificate');
    for (final who in [fam, safe]) {
      await blind(who, 'certificates', Find('providers/$pid/papers'));
    }

    asha.s.tellUs(about: 'f:$f', aboutName: 'Kavya', why: 'Rude messages');
    await asha.fine();
    await blind(fam, 'a report about me', const Find('reports'));
    await safe.until(() => safe.s.reports.isNotEmpty, 'report');

    // The provider stops the family from writing.
    await asha.until(() => asha.s.messages.isNotEmpty, 'message');
    asha.s.setBlock(f, pid, true, family: false);
    await asha.fine();
    await fam.until(() => fam.s.quiet(f, pid), 'blocked');
    await no(fam, 'write to someone who blocked me', [
      Put('messages/zz', {
        'id': 'zz', 'f': f, 'p': pid, 'ff': true, 't': 'Hi', //
        'at': fam.s.now.toIso8601String(), 'r': false,
      }),
    ]);
    await no(fam, 'lift the block', [
      Patch('links/${f}_$pid', const {
        ['stopP']: false,
      }),
    ]);

    // Safety puts the family on hold: no new bookings, old ones stay.
    safe.s.stopFamily(f, 'Three reports');
    await safe.fine();
    await fam.until(() => fam.s.stops.isNotEmpty, 'on hold');
    expect(await bookTomorrow(fam, asha, nth: 4), isNull);
    fam.s.problem = '';
    await no(fam, 'lift the hold', [Drop('stopped/$f')]);
    expect(await bookTomorrow(other, asha, nth: 5), isNotNull);
    expect((await doc('bookings/${b.id}'))['status'], 'requested');
    safe.s.restartFamily(f);
    await safe.fine();
    await fam.until(() => fam.s.stops.isEmpty, 'free again');
    expect(await bookTomorrow(fam, asha, nth: 6), isNotNull);

    // A conversation with support, and nobody else's.
    fam.s.ask('Where is my report?', 'A booking');
    await fam.fine();
    await boss.until(() => boss.s.tickets.isNotEmpty, 'question');
    boss.s.answer(boss.s.tickets.single, 'It comes tomorrow.');
    await boss.fine();
    await fam.until(() => !fam.s.tickets.single.open, 'answer');
    fam.s.askMore(fam.s.tickets.single, 'Thank you');
    await fam.fine();
    await no(fam, 'write as the team', [
      Patch('tickets/${fam.s.tickets.single.id}', {
        const ['turns']: [
          for (final t in fam.s.tickets.single.turns) t.toJson(),
          Turn(true, 'You are owed money', fam.s.now).toJson(),
        ],
      }),
    ]);
    await blind(safe, 'questions', const Find('tickets'));
    await yes(other, 'nothing at all', const []);
    expect(owner, isNotNull);
  });
}
