import 'dart:io';

import 'package:bridgr/domain/vaccines.dart';
import 'package:bridgr/domain/lessons.dart';
import 'package:bridgr/family/learn.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/main.dart';
import 'package:bridgr/ops/parts.dart' show teamPlaces;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';

/// Real fonts, so overflow in a test means overflow on a phone.
Future<void> fonts() async {
  for (final (fam, files) in [
    (
      'Anek',
      ['AnekLatin-400', 'AnekLatin-500', 'AnekLatin-600', 'AnekLatin-700'],
    ),
    ('AnekKannada', ['AnekKannada-400', 'AnekKannada-600']),
    ('AnekDevanagari', ['AnekDevanagari-400', 'AnekDevanagari-600']),
  ]) {
    final l = FontLoader(fam);
    for (final f in files) {
      final x = File('assets/fonts/$f.ttf');
      l.addFont(x.readAsBytes().then((b) => ByteData.sublistView(b)));
    }
    await l.load();
  }
}

typedef Stop = (void Function(Store) as, List<String> at);

List<Stop> tour() {
  final s = fresh();
  List<String> family(String f) {
    s.enterFamily(f);
    final fam = s.family, kids = fam.children.map((m) => m.id);
    return [
      '/f/today',
      '/f/journey',
      '/f/tools',
      '/f/period',
      for (final x in [
        'due',
        'vaccines',
        'growth',
        'fertile',
        'weight',
        'early',
        'height',
        'nope',
      ])
        '/f/calc/$x',
      '/f/prices',
      '/f/care',
      '/f/shop',
      '/f/family',
      '/f/find',
      '/f/find?need=scan',
      '/f/find?need=women&about=Heavy%20periods',
      '/f/find?q=zzz',
      '/f/bookings',
      '/f/arrived',
      '/f/add',
      '/f/add?who=pregnancy',
      '/f/add?who=twins',
      '/f/add?who=child',
      '/f/add?who=woman',
      '/f/profiles',
      '/f/records',
      '/f/sharing',
      '/f/health',
      '/f/mood',
      '/f/contractions',
      '/f/reminders',
      '/f/cart',
      '/f/orders',
      '/f/help',
      '/f/learn',
      '/f/search',
      '/f/myths',
      '/f/answers',
      '/f/ask',
      '/f/bag',
      '/f/wishes',
      '/f/helpers',
      '/f/breathe',
      '/f/names',
      '/f/body',
      '/f/money',
      '/f/credits',
      '/f/journey',
      '/f/shop',
      '/f/messages',
      '/f/alerts',
      '/f/settings',
      '/f/support',
      '/f/support?topic=An%20order',
      '/f/contact',
      '/f/blocked',
      for (final x in s.tickets.where((x) => x.from == 'f:$f'))
        '/f/question/${x.id}',
      '/f/nope',
      '/f/booking/none',
      for (final m in fam.members) ...[
        '/f/member/${m.id}',
        '/f/summary/${m.id}',
        '/f/letters/${m.id}',
      ],
      for (final k in kids) ...[
        '/f/vaccines/$k',
        '/f/prices?m=$k',
        '/f/growth/$k',
        '/f/milestones/$k',
        '/f/diary/$k',
        '/f/memories/$k',
        '/f/teeth/$k',
        '/f/foods/$k',
        '/f/medicines/$k',
      ],
      for (final b in s.bookings.where((b) => b.familyId == f))
        '/f/booking/${b.id}',
      for (final o in s.orders.where((o) => o.familyId == f))
        '/f/order/${o.id}',
      for (final r
          in s.records.where((r) => fam.member(r.memberId) != null).take(4))
        '/f/record/${r.id}',
      for (final p in {
        for (final m in s.messages.where((m) => m.familyId == f)) m.providerId,
      })
        '/f/chat/$p',
    ];
  }

  final once = [
    for (final p in s.providers.where((p) => p.isLive)) ...[
      '/f/provider/${p.id}',
      if (p.services.isNotEmpty) '/f/book/${p.id}',
    ],
    for (final p in s.products) '/f/product/${p.id}',
    for (final a in lessons) '/f/learn/${a.id}',
    for (final v in vaccineInfo) '/f/vaccine/${v.id}',
    '/f/vaccine',
    '/f/calc/fever',
    for (final t in topics.keys) '/f/topic/$t',
    for (final w in [4, 12, 25, 40]) '/f/week/$w',
  ];
  List<String> provider(String id) {
    final p = s.provider(id)!,
        mine = s.bookings.where((b) => b.providerId == id).toList();
    final by = {for (final b in mine) b.status: b.id};
    return [
      '/p/today',
      '/p/earnings',
      '/p/practice',
      '/p/profile',
      '/p/reviews',
      '/p/messages',
      '/p/alerts',
      '/p/settings',
      '/p/support',
      '/p/blocked',
      '/p/papers',
      for (final x in s.tickets.where((x) => x.from == 'p:$id'))
        '/p/question/${x.id}',
      for (final b in s.bills.where((b) => b.providerId == id))
        '/p/bill/${b.id}',
      if (p.kind != ProviderKind.shop) ...[
        '/p/calendar',
        '/p/patients',
      ] else
        '/p/products',
      if (p.kind == ProviderKind.person || p.kind == ProviderKind.lab) ...[
        '/p/services',
        '/p/hours',
      ],
      if (p.kind == ProviderKind.clinic) '/p/team',
      for (final b in by.values) '/p/booking/$b',
      for (final m in {for (final b in mine) b.memberId}.take(3))
        '/p/patient/$m',
      for (final o in {
        for (final o in s.orders.where((o) => o.sellerId == id)) o.status: o.id,
      }.values)
        '/p/order/$o',
      for (final f in {
        for (final m in s.messages.where((m) => m.providerId == id)) m.familyId,
      })
        '/p/chat/$f',
    ];
  }

  return [
    (
      (s) => s.leave(),
      ['/', '/privacy', '/terms', '/about', '/start/family', '/start/provider'],
    ),
    ((s) => s.enterFamily('f1'), [...family('f1'), ...once]),
    ((s) => s.enterFamily('f2'), family('f2')),
    ((s) => s.enterFamily('f3'), family('f3')),
    for (final p in ['d1', 'd2', 'l1', 'c1', 'x1', 'q1'])
      ((s) => s.enterProvider(p), provider(p)),
    (
      (s) => s.enterOps(),
      [
        for (final p in teamPlaces) p.path,
        '/o/more',
        '/o/alerts',
        '/o/onboard?part=contact',
        '/o/onboard?part=live',
        '/o/money?tab=bills',
        '/o/provider/q1',
        '/o/provider/d1',
        '/o/provider/x2',
        '/o/lead/n1',
        '/o/task/task_1',
        '/o/order/${s.orders.first.id}',
        '/o/family/f1',
        '/o/family/z5',
        '/o/ticket/i1',
        '/o/report/g1',
        '/o/report/g2',
        '/o/staff/s1',
        '/o/staff/s4',
        '/o/squad/u1',
        '/o/bill/${s.bills.first.id}',
        for (final b in {
          for (final b in s.bookings) (b.status, b.owed): b.id,
        }.values)
          '/o/booking/$b',
      ],
    ),
    // The smallest role: a menu with few doors, and one that is shut.
    (
      (s) {
        s.enterOps();
        s.staffId = 's5';
      },
      ['/o/overview', '/o/support', '/o/money'],
    ),
  ];
}

