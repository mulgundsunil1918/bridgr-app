import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:bridgr/app/portrait.dart';
import 'package:bridgr/design/kit.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/family/journey.dart';
import 'package:bridgr/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'help.dart';
import 'screens.dart';

void main() {
  setUpAll(fonts);
  const desk = Size(1440, 1000), phone = Size(390, 2600);

  Future<void> show(WidgetTester t, Store s, String at, Size size) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(BridgrApp(s, at: at, key: UniqueKey()));
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
  }

  String face() =>
      base64Encode(File('assets/photos/play-baby.jpg').readAsBytesSync());

  test('a photo is saved with the person and comes back', () {
    final s = fresh()..enterFamily('f1');
    final m = s.family.children.first..photo = 'abc';
    expect(Member.of(m.toJson()).photo, 'abc');
    // People saved before photos existed.
    expect(Member.of(m.toJson()..remove('photo')).photo, '');
  });

  test('a birth keeps the photo of each baby', () {
    final s = fresh()..enterFamily('f1');
    final b = s.recordBirths(
      s.family.mother!,
      on: day(s.now),
      babies: [const Newborn(name: 'Dev', photo: 'abc')],
    );
    expect(b.single.photo, 'abc');
  });

  test('a profile photo stays small', () {
    final raw = Uint8List(portraitSide * portraitSide * 4);
    for (var i = 0; i < raw.length; i++) {
      raw[i] = i % 4 == 3 ? 255 : (i * 7) % 251;
    }
    final text = portraitText(
      ByteData.sublistView(raw),
      portraitSide,
      portraitSide,
    );
    final x = img.decodeJpg(base64Decode(text))!;
    expect((x.width, x.height), (portraitSide, portraitSide));
    expect(text.length, lessThan(500000));
  });

  testWidgets('the photo takes the place of the drawing', (t) async {
    final s = fresh()..enterFamily('f1');
    final m = s.family.children.first..photo = face();
    s.memberId = m.id;
    for (final size in [desk, phone]) {
      await show(t, s, '/f/today', size);
      expect(find.byType(RoundPhoto), findsNWidgets(2));
    }
    await show(t, s, '/f/member/${m.id}', phone);
    expect(find.text('Change the photo'), findsOneWidget);
    await t.tap(find.text('Remove'));
    await t.pump();
    expect(find.text('Add a photo'), findsOneWidget);
    await t.tap(find.text('Save'));
    await t.pump(const Duration(seconds: 1));
    expect(s.family.member(m.id)!.photo, '');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets('Settings lists everyone’s photo', (t) async {
    final s = fresh()..enterFamily('f1');
    await show(t, s, '/f/settings', phone);
    await t.tap(find.text('Profile photos'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Add a photo'), findsNWidgets(2));
  });

  testWidgets('setting up offers a photo', (t) async {
    await show(t, fresh()..enterFamily('f1'), '/f/add?who=twins', phone);
    expect(find.byType(PhotoField), findsNWidgets(2));
  });

  testWidgets('a provider sees the photo only while the person is shared', (
    t,
  ) async {
    final s = fresh()..enterFamily('f1');
    s.family.member('m1')!.photo = face();
    s.enterProvider('d1');
    final on = s.canSee('d1', 'm1');
    await show(t, s, '/p/patient/m1', phone);
    expect(find.byType(RoundPhoto), on ? findsOneWidget : findsNothing);
    s.grants.clear();
    await show(t, s, '/p/patient/m1', phone);
    expect(find.byType(RoundPhoto), findsNothing);
  });

  testWidgets('the desktop menu wears the colour of the page', (t) async {
    final s = fresh()..enterFamily('f1');
    await show(t, s, '/f/care', desk);
    expect(frameTone.value, ToneName.mother);
    await t.tap(find.text('Child doctor').first);
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(frameTone.value, ToneName.child);
    await t.tap(find.byTooltip('Back').last);
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(frameTone.value, ToneName.mother);
    frameTone.value = ToneName.child;
    await t.tap(find.text('Overview'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(frameTone.value, ToneName.mother);
  });

  testWidgets('people are chosen in one place on a desktop', (t) async {
    final s = fresh()..enterFamily('f1');
    await show(t, s, '/f/tools', desk);
    expect(find.text('Aarav'), findsOneWidget);
    await t.tap(find.text('Aarav'));
    await t.pump(const Duration(seconds: 1));
    expect(s.member.name, 'Aarav');
  });

  testWidgets('the road is on the overview at every size', (t) async {
    final s = fresh()..enterFamily('f1');
    await show(t, s, '/f/today', desk);
    expect(find.byType(RoadStrip), findsOneWidget);
    expect(find.text('You are here'), findsOneWidget);
    await show(t, s, '/f/today', phone);
    expect(find.byType(RoadCard), findsOneWidget);
    expect(find.text('You are here'), findsOneWidget);
  });

  testWidgets('a desktop page is light, with one search and one colour', (
    t,
  ) async {
    t.view
      ..physicalSize = const Size(1440, 900)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    for (final at in ['/f/today', '/f/care', '/f/tools', '/f/records']) {
      final s = fresh()..enterFamily('f1');
      await t.pumpWidget(BridgrApp(s, at: at, key: UniqueKey()));
      await t.pumpAndSettle();
      final c = Palette.day;
      expect(
        headOf(t.element(find.text('Emergency: 108')), ToneName.mother),
        c.ground,
      );
      expect(find.byIcon(Ph.magnifyingGlass), findsOneWidget, reason: at);
      for (final x in ['Messages', 'Alerts', 'Settings']) {
        expect(find.byTooltip(x), findsWidgets, reason: '$x on $at');
      }
      // Never more than one drawing at the top.
      expect(
        find.byType(Doodle).evaluate().where((e) {
          final o = (e.renderObject! as RenderBox).localToGlobal(Offset.zero);
          return o.dy < 260;
        }).length,
        lessThan(2),
        reason: at,
      );
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 6));
    }
  });
}
