import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/models.dart';
import '../family/booking.dart';
import '../family/guard.dart';
import '../family/more.dart';
import '../family/shared.dart';
import '../family/shop.dart';
import 'workday.dart';

/// What the seller does next with an order: the heading, the button, and what
/// is said when there is none.
const _next = {
  OrderStatus.placed: ('To pack', 'Mark packed', 'Nothing to pack'),
  OrderStatus.packed: ('To send', 'Mark sent', 'Nothing to send'),
  OrderStatus.shipped: ('On the way', 'Mark delivered', 'Nothing on the way'),
};

class SellerHome extends StatefulWidget {
  const SellerHome({super.key});
  @override
  State<SellerHome> createState() => _SellerHomeState();
}

class _SellerHomeState extends State<SellerHome> {
  final parts = {for (final x in _next.keys) x: GlobalKey()};
  bool every = false;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final all = s.orders.where((o) => o.sellerId == s.me.id).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    List<Order> of(OrderStatus x) => all.where((o) => o.status == x).toList();
    final low = s.products
        .where((p) => p.sellerId == s.me.id && p.listed && p.stock < 6)
        .toList();
    final done = all
        .where((o) => o.status.index >= OrderStatus.delivered.index)
        .toList();
    final busy = _next.keys.any((x) => of(x).isNotEmpty);

    Choice cell(OrderStatus x, IconData icon) {
      final n = of(x).length;
      final (name, _, none) = _next[x]!;
      return Choice(
        icon,
        name,
        () {
          final at = parts[x]!.currentContext;
          at == null
              ? say(context, none)
              : Scrollable.ensureVisible(
                  at,
                  duration: const Duration(milliseconds: 250),
                );
        },
        sub: n == 0 ? 'None now' : count(n, 'order'),
        badge: n,
      );
    }

    return Screen(
      back: false,
      width: deskWidth,
      tone: ToneName.plain,
      title: tr('Orders'),
      lead: s.me.name,
      actions: [
        IconAct(
          Ph.bell,
          'Alerts',
          () => context.push('/p/alerts'),
          badge: s.myAlerts.where((a) => !a.read).length,
          round: true,
        ),
      ],
      seam: OneCard([
        cell(OrderStatus.placed, Ph.package),
        cell(OrderStatus.packed, Ph.bag),
        cell(OrderStatus.shipped, Ph.truck),
      ]),
      children: [
        gap(12),
        const NoticeCard(),
        const StatusBanner(),
        Cols([
          if (!busy)
            Section(
              'To do',
              children: [
                Tile(
                  child: Blank(
                    all.isEmpty ? 'No orders yet' : 'All done',
                    'New orders appear here as soon as they are placed.',
                    doodle: Dood.plane,
                  ),
                ),
              ],
            ),
          for (final e in _next.entries)
            if (of(e.key).isNotEmpty)
              Section(
                e.value.$1,
                key: parts[e.key],
                children: [
                  Rows([
                    for (final o in of(e.key))
                      Item(
                        lead: ProductDot(s.product(o.lines.first.ref)),
                        title: orderName(o),
                        sub:
                            '${s.familyBy(o.familyId)?.name ?? 'Removed'}, ${When.ago(o.createdAt, s.now)}',
                        trail: Btn(
                          e.value.$2,
                          () => context.act.advance(o),
                          small: true,
                          wide: false,
                          second: e.key != OrderStatus.placed,
                        ),
                        onTap: () => context.push('/p/order/${o.id}'),
                      ),
                  ], indent: 86),
                ],
              ),
          if (low.isNotEmpty)
            Side(
              Section(
                'Running low',
                children: [
                  Rows([
                    for (final p in low)
                      Item(
                        lead: ProductDot(p),
                        title: p.name,
                        sub: p.stock == 0 ? 'Sold out' : '${p.stock} left',
                        go: true,
                        onTap: () => productSheet(context, p),
                      ),
                  ], indent: 86),
                ],
              ),
            ),
          if (done.isNotEmpty)
            Side(
              Section(
                'Finished',
                action: done.length <= 6 ? null : (every ? 'Fewer' : 'All'),
                onAction: done.length <= 6
                    ? null
                    : () => setState(() => every = !every),
                children: [
                  Rows([
                    for (final o in every ? done : done.take(6))
                      Item(
                        lead: ProductDot(s.product(o.lines.first.ref)),
                        title: orderName(o),
                        sub:
                            '${orderTag(o.status).$1}, ordered ${When.nearIn(o.createdAt, s.now)}',
                        trail: Text(
                          money(o.total),
                          style: T.strong.copyWith(color: c.ink),
                        ),
                        onTap: () => context.push('/p/order/${o.id}'),
                      ),
                  ], indent: 86),
                ],
              ),
            ),
        ]),
      ],
    );
  }
}

