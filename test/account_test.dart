import 'dart:async';

import 'package:bridgr/app/place.dart';
import 'package:bridgr/app/push.dart';
import 'package:bridgr/cloud/cloud.dart';
import 'package:bridgr/cloud/live.dart';
import 'package:bridgr/design/kit.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'help.dart';
import 'memory.dart';
import 'screens.dart';

class _Bell implements Bell {
  final taps = StreamController<String>.broadcast();
  @override
  Future<bool> ask() async => true;
  @override
  Future<String?> address() async => 'this-phone';
  @override
  Stream<String> get moved => const Stream.empty();
  @override
  Future<void> forget() async {}
  @override
  Stream<String> get tapped => taps.stream;
  @override
  Future<String?> first() async => null;
}

/// Signed-in people, screen by screen, against an in-memory server.
void main() {
  setUpAll(fonts);

  test('the address a browser push opens names its page', () {
    String? at(String x) =>
        newsIn(Uri.parse('https://example.test/bridgr-app/$x'));
    expect(at('#/?news=/o/ticket/t1'), '/o/ticket/t1');
    for (final x in ['', '#/', '#/f/home', '?news=/f/home']) {
      expect(at(x), isNull, reason: x);
    }
  });

  Memory server() => Memory()
    ..docs['config/rates'] = {'visit': 10, 'home': 15, 'test': 12, 'shop': 12};
  LiveStore phone(Memory m) => LiveStore(Client(m), clock: () => noon);

  Future<void> wait(WidgetTester t) async {
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 60));
    }
  }

  Future<void> show(WidgetTester t, LiveStore s, [String? at]) async {
    await t.pumpWidget(
      BridgrApp(fresh(), account: s, at: at, key: UniqueKey()),
    );
    await wait(t);
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f.first);
    await t.pumpAndSettle();
    await t.tap(f.first);
    await wait(t);
    await t.pumpAndSettle();
  }

  Future<void> reach(WidgetTester t, Finder f) async {
    // Rows below the fold are not built yet, so look again after each drag.
    for (var i = 0; i < 40 && f.evaluate().isEmpty; i++) {
      await t.drag(find.byType(Scrollable).first, const Offset(0, -250));
      await t.pump(const Duration(milliseconds: 50));
    }
    await t.ensureVisible(f.first);
    await t.pumpAndSettle();
  }

  Future<void> fill(WidgetTester t, int i, String x) async {
    await t.enterText(find.byType(EditableText).at(i), x);
    await t.pumpAndSettle();
  }

  void size(WidgetTester t, [Size s = const Size(390, 844)]) {
    t.view
      ..physicalSize = s
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  Future<void> end(WidgetTester t, List<LiveStore> all) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 7));
    for (final s in all) {
      s.dispose();
    }
  }

  testWidgets('a report is never lost when a visit’s details arrive late', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final m = server(), doc = phone(m), mum = phone(m);
    await doc.cloud.signUp('doc@example.test', 'long-enough');
    await wait(t);
    final x = Provider(
      id: doc.newId('d'),
      name: 'Dr. Asha',
      kind: ProviderKind.person,
      specialty: 'paed',
      city: 'Mysuru',
      area: 'Gokulam',
      qualification: 'MBBS, MD',
      registration: 'KMC 1',
      services: [Service(id: doc.newId('s'), name: 'Child check', price: 500)],
      hours: {
        for (var d = 1; d <= 7; d++) d: [600, 1200],
      },
    );
    doc.providers.add(x);
    doc.submit(x);
    doc.enterProvider(x.id);
    await wait(t);
    m.docs['providers/${x.id}']!.addAll({'status': 'live', 'seen': true});
    await mum.cloud.signUp('mum@example.test', 'long-enough');
    await wait(t);
    final f = Family(
      id: mum.newId('f'),
      name: 'Kavya Rao',
      phone: '9000000000',
      city: 'Mysuru',
      members: [
        Member(
          id: mum.newId('m'),
          name: 'Aarav',
          role: MemberRole.child,
          dob: addDays(noon, -500),
        ),
      ],
    );
    mum.families.add(f);
    mum.enterFamily(f.id);
    await wait(t);

    // The booking reaches the doctor first, and what it is about later.
    (doc.cloud as Client).late = 'visits';
    final p = mum.provider(x.id)!;
    final made = mum.book(
      p: p,
      services: [p.services.first],
      start: mum.slots(p, addDays(noon, 1), p.services.first.minutes).first,
      forMember: mum.family.members.first.id,
    );
    await wait(t);
    final id = (await made)!.id;
    void finish() {
      final b = doc.booking(id);
      if (b == null) return;
      doc.accept(b);
      doc.begin(b);
      doc.complete(b, note: 'All normal');
    }

    finish();
    await wait(t);
    final report =
        'families/${f.id}/members/${f.members.first.id}/records/r_$id';
    // Finished without its report is the one thing that must not happen.
    expect(
      m.docs['bookings/$id']!['status'] == 'completed',
      m.docs.containsKey(report),
    );

    (doc.cloud as Client).arrive();
    await wait(t);
    expect(doc.booking(id)!.memberId, f.members.first.id);
    finish();
    await wait(t);
    expect(m.docs['bookings/$id']!['status'], 'completed');
    expect(m.docs[report]?['note'], 'All normal');
    expect(mum.records.map((r) => r.id), contains('r_$id'));
    await end(t, [doc, mum]);
  });

  testWidgets('news: offered while waiting, and a tap opens the page', (
    t,
  ) async {
    size(t, const Size(390, 1600));
    SharedPreferences.setMockInitialValues({});
    final m = server(), mum = phone(m), bell = _Bell();
    await mum.cloud.signUp('mum@example.test', 'long-enough');
    await wait(t);
    final f = Family(
      id: mum.newId('f'),
      name: 'Nisha Rao',
      phone: '9000000000',
      city: 'Hubballi',
      members: [
        Member(id: mum.newId('m'), name: 'Nisha', role: MemberRole.mother),
      ],
    );
    mum.families.add(f);
    mum.enterFamily(f.id);
    await wait(t);
    final prefs = await SharedPreferences.getInstance();
    await t.pumpWidget(
      BridgrApp(
        Store(prefs: prefs, clock: () => noon)..start(),
        account: mum,
        bell: bell,
      ),
    );
    await wait(t);
    await t.pumpAndSettle();

    // Tapped while the app was closed or on another page.
    bell.taps.add('/f/alerts');
    await wait(t);
    await t.pumpAndSettle();
    expect(find.text('All quiet'), findsOneWidget);
    await tap(t, find.text('Tell me on this phone when there is news'));
    final phones = m.docs.keys.where((k) => k.contains('/phones/'));
    expect(phones.length, 1);
    expect(find.text('Tell me on this phone when there is news'), findsNothing);

    // Not a page of theirs, or not a page at all.
    for (final x in ['/o/overview', 'https://bad.example', '/x/y']) {
      bell.taps.add(x);
      await wait(t);
      await t.pumpAndSettle();
      expect(find.text('All quiet'), findsOneWidget, reason: x);
    }
    await mum.signOut();
    expect(m.docs.keys.where((k) => k.contains('/phones/')), isEmpty);
    expect(prefs.getString('bridgr.push'), isNull);
    await end(t, [mum]);
  });

  testWidgets('sign up, leave, come back, and invite a partner', (t) async {
    size(t);
    final m = server(), mum = phone(m), dad = phone(m);
    await show(t, mum);
    expect(find.text('Just explore the app'), findsOneWidget);
    await reach(t, find.text('Start with my family'));
    await tap(t, find.text('Start with my family'));
    expect(find.text('Create your account'), findsOneWidget);
    await fill(t, 0, 'mum@example.test');
    await fill(t, 1, 'short');
    expect(
      t.widget<Btn>(find.widgetWithText(Btn, 'Create account')).onTap,
      null,
    );
    await fill(t, 1, 'long-enough');
    await tap(t, find.text('Create account'));
    await tap(t, find.text('I have a child'));
    await tap(t, find.text('Continue'));
    await fill(t, 0, 'Isha');
    await tap(t, find.text('Choose a date'));
    await tap(t, find.text('OK'));
    await tap(t, find.text('Continue'));
    // Born today: the app asks about the mother too.
    await tap(t, find.text('Continue'));
    await fill(t, 0, 'Nisha Rao');
    t
        .widget<PlaceFields>(find.byType(PlaceFields))
        .onPick('Karnataka', 'Mangaluru');
    await t.pumpAndSettle();
    expect(find.textContaining('Bridgr’s server'), findsOneWidget);
    await tap(t, find.byType(CheckboxListTile));
    await tap(t, find.text('Open my plan'));
    expect(mum.role, Role.family);
    expect(m.docs['families/${mum.familyId}']!['name'], 'Nisha Rao');

    await tap(t, find.byTooltip('Family'));
    await reach(t, find.text('Adults'));
    await tap(t, find.text('Invite'));
    final code = t
        .widget<SelectableText>(find.byType(SelectableText).last)
        .data!;
    await tap(t, find.text('Copy the code'));

    await show(t, dad);
    await tap(t, find.text('Sign in'));
    await tap(t, find.text('I am new here'));
    await fill(t, 0, 'dad@example.test');
    await fill(t, 1, 'long-enough');
    await tap(t, find.text('Create account'));
    expect(find.text('What brings you here?'), findsOneWidget);
    await tap(t, find.text('Join my family with a code'));
    await fill(t, 0, code);
    await fill(t, 1, 'Rohan');
    await tap(t, find.text('Join'));
    expect(dad.role, Role.family);
    expect(dad.family.name, 'Nisha Rao');

    await show(t, mum, '/f/family');
    await reach(t, find.text('Rohan'));

    // Sign out, wrong password, then the right one lands back in the family.
    await show(t, mum, '/f/settings');
    await reach(t, find.text('Sign out'));
    await tap(t, find.text('Sign out'));
    expect(mum.families, isEmpty);
    await tap(t, find.text('Sign in'));
    await fill(t, 0, 'mum@example.test');
    await fill(t, 1, 'wrong');
    await tap(t, find.widgetWithText(Btn, 'Sign in'));
    expect(find.text('The email or password is not right.'), findsOneWidget);
    await fill(t, 1, 'long-enough');
    await tap(t, find.widgetWithText(Btn, 'Sign in'));
    expect(mum.role, Role.family);
    expect(mum.family.name, 'Nisha Rao');
    await end(t, [mum, dad]);
  });

  testWidgets('the preview opens and closes without touching the account', (
    t,
  ) async {
    size(t);
    final m = server(), s = phone(m);
    await show(t, s);
    await reach(t, find.text('Just explore the app'));
    await tap(t, find.text('Just explore the app'));
    await tap(t, find.text('Just explore the app'));
    await tap(t, find.text('Kavya and Aarav'));
    expect(find.text('25 weeks'), findsOneWidget);
    expect(m.docs, hasLength(1));
    await end(t, [s]);
  });

  /// One of everything, on three devices.
  Future<(LiveStore, LiveStore, LiveStore, LiveStore)> world(
    WidgetTester t, {
    bool full = true,
  }) async {
    final m = server();
    final fam = phone(m), doc = phone(m), shop = phone(m), ops = phone(m);
    for (final (s, n) in [(fam, 'f'), (doc, 'd'), (shop, 's'), (ops, 'o')]) {
      await s.cloud.signUp('$n@example.test', 'long-enough');
    }
    m.docs['admins/${ops.uid}'] = {'name': 'Ops'};
    await wait(t);
    final kid = Member(
      id: fam.newId('m'),
      name: 'Isha',
      role: MemberRole.child,
      dob: addDays(noon, -400),
    );
    final f = Family(
      id: fam.newId('f'),
      name: 'Nisha Rao',
      phone: '',
      city: 'Mysuru',
      members: [
        Member(
          id: fam.newId('m'),
          name: 'Nisha',
          role: MemberRole.mother,
          edd: addDays(noon, 120),
        ),
        kid,
      ],
    );
    fam.families.add(f);
    fam.enterFamily(f.id);
    for (final (s, k, spec) in [
      (doc, ProviderKind.person, 'paed'),
      (shop, ProviderKind.shop, 'shop'),
    ]) {
      final p = Provider(
        id: s.newId('d'),
        name: 'Test ${k.name}',
        kind: k,
        specialty: spec,
        city: 'Mysuru',
        area: 'Gokulam',
        services: [
          if (k == ProviderKind.person)
            Service(id: 'v', name: 'Video visit', price: 400, mode: Mode.video),
        ],
        hours: {
          for (var d = 1; d < 8; d++) d: [600, 1200],
        },
      );
      s.providers.add(p);
      s.submit(p);
      s.enterProvider(p.id);
    }
    ops.enterOps();
    await wait(t);
    if (!full) return (fam, doc, shop, ops);
    for (final p in [...ops.providers]) {
      ops.verify(p, Verification.live);
    }
    await wait(t);
    shop.products.add(
      Product(
        id: 'g1',
        sellerId: shop.pid,
        name: 'Cotton swaddle',
        price: 299,
        shelf: Shelf.newborn,
      ),
    );
    shop.change();
    await wait(t);
    final p = fam.provider(doc.pid)!;
    for (var i = 0; i < 2; i++) {
      final made = fam.book(
        p: p,
        services: [p.services.first],
        start: fam.slots(p, addDays(noon, 1), 20)[i],
        forMember: kid.id,
        share: true,
        reason: 'Cough',
      );
      await wait(t);
      expect(await made, isNotNull);
    }
    doc.accept(doc.bookings.first);
    await wait(t);
    fam.setQty('g1', 2);
    fam.checkout('12, Third Main, Mysuru', PayWith.atVisit);
    await wait(t);
    fam.send(f.id, doc.pid, 'Hello doctor', fromFamily: true);
    fam.ask('How do I change my address?');
    await wait(t);
    for (final s in [fam, doc, shop, ops]) {
      expect(s.problem, '');
    }
    return (fam, doc, shop, ops);
  }

  testWidgets('a video visit: the doctor adds a link, the family joins', (
    t,
  ) async {
    size(t);
    final (fam, doc, shop, ops) = await world(t);
    final b = doc.bookings.firstWhere(
      (b) => b.status == BookingStatus.confirmed,
    );
    await show(t, fam, '/f/booking/${b.id}');
    expect(find.textContaining('adds the link here'), findsOneWidget);
    Btn join() => t.widget<Btn>(find.widgetWithText(Btn, 'Join video call'));
    expect(join().onTap, isNull);
    await show(t, doc, '/p/booking/${b.id}');
    expect(find.text('Isha'), findsWidgets);
    await fill(t, 0, 'meet.google.com/abc');
    expect(find.textContaining('starting with https://'), findsOneWidget);
    await fill(t, 0, 'https://meet.google.com/abc');
    await tap(t, find.text('Send the link'));
    await show(t, fam, '/f/booking/${b.id}');
    expect(join().onTap, isNotNull);
    await end(t, [fam, doc, shop, ops]);
  });

  testWidgets('news that arrives during a save does not undo it', (t) async {
    final (fam, doc, shop, ops) = await world(t);
    final net = fam.cloud as Client;
    Future<void> news(String x) async {
      doc.send(fam.familyId, doc.pid, x, fromFamily: false);
      await wait(t);
      expect(fam.messages.any((m) => m.text == x), isTrue);
    }

    var gate = Completer<void>();
    net.gate = gate.future;
    fam.setQty('g1', 3);
    await news('First');
    expect(fam.cartCount, 3);
    fam.setQty('g1', 1);
    await news('Second');
    expect(fam.cartCount, 1);
    gate.complete();
    await wait(t);
    expect(fam.cartCount, 1);
    expect(
      net.on.docs['families/${fam.familyId}/care/state'].toString(),
      contains('g1: 1'),
    );

    // Refused: back to what the server has, and the person is told.
    gate = Completer<void>();
    net.gate = gate.future;
    fam.setQty('g1', 4);
    await news('Third');
    expect(fam.cartCount, 4);
    gate.completeError(const Trouble('No connection.'));
    await wait(t);
    expect(fam.cartCount, 1);
    expect(fam.problem, 'No connection.');
    await end(t, [fam, doc, shop, ops]);
  });

  testWidgets('booking offers only what is true: pay the provider', (t) async {
    size(t);
    final (fam, doc, shop, ops) = await world(t);
    await show(t, fam, '/f/book/${doc.pid}');
    await tap(t, find.text('Tomorrow'));
    final slot = find.byWidgetPredicate(
      (w) => w is Pick && w.label.endsWith(' am'),
    );
    await reach(t, slot);
    await tap(t, slot);
    await reach(t, find.text('Payment'));
    expect(find.text('UPI'), findsNothing);
    expect(find.text('Pay at the visit'), findsOneWidget);
    expect(find.textContaining('preview'), findsNothing);
    await end(t, [fam, doc, shop, ops]);
  });

  // Every signed-in screen, empty and full, on a small phone with large text
  // and on a wide window.
  for (final full in [false, true]) {
    for (final (name, s, text) in [
      ('small phone', const Size(340, 700), 1.0),
      ('large text', const Size(390, 844), 1.6),
      ('wide', const Size(1280, 860), 1.0),
    ]) {
      testWidgets('every screen fits: $name, ${full ? 'in use' : 'new'}', (
        t,
      ) async {
        size(t, s);
        t.platformDispatcher.textScaleFactorTestValue = text;
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        final (fam, doc, shop, ops) = await world(t, full: full);
        final kid = fam.family.children.first.id;
        final book = [for (final b in fam.bookings) b.id];
        final order = [for (final o in fam.orders) o.id];
        final out = phone(server());
        for (final (who, at) in [
          (out, ['/', '/account', '/account?new=1&for=family']),
          (
            fam,
            [
              '/f/today', '/f/journey', '/f/care', '/f/shop', '/f/family', //
              '/f/find', '/f/bookings', '/f/records', '/f/sharing',
              '/f/messages', '/f/alerts', '/f/settings', '/f/support',
              '/f/cart', '/f/orders', '/f/member/$kid', '/f/vaccines/$kid',
              if (full) ...[
                '/f/provider/${doc.pid}',
                '/f/book/${doc.pid}',
                '/f/chat/${doc.pid}',
                '/f/product/g1',
              ],
              for (final b in book) '/f/booking/$b',
              for (final o in order) '/f/order/$o',
            ],
          ),
          (
            doc,
            [
              '/p/today', '/p/calendar', '/p/patients', '/p/earnings', //
              '/p/practice', '/p/services', '/p/hours', '/p/profile',
              '/p/reviews', '/p/messages', '/p/alerts', '/p/settings',
              for (final b in book) '/p/booking/$b',
              if (full) '/p/patient/$kid',
            ],
          ),
          (
            shop,
            [
              '/p/today', '/p/products', '/p/earnings', '/p/team', //
              for (final o in order) '/p/order/$o',
            ],
          ),
          (
            ops,
            [
              '/o/overview', '/o/onboard', '/o/bookings', '/o/supply', //
              '/o/rates',
              '/o/support',
              '/o/safety',
              '/o/money',
              '/o/team',
              '/o/log',
              '/o/provider/${doc.pid}',
            ],
          ),
        ]) {
          for (final r in at) {
            await t.pumpWidget(
              BridgrApp(fresh(), account: who, at: r, key: UniqueKey()),
            );
            await t.pump(const Duration(milliseconds: 400));
            expect(t.takeException(), isNull, reason: r);
            final list = find.byType(Scrollable);
            for (var i = 0; i < 5 && list.evaluate().isNotEmpty; i++) {
              await t.drag(
                list.first,
                const Offset(0, -900),
                warnIfMissed: false,
              );
              await t.pump(const Duration(milliseconds: 60));
              expect(t.takeException(), isNull, reason: r);
            }
          }
        }
        // The page for choosing a workspace.
        fam.leave();
        await show(t, fam);
        expect(find.text('Where to?'), findsOneWidget);
        expect(t.takeException(), isNull);
        await end(t, [fam, doc, shop, ops, out]);
      });
    }
  }
}
