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
import 'paper.dart';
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
    final wide = context.isWide, n = s.cartCount;
    final mine = s.orders.where((o) => o.familyId == s.familyId).toList();
    final coming = mine
        .where((o) => o.status.index < OrderStatus.delivered.index)
        .length;
    return Screen(
      home: '/f/care',
      width: deskWidth,
      tone: ToneName.plain,
      title: tr('Shop'),
      lead: 'Chosen for every stage. Nothing you do not need.',
      doodles: const [Dood.duck, Dood.star],
      top: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: Input(
          q,
          label: 'Search the shop',
          hint: 'Search the shop',
          onChanged: (_) => setState(() {}),
        ),
      ),
      seam: OneCard([
        Choice(
          Ph.bag,
          'Your cart',
          () => context.push('/f/cart'),
          sub: n == 0 ? 'Empty for now' : '${count(n, 'item')} waiting',
          badge: n,
        ),
        Choice(
          Ph.package,
          'Your orders',
          () => context.push('/f/orders'),
          sub: coming > 0
              ? '$coming on the way'
              : mine.isEmpty
              ? 'None yet'
              : 'All delivered',
          badge: coming,
        ),
      ]),
      bottom: n == 0
          ? null
          : Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        money(s.cartGoods),
                        style: T.head.copyWith(color: c.ink),
                      ),
                      Text(
                        '${count(n, 'item')} in your cart',
                        style: T.small.copyWith(color: c.soft),
                      ),
                    ],
                  ),
                ),
                gap(12),
                Btn('View cart', () => context.push('/f/cart'), wide: false),
              ],
            ),
      children: [
        Pad(
          top: 12,
          bottom: 4,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final x in [null, ...shelves])
                Pick(
                  x == null ? 'All' : tr(x.label),
                  shelf == x,
                  () => setState(() => shelf = x),
                ),
            ],
          ),
        ),
        if (list.isEmpty)
          Tile(
            child: Blank(
              'Nothing found',
              'Try a simpler word, like towel or pillow.',
              doodle: Dood.duck,
              action: 'Show everything',
              onAction: () => setState(() {
                q.clear();
                shelf = null;
              }),
            ),
          )
        else if (plain) ...[
          gap(12),
          ProductGrid(list),
        ] else ...[
          if (fit.isNotEmpty)
            Section(
              'Useful for ${s.member.name} now',
              children: [_shelf(context, fit)],
            ),
          if (sets.isNotEmpty)
            Section(
              'Ready-made sets',
              children: [
                wide
                    ? Even(
                        [for (final p in sets) _Set(p)],
                        least: 300,
                        most: sets.length.clamp(1, 3),
                      )
                    : Deck([for (final p in sets) _Set(p)]),
              ],
            ),
          for (final x
              in m.isChild ? [...shelves.skip(1), shelves.first] : shelves)
            if (rest.where((p) => p.shelf == x).toList() case final some
                when some.isNotEmpty)
              Section(
                tr(x.label),
                action: 'All',
                onAction: () => setState(() => shelf = x),
                children: [
                  x == Shelf.bundle
                      ? Deck([for (final p in some) _Set(p)])
                      : _shelf(context, some),
                ],
              ),
        ],
        gap(20),
        const Note(
          'We do not sell or advertise infant formula, bottles or baby food. Indian law protects breastfeeding from such promotion. If you need help with feeding, talk to a breastfeeding helper or your child’s doctor.',
          icon: Ph.scales,
        ),
      ],
    );
  }

  /// A row to swipe on a phone, everything in view on a desktop.
  static Widget _shelf(BuildContext context, List<Product> list) =>
      context.isWide
      ? ProductGrid(list.take(10).toList())
      : Deck([for (final p in list.take(10)) ProductTile(p)], width: 168);
}

