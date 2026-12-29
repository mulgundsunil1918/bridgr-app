import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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
  }

  /// Six months old, nothing filled in yet.
  Store tara() {
    final s = fresh()..enterFamily('f1');
    s.family.members.add(
      Member(
        id: 'six',
        name: 'Tara',
        role: MemberRole.child,
        dob: addDays(s.now, -190),
      ),
    );
    return s..memberId = 'six';
  }

  testWidgets('Track and the vaccine page count the same', (t) async {
    final s = tara();
    await show(t, s, '/f/tools');
    expect(find.text('6 to catch up'), findsOneWidget);
    await show(t, s, '/f/vaccines/six');
    expect(find.text('6 to catch up'), findsOneWidget);
  });

  testWidgets('girl or boy is chosen on the growth page itself', (t) async {
    final s = tara();
    await show(t, s, '/f/growth/six');
    expect(find.text('Is Tara a girl or a boy?'), findsOneWidget);
    await t.tap(find.text('Girl'));
    await t.pump(const Duration(seconds: 1));
    expect(s.member.sex, Sex.girl);
    expect(find.text('Weight for age, girls'), findsOneWidget);
    // The note at the foot has finished sliding in.
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('Undo'));
    await t.pump(const Duration(seconds: 1));
    expect(s.member.sex, Sex.unset);
  });

  testWidgets('milestones to check are named', (t) async {
    final s = fresh()..enterFamily('f1');
    s.memberId = s.family.children.first.id;
    await show(t, s, '/f/milestones/${s.memberId}');
    expect(find.text('• Plays near other children'), findsOneWidget);
  });

  testWidgets('someone tracking periods has visits and her own lessons', (
    t,
  ) async {
    final s = fresh()..enterFamily('f3');
    await show(t, s, '/f/tools');
    await t.tap(find.text('More for ${s.member.name}'));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Hospital visits'), findsOneWidget);
    await show(t, s, '/f/mood');
    expect(find.text('Feeling low after birth'), findsNothing);
    expect(find.text('Mood and body before a period'), findsOneWidget);
  });
}
