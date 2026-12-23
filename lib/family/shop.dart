import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/content.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import 'booking.dart';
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
    final stage = CarePlan.stageOf(s.member, s.now);
    final t = q.text.trim().toLowerCase();
    final list = s.products
        .where(
          (p) =>
              p.listed &&
              (shelf == null || p.shelf == shelf) &&
              (t.isEmpty || '${p.name} ${p.about}'.toLowerCase().contains(t)),
        )
        .toList();
    final fit = list.where((p) => p.stages.contains(stage.name)).toList()
      ..sort((a, b) => b.shelf.index.compareTo(a.shelf.index));
    final rest = list.where((p) => !fit.contains(p)).toList();
    final plain = shelf != null || t.isNotEmpty;
    return Screen(
      back: false,
      width: 1040,
      title: tr('Shop'),
      children: [
        Pad(
          bottom: 12,
          child: Input(
            q,
            label: 'Search the shop',
            hint: 'Search',
            onChanged: (_) => setState(() {}),
          ),
        ),
        PickRow([
          Pick('All', shelf == null, () => setState(() => shelf = null)),
          for (final x in Shelf.values)
            Pick(tr(x.label), shelf == x, () => setState(() => shelf = x)),
        ]),
        if (s.cartCount > 0)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Panel(
              tone: ToneName.teal,
              pad: 14,
              onTap: () => context.push('/f/cart'),
              child: Row(
                children: [
                  Icon(Ph.bag, color: context.c.tealDeep),
                  gap(12),
                  Expanded(
                    child: Text(
                      '${count(s.cartCount, 'item')}, ${money(s.cartGoods)}',
                      style: T.strong.copyWith(color: context.c.ink),
                    ),
                  ),
                  Text(
                    'View cart',
                    style: T.label.copyWith(
                      fontSize: 15,
                      color: context.c.tealDeep,
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (list.isEmpty)
          const Blank(
            'Nothing found',
            'Try a simpler word, like towel or pillow.',
          ),
        if (plain) ...[
          gap(20),
          ProductGrid(list),
        ] else ...[
          if (fit.isNotEmpty)
            Section(
              'Useful for ${s.member.name} now',
              top: 26,
              children: [gap(8), ProductGrid(fit)],
            ),
          if (rest.isNotEmpty)
            Section(
              'For other stages',
              top: 40,
              children: [gap(8), ProductGrid(rest)],
            ),
        ],
        gap(32),
        const Note(
          'We do not sell or advertise infant formula, bottles or baby food. Indian law protects breastfeeding from such promotion. If you need help with feeding, talk to a lactation consultant or your paediatrician.',
          icon: Ph.scales,
        ),
      ],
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
    final t = c.tone(ProductTile.tone(p)), q = s.cart[id] ?? 0;
    return Screen(
      home: '/f/shop',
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
        Container(
          height: 260,
          margin: const EdgeInsets.symmetric(horizontal: gutter),
          decoration: BoxDecoration(
            color: t.tint,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(productIcons[p.icon], size: 112, color: t.deep),
        ),
        Pad(
          top: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(p.name, style: T.title.copyWith(color: c.ink)),
              gap(8),
              Text(p.about, style: T.body.copyWith(color: c.soft)),
              if (p.inside.isNotEmpty) ...[
                gap(22),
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
      border: Border.all(color: context.c.line),
      borderRadius: BorderRadius.circular(12),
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
    final total = s.cartGoods + s.cartDelivery;
    final sellers = {for (final e in list) s.product(e.key)!.sellerId};
    return Screen(
      home: '/f/shop',
      title: 'Your cart',
      bottom: Btn(
        'Place order, ${money(total)}',
        address.text.trim().length < 9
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
        for (final seller in sellers) ...[
          Pad(
            top: 6,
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
                title: s.product(e.key)!.name,
                sub: money(s.product(e.key)!.price * e.value),
                trail: Qty(
                  e.value,
                  s.product(e.key)!.stock,
                  (v) => context.act.setQty(e.key, v),
                ),
              ),
          ]),
          gap(10),
        ],
        Pad(
          top: 10,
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
              MoneyRow('Delivery', s.cartDelivery),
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
      lead: DateBlock(o.createdAt, tone: ToneName.plain),
      title: o.lines.map((l) => l.name).join(', '),
      sub: money(o.total),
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
    final s = context.store, c = context.c, o = s.order(id);
    if (o == null || o.familyId != s.familyId)
      return const Missing(home: '/f/orders');
    final (label, tone) = orderTag(o.status);
    return Screen(
      home: '/f/orders',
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
        Pad(
          top: 20,
          child: Column(
            children: [
              FactRow(
                Ph.calendarBlank,
                'Ordered ${When.bothIn(o.createdAt, s.now)}',
              ),
              FactRow(Ph.mapPin, o.address),
              gap(10),
              for (final l in o.lines)
                MoneyRow(l.qty == 1 ? l.name : '${l.name}, ${l.qty}', l.total),
              MoneyRow('Delivery', o.delivery),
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
              gap(6),
              Text(
                'Something wrong with it? Tell us from Family, Ask Bridgr.',
                style: T.small.copyWith(color: c.faint),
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
      top: 18,
      child: Column(
        children: [
          Viaduct(
            current: o.status.index + 1,
            progress: 0,
            tones: List.filled(4, c.teal),
            height: 34,
          ),
          Container(height: 2, color: c.ink),
          gap(5),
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
                      fontSize: 13,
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
