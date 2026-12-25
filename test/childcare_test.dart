import 'package:bridgr/domain/content.dart';
import 'package:bridgr/domain/desk.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/domain/team.dart';
import 'package:bridgr/main.dart';
import 'package:bridgr/ops/onboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';

const dot =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

void main() {
  Future<void> open(WidgetTester t, Store s, String at) async {
    t.view
      ..physicalSize = const Size(412, 4000)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(BridgrApp(s, at: at, key: UniqueKey()));
    await t.pumpAndSettle();
  }

  test('one search finds both, and each can be found alone', () {
    final s = fresh()..enterFamily('f1');
    Set<String> found(String need) => {
      for (final p in s.search(need: need)) p.specialty,
    };
    expect(found('childcare'), {'nanny', 'manny'});
    expect(found('nanny'), {'nanny'});
    expect(found('manny'), {'manny'});
    for (final p in s.providers.where(minds)) {
      expect(p.modes, {Mode.home}, reason: p.name);
      expect(s.nextSlot(p), isNotNull, reason: p.name);
    }
  });

  test('a full day can begin on the hour', () {
    final s = fresh()..enterFamily('f1');
    final p = s.provider('e1')!;
    final l = s.slots(p, addDays(day(s.now), 1), 480);
    expect(l.map((x) => x.hour), [8, 9, 10, 11, 12]);
  });

  test('a finished day tells the family and adds no health record', () async {
    final s = fresh()..enterFamily('f1');
    final p = s.provider('e1')!, kid = s.family.children.first;
    final b = (await s.book(
      p: p,
      services: [p.services.first],
      start: s.slots(p, addDays(day(s.now), 1), 120).first,
      forMember: kid.id,
      pay: PayWith.atVisit,
      address: '12, Vidyanagar',
    ))!;
    expect(s.canSee(p.id, kid.id), isFalse);
    final before = s.records.length;
    s
      ..accept(b)
      ..begin(b)
      ..complete(b, note: 'Slept well, ate khichdi.');
    expect(b.status, BookingStatus.completed);
    expect(b.visitNote, 'Slept well, ate khichdi.');
    expect(s.records.length, before);
    expect(s.alerts.any((a) => a.body.contains('wrote about')), isTrue);
  });

  testWidgets('booking is for a child, without sharing records', (t) async {
    final s = fresh()..enterFamily('f1');
    await open(t, s, '/f/book/e1');
    expect(find.textContaining('records'), findsNothing);
    expect(find.textContaining('Start with one trial visit'), findsOneWidget);
    for (final m in s.family.members.where((m) => !m.isChild)) {
      expect(find.text(m.name), findsNothing);
    }
    await open(t, s, '/f/provider/e1');
    for (final (_, x) in childcarePapers) {
      expect(find.text(x), findsOneWidget);
    }
    expect(find.text('Share records'), findsNothing);
  });

  testWidgets('nobody is approved until every paper is in', (t) async {
    final s = fresh();
    final p = Provider(
      id: 'e9',
      name: 'New Nanny',
      kind: ProviderKind.person,
      specialty: 'nanny',
      city: 'Mysuru',
    )..status = Verification.submitted;
    s
      ..providers.add(p)
      ..enterOps();
    await open(t, s, '/o/provider/e9');
    Future<void> approve() async {
      await t.tap(find.text('Approve'), warnIfMissed: false);
      await t.pumpAndSettle();
    }

    expect(find.textContaining('Not sent yet: photo identity'), findsOneWidget);
    for (final e in find.byType(CheckboxListTile).evaluate().toList()) {
      await t.tap(find.byWidget(e.widget));
      await t.pumpAndSettle();
    }
    await approve();
    expect(p.isLive, isFalse);
    s.change(() {
      for (final (i, k) in papersOf(p).indexed) {
        s.papers.add(Paper('w$i', p.id, k, dot, s.now));
      }
    });
    await t.pumpAndSettle();
    expect(find.textContaining('Not sent yet'), findsNothing);
    await approve();
    expect(p.isLive, isTrue);
    expect(find.byType(ProviderDeskPage), findsNothing);
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets('five days are asked for in one go, days off passed over', (
    t,
  ) async {
    final s = fresh()..enterFamily('f1');
    await open(t, s, '/f/book/e1');
    final had = s.bookings.length;
    await t.ensureVisible(find.text('10:00 am').first);
    await t.pumpAndSettle();
    await t.tap(find.text('10:00 am').first);
    await t.pumpAndSettle();
    await t.tap(find.text('Next 5 days they work'));
    await t.pumpAndSettle();
    expect(find.textContaining('5 visits, from'), findsOneWidget);
    expect(find.text('₹1,500'), findsOneWidget);
    await t.tap(find.text('Request booking'));
    await t.pumpAndSettle();
    final made = s.bookings.skip(had).toList();
    expect(made, hasLength(5));
    expect({for (final b in made) day(b.start)}, hasLength(5));
    for (final b in made) {
      expect(b.start.weekday, isNot(DateTime.sunday));
      expect((b.start.hour, b.total), (10, 300));
    }
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets('a police check is asked for again after a year', (t) async {
    final s = fresh();
    final p = Provider(
      id: 'e9',
      name: 'New Nanny',
      kind: ProviderKind.person,
      specialty: 'nanny',
      city: 'Mysuru',
    )..status = Verification.submitted;
    s.providers.add(p);
    s.enterOps();
    s.check(p, Verification.live);
    expect(p.checkedOn, day(s.now));
    expect(Provider.of(p.toJson()).checkedOn, day(s.now));
    expect(recheckDue(p, addDays(s.now, 300)), isFalse);
    expect(recheckDue(p, addDays(s.now, 340)), isTrue);
    // Nobody else is asked, and neither are the made-up people.
    expect(s.providers.where((x) => recheckDue(x, s.now)), isEmpty);

    p.checkedOn = addDays(day(s.now), -340);
    // The one from last year, sent the day they were approved, is not new.
    s.papers.add(
      Paper(
        'old',
        p.id,
        'Police verification certificate',
        dot,
        addDays(s.now, -340),
      ),
    );
    await open(t, s, '/o/provider/e9');
    expect(find.text('Police check is due again'), findsOneWidget);
    await t.tap(find.text('Checked again today'), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(recheckDue(p, s.now), isTrue, reason: 'no new certificate yet');
    s.change(
      () => s.papers.add(
        Paper('w', p.id, 'Police verification certificate', dot, s.now),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Checked again today'));
    await t.pumpAndSettle();
    expect(recheckDue(p, s.now), isFalse);
    expect(find.text('Police check is due again'), findsNothing);
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets('a nanny sees children, a doctor sees patients', (t) async {
    await open(t, fresh()..enterProvider('e1'), '/p/patients');
    expect(find.text('Children'), findsWidgets);
    expect(find.text('Patients'), findsNothing);
    await open(t, fresh()..enterProvider('d1'), '/p/patients');
    expect(find.text('Patients'), findsWidgets);
    await t.pump(const Duration(seconds: 6));
  });
}
