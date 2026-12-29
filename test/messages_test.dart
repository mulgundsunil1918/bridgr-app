import 'package:bridgr/design/kit.dart';
import 'package:bridgr/domain/desk.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/family/care.dart';
import 'package:bridgr/family/chat.dart';
import 'package:bridgr/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';
import 'screens.dart';

void main() {
  setUpAll(fonts);
  const phone = Size(390, 844), desk = Size(1440, 900);

  Future<void> settle(WidgetTester t) async {
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> show(
    WidgetTester t,
    Store s,
    String at, [
    Size size = phone,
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

  final box = find.byWidgetPredicate(
    (w) => w is TextField && w.decoration?.hintText == 'Write a message',
  );

  testWidgets('a message goes from the list to the other side', (t) async {
    final s = fresh()..enterFamily('f1');
    expect(s.unread, 1);
    await show(t, s, '/f/messages');
    expect(s.unread, 1, reason: 'the list alone reads nothing');
    await tap(t, find.text('Dr. Ananya Kulkarni'));
    expect(find.byType(ChatPage), findsOneWidget);
    expect(s.unread, 0);
    await t.enterText(box, '  Thank you, doctor  ');
    await t.pump();
    await tap(t, find.byTooltip('Send'));
    expect(s.thread('f1', 'd1').last.text, 'Thank you, doctor');
    expect(t.widget<TextField>(box).controller!.text, '');
    expect(find.textContaining('Sent'), findsOneWidget);
    s.readThread('f1', 'd1', asFamily: false);
    await settle(t);
    expect(find.textContaining('Seen'), findsOneWidget);
    await end(t);
  });

  testWidgets('nothing written means nothing sent', (t) async {
    final s = fresh()..enterFamily('f1');
    await show(t, s, '/f/chat/d1');
    final n = s.messages.length;
    await t.enterText(box, '   ');
    await t.pump();
    await tap(t, find.byTooltip('Send'));
    await t.testTextInput.receiveAction(TextInputAction.send);
    await settle(t);
    expect(s.messages.length, n);
    await end(t);
  });

  testWidgets('a half-written message is still there on coming back', (
    t,
  ) async {
    final s = fresh()..enterFamily('f1');
    await show(t, s, '/f/messages');
    await tap(t, find.text('Dr. Ananya Kulkarni'));
    await t.enterText(box, 'Is it safe to');
    await t.pump();
    await tap(t, find.byTooltip('Back').last);
    await tap(t, find.text('Dr. Ananya Kulkarni'));
    expect(t.widget<TextField>(box).controller!.text, 'Is it safe to');
    // The doctor, on the same device, does not see the family's draft.
    s.enterProvider('d1');
    await show(t, s, '/p/chat/f1');
    expect(t.widget<TextField>(box).controller!.text, '');
    s.enterFamily('f1');
    await show(t, s, '/f/chat/d1');
    await t.enterText(box, '');
    await end(t);
  });

  testWidgets('a ready sentence is put in the line, not sent', (t) async {
    final s = fresh()..enterFamily('f1');
    await show(t, s, '/f/chat/d2');
    await tap(t, find.text('I have a question before our visit.'));
    expect(s.thread('f1', 'd2'), isEmpty);
    expect(
      t.widget<TextField>(box).controller!.text,
      'I have a question before our visit.',
    );
    expect(find.byType(Pick), findsNothing);
    await tap(t, find.byTooltip('Send'));
    expect(s.thread('f1', 'd2').length, 1);
    await end(t);
  });

  testWidgets('people already seen can be written to from the list', (t) async {
    final s = fresh()..enterFamily('f1');
    await show(t, s, '/f/messages');
    expect(find.text('Dr. Vivek Hiremath'), findsOneWidget);
    s.setBlock('f1', 'd2', true, family: true);
    await settle(t);
    expect(find.text('Dr. Vivek Hiremath'), findsNothing);
    await tap(t, find.text('Find someone else'));
    expect(find.byType(CarePage), findsOneWidget);
    await end(t);
  });

  testWidgets('blocking closes the writing line until it is undone', (t) async {
    final s = fresh()..enterFamily('f1');
    await show(t, s, '/f/chat/d1');
    s.setBlock('f1', 'd1', true, family: true);
    await settle(t);
    expect(box, findsNothing);
    await tap(t, find.text('Unblock'));
    expect(box, findsOneWidget);
    await end(t);
  });

  testWidgets('on a desktop the list and the conversation share a page', (
    t,
  ) async {
    final s = fresh()..enterProvider('d1');
    await show(t, s, '/p/messages', desk);
    // The newest is open beside the list, so it counts as read.
    expect(find.byType(SelectableText), findsOneWidget);
    expect(s.unread, 0);
    await tap(t, find.text('Kavya Bellad'));
    expect(find.byType(SelectableText), findsNWidgets(2));
    expect(find.byType(MessagesPage), findsOneWidget);
    await t.enterText(
      find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.hintText == 'Search by name',
      ),
      'lata',
    );
    await settle(t);
    expect(find.text('Lata Doddamani'), findsOneWidget);
    expect(find.text('Bhavya Jain'), findsNothing);
    await end(t);
  });

  testWidgets('a reply that lands under another page stays unread', (t) async {
    final s = fresh()..enterFamily('f1');
    await show(t, s, '/f/chat/d1');
    await tap(t, find.text('Dr. Ananya Kulkarni'));
    expect(find.byType(ProviderPage), findsOneWidget);
    s.send('f1', 'd1', 'Your report is here', fromFamily: false);
    await settle(t);
    expect(s.unread, 1);
    await end(t);
  });

  testWidgets('a conversation with nobody says so', (t) async {
    await show(t, fresh()..enterFamily('f1'), '/f/chat/zzz');
    expect(find.byType(MessagesPage), findsNothing);
    expect(box, findsNothing);
    await end(t);
  });
}