void sweep(
  String name,
  Size size, {
  double text = 1,
  bool dusk = false,
  String lang = 'en',
}) {
  group(name, () {
    setUpAll(fonts);
    for (final (enter, routes) in tour()) {
      for (final r in routes) {
        testWidgets(r, (t) async {
          t.view
            ..physicalSize = size
            ..devicePixelRatio = 1;
          t.platformDispatcher.textScaleFactorTestValue = text;
          addTearDown(t.view.reset);
          addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
          final s = fresh();
          enter(s);
          s
            ..shade = dusk ? 'dark' : 'light'
            ..lang = lang;
          await t.pumpWidget(BridgrApp(s, at: r, key: UniqueKey()));
          await t.pump(const Duration(milliseconds: 400));
          expect(t.takeException(), isNull);
          // Walk the page so lazily built rows are laid out too.
          final list = find.byType(Scrollable);
          for (var i = 0; i < 6 && list.evaluate().isNotEmpty; i++) {
            await t.drag(
              list.first,
              const Offset(0, -900),
              warnIfMissed: false,
            );
            await t.pump(const Duration(milliseconds: 60));
            expect(t.takeException(), isNull);
          }
          await t.pumpWidget(const SizedBox());
          await t.pump(const Duration(seconds: 6));
        });
      }
    }
  });
}