class SellerOrderPage extends StatelessWidget {
  const SellerOrderPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final s = context.store, o = s.order(id);
    if (o == null || o.sellerId != s.me.id)
      return const Missing(home: '/p/today');
    final f = s.familyBy(o.familyId), step = _next[o.status]?.$2;
    final cash = o.pay == PayWith.atVisit;
    return Screen(
      home: '/p/today',
      width: deskWidth,
      tone: ToneName.plain,
      doodles: const [Dood.plane, Dood.star],
      title: orderTag(o.status).$1,
      lead: 'Order for ${f?.name ?? 'Removed'}',
      seam: OneCard([
        Choice(
          Ph.chatCircle,
          'Message',
          () => context.push('/p/chat/${o.familyId}'),
          sub: 'The family',
        ),
        if (f != null && f.phone.isNotEmpty)
          Choice(
            Ph.phone,
            'Call',
            () => dial(context, f.phone),
            sub: phoneText(f.phone),
          ),
      ]),
      bottom: step == null ? null : Btn(step, () => context.act.advance(o)),
      children: [
        Cols([
          Section(
            'Right now',
            children: [
              OrderNow(o, switch (o.status) {
                OrderStatus.placed =>
                  'Pack these, then mark the order packed. The family is told at each step.',
                OrderStatus.packed => 'Packed. Mark it sent once it leaves.',
                OrderStatus.shipped =>
                  cash
                      ? 'On its way. Collect ${money(o.total)} when it is handed over.'
                      : 'On its way. Mark it delivered once it is handed over.',
                OrderStatus.delivered => 'Delivered. Nothing left to do.',
                OrderStatus.cancelled =>
                  'The family cancelled this order. The items are back in your stock.',
              }),
            ],
          ),
          Section('What they ordered', children: [OrderLines(o)]),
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
                              cash ? 'Pays on delivery' : 'By ${o.pay.label}',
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
                            MoneyRow(
                              'Bridgr’s share, ${o.commissionPct}% of items',
                              o.commission,
                              minus: true,
                            ),
                            MoneyRow('You receive', o.net, strong: true),
                          ],
                        ),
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
}

/// Which of the seller's products to look at.
enum _Which {
  all('All'),
  low('Running low'),
  hidden('Hidden');

  const _Which(this.label);
  final String label;
  bool has(Product p) => switch (this) {
    all => true,
    low => p.listed && p.stock < 6,
    hidden => !p.listed,
  };
}

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});
  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  _Which which = _Which.all;
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final every = s.products.where((p) => p.sellerId == s.me.id).toList();
    if (!every.any(which.has)) which = _Which.all;
    final sold = <String, int>{};
    for (final o in s.orders) {
      if (o.sellerId != s.me.id || o.status == OrderStatus.cancelled) continue;
      for (final l in o.lines) {
        sold[l.ref] = (sold[l.ref] ?? 0) + l.qty;
      }
    }
    final some = _Which.values.where((x) => every.any(x.has)).toList();
    return Screen(
      back: false,
      width: deskWidth,
      tone: ToneName.plain,
      doodles: const [Dood.duck],
      title: tr('Products'),
      lead: every.isEmpty
          ? null
          : '${every.where((p) => p.listed).length} in the shop',
      bottom: Btn(
        'Add a product',
        () => productSheet(context, null),
        icon: Ph.plus,
      ),
      children: [
        if (every.isEmpty)
          const Blank(
            'Nothing listed',
            'Add your first product to appear in the shop.',
          ),
        if (some.length > 1)
          Pad(
            bottom: 12,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final x in some)
                  Pick(x.label, which == x, () => setState(() => which = x)),
              ],
            ),
          ),
        Even([
          for (final p in every.where(which.has)) _Mine(p, sold[p.id] ?? 0),
        ]),
      ],
    );
  }
}

