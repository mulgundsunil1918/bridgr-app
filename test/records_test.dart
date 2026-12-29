import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:bridgr/app/photo.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/family/paper.dart';
import 'package:bridgr/family/records.dart';
import 'package:bridgr/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'help.dart';
import 'screens.dart';

void main() {
  setUpAll(fonts);

  Future<void> show(WidgetTester t, Store s, String at) async {
    t.view
      ..physicalSize = const Size(390, 2600)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(BridgrApp(s, at: at, key: UniqueKey()));
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.tap(f);
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> end(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  }

  void more(Store s, {String? image}) => s.records.addAll([
    for (var i = 0; i < 4; i++)
      HealthRecord(
        id: 'x$i',
        memberId: 'm1',
        type: RecordType.prescription,
        title: 'Tablets $i',
        date: addDays(s.now, -300 * i),
        from: 'Unkal Diagnostics',
        image: image,
      ),
  ]);

  testWidgets('a few records need no search, many do', (t) async {
    final s = fresh()..enterFamily('f1');
    await show(t, s, '/f/records');
    expect(find.text('Detailed scan'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    more(s);
    await show(t, s, '/f/records');
    expect(find.text('2026'), findsOneWidget);
    expect(find.text('2025'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'tablets unkal 2');
    await t.pump();
    expect(find.text('Tablets 2'), findsOneWidget);
    expect(find.text('Detailed scan'), findsNothing);
    await t.enterText(find.byType(TextField), 'zzz');
    await t.pump();
    await tap(t, find.text('Show all'));
    expect(find.text('Detailed scan'), findsOneWidget);
    await tap(t, find.text('Scans'));
    expect(find.text('Tablets 2'), findsNothing);
    // Another person starts from everything.
    await tap(t, find.text('Aarav'));
    expect(find.text('Fever and cough'), findsOneWidget);
    await end(t);
  });

  testWidgets('a record is added, changed, deleted and brought back', (
    t,
  ) async {
    final s = fresh()..enterFamily('f1');
    final before = s.records.length;
    await show(t, s, '/f/records');
    await tap(t, find.text('Latest prescription'));
    await tap(t, find.text('Save'));
    final r = s.records.last;
    expect(s.records.length, before + 1);
    expect((r.title, r.type), ('Latest prescription', RecordType.prescription));
    // It is here now, so it is not asked for again.
    expect(
      worthKeeping(s, s.member).map((x) => x.$1),
      isNot(contains(r.title)),
    );
    await t.pump(const Duration(seconds: 6));
    await tap(t, find.text('Latest prescription'));
    await tap(t, find.byTooltip('Change this record'));
    await t.enterText(find.byType(TextField).first, 'Iron tablets');
    await tap(t, find.text('Save'));
    expect(s.records.length, before + 1);
    expect(s.records.last.title, 'Iron tablets');
    expect(find.text('Iron tablets'), findsWidgets);
    await tap(t, find.byTooltip('Delete this record'));
    await tap(t, find.text('Delete'));
    expect(s.records.length, before);
    await tap(t, find.text('Undo'));
    expect(s.records.last.title, 'Iron tablets');
    await end(t);
  });

  testWidgets('a record without a title is named after its type', (t) async {
    final s = fresh()..enterFamily('f1');
    await show(t, s, '/f/records');
    await tap(t, find.text('Add a record'));
    await tap(t, find.text('Save'));
    expect(s.records.last.title, 'Lab report');
    await end(t);
  });

  testWidgets('a hospital visit has its own questions', (t) async {
    final s = fresh()..enterFamily('f1');
    await show(t, s, '/f/records');
    await tap(t, find.text('Add a record'));
    await tap(t, find.text('Hospital visit'));
    expect(find.text('A hospital visit for Kavya'), findsOneWidget);
    await end(t);
  });

  testWidgets('what a doctor wrote on Bridgr is not changed by the family', (
    t,
  ) async {
    final s = fresh()..enterFamily('f1');
    final b = s.bookings.firstWhere((b) => b.memberId == 'm1');
    s.records.add(
      HealthRecord(
        id: 'r_${b.id}',
        memberId: 'm1',
        type: RecordType.visit,
        title: 'Pregnancy visit',
        date: s.now,
      ),
    );
    await show(t, s, '/f/record/r_${b.id}');
    expect(find.byTooltip('Change this record'), findsNothing);
    expect(find.byTooltip('Delete this record'), findsOneWidget);
    await end(t);
  });

  testWidgets('the list of papers worth keeping can be hidden', (t) async {
    final s = fresh()..enterFamily('f1');
    await show(t, s, '/f/records');
    await tap(t, find.text('Hide'));
    expect(find.text('Worth keeping here'), findsNothing);
    await tap(t, find.text('Undo'));
    expect(find.text('Worth keeping here'), findsOneWidget);
    await end(t);
  });

  test('nobody is asked for papers after a loss', () {
    final s = fresh()..enterFamily('f1');
    final m = s.family.mother!;
    expect(worthKeeping(s, m), isNotEmpty);
    m.edd = null;
    s.measures.add(Measure(m.id, 'loss', s.now, 1));
    expect(worthKeeping(s, m), isEmpty);
  });

  testWidgets('a doctor opens the photo of a shared record', (t) async {
    final s = fresh()..enterFamily('f1');
    more(
      s,
      image: base64Encode(
        File('assets/photos/play-baby.jpg').readAsBytesSync(),
      ),
    );
    s.share('m1', 'd1', 30);
    s.enterProvider('d1');
    await show(t, s, '/p/patient/m1');
    await tap(t, find.text('Tablets 0'));
    expect(find.bySemanticsLabel('Photo of Tablets 0'), findsOneWidget);
    await tap(t, find.byTooltip('Close'));
    s.grants.clear();
    await show(t, s, '/p/patient/m1');
    expect(find.text('Tablets 0'), findsNothing);
    await end(t);
  });

  testWidgets('sharing says what is seen and offers doctors already booked', (
    t,
  ) async {
    final s = fresh()..enterFamily('f1');
    s.grants.clear();
    await show(t, s, '/f/sharing');
    expect(find.text('Nobody but you'), findsOneWidget);
    expect(find.text('They never see'), findsOneWidget);
    await tap(t, find.text('Dr. Ananya Kulkarni'));
    await tap(t, find.byType(SwitchListTile).first);
    expect(s.canSee('d1', 'm1'), isTrue);
    await end(t);
  });

  testWidgets('search finds a record by its name', (t) async {
    final s = fresh()..enterFamily('f1');
    await show(t, s, '/f/search');
    await t.enterText(find.byType(TextField), 'pregnancy panel');
    await t.pump();
    expect(find.text('First pregnancy panel'), findsOneWidget);
    await end(t);
  });

  test('daily reminders are not in what a doctor is given', () {
    final s = fresh()..enterFamily('f1');
    final f = SummaryPage.facts(s, s.family.mother!);
    expect(f.map((x) => x.$1), isNot(contains('Daily reminders')));
  });

  test('pages scanned together are cut back into sheets, losing nothing', () {
    Uint8List page(int shade) => img.encodeJpg(
      img.Image(width: 600, height: 850)
        ..clear(img.ColorRgb8(shade, shade, shade)),
    );
    expect(paperPages(page(90)), hasLength(1));
    final three = joinPages([page(60), page(120), page(180)])!;
    final cut = [
      for (final x in paperPages(base64Decode(three))) img.decodeImage(x)!,
    ];
    expect(cut.length, inInclusiveRange(3, 4));
    final tall = img.decodeImage(base64Decode(three))!.height;
    expect(cut.fold(0, (h, x) => h + x.height), greaterThanOrEqualTo(tall));
    expect(cut.last.getPixel(5, cut.last.height - 5).r, closeTo(180, 6));
  });
}
