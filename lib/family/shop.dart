import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/cycle.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import 'booking.dart';
import 'guard.dart';
import 'shared.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});
  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  Shelf? shelf;
  final q = TextEditingController();
  @override
  void dispose() {
    q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final m = s.member;
    // Someone who tracks her periods has not just given birth.
    final stage = cyclic(m, s.now) ? 'women' : CarePlan.stageOf(m, s.now).name;
    final t = q.text.trim().toLowerCase();
    final list = s.products
        .where(
          (p) =>
              p.listed &&
              (shelf == null || p.shelf == shelf) &&
              (t.isEmpty || '${p.name} ${p.about}'.toLowerCase().contains(t)),
        )
        .toList();
    bool suits(Product p) => p.stages.contains(stage);
    final fit = list.where((p) => suits(p) && p.shelf != Shelf.bundle).toList();
    final rest = list.where((p) => !suits(p)).toList();
    final plain = shelf != null || t.isNotEmpty;
    final c = context.c;
    final sets = list
        .where((p) => p.shelf == Shelf.bundle && suits(p))
        .toList();
    const shelves = Shelf.values;
    return Screen(
      home: '/f/care',
      width: deskWidth,
      tone: ToneName.plain,
      title: tr('Shop'),
      lead: 'Chosen for every stage. Nothing you do not need.',
      doodles: const [Dood.duck, Dood.star],
      actions: [
        IconAct(
          Ph.bag,
          'View cart',
          () => context.push('/f/cart'),
          badge: s.cartCount,
          round: true,
        ),
      ],
      top: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: Input(
          q,
          label: 'Search the shop',
          hint: 'Search',
          onChanged: (_) => setState(() {}),
        ),
      ),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (x, art, tone) in [
                (null, 'gift', ToneName.plain),
                (Shelf.mother, 'belt', ToneName.mother),
                (Shelf.newborn, 'moon', ToneName.child),
                (Shelf.child, 'puzzle', ToneName.child),
                (Shelf.bundle, 'bag', ToneName.plain),
              ])
                Semantics(
                  button: true,
                  selected: shelf == x,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(R.md),
                    onTap: () => setState(() => shelf = x),
                    child: SizedBox(
                      width: 88,
                      child: Column(
                        children: [
                          gap(4),
                          Container(
                            width: 70,
                            height: 70,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: c.tone(tone).bold,
                              shape: BoxShape.circle,
                              border: Border.all(
                                width: 3,
                                color: shelf == x ? c.ink : c.tone(tone).bold,
                              ),
                            ),
                            child: ProductArt(art, size: 50),
                          ),
                          gap(8),
                          Text(
                            x == null ? 'All' : tr(x.label),
                            textAlign: TextAlign.center,
                            style: T.small.copyWith(
                              fontSize: T.least,
                              height: 1.2,
                              fontWeight: FontWeight.w400,
                              color: c.ink,
                            ),
                          ),
                          gap(8),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (list.isEmpty)
          const Blank(
            'Nothing found',
            'Try a simpler word, like towel or pillow.',
            doodle: Dood.duck,
          ),
        gap(12),
        if (plain)
          ProductGrid(list)
        else ...[
          if (sets.isNotEmpty) Deck([for (final p in sets) _Set(p)]),
          if (fit.isNotEmpty)
            Section(
              'Useful for ${s.member.name} now',
              top: 22,
              children: [_shelf(fit)],
            ),
          for (final x
              in m.isChild ? [...shelves.skip(1), shelves.first] : shelves)
            if (rest.any((p) => p.shelf == x))
              Section(
                tr(x.label),
                top: 22,
                action: 'All',
                onAction: () => setState(() => shelf = x),
                children: [
                  if (rest.where((p) => p.shelf == x).toList() case final list)
                    x == Shelf.bundle
                        ? Deck([for (final p in list) _Set(p)])
                        : _shelf(list),
                ],
              ),
        ],
        gap(24),
        const Note(
          'We do not sell or advertise infant formula, bottles or baby food. Indian law protects breastfeeding from such promotion. If you need help with feeding, talk to a breastfeeding helper or your child’s doctor.',
          icon: Ph.scales,
        ),
      ],
    );
  }

  static Widget _shelf(List<Product> list) =>
      Deck([for (final p in list.take(10)) ProductTile(p)], width: 172);
}