/// A product as its seller sees it.
class _Mine extends StatelessWidget {
  const _Mine(this.p, this.sold);
  final Product p;
  final int sold;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final small = T.small.copyWith(color: c.soft);
    return Tile(
      margin: EdgeInsets.zero,
      pad: 8,
      onTap: () => productSheet(context, p),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 104,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.tone(ProductTile.tone(p)).bold,
              borderRadius: BorderRadius.circular(R.md),
            ),
            child: Opacity(
              opacity: p.listed ? 1 : .4,
              child: ProductArt(p.icon, size: 84),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name, style: T.small.copyWith(color: c.ink)),
                Text(money(p.price), style: T.strong.copyWith(color: c.ink)),
                Text(
                  p.stock == 0 ? 'Sold out' : '${p.stock} in stock',
                  style: small.copyWith(color: p.stock < 6 ? c.danger : c.soft),
                ),
                Text('$sold sold', style: small),
                if (!p.listed) Text('Hidden from the shop', style: small),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Formula, bottles, teats and food for under-twos may not be promoted to
/// the public in India (IMS Act, 1992).
bool cannotSell(String text) => RegExp(
  r'\b(formula|infant milk|baby milk|milk powder|milk substitute|feeding bottles?|baby bottles?|bottles? teats?|teats?|baby cereal|infant cereal|baby food|infant food)\b',
  caseSensitive: false,
).hasMatch(text);

/// Adds a product, or changes [p].
void productSheet(BuildContext context, Product? p) {
  final s = context.act;
  final name = TextEditingController(text: p?.name),
      about = TextEditingController(text: p?.about),
      price = TextEditingController(text: p == null ? '' : '${p.price}'),
      stock = TextEditingController(text: p == null ? '' : '${p.stock}');
  var shelf = p?.shelf ?? Shelf.newborn, listed = p?.listed ?? true;
  var icon = p?.icon ?? 'package';
  String? err;
  sheet(
    context,
    title: p == null ? 'Add a product' : 'Edit product',
    body: (ctx, set) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (err != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(err!, style: T.small.copyWith(color: ctx.c.danger)),
          ),
        Labelled('Name', Input(name, label: 'Name')),
        Labelled(
          'What it is and why it helps',
          Input(about, label: 'About', lines: 2),
        ),
        Row(
          children: [
            Expanded(
              child: Labelled(
                'Price',
                Input(
                  price,
                  label: 'Price',
                  prefix: '₹ ',
                  type: TextInputType.number,
                ),
              ),
            ),
            gap(12),
            Expanded(
              child: Labelled(
                'In stock',
                Input(stock, label: 'In stock', type: TextInputType.number),
              ),
            ),
          ],
        ),
        if (p == null)
          Labelled(
            'Shelf',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final x in Shelf.values)
                  Pick(x.label, shelf == x, () => set(() => shelf = x)),
              ],
            ),
          ),
        Labelled(
          'Picture',
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final x in ProductArt.all)
                Semantics(
                  button: true,
                  selected: icon == x,
                  label: x,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(R.md),
                    onTap: () => set(() => icon = x),
                    child: Container(
                      width: 56,
                      height: 56,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(R.md),
                        border: Border.all(
                          color: icon == x ? ctx.c.ink : ctx.c.line,
                          width: icon == x ? 2.5 : 1.4,
                        ),
                      ),
                      child: ProductArt(x, size: 40),
                    ),
                  ),
                ),
            ],
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: listed,
          onChanged: (v) => set(() => listed = v),
          title: Text(
            'Show in the shop',
            style: T.body.copyWith(color: ctx.c.ink),
          ),
        ),
        gap(8),
        Btn(tr('Save'), () {
          final pr = int.tryParse(price.text), st = int.tryParse(stock.text);
          if (name.text.trim().isEmpty ||
              pr == null ||
              pr <= 0 ||
              st == null ||
              st < 0) {
            set(
              () =>
                  err = 'Add a name, a price above zero and how many you have.',
            );
            return;
          }
          if (cannotSell('${name.text} ${about.text}')) {
            set(
              () => err =
                  'Formula, feeding bottles and baby food cannot be listed. India’s Infant Milk Substitutes Act does not allow them to be promoted.',
            );
            return;
          }
          s.change(() {
            if (p == null) {
              s.products.add(
                Product(
                  id: s.newId('g'),
                  sellerId: s.me.id,
                  name: name.text.trim(),
                  about: about.text.trim(),
                  price: pr,
                  stock: st,
                  shelf: shelf,
                  icon: icon,
                  listed: listed,
                  stages: switch (shelf) {
                    Shelf.mother => ['pregnancy', 'birth'],
                    Shelf.child => ['childhood'],
                    _ => ['newborn'],
                  },
                ),
              );
            } else {
              p
                ..name = name.text.trim()
                ..about = about.text.trim()
                ..price = pr
                ..icon = icon
                ..stock = st
                ..listed = listed;
            }
          });
          Navigator.pop(ctx);
        }),
      ],
    ),
  );
}