/// A bundle, large, with a look inside.
class _Set extends StatelessWidget {
  const _Set(this.p);
  final Product p;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Tile(
      margin: EdgeInsets.zero,
      onTap: () => context.push('/f/product/${p.id}'),
      child: Row(
        children: [
          ProductDot(p, size: 88),
          gap(16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(p.name, style: T.strong.copyWith(color: c.ink)),
                Text(
                  count(p.inside.length, 'thing inside', 'things inside'),
                  style: T.small.copyWith(color: c.soft),
                ),
                gap(4),
                Text(
                  p.stock > 0 ? money(p.price) : 'Out of stock',
                  style: T.strong.copyWith(color: p.stock > 0 ? c.ink : c.soft),
                ),
              ],
            ),
          ),
          Icon(Ph.caretRight, size: 18, color: c.faint),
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
        .take(5)
        .toList();
    final two = twoCols(context), seller = s.provider(p.sellerId);
    final buy = p.stock <= 0
        ? Btn('Out of stock', null, wide: two)
        : q == 0
        ? Btn(
            'Add to cart',
            () => context.act.setQty(id, 1),
            wide: two,
            icon: Ph.bag,
          )
        : Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.end,
            children: [
              Qty(q, p.stock, (v) => context.act.setQty(id, v)),
              Btn('View cart', () => context.push('/f/cart'), wide: false),
            ],
          );
    final price = Text(money(p.price), style: T.title.copyWith(color: c.ink));
    final facts = [
      FactRow(
        Ph.truck,
        'Delivery ${money(Store.deliveryFee)}, free from ${money(Store.freeDeliveryFrom)} per seller',
      ),
      const FactRow(Ph.arrowUUpLeft, 'Return unopened items within 7 days'),
      if (p.stock > 0 && p.stock < 6) FactRow(Ph.info, 'Only ${p.stock} left'),
    ];
    return Screen(
      home: '/f/shop',
      width: deskWidth,
      tone: ProductTile.tone(p),
      title: p.name,
      lead: 'Sold by ${seller?.name}',
      doodles: const [Dood.star, Dood.heart],
      bottom: two
          ? null
          : Row(
              children: [
                Expanded(child: price),
                gap(12),
                q == 0 ? buy : Flexible(flex: 3, child: buy),
              ],
            ),
      children: [
        Cols([
          Tile(
            pad: 8,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 220,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.tone(ProductTile.tone(p)).bold,
                    borderRadius: BorderRadius.circular(R.md),
                  ),
                  child: ProductArt(p.icon, size: 180),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
                  child: Text(p.about, style: T.body.copyWith(color: c.ink)),
                ),
              ],
            ),
          ),
          if (p.inside.isNotEmpty)
            Section(
              'What is inside',
              children: [
                Tile(
                  child: Column(
                    children: [for (final x in p.inside) FactRow(Ph.check, x)],
                  ),
                ),
              ],
            ),
          Side(
            Padding(
              padding: EdgeInsets.only(top: two ? 0 : 12),
              child: Tile(
                pad: 0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(gutter),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (two) ...[
                            price,
                            gap(12),
                            Align(alignment: Alignment.centerLeft, child: buy),
                            gap(12),
                          ],
                          ...facts,
                        ],
                      ),
                    ),
                    if (seller != null) ...[
                      const Rule(),
                      Item(
                        lead: const Glyph(Ph.chatCircle),
                        title: 'Ask the seller',
                        sub: seller.name,
                        go: true,
                        onTap: () => context.push('/f/chat/${seller.id}'),
                      ),
                    ],
                    const Rule(),
                    Item(
                      lead: const Glyph(Ph.warning),
                      title: 'Report this product',
                      sub: 'Unsafe, wrong or not as described',
                      go: true,
                      onTap: () =>
                          reportSheet(context, about: 'x:$id', name: p.name),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ]),
        if (also.isNotEmpty)
          Section(
            'Also useful',
            children: [_ShopPageState._shelf(context, also)],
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
    final two = twoCols(context);
    final place = Btn(
      'Place order, ${money(total)}',
      shut != null || s.cartCount == 0 || address.text.trim().length < 9
          ? null
          : () => _place(context),
    );
    return Screen(
      home: '/f/shop',
      width: deskWidth,
      tone: ToneName.plain,
      doodles: const [Dood.duck, Dood.star],
      title: 'Your cart',
      lead:
          '${count(s.cartCount, 'item')} from ${count(sellers.length, 'seller')}',
      bottom: two ? null : place,
      children: [
        if (shut != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Note(shut, icon: Ph.info),
          ),
        Cols([
          for (final (i, seller) in sellers.indexed)
            Section(
              'From ${s.provider(seller)?.name}',
              top: i == 0 ? 4 : 18,
              children: [
                Tile(
                  pad: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      gap(4),
                      for (final (j, e)
                          in list
                              .where(
                                (e) => s.product(e.key)!.sellerId == seller,
                              )
                              .indexed) ...[
                        if (j > 0) const Rule(),
                        _CartRow(e.key),
                      ],
                      const Rule(),
                      Pad(
                        top: 8,
                        bottom: 8,
                        child: Text(
                          s.deliveryFrom(seller) == 0
                              ? 'Free delivery'
                              : 'Delivery ${money(Store.deliveryFee)}. Free from ${money(Store.freeDeliveryFrom)}.',
                          style: T.small.copyWith(color: c.soft),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          Side(
            Section(
              'Delivery and payment',
              top: two ? 4 : 18,
              children: [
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
                          hint: 'House, street, area, city and PIN code',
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
                                in s.live
                                    ? s.ways
                                    : [PayWith.upi, PayWith.card])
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
                      if (two) ...[gap(8), place],
                      gap(8),
                      Text(
                        'You can cancel until it is sent, and return unopened items within 7 days.',
                        style: T.small.copyWith(color: c.soft),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ]),
      ],
    );
  }

  Future<void> _place(BuildContext context) async {
    if (sending) return;
    final s = context.act;
    setState(() => sending = true);
    final made = await s.checkout(address.text.trim(), pay);
    if (!context.mounted) return;
    setState(() => sending = false);
    if (made.isEmpty) {
      say(context, 'This was not ordered. Please look at your cart again.');
      return;
    }
    if (s.family.address.isEmpty)
      s.change(() => s.family.address = address.text.trim());
    context.go('/f/shop');
    context.push(made.length == 1 ? '/f/order/${made.first.id}' : '/f/orders');
    say(context, 'Order placed');
  }
}

/// One thing in the cart, with how many of it.
class _CartRow extends StatelessWidget {
  const _CartRow(this.id);
  final String id;
  @override
  Widget build(BuildContext context) {
    final s = context.store, p = s.product(id)!;
    final n = s.inCart(id), was = s.cart[id] ?? 0;
    void set(int v) {
      final a = context.act;
      a.setQty(id, v);
      if (v > 0) return;
      say(
        context,
        '${p.name} removed',
        undo: 'Undo',
        onUndo: () => a.setQty(id, was),
      );
    }

    return Item(
      lead: ProductDot(p),
      title: p.name,
      sub: n == 0
          ? 'No longer for sale'
          : n == 1
          ? money(p.price)
          : '${money(p.price * n)}, ${money(p.price)} each',
      note: n > 0 && n < was ? 'Only $n left' : null,
      onTap: n == 0 ? null : () => context.push('/f/product/$id'),
      trail: n == 0
          ? Btn('Remove', () => set(0), small: true, second: true, wide: false)
          : Qty(n, p.stock, set),
    );
  }
}

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store, n = s.cartCount;
    final list = s.orders.where((o) => o.familyId == s.familyId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    bool open(Order o) => o.status.index < OrderStatus.delivered.index;
    final now = list.where(open).toList();
    final past = list.where((o) => !open(o)).toList();
    Widget rows(List<Order> x) =>
        Rows([for (final o in x) OrderRow(o, '/f/order/${o.id}')], indent: 88);
    return Screen(
      home: '/f/shop',
      width: deskWidth,
      tone: ToneName.plain,
      doodles: const [Dood.plane, Dood.star],
      title: tr('Orders'),
      seam: OneCard([
        Choice(
          Ph.storefront,
          tr('Shop'),
          () => context.go('/f/shop'),
          sub: 'For every stage',
        ),
        Choice(
          Ph.bag,
          'Your cart',
          () => context.push('/f/cart'),
          sub: n == 0 ? 'Empty for now' : '${count(n, 'item')} waiting',
          badge: n,
        ),
        Choice(
          Ph.question,
          'Get help',
          () => context.push('/f/support?topic=An%20order'),
          sub: 'With an order',
        ),
      ]),
      children: [
        Cols([
          Section(
            'On the way',
            children: [
              if (now.isEmpty)
                Tile(
                  child: Blank(
                    list.isEmpty ? 'No orders yet' : 'Nothing on the way',
                    'Essentials for each stage are in the shop.',
                    action: 'Go to the shop',
                    onAction: () => context.go('/f/shop'),
                  ),
                )
              else
                rows(now),
            ],
          ),
          if (past.isNotEmpty) Side(Section('Earlier', children: [rows(past)])),
        ]),
      ],
    );
  }
}

/// `Steel bowl and spoon and 2 more`.
String orderName(Order o) => o.lines.length < 3
    ? o.lines.map((l) => l.name).join(', ')
    : '${o.lines.first.name} and ${o.lines.length - 1} more';

class OrderRow extends StatelessWidget {
  const OrderRow(this.o, this.to, {super.key});
  final Order o;
  final String to;
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final (label, tone) = orderTag(o.status);
    final usual = o.status == OrderStatus.delivered;
    return Item(
      lead: ProductDot(s.product(o.lines.first.ref), size: 56),
      title: orderName(o),
      sub: '${money(o.total)}, from ${s.provider(o.sellerId)?.name}',
      note: 'Ordered ${When.nearIn(o.createdAt, s.now)}',
      trail: usual ? null : Tag(label, tone: tone),
      go: usual,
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
    final (label, _) = orderTag(o.status);
    final seller = s.provider(o.sellerId)?.name ?? 'the seller';
    final cash = o.pay == PayWith.atVisit;
    final over = !(o.status.index < OrderStatus.delivered.index);
    return Screen(
      home: '/f/orders',
      width: deskWidth,
      tone: ToneName.plain,
      doodles: const [Dood.plane, Dood.star],
      title: label,
      lead: 'Order from $seller',
      seam: OneCard([
        Choice(
          Ph.chatCircle,
          'Message',
          () => context.push('/f/chat/${o.sellerId}'),
          sub: seller,
        ),
        if (over)
          Choice(
            Ph.arrowClockwise,
            'Buy again',
            () => _again(context, o),
            sub: 'Puts it in your cart',
          ),
        if (o.status == OrderStatus.delivered)
          Choice(
            Ph.filePdf,
            'Receipt',
            () => orderPdf(context, o),
            sub: 'Save as PDF',
          )
        else
          Choice(
            Ph.question,
            'Get help',
            () => context.push('/f/support?topic=An%20order'),
            sub: 'From the Bridgr team',
          ),
      ]),
      children: [
        Cols([
          Section(
            'Right now',
            children: [
              OrderNow(o, switch (o.status) {
                OrderStatus.placed =>
                  '$seller has your order and packs it next. You can cancel until it is sent.',
                OrderStatus.packed =>
                  'Packed, and waiting to be sent. You can still cancel.',
                OrderStatus.shipped =>
                  cash
                      ? 'On its way to you. Keep ${money(o.total)} ready, in cash or UPI.'
                      : 'On its way to you.',
                OrderStatus.delivered =>
                  'It has reached you. Unopened items can go back within 7 days.',
                OrderStatus.cancelled =>
                  cash
                      ? 'This order was cancelled. Nothing was charged.'
                      : 'This order was cancelled and the payment returned.',
              }),
            ],
          ),
          Section('What you ordered', children: [OrderLines(o, shop: true)]),
          Side(
            Section(
              'Details',
              children: [
                Tile(
                  pad: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Pad(
                        top: 12,
                        bottom: 8,
                        child: Column(
                          children: [
                            FactRow(
                              Ph.calendarBlank,
                              'Ordered ${When.bothIn(o.createdAt, s.now)}',
                            ),
                            FactRow(Ph.mapPin, o.address),
                            FactRow(
                              Ph.wallet,
                              cash ? 'Pay on delivery' : 'By ${o.pay.label}',
                            ),
                          ],
                        ),
                      ),
                      const Rule(),
                      Pad(
                        top: 4,
                        bottom: 4,
                        child: Column(
                          children: [
                            MoneyRow('Items', o.goods),
                            MoneyRow('Delivery', o.delivery, zero: 'Free'),
                            MoneyRow('Total', o.total, strong: true),
                          ],
                        ),
                      ),
                      if (o.status == OrderStatus.delivered) ...[
                        const Rule(),
                        Item(
                          lead: const Glyph(Ph.question),
                          title: 'Something is wrong with it',
                          sub: 'The Bridgr team helps you sort it out',
                          go: true,
                          onTap: () =>
                              context.push('/f/support?topic=An%20order'),
                        ),
                      ],
                    ],
                  ),
                ),
                if (s.canCancel(o)) ...[
                  gap(12),
                  Pad(
                    child: Btn(
                      'Cancel this order',
                      () async {
                        if (await confirm(
                          context,
                          title: 'Cancel this order?',
                          text: cash
                              ? 'It has not been sent yet, and you have not paid. Nothing is charged.'
                              : 'It has not been sent yet, so you will get ${money(o.total)} back in full.',
                          yes: 'Cancel order',
                          no: 'Keep it',
                          danger: true,
                        ))
                          s.cancelOrder(o);
                      },
                      second: true,
                      danger: true,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ]),
      ],
    );
  }

  /// Puts back what is still sold, and says what is not.
  void _again(BuildContext context, Order o) {
    final s = context.act, was = {...s.cart};
    final gone = <String>[];
    for (final l in o.lines) {
      final p = s.product(l.ref);
      p == null || !p.listed || p.stock <= 0
          ? gone.add(l.name)
          : s.setQty(l.ref, (s.cart[l.ref] ?? 0) + l.qty);
    }
    if (gone.length == o.lines.length) {
      say(context, 'None of this is for sale now');
      return;
    }
    context.push('/f/cart');
    say(
      context,
      gone.isEmpty
          ? 'Added to your cart'
          : 'Added, without ${gone.join(' and ')}. Not for sale now.',
      undo: 'Undo',
      onUndo: () => s.change(
        () => s.cart
          ..clear()
          ..addAll(was),
      ),
    );
  }
}

/// How far an order has come, and what that means.
class OrderNow extends StatelessWidget {
  const OrderNow(this.o, this.words, {super.key});
  final Order o;
  final String words;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Tile(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (o.status.index < OrderStatus.delivered.index) ...[
            Viaduct(
              current: o.status.index + 1,
              progress: 0,
              tones: List.filled(4, c.plain.mark),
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
            gap(12),
          ],
          Text(words, style: T.body.copyWith(color: c.ink)),
        ],
      ),
    );
  }
}

/// The things in an order, each with its picture.
class OrderLines extends StatelessWidget {
  const OrderLines(this.o, {super.key, this.shop = false});
  final Order o;

  /// Opens the product in the shop.
  final bool shop;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    return Rows([
      for (final l in o.lines)
        Item(
          lead: ProductDot(s.product(l.ref)),
          title: l.name,
          sub: l.qty == 1
              ? '1 piece'
              : '${l.qty} pieces, ${money(l.price)} each',
          trail: Text(money(l.total), style: T.strong.copyWith(color: c.ink)),
          onTap: shop && (s.product(l.ref)?.listed ?? false)
              ? () => context.push('/f/product/${l.ref}')
              : null,
        ),
    ], indent: 86);
  }
}

/// What was bought, from whom and for how much.
Future<void> orderPdf(BuildContext context, Order o) {
  final s = context.act, p = s.provider(o.sellerId);
  return savePages(
    context,
    'Receipt ${p?.name ?? ''} ${When.full(o.createdAt)}',
    [
      [
        PaperHead('Receipt', p?.name ?? 'Order'),
        PaperPart('Order', [
          ('Number', o.id.toUpperCase()),
          ('Ordered', When.full(o.createdAt)),
          ('Sold by', p?.name ?? ''),
          ('Sent to', o.address),
        ]),
        PaperPart('Paid', [
          for (final l in o.lines)
            (l.qty == 1 ? l.name : '${l.name}, ${l.qty}', money(l.total)),
          ('Delivery', o.delivery == 0 ? 'Free' : money(o.delivery)),
          ('Total', money(o.total)),
          ('How', o.pay == PayWith.atVisit ? 'To the seller' : o.pay.label),
        ]),
      ],
    ],
  );
}
