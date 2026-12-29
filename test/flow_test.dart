import 'package:bridgr/app/place.dart';
import 'package:bridgr/app/privacy.dart';
import 'package:bridgr/design/kit.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/family/tracking.dart';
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
    for (var i = 0; i < 40 && f.evaluate().isEmpty; i++) {
      await t.drag(find.byType(Scrollable).first, const Offset(0, -250));
      await t.pumpAndSettle();
    }
    await t.ensureVisible(f.first);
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
    await tap(t, find.text('Just explore the app'));
    await tap(t, find.text('Kavya and Aarav'));
    expect(find.text('25 weeks'), findsOneWidget);

    await tap(t, find.text('Services'));
    await tap(t, find.text('Pregnancy doctor'));
    await tap(t, find.text('Dr. Ananya Kulkarni'));
    await tap(t, find.widgetWithText(Btn, 'Book'));
    final n = s.bookings.length;
    await reach(t, find.text('Tomorrow'));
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

  testWidgets(
    'a new family with a four-year-old signs up and copies the card',
    (t) async {
      t.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final s = fresh();
      await t.pumpWidget(BridgrApp(s, at: '/start/family'));
      await t.pumpAndSettle();
      await tap(t, find.text('I have a child'));
      await tap(t, find.text('Continue'));
      await t.enterText(find.byType(EditableText).first, 'Isha');
      t.widget<DateField>(find.byType(DateField)).onPick(DateTime(2022, 6, 1));
      await t.pumpAndSettle();
      await tap(t, find.text('Girl'));
      await tap(t, find.text('Continue'));
      await t.enterText(find.byType(EditableText).first, 'Nisha Rao');
      await t.pumpAndSettle();
      t
          .widget<PlaceFields>(find.byType(PlaceFields))
          .onPick('Maharashtra', 'Nagpur');
      await t.pumpAndSettle();
      expect(find.text('Your rights'), findsNothing);
      await tap(t, find.text('Read the privacy policy'));
      await reach(t, find.text('Your rights'));
      await tap(t, find.text('Open it as a page'));
      expect(find.byType(PolicyPage), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      await tap(t, find.byType(CheckboxListTile));
      await tap(t, find.text('Open my plan'));
      expect(s.family.name, 'Nisha Rao');
      expect((s.family.city, s.family.state), ('Nagpur', 'Maharashtra'));
      expect(s.member.name, 'Isha');
      expect(CardCopy.open(s, s.member).length, greaterThan(3));
      await tap(t, find.text('Copy from the card'));
      await tap(t, find.text('All of these'));
      await tap(t, find.text('Save'));
      expect(CardCopy.open(s, s.member), isEmpty);
      expect(find.text('Copy from the card'), findsNothing);
      await t.pump(const Duration(seconds: 6));
    },
  );

  testWidgets('a new doctor signs up, is approved, and can be found', (
    t,
  ) async {
    t.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final s = fresh();
    await t.pumpWidget(BridgrApp(s, at: '/start/provider'));
    await t.pumpAndSettle();
    Future<void> fill(int i, String x) async {
      await t.enterText(find.byType(EditableText).at(i), x);
      await t.pumpAndSettle();
    }

    await tap(t, find.text('Paediatrician'));
    await tap(t, find.text('Continue'));
    await fill(0, 'Dr. Test Person');
    await fill(1, 'MBBS, MD');
    await fill(2, 'Test only');
    await tap(t, find.text('Continue'));
    t
        .widget<PlaceFields>(find.byType(PlaceFields))
        .onPick('Karnataka', 'Mangaluru');
    await t.pumpAndSettle();
    await fill(0, 'Hampankatta');
    await tap(t, find.text('Continue'));
    await fill(0, 'Child visit');
    await fill(1, '500');
    await reach(t, find.byType(CheckboxListTile));
    await tap(t, find.byType(CheckboxListTile));
    await tap(t, find.text('Send for checking'));
    expect(s.role, Role.provider);
    expect(s.me.status, Verification.submitted);
    expect(find.textContaining('Bridgr is checking'), findsOneWidget);
    final id = s.me.id;
    expect(s.search().any((p) => p.id == id), isFalse);

    await tap(t, find.textContaining('approve yourself'));
    await tap(t, find.text('Dr. Test Person'));
    for (var i = 0; i < 4; i++) {
      await tap(t, find.byType(CheckboxListTile).at(i));
    }
    await tap(t, find.text('Approve'));
    expect(s.search().any((p) => p.id == id), isTrue);
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets('text size and dark mode change at once and are kept', (t) async {
    final s = fresh()..enterFamily('f1');
    await t.pumpWidget(BridgrApp(s, at: '/f/settings/look'));
    await t.pump(const Duration(seconds: 1));
    await reach(t, find.byKey(const ValueKey('text-5')));
    double tall() => t.getSize(find.text('Text size').first).height;
    final before = tall();
    await t.tap(find.byKey(const ValueKey('text-5')));
    await t.pump(const Duration(seconds: 1));
    expect(s.textSize, 5);
    expect(tall(), greaterThan(before * 1.3));
    await t.ensureVisible(find.text('Dark'));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.text('Dark'));
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
    final at = t.element(find.text('Dark'));
    expect(Theme.of(at).brightness, Brightness.dark);

    final again = fresh()..fromJson(s.toJson());
    expect((again.textSize, again.shade), (5, 'dark'));
    // Someone who had the old night switch on stays in the dark.
    again.fromJson({...s.toJson(), 'shade': null, 'dusk': true});
    expect(again.shade, 'dark');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });
}