/// A bundle, large, with a look inside.
class _Set extends StatelessWidget {
  const _Set(this.p);
  final Product p;
  @override
  Widget build(BuildContext context) {
    final c = context.c, t = c.tone(ProductTile.tone(p));
    return Tile(
      margin: EdgeInsets.zero,
      color: t.bold,
      onTap: () => context.push('/f/product/${p.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: ProductArt(p.icon, size: 124)),
          gap(8),
          Text(p.name, style: T.head.copyWith(color: c.ink)),
          Text(
            count(p.inside.length, 'thing inside', 'things inside'),
            style: T.small.copyWith(color: c.ink),
          ),
          const Spacer(),
          gap(8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(R.md),
            ),
            child: Text(money(p.price), style: T.strong.copyWith(color: c.ink)),
          ),
        ],
      ),
    );
  }
}

class ProductPage extends StatelessWidget {
  const ProductPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, p = s.product(id);
    if (p == null || !p.listed) return const Missing(home: '/f/shop');
    final q = s.cart[id] ?? 0;
    final also = s.products
        .where(
          (x) =>
              x.id != id &&
              x.listed &&
              x.stock > 0 &&
              x.shelf != Shelf.bundle &&
              x.stages.any(p.stages.contains),
        )
        .take(6)
        .toList();
    return Screen(
      home: '/f/shop',
      tone: ProductTile.tone(p),
      title: p.name,
      doodles: const [Dood.star, Dood.heart],
      top: Builder(
        builder: (context) {
          final c = context.c;
          return Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Center(
              child: Container(
                width: 236,
                height: 236,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.surface,
                  shape: BoxShape.circle,
                ),
                child: ProductArt(p.icon, size: 186),
              ),
            ),
          );
        },
      ),
      bottom: Row(
        children: [
          Expanded(
            child: Text(money(p.price), style: T.title.copyWith(color: c.ink)),
          ),
          if (p.stock <= 0)
            const Btn('Out of stock', null, wide: false)
          else if (q == 0)
            Btn(
              'Add to cart',
              () => context.act.setQty(id, 1),
              wide: false,
              icon: Ph.bag,
            )
          else ...[
            Qty(q, p.stock, (v) => context.act.setQty(id, v)),
            gap(12),
            Btn('View cart', () => context.push('/f/cart'), wide: false),
          ],
        ],
      ),
      children: [
        Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(p.about, style: T.body.copyWith(color: c.ink)),
              if (p.inside.isNotEmpty) ...[
                gap(16),
                Text('What is inside', style: T.head.copyWith(color: c.ink)),
                gap(4),
                for (final x in p.inside) FactRow(Ph.check, x),
              ],
              gap(16),
              FactRow(Ph.storefront, 'Sold by ${s.provider(p.sellerId)?.name}'),
              FactRow(
                Ph.truck,
                'Delivery ${money(Store.deliveryFee)}, free from ${money(Store.freeDeliveryFrom)} per seller',
              ),
              FactRow(Ph.arrowUUpLeft, 'Return unopened items within 7 days'),
              if (p.stock > 0 && p.stock < 6)
                FactRow(Ph.info, 'Only ${p.stock} left'),
            ],
          ),
        ),
        if (also.isNotEmpty)
          Section('Also useful', children: [_ShopPageState._shelf(also)]),
        gap(8),
        Center(
          child: Quiet(
            'Report this product',
            () => reportSheet(context, about: 'x:$id', name: p.name),
          ),
        ),
      ],
    );
  }
}

