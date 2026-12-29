import 'package:bridgr/app/scope.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/family/shop.dart';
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

  testWidgets('one tap adds from the shelf, and Undo takes it out', (t) async {
    final s = kavya();
    await show(t, s, '/f/shop');
    expect(find.text('Empty for now'), findsOneWidget);
    expect(find.text('View cart'), findsNothing);
    final p = s.product('g1')!;
    await tap(t, find.byTooltip('Add ${p.name} to the cart').first);
    expect(s.cart, {'g1': 1});
    expect(find.text('1 in cart'), findsWidgets);
    expect(find.text('View cart'), findsOneWidget);
    await tap(t, find.text('Undo'));
    expect(s.cart, isEmpty);
    await end(t);
  });

  testWidgets('what is no longer sold is not counted or charged', (t) async {
    final s = kavya(), a = s.product('g1')!, b = s.product('g6')!;
    s
      ..setQty('g1', 1)
      ..setQty('g6', 3);
    a.listed = false;
    b.stock = 2;
    expect((s.cartCount, s.cartGoods), (2, b.price * 2));
    await show(t, s, '/f/cart');
    expect(find.text('No longer for sale'), findsOneWidget);
    expect(find.text('Only 2 left'), findsOneWidget);
    final total = s.cartGoods + s.cartDelivery;
    await tap(t, find.text('Place order, ${money(total)}'));
    final made = s.orders.last;
    expect(made.total, total);
    expect(made.lines.single.ref, 'g6');
    expect(find.text('Right now'), findsOneWidget);
    await end(t);
  });

  testWidgets('taking the last one out of the cart can be undone', (t) async {
    final s = kavya()
      ..setQty('g1', 1)
      ..setQty('g6', 1);
    await show(t, s, '/f/cart');
    await tap(t, find.byTooltip('Remove').first);
    expect(s.cart, hasLength(1));
    await tap(t, find.text('Undo'));
    expect(s.cart, {'g1': 1, 'g6': 1});
    await end(t);
  });

  testWidgets('buying again leaves out what is gone, and says so', (t) async {
    final s = kavya(), o = s.order('y8')!;
    expect(o.lines, hasLength(2));
    s.product(o.lines.first.ref)!.stock = 0;
    await show(t, s, '/f/order/y8');
    expect(find.text('Cancel this order'), findsNothing);
    expect(find.text('Receipt'), findsOneWidget);
    await tap(t, find.text('Buy again'));
    expect(s.cart.keys, [o.lines.last.ref]);
    expect(
      find.textContaining('without ${o.lines.first.name}'),
      findsOneWidget,
    );
    await end(t);
  });

  testWidgets('cancelling an unpaid order promises no money back', (t) async {
    final s = kavya(), was = s.order('y8')!;
    s.orders.add(
      Order(
        id: 'zz',
        familyId: 'f1',
        sellerId: was.sellerId,
        lines: was.lines,
        address: was.address,
        createdAt: s.now,
        commissionPct: 12,
        pay: PayWith.atVisit,
      ),
    );
    await show(t, s, '/f/order/zz');
    await tap(t, find.text('Cancel this order'));
    expect(find.textContaining('back in full'), findsNothing);
    expect(find.textContaining('you have not paid'), findsOneWidget);
    await tap(t, find.text('Cancel order'));
    expect(s.order('zz')!.status, OrderStatus.cancelled);
    await end(t);
  });

  testWidgets('a shop is asked about orders, not visits', (t) async {
    final s = kavya(), shop = s.order('y8')!.sellerId;
    await show(t, s, '/f/chat/$shop');
    expect(find.text('Book a visit'), findsNothing);
    expect(find.text('When will my order arrive?'), findsOneWidget);
    await end(t);
  });

  testWidgets('a seller packs, sees what runs low and changes the picture', (
    t,
  ) async {
    final s = fresh()..enterProvider('x1');
    final o = s.orders.firstWhere(
      (o) => o.sellerId == 'x1' && o.status == OrderStatus.placed,
    );
    final p = s.products.firstWhere((p) => p.sellerId == 'x1' && p.listed)
      ..stock = 2;
    await show(t, s, '/p/today');
    await tap(t, find.text('Mark packed').first);
    expect(o.status, OrderStatus.packed);
    // Nothing left to pack, and a tap on it says so.
    await tap(t, find.text('To pack'));
    expect(find.text('Nothing to pack'), findsOneWidget);
    expect(find.text('Running low'), findsOneWidget);
    await tap(t, find.text('2 left'));
    await tap(t, find.bySemanticsLabel('puzzle'));
    await tap(t, find.text('Save'));
    expect(p.icon, 'puzzle');
    await end(t);
  });

  testWidgets('a seller can look at only what runs low or is hidden', (
    t,
  ) async {
    final s = fresh()..enterProvider('x1');
    final mine = s.products.where((p) => p.sellerId == 'x1').toList();
    await show(t, s, '/p/products');
    expect(find.text('Running low'), findsNothing);
    mine.first.stock = 0;
    mine.last.listed = false;
    await show(t, s, '/p/products');
    await tap(t, find.text('Running low'));
    expect(find.text(mine.first.name), findsOneWidget);
    expect(find.text(mine.last.name), findsNothing);
    await tap(t, find.text('Hidden'));
    expect(find.text(mine.last.name), findsOneWidget);
    await end(t);
  });

  test('a long order has a short name', () {
    final s = kavya(), o = s.order('y8')!;
    expect(orderName(o), contains(', '));
    o.lines.add(Line('A third thing', 10));
    expect(orderName(o), '${o.lines.first.name} and 2 more');
  });
}
