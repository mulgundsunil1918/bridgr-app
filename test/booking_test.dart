import 'package:bridgr/design/kit.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/family/shared.dart';
import 'package:bridgr/family/visits.dart';
import 'package:bridgr/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';
import 'screens.dart';

void main() {
  setUpAll(fonts);

  Future<void> settle(WidgetTester t) async {
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> show(
    WidgetTester t,
    Store s,
    String at, [
    Size size = const Size(390, 2400),
  ]) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(BridgrApp(s, at: at, key: UniqueKey()));
    await settle(t);
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pump();
    await t.tap(f);
    await settle(t);
  }

  Future<void> end(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  }

  Store kavya() => fresh()..enterFamily('f1');
  Booking visit(Store s) =>
      s.bookings.lastWhere((b) => b.memberId == 'm1' && b.providerId == 'd1');

  testWidgets('on a desktop the last step stands beside the times', (t) async {
    final s = kavya(), had = s.bookings.length;
    await show(t, s, '/f/book/d1', const Size(1440, 1300));
    final ask = find.widgetWithText(Btn, 'Request booking');
    expect(t.widget<Btn>(ask).onTap, isNull);
    expect(
      t.getTopLeft(ask).dx,
      greaterThan(t.getTopLeft(find.text('When?')).dx + 300),
    );
    await tap(t, find.text('Tomorrow'));
    await tap(
      t,
      find.byWidgetPredicate((w) => w is Pick && w.label.endsWith(' am')).first,
    );
    await tap(t, ask);
    expect(s.bookings, hasLength(had + 1));
    expect(find.text('Right now'), findsOneWidget);
    expect(find.textContaining('usually replies'), findsOneWidget);
    await end(t);
  });

  testWidgets('sharing is seen and stopped from the booking', (t) async {
    final s = kavya(), b = visit(s);
    s.share('m1', 'd1', 10);
    final until = s.grants.last.until;
    await show(t, s, '/f/booking/${b.id}');
    expect(find.text('Kavya’s records are shared'), findsOneWidget);
    await tap(t, find.widgetWithText(Btn, 'Stop'));
    expect(s.canSee('d1', 'm1'), isFalse);
    expect(find.text('Kavya’s records are private'), findsOneWidget);
    await tap(t, find.text('Undo'));
    expect(s.canSee('d1', 'm1'), isTrue);
    expect(s.grants.last.until, until);
    await end(t);
  });

  testWidgets('a closed booking offers no change, a paid one a receipt', (
    t,
  ) async {
    final s = kavya(), b = visit(s);
    b
      ..status = BookingStatus.completed
      ..paid = true;
    await show(t, s, '/f/booking/${b.id}');
    for (final x in ['Change the time', 'Cancel this booking', 'Directions']) {
      expect(find.text(x), findsNothing);
    }
    expect(find.text('Receipt'), findsOneWidget);
    expect(find.text('Book again'), findsOneWidget);
    b.status = BookingStatus.cancelled;
    await show(t, s, '/f/booking/${b.id}');
    expect(find.text('Receipt'), findsNothing);
    expect(find.text('Right now'), findsOneWidget);
    await end(t);
  });

  testWidgets('bookings can be read for one person', (t) async {
    final s = kavya();
    final kid = s.family.children.first;
    await show(t, s, '/f/bookings');
    int rows() => find.byType(BookingRow).evaluate().length;
    final all = rows();
    // Three bookings need no filter. A fourth brings it.
    expect(find.text('Everyone'), findsNothing);
    await s.book(
      p: s.provider('d2')!,
      services: [s.provider('d2')!.services.first],
      start: addDays(day(s.now), 3).add(const Duration(hours: 10)),
      forMember: kid.id,
      pay: PayWith.atVisit,
    );
    await settle(t);
    expect(rows(), all + 1);
    await tap(t, find.widgetWithText(Pick, kid.name));
    expect(
      t
          .widgetList<BookingRow>(find.byType(BookingRow))
          .every((x) => x.b.memberId == kid.id),
      isTrue,
    );
    await tap(t, find.text('Everyone'));
    expect(rows(), all + 1);
    await end(t);
  });

  testWidgets('notes half written are there after another page', (t) async {
    final s = fresh()..enterProvider('d1');
    final b = visit(s)..status = BookingStatus.started;
    await show(t, s, '/p/booking/${b.id}');
    await t.enterText(find.byType(EditableText).first, 'Baby growing well.');
    await settle(t);
    await tap(t, find.text('4 weeks'));
    await show(t, s, '/p/today');
    await show(t, s, '/p/booking/${b.id}');
    expect(find.text('Baby growing well.'), findsOneWidget);
    await tap(t, find.text('Finish and send notes'));
    expect(b.visitNote, 'Baby growing well.');
    expect(b.followUp, addDays(day(s.now), 28));
    // Sent notes do not wait for the next visit.
    b
      ..status = BookingStatus.started
      ..visitNote = '';
    await show(t, s, '/p/booking/${b.id}');
    expect(
      t.widget<EditableText>(find.byType(EditableText).first).controller.text,
      '',
    );
    await end(t);
  });

  testWidgets('hospital visits say when to go back', (t) async {
    final s = kavya(), kid = s.family.children.first;
    s.memberId = kid.id;
    await show(t, s, '/f/visits/${kid.id}');
    expect(find.text('Follow-ups'), findsOneWidget);
    final next = followUps(s, kid).single;
    // Once under follow-ups, once in the list.
    expect(find.text(next.title), findsNWidgets(2));
    // A later visit closes it.
    s.change(
      () => s.records.add(
        HealthRecord(
          id: 'zz',
          memberId: kid.id,
          type: RecordType.hospital,
          title: 'Seen again',
          date: next.again!,
        ),
      ),
    );
    await settle(t);
    expect(find.text('Follow-ups'), findsNothing);
    await tap(t, find.text('Add a visit'));
    expect(find.text('A hospital visit for ${kid.name}'), findsOneWidget);
    await end(t);
  });
}