class Qty extends StatelessWidget {
  const Qty(this.n, this.max, this.onChange, {super.key});
  final int n, max;
  final ValueChanged<int> onChange;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: context.c.band,
      borderRadius: BorderRadius.circular(R.md),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconAct(
          n == 1 ? Ph.trash : Ph.minus,
          n == 1 ? 'Remove' : 'One less',
          () => onChange(n - 1),
        ),
        Text('$n', style: T.strong.copyWith(color: context.c.ink)),
        IconAct(Ph.plus, 'One more', n < max ? () => onChange(n + 1) : null),
      ],
    ),
  );
}

class CartPage extends StatefulWidget {
  const CartPage({super.key});
  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final address = TextEditingController();
  late PayWith pay = context.act.ways.first;
  bool sending = false;
  @override
  void initState() {
    super.initState();
    address.text = context.act.family.address;
  }

  @override
  void dispose() {
    address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final list = s.cart.entries.where((e) => s.product(e.key) != null).toList();
    if (list.isEmpty) {
      return Screen(
        home: '/f/shop',
        tone: ToneName.plain,
        doodles: const [Dood.duck, Dood.star],
        title: 'Your cart',
        children: [
          Blank(
            'Empty for now',
            'Things you add will wait here.',
            action: 'Go to the shop',
            onAction: () => context.go('/f/shop'),
          ),
        ],
      );
    }
    final total = s.cartGoods + s.cartDelivery, shut = cannotOrder(s);
    final sellers = {for (final e in list) s.product(e.key)!.sellerId};
    return Screen(
      home: '/f/shop',
      tone: ToneName.plain,
      doodles: const [Dood.duck, Dood.star],
      title: 'Your cart',
      bottom: Btn(
        'Place order, ${money(total)}',
        shut != null || address.text.trim().length < 9
            ? null
            : () async {
                if (sending) return;
                setState(() => sending = true);
                final made = await context.act.checkout(
                  address.text.trim(),
                  pay,
                );
                if (!context.mounted) return;
                setState(() => sending = false);
                if (made.isEmpty) return;
                if (s.family.address.isEmpty)
                  s.change(() => s.family.address = address.text.trim());
                context.go('/f/shop');
                context.push(
                  made.length == 1 ? '/f/order/${made.first.id}' : '/f/orders',
                );
                say(context, 'Order placed');
              },
      ),
      children: [
        if (shut != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Note(shut, icon: Ph.info),
          ),
        for (final seller in sellers) ...[
          Pad(
            top: 8,
            child: Text(
              'From ${s.provider(seller)?.name}',
              style: T.label.copyWith(color: c.soft),
            ),
          ),
          Rows([
            for (final e in list.where(
              (e) => s.product(e.key)!.sellerId == seller,
            ))
              Item(
                lead: ProductDot(s.product(e.key)),
                title: s.product(e.key)!.name,
                sub: money(s.product(e.key)!.price * e.value),
                trail: Qty(
                  e.value,
                  s.product(e.key)!.stock,
                  (v) => context.act.setQty(e.key, v),
                ),
              ),
          ]),
          gap(8),
        ],
        Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Labelled(
                'Deliver to',
                Input(
                  address,
                  label: 'Deliver to',
                  lines: 2,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              Labelled(
                'Payment',
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final x
                        in s.live ? s.ways : [PayWith.upi, PayWith.card])
                      Pick(
                        s.live ? 'Pay on delivery' : x.label,
                        pay == x,
                        () => setState(() => pay = x),
                      ),
                  ],
                ),
                help: s.live
                    ? 'Cash or UPI to the seller. Bridgr does not take payments yet.'
                    : 'This is a preview, so no money is taken.',
              ),
              MoneyRow('Items', s.cartGoods),
              MoneyRow('Delivery', s.cartDelivery, zero: 'Free'),
              MoneyRow('Total', total, strong: true),
            ],
          ),
        ),
      ],
    );
  }
}

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final list = s.orders.where((o) => o.familyId == s.familyId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Screen(
      home: '/f/family',
      tone: ToneName.plain,
      doodles: const [Dood.plane, Dood.star],
      title: tr('Orders'),
      children: [
        if (list.isEmpty)
          Blank(
            'No orders yet',
            'Essentials for each stage are in the shop.',
            action: 'Go to the shop',
            onAction: () => context.go('/f/shop'),
          )
        else
          Rows([
            for (final o in list) OrderRow(o, '/f/order/${o.id}'),
          ], indent: 84),
      ],
    );
  }
}

