import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/content.dart';
import '../domain/models.dart';
import '../family/booking.dart';
import '../family/shared.dart';
import '../family/shop.dart';
import 'workday.dart';

class SellerHome extends StatelessWidget {
  const SellerHome({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final all = s.orders.where((o) => o.sellerId == s.me.id).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    List<Order> of(OrderStatus x) => all.where((o) => o.status == x).toList();
    final low = s.products
        .where((p) => p.sellerId == s.me.id && p.listed && p.stock < 6)
        .toList();
    const next = {
      OrderStatus.placed: ('To pack', 'Mark packed'),
      OrderStatus.packed: ('To send', 'Mark sent'),
      OrderStatus.shipped: ('On the way', 'Mark delivered'),
    };
    return Screen(
      back: false,
      width: 820,
      title: tr('Orders'),
      actions: [
        IconAct(
          Ph.bell,
          'Alerts',
          () => context.push('/p/alerts'),
          badge: s.myAlerts.where((a) => !a.read).length,
        ),
      ],
      children: [
        const StatusBanner(),
        Figures([
          Figure(
            '${of(OrderStatus.placed).length}',
            'to pack',
            tone: ToneName.coral,
          ),
          Figure('${of(OrderStatus.packed).length}', 'to send'),
          Figure('${of(OrderStatus.shipped).length}', 'on the way'),
        ]),
        if (low.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Note(
              'Running low: ${low.map((p) => p.name).join(', ')}.',
              tone: ToneName.amber,
            ),
          ),
        for (final e in next.entries)
          if (of(e.key).isNotEmpty)
            Section(
              e.value.$1,
              children: [
                Rows([
                  for (final o in of(e.key))
                    Item(
                      title: o.lines
                          .map(
                            (l) => l.qty == 1 ? l.name : '${l.name} × ${l.qty}',
                          )
                          .join(', '),
                      sub:
                          '${s.familyBy(o.familyId)?.name ?? 'Removed'}, ${When.ago(o.createdAt, s.now)}',
                      trail: Btn(
                        e.value.$2,
                        () => context.act.advance(o),
                        small: true,
                        second: e.key != OrderStatus.placed,
                      ),
                      onTap: () => context.push('/p/order/${o.id}'),
                    ),
                ]),
              ],
            ),
        if (all.isEmpty)
          const Blank(
            'No orders yet',
            'New orders appear here as soon as they are placed.',
          ),
        if (of(OrderStatus.delivered).isNotEmpty ||
            of(OrderStatus.cancelled).isNotEmpty)
          Section(
            'Finished',
            children: [
              Rows([
                for (final o in [
                  ...of(OrderStatus.delivered),
                  ...of(OrderStatus.cancelled),
                ])
                  Item(
                    title: o.lines.map((l) => l.name).join(', '),
                    sub:
                        '${orderTag(o.status).$1}, ordered ${When.nearIn(o.createdAt, s.now)}',
                    trail: Text(
                      money(o.total),
                      style: T.strong.copyWith(color: c.ink),
                    ),
                    onTap: () => context.push('/p/order/${o.id}'),
                  ),
              ]),
            ],
          ),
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
    final (label, tone) = orderTag(o.status);
    final step = switch (o.status) {
      OrderStatus.placed => 'Mark packed',
      OrderStatus.packed => 'Mark sent',
      OrderStatus.shipped => 'Mark delivered',
      _ => null,
    };
    return Screen(
      home: '/p/today',
      title: 'Order for ${s.familyBy(o.familyId)?.name ?? 'Removed'}',
      bottom: step == null ? null : Btn(step, () => context.act.advance(o)),
      children: [
        Pad(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Tag(label, tone: tone),
          ),
        ),
        if (o.status != OrderStatus.cancelled) OrderSpans(o),
        Pad(
          top: 20,
          child: Column(
            children: [
              FactRow(Ph.mapPin, o.address),
              for (final l in o.lines)
                MoneyRow(l.qty == 1 ? l.name : '${l.name} × ${l.qty}', l.total),
              MoneyRow('Delivery', o.delivery),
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
    );
  }
}

class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final list = s.products.where((p) => p.sellerId == s.me.id).toList();
    return Screen(
      back: false,
      width: 820,
      title: tr('Products'),
      bottom: Btn('Add a product', () => _edit(context, null), icon: Ph.plus),
      children: [
        if (list.isEmpty)
          const Blank(
            'Nothing listed',
            'Add your first product to appear in the shop.',
          ),
        Rows([
          for (final p in list)
            Item(
              lead: Glyph(
                productIcons[p.icon] ?? Ph.package,
                tone: ProductTile.tone(p),
              ),
              title: p.name,
              sub: '${money(p.price)}, ${p.stock} in stock',
              note: p.listed ? null : 'Hidden from the shop',
              trail: Text(
                '${s.orders.where((o) => o.sellerId == s.me.id && o.status != OrderStatus.cancelled).expand((o) => o.lines).where((l) => l.ref == p.id).fold(0, (a, l) => a + l.qty)} sold',
                style: T.small.copyWith(color: c.soft),
              ),
              go: true,
              onTap: () => _edit(context, p),
            ),
        ], indent: 78),
      ],
    );
  }

  /// Formula, bottles, teats and food for under-twos may not be promoted to
  /// the public in India (IMS Act, 1992).
  static bool blocked(String text) => RegExp(
    r'\b(formula|infant milk|baby milk|milk powder|milk substitute|feeding bottles?|baby bottles?|bottles? teats?|teats?|baby cereal|infant cereal|baby food|infant food)\b',
    caseSensitive: false,
  ).hasMatch(text);

  void _edit(BuildContext context, Product? p) {
    final s = context.act;
    final name = TextEditingController(text: p?.name),
        about = TextEditingController(text: p?.about),
        price = TextEditingController(text: p == null ? '' : '${p.price}'),
        stock = TextEditingController(text: p == null ? '' : '${p.stock}');
    var shelf = p?.shelf ?? Shelf.newborn, listed = p?.listed ?? true;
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
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: listed,
            onChanged: (v) => set(() => listed = v),
            title: Text(
              'Show in the shop',
              style: T.body.copyWith(color: ctx.c.ink),
            ),
          ),
          gap(10),
          Btn(tr('Save'), () {
            final pr = int.tryParse(price.text), st = int.tryParse(stock.text);
            if (name.text.trim().isEmpty ||
                pr == null ||
                pr <= 0 ||
                st == null ||
                st < 0) {
              set(
                () => err =
                    'Add a name, a price above zero and how many you have.',
              );
              return;
            }
            if (blocked('${name.text} ${about.text}')) {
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
}
