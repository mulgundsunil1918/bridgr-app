import 'package:bridgr/design/kit.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';
import 'screens.dart';

/// The deck's loop, tapped through: discover, book, accept, receive, record,
/// review. One device, two sides.
void main() {
  setUpAll(fonts);

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f.first);
    await t.pumpAndSettle();
    await t.tap(f.first);
    await t.pumpAndSettle();
  }

  Future<void> reach(WidgetTester t, Finder f) async {
    await t.scrollUntilVisible(
      f.first,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await t.pumpAndSettle();
  }

  testWidgets('a family books, the doctor sees them, the note comes home', (
    t,
  ) async {
    t.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final s = fresh();
    await t.pumpWidget(BridgrApp(s));
    await t.pumpAndSettle();
    await reach(t, find.text('Kavya and Aarav'));
    await tap(t, find.text('Kavya and Aarav'));
    expect(find.text('25 weeks'), findsOneWidget);

    await tap(t, find.text('Care'));
    await tap(t, find.text('Obstetrician & gynaecologist'));
    await tap(t, find.text('Dr. Ananya Kulkarni'));
    await tap(t, find.widgetWithText(Btn, 'Book'));
    final n = s.bookings.length;
    await tap(t, find.text('Tomorrow'));
    final slot = find.byWidgetPredicate(
      (w) => w is Pick && w.label.endsWith(' am'),
    );
    await reach(t, slot);
    await tap(t, slot);
    await tap(t, find.text('Request booking'));
    expect(s.bookings.length, n + 1);
    final b = s.bookings.last;
    expect(
      find.text('Waiting for reply').evaluate().isNotEmpty ||
          b.status == BookingStatus.requested,
      isTrue,
    );
    expect(s.canSee('d1', 'm1'), isTrue);

    await tap(t, find.textContaining('Preview: open'));
    expect(s.role, Role.provider);
    await tap(t, find.text('Accept'));
    await tap(t, find.text('Start visit'));
    await t.enterText(
      find.byType(EditableText).first,
      'Doing well. Come back in four weeks.',
    );
    await t.pumpAndSettle();
    await tap(t, find.text('4 weeks'));
    await tap(t, find.text('Finish and send notes'));
    expect(b.status, BookingStatus.completed);

    await t.pumpWidget(const SizedBox());
    s.enterFamily('f1');
    await t.pumpWidget(
      BridgrApp(s, key: UniqueKey(), at: '/f/booking/${b.id}'),
    );
    await t.pumpAndSettle();
    expect(find.text('Doing well. Come back in four weeks.'), findsOneWidget);
    await reach(t, find.text('How was it?'));
    await tap(
      t,
      find
              .descendant(
                of: find.byType(Stars),
                matching: find.byType(InkResponse),
              )
              .evaluate()
              .isEmpty
          ? find
                .descendant(
                  of: find.byType(Stars),
                  matching: find.byType(IconButton),
                )
                .at(4)
          : find
                .descendant(
                  of: find.byType(Stars),
                  matching: find.byType(InkResponse),
                )
                .at(4),
    );
    await reach(t, find.text('Post review'));
    await tap(t, find.text('Post review'));
    expect(s.reviewFor(b.id)!.stars, 5);
    await t.pump(const Duration(seconds: 6));
  });
}