class OrderRow extends StatelessWidget {
  const OrderRow(this.o, this.to, {super.key});
  final Order o;
  final String to;
  @override
  Widget build(BuildContext context) {
    final (label, tone) = orderTag(o.status);
    return Item(
      lead: ProductDot(context.store.product(o.lines.first.ref), size: 56),
      title: o.lines.map((l) => l.name).join(', '),
      sub: money(o.total),
      note: 'Ordered ${When.nearIn(o.createdAt, context.store.now)}',
      trail: Tag(label, tone: tone),
      onTap: () => context.push(to),
    );
  }
}

class OrderPage extends StatelessWidget {
  const OrderPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final s = context.store, o = s.order(id);
    if (o == null || o.familyId != s.familyId)
      return const Missing(home: '/f/orders');
    final (label, tone) = orderTag(o.status);
    return Screen(
      home: '/f/orders',
      tone: ToneName.plain,
      doodles: const [Dood.plane, Dood.star],
      title: 'Order from ${s.provider(o.sellerId)?.name}',
      children: [
        Pad(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Tag(label, tone: tone),
          ),
        ),
        if (o.status != OrderStatus.cancelled)
          OrderSpans(o)
        else
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Note(
              o.pay == PayWith.atVisit
                  ? 'This order was cancelled. Nothing was charged.'
                  : 'This order was cancelled and the payment returned.',
            ),
          ),
        gap(16),
        Tile(
          child: Column(
            children: [
              FactRow(
                Ph.calendarBlank,
                'Ordered ${When.bothIn(o.createdAt, s.now)}',
              ),
              FactRow(Ph.mapPin, o.address),
              gap(8),
              for (final l in o.lines)
                MoneyRow(l.qty == 1 ? l.name : '${l.name}, ${l.qty}', l.total),
              MoneyRow('Delivery', o.delivery, zero: 'Free'),
              MoneyRow('Total', o.total, strong: true),
            ],
          ),
        ),
        Pad(
          top: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (s.canCancel(o))
                Btn(
                  'Cancel this order',
                  () async {
                    if (await confirm(
                      context,
                      title: 'Cancel this order?',
                      text:
                          'It has not been sent yet, so you will get ${money(o.total)} back in full.',
                      yes: 'Cancel order',
                      no: 'Keep it',
                      danger: true,
                    ))
                      s.cancelOrder(o);
                  },
                  second: true,
                  danger: true,
                ),
              if (o.status == OrderStatus.delivered)
                Btn(
                  'Buy again',
                  () {
                    for (final l in o.lines) {
                      context.act.setQty(l.ref, (s.cart[l.ref] ?? 0) + l.qty);
                    }
                    context.push('/f/cart');
                  },
                  second: true,
                  icon: Ph.arrowClockwise,
                ),
              gap(8),
              Btn(
                'Something is wrong with it',
                () => context.push('/f/support?topic=An%20order'),
                second: true,
                icon: Ph.question,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class OrderSpans extends StatelessWidget {
  const OrderSpans(this.o, {super.key});
  final Order o;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pad(
      top: 16,
      child: Column(
        children: [
          Viaduct(
            current: o.status.index + 1,
            progress: 0,
            tones: List.filled(4, c.faint),
            height: 34,
          ),
          Container(height: 2, color: c.ink),
          gap(4),
          Row(
            children: [
              for (final (i, x) in [
                'Placed',
                'Packed',
                'On the way',
                'Delivered',
              ].indexed)
                Expanded(
                  child: Text(
                    x,
                    textAlign: TextAlign.center,
                    style: T.label.copyWith(
                      fontSize: T.least,
                      color: i <= o.status.index ? c.ink : c.faint,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
