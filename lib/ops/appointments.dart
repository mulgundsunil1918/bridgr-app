import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/content.dart';
import '../domain/desk.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import '../domain/team.dart';
import '../family/booking.dart';
import '../family/shared.dart';
import 'onboard.dart';
import 'parts.dart';
import 'payments.dart';

const _shown = 40;

class AllBookingsPage extends StatefulWidget {
  const AllBookingsPage({super.key});
  @override
  State<AllBookingsPage> createState() => _BookingsPageState();
}

enum _Cut { attention, today, coming, past, cancelled }

class _BookingsPageState extends State<AllBookingsPage> {
  _Cut? cut;
  String city = '';
  int show = _shown;
  final find = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final s = context.store, q = find.text.trim().toLowerCase();
    final slow = slowRequests(s);
    final forgotten = s.bookings
        .where(
          (b) =>
              b.status == BookingStatus.confirmed &&
              b.end.isBefore(s.now.subtract(const Duration(hours: 3))),
        )
        .toList();
    List<Booking> of(_Cut x) => switch (x) {
      _Cut.attention => [...slow, ...forgotten],
      _Cut.today =>
        s.bookings.where((b) => daysBetween(b.start, s.now) == 0).toList()
          ..sort((a, b) => a.start.compareTo(b.start)),
      _Cut.coming =>
        s.bookings
            .where((b) => b.status.isOpen && b.start.isAfter(s.now))
            .toList()
          ..sort((a, b) => a.start.compareTo(b.start)),
      _Cut.past =>
        s.bookings
            .where(
              (b) =>
                  b.status == BookingStatus.completed ||
                  b.status == BookingStatus.missed,
            )
            .toList()
          ..sort((a, b) => b.start.compareTo(a.start)),
      _Cut.cancelled =>
        s.bookings
            .where(
              (b) =>
                  b.status == BookingStatus.cancelled ||
                  b.status == BookingStatus.declined,
            )
            .toList()
          ..sort((a, b) => b.start.compareTo(a.start)),
    };
    final on =
        cut ?? (of(_Cut.attention).isEmpty ? _Cut.today : _Cut.attention);
    final cities = {
      for (final b in s.bookings) s.provider(b.providerId)?.city ?? '',
    }.where((x) => x != '').toList()..sort();
    final list = [
      for (final b in of(on))
        if ((city == '' || s.provider(b.providerId)?.city == city) &&
            (q.isEmpty ||
                '${b.id} ${b.what} ${s.provider(b.providerId)?.name} ${s.familyName(b.familyId)}'
                    .toLowerCase()
                    .contains(q)))
          b,
    ];
    return Screen(
      back: false,
      width: deskWidth,
      tone: ToneName.plain,
      title: 'Appointments',
      lead: 'Step in when a request waits, or when a visit has to change.',
      children: [
        ListHead(
          picks: [
            for (final (v, t) in const [
              (_Cut.attention, 'Needs you'),
              (_Cut.today, 'Today'),
              (_Cut.coming, 'Coming up'),
              (_Cut.past, 'Past'),
              (_Cut.cancelled, 'Cancelled'),
            ])
              Pick(
                '$t ${of(v).length}',
                on == v,
                () => setState(() => (cut = v, show = _shown)),
              ),
          ],
          search: SearchBox(
            find,
            'Search by family, provider or service',
            (_) => setState(() => show = _shown),
          ),
          filters: [
            if (cities.length > 1)
              DropPick(
                'City',
                city == '' ? null : city,
                {for (final x in cities) x: x},
                (x) => setState(() => city = x ?? ''),
                all: 'Every city',
              ),
          ],
        ),
        if (list.isEmpty)
          Blank(
            on == _Cut.attention ? 'Nothing needs you' : 'Nothing here',
            on == _Cut.attention
                ? 'Requests that wait too long come here.'
                : 'Try another day or city.',
          )
        else
          Rows([
            for (final b in list.take(show)) DeskBookingRow(b),
          ], indent: 84),
        if (list.length > show)
          Pad(
            top: 12,
            child: Btn(
              'Show more',
              () => setState(() => show += _shown),
              second: true,
            ),
          ),
        if (list.isNotEmpty)
          Pad(
            top: 8,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Quiet(
                'Copy these ${list.length} for a spreadsheet',
                () => copyTable(
                  context,
                  const [
                    'Date',
                    'Time',
                    'Service',
                    'Provider',
                    'City',
                    'Status',
                    'Amount',
                    'Bridgr share',
                  ],
                  [
                    for (final b in list)
                      [
                        When.full(b.start),
                        When.time(b.start),
                        b.what,
                        s.provider(b.providerId)?.name ?? '',
                        s.provider(b.providerId)?.city ?? '',
                        bookingTag(b.status).$1,
                        b.total,
                        b.commission,
                      ],
                  ],
                ),
              ),
            ),
          ),
        gap(16),
        const Note(
          'Health details, notes and records are never visible to the Bridgr team.',
          icon: Ph.lock,
        ),
      ],
    );
  }
}

class BookingDeskPage extends StatelessWidget {
  const BookingDeskPage(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, b = s.booking(id);
    if (b == null) return const Missing(home: '/o/bookings');
    final p = s.provider(b.providerId), mine = s.can(Area.bookings);
    final who = s.contact(b.familyId);
    final soon =
        b.status == BookingStatus.requested ||
        b.status == BookingStatus.confirmed;
    final future = b.start.isAfter(s.now);
    Booking? now(BuildContext x) => x.act.booking(id);
    final steps = [
      ('Asked for', When.both(b.createdAt, s.now), true),
      (
        switch (b.status) {
          BookingStatus.requested => 'Waiting for ${p?.name ?? 'the provider'}',
          BookingStatus.declined => 'Could not be taken',
          BookingStatus.cancelled => 'Cancelled',
          _ => 'Confirmed',
        },
        '',
        b.status != BookingStatus.requested,
      ),
      if (b.status != BookingStatus.declined &&
          b.status != BookingStatus.cancelled)
        (
          switch (b.status) {
            BookingStatus.missed => 'Missed',
            BookingStatus.completed => 'Took place',
            _ => 'Takes place',
          },
          When.both(b.start, s.now),
          b.status == BookingStatus.completed ||
              b.status == BookingStatus.missed,
        ),
      if (b.pay == PayWith.atVisit)
        (
          b.paid
              ? 'Paid to the provider'
              : (b.told ? 'Family says it is paid' : 'Not paid yet'),
          money(b.total),
          b.paid,
        )
      else
        ('Paid by ${b.pay.label}', money(b.total), b.paid),
      if (b.owed || b.refunded)
        (
          b.refunded ? 'Refund settled' : 'Refund still to be sent',
          money(b.refund),
          b.refunded,
        ),
    ];
    return Screen(
      home: '/o/bookings',
      width: deskWidth,
      tone: ToneName.plain,
      title: b.what,
      lead: '${When.both(b.start, s.now)}, ${b.mode.label.toLowerCase()}',
      children: [
        Pad(
          bottom: 4,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Tag(bookingTag(b.status).$1, tone: bookingTag(b.status).$2),
              if (b.owed) const Tag.late('Refund due'),
              if (slowRequests(s).contains(b))
                const Tag.late('Waited too long'),
            ],
          ),
        ),
        Cols([
          Side(
            Section(
              'Who',
              top: 12,
              children: [
                Rows([
                  if (p != null)
                    Item(
                      lead: ProviderFace(p, size: 44),
                      title: p.name,
                      sub: '${needOf(p.specialty).label}, ${p.city}',
                      go: true,
                      onTap: () => context.push('/o/provider/${p.id}'),
                    ),
                  Item(
                    lead: const Glyph(Ph.usersThree),
                    title: s.familyName(b.familyId),
                    sub: who == null || who.city == '' ? 'Family' : who.city,
                    go: true,
                    onTap: () => context.push('/o/family/${b.familyId}'),
                  ),
                  PhoneRow(p?.phone ?? '', p?.name ?? '', '/o/booking/$id'),
                  PhoneRow(
                    who?.phone ?? '',
                    s.familyName(b.familyId),
                    '/o/booking/$id',
                  ),
                ], indent: 78),
              ],
            ),
          ),
          Section(
            'How it went',
            top: 12,
            children: [
              Rows([
                for (final (what, at, done) in steps)
                  Item(
                    lead: Icon(
                      done ? PhFill.checkCircle : Ph.circleDashed,
                      size: 24,
                      color: done ? c.plain.mark : c.faint,
                    ),
                    title: what,
                    sub: at.isEmpty ? null : at,
                  ),
              ], indent: 54),
            ],
          ),
          Section(
            'Money',
            children: [
              Tile(
                child: Column(
                  children: [
                    for (final l in b.lines)
                      MoneyRow(
                        l.qty > 1 ? '${l.name} × ${l.qty}' : l.name,
                        l.total,
                      ),
                    if (b.owed || b.refunded)
                      MoneyRow('Goes back', b.refund, minus: true),
                    MoneyRow(
                      'Bridgr’s share, ${b.commissionPct}%',
                      b.commission,
                    ),
                    MoneyRow('Provider keeps', b.net, strong: true),
                  ],
                ),
              ),
              if (s.can(Area.money)) ...[gap(8), RefundActions(id)],
            ],
          ),
          if (mine && soon)
            Side(
              Section(
                'What you can do',
                children: [
                  Pad(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (b.status == BookingStatus.requested && future) ...[
                          Btn('Confirm for the provider', () async {
                            if (!await confirm(
                              context,
                              title: 'Confirm this appointment?',
                              text:
                                  'Speak to ${p?.name ?? 'the provider'} first. Both sides are told.',
                              yes: 'Confirm it',
                            )) {
                              return;
                            }
                            if (!context.mounted) return;
                            final x = now(context);
                            if (x != null) context.act.deskConfirm(x);
                          }, icon: Ph.check),
                          gap(8),
                        ],
                        if (p != null && future) ...[
                          Btn(
                            'Move to another time',
                            () => moveSheet(
                              context,
                              b,
                              byFamily: false,
                              how: (to) async {
                                final x = s.booking(id);
                                return x != null && await s.deskMove(x, to);
                              },
                            ),
                            second: true,
                            icon: Ph.clockClockwise,
                          ),
                          gap(8),
                        ],
                        if (b.status == BookingStatus.confirmed && !future) ...[
                          Btn('Mark as missed', () async {
                            if (!await confirm(
                              context,
                              title: 'Did nobody come?',
                              text:
                                  'Both sides see that the visit did not take place.',
                              yes: 'Mark as missed',
                            )) {
                              return;
                            }
                            if (!context.mounted) return;
                            final x = now(context);
                            if (x != null) context.act.deskMissed(x);
                          }, second: true),
                          gap(8),
                        ],
                        Btn(
                          'Cancel it',
                          () => _cancel(context, b),
                          second: true,
                          danger: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (s.can(Area.bookings))
            Side(
              CaseCard(
                Area.bookings,
                id,
                title: '${b.what}, ${When.date(b.start)}',
                route: '/o/booking/$id',
              ),
            ),
        ]),
      ],
    );
  }

  void _cancel(BuildContext context, Booking b) {
    final s = context.act, p = s.provider(b.providerId);
    final t = TextEditingController();
    String? instead;
    final others = p == null
        ? const <Provider>[]
        : (s.providers
                  .where(
                    (x) =>
                        x.isLive &&
                        x.id != p.id &&
                        x.specialty == p.specialty &&
                        (x.city == p.city || x.modes.contains(Mode.video)) &&
                        s.nextSlot(x) != null,
                  )
                  .toList()
                ..sort((a, b) => s.nextSlot(a)!.compareTo(s.nextSlot(b)!)))
              .take(3)
              .toList();
    sheet(
      context,
      title: 'Cancel this appointment?',
      body: (ctx, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final r in const [
                'The provider is not available.',
                'The clinic is closed that day.',
                'The family asked us to cancel.',
              ])
                Pick(r, t.text == r, () => set(() => t.text = r)),
            ],
          ),
          gap(16),
          Labelled(
            'Reason, sent to both sides',
            Input(
              t,
              label: 'Reason',
              lines: 2,
              max: 300,
              onChanged: (_) => set(() {}),
            ),
          ),
          if (others.isNotEmpty)
            Labelled(
              'Offer someone else',
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final x in others)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Pick(
                        '${x.name}, ${When.nearIn(s.nextSlot(x)!, s.now)}',
                        instead == x.id,
                        () =>
                            set(() => instead = instead == x.id ? null : x.id),
                      ),
                    ),
                ],
              ),
            ),
          if (b.paid || b.told)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                '${money(b.total)} goes back to the family in full.',
                style: T.body.copyWith(color: ctx.c.ink),
              ),
            ),
          Btn(
            'Cancel the appointment',
            t.text.trim().isEmpty
                ? null
                : () {
                    Navigator.pop(ctx);
                    final x = s.booking(b.id);
                    if (x != null) {
                      s.deskCancel(x, t.text.trim(), instead: instead);
                    }
                    say(context, 'Cancelled. Both sides are told.');
                  },
            danger: true,
          ),
        ],
      ),
    );
  }
}

class AllOrdersPage extends StatefulWidget {
  const AllOrdersPage({super.key});
  @override
  State<AllOrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<AllOrdersPage> {
  OrderStatus? st;
  int show = _shown;
  final find = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final s = context.store, q = find.text.trim().toLowerCase();
    final list =
        s.orders
            .where((o) => st == null || o.status == st)
            .where(
              (o) =>
                  q.isEmpty ||
                  '${o.id} ${s.provider(o.sellerId)?.name} ${s.familyName(o.familyId)} ${o.lines.map((l) => l.name).join(' ')}'
                      .toLowerCase()
                      .contains(q),
            )
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Screen(
      back: false,
      width: deskWidth,
      tone: ToneName.plain,
      title: 'Orders',
      lead: 'Sellers pack and send. You see where each order stands.',
      children: [
        ListHead(
          picks: [
            Pick(
              'All ${s.orders.length}',
              st == null,
              () => setState(() => st = null),
            ),
            for (final x in OrderStatus.values)
              if (s.orders.where((o) => o.status == x).length case final n
                  when n > 0)
                Pick(
                  '${orderTag(x).$1} $n',
                  st == x,
                  () => setState(() => st = x),
                ),
          ],
          search: SearchBox(
            find,
            'Search by family, shop or product',
            (_) => setState(() => show = _shown),
          ),
        ),
        if (list.isEmpty)
          const Blank('No orders here', 'New orders appear at the top.')
        else
          Rows([
            for (final o in list.take(show))
              Item(
                lead: DateBlock(o.createdAt),
                title: o.lines.map((l) => l.name).join(', '),
                sub:
                    '${s.provider(o.sellerId)?.name ?? ''}, for ${s.familyName(o.familyId)}',
                note: '${money(o.total)}, Bridgr ${money(o.commission)}',
                flag: _late(s, o) ? 'Slow to send' : null,
                trail: Tag(orderTag(o.status).$1, tone: orderTag(o.status).$2),
                onTap: () => context.push('/o/order/${o.id}'),
              ),
          ], indent: 84),
        if (list.length > show)
          Pad(
            top: 12,
            child: Btn(
              'Show more',
              () => setState(() => show += _shown),
              second: true,
            ),
          ),
      ],
    );
  }
}

/// Not sent three days after it was ordered.
bool _late(Store s, Order o) =>
    o.status.index < OrderStatus.shipped.index &&
    daysBetween(o.createdAt, s.now) >= 3;

class OrderDeskPage extends StatelessWidget {
  const OrderDeskPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, o = s.order(id);
    if (o == null) return const Missing(home: '/o/orders');
    final p = s.provider(o.sellerId), who = s.contact(o.familyId);
    return Screen(
      home: '/o/orders',
      width: deskWidth,
      tone: ToneName.plain,
      title: 'Order from ${p?.name ?? 'a shop'}',
      lead: 'Placed ${When.ago(o.createdAt, s.now)}',
      children: [
        Cols([
          Side(
            Section(
              'Who',
              top: 12,
              children: [
                Rows([
                  if (p != null)
                    Item(
                      lead: ProviderFace(p, size: 44),
                      title: p.name,
                      sub: 'Seller, ${p.city}',
                      go: true,
                      onTap: () => context.push('/o/provider/${p.id}'),
                    ),
                  Item(
                    lead: const Glyph(Ph.usersThree),
                    title: s.familyName(o.familyId),
                    sub: o.address,
                    go: true,
                    onTap: () => context.push('/o/family/${o.familyId}'),
                  ),
                  PhoneRow(p?.phone ?? '', p?.name ?? '', '/o/order/$id'),
                  PhoneRow(
                    who?.phone ?? '',
                    s.familyName(o.familyId),
                    '/o/order/$id',
                  ),
                ], indent: 78),
              ],
            ),
          ),
          Section(
            'Where it is',
            top: 12,
            children: [
              Rows([
                if (o.status == OrderStatus.cancelled)
                  Item(
                    lead: Icon(Ph.x, size: 24, color: c.danger),
                    title: 'Cancelled',
                  )
                else
                  for (final x in OrderStatus.values.take(4))
                    Item(
                      lead: Icon(
                        x.index <= o.status.index
                            ? PhFill.checkCircle
                            : Ph.circleDashed,
                        size: 24,
                        color: x.index <= o.status.index
                            ? c.plain.mark
                            : c.faint,
                      ),
                      title: orderTag(x).$1,
                    ),
              ], indent: 54),
            ],
          ),
          Section(
            'Money',
            children: [
              Tile(
                child: Column(
                  children: [
                    for (final l in o.lines)
                      MoneyRow(
                        l.qty > 1 ? '${l.name} × ${l.qty}' : l.name,
                        l.total,
                      ),
                    if (o.delivery > 0) MoneyRow('Delivery', o.delivery),
                    MoneyRow('Total', o.total, strong: true),
                    MoneyRow(
                      'Bridgr’s share, ${o.commissionPct}%',
                      o.commission,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (s.can(Area.shop) &&
              p != null &&
              o.status.index < OrderStatus.delivered.index)
            Side(
              Pad(
                top: 16,
                child: Btn(
                  'Remind the seller',
                  () {
                    final s = context.act;
                    s.change(
                      () => s.tell(
                        'p:${o.sellerId}',
                        'An order is waiting',
                        'Please update the order placed on ${When.date(o.createdAt)}.',
                        '/p/order/${o.id}',
                      ),
                    );
                    s.logged(
                      Area.shop,
                      'Reminded ${p.name} about an order',
                      '/o/order/$id',
                    );
                    say(context, '${p.name} is told');
                  },
                  second: true,
                  icon: Ph.bell,
                ),
              ),
            ),
          Side(
            CaseCard(
              Area.shop,
              id,
              title: 'Order from ${p?.name ?? 'a shop'}',
              route: '/o/order/$id',
            ),
          ),
        ]),
      ],
    );
  }
}

class FamiliesPage extends StatefulWidget {
  const FamiliesPage({super.key});
  @override
  State<FamiliesPage> createState() => _FamiliesPageState();
}

class _FamiliesPageState extends State<FamiliesPage> {
  final find = TextEditingController();
  bool held = false;
  int show = _shown;
  @override
  Widget build(BuildContext context) {
    final s = context.store, q = find.text.trim().toLowerCase();
    final n = <String, int>{};
    for (final b in s.bookings) {
      n[b.familyId] = (n[b.familyId] ?? 0) + 1;
    }
    final all = [
      for (final f in s.contacts)
        if ((!held || s.stopped(f.id) != null) &&
            (q.isEmpty ||
                '${f.name} ${f.city}'.toLowerCase().contains(q) ||
                (q.length > 3 && f.phone.contains(q))))
          f,
    ]..sort((a, b) => a.name.compareTo(b.name));
    return Screen(
      back: false,
      width: deskWidth,
      tone: ToneName.plain,
      title: 'Families',
      lead: 'Names, cities and bookings only. Nothing about anyone’s health.',
      children: [
        ListHead(
          picks: [
            Pick(
              'Everyone ${s.contacts.length}',
              !held,
              () => setState(() => held = false),
            ),
            Pick(
              'On hold ${s.stops.length}',
              held,
              () => setState(() => held = true),
            ),
          ],
          search: SearchBox(
            find,
            'Search by name, city or phone',
            (_) => setState(() => show = _shown),
          ),
        ),
        if (all.isEmpty)
          Blank(
            held ? 'Nobody is on hold' : 'Nobody matches',
            held
                ? 'The safety team can stop a family from booking.'
                : 'Try part of the name, or the city.',
          )
        else
          Rows([
            for (final f in all.take(show))
              Item(
                lead: ArchPortrait(
                  name: f.name,
                  tone: context.c.tone(ToneName.plain),
                  size: 44,
                ),
                title: f.name,
                sub: [
                  if (f.city != '') f.city,
                  count(n[f.id] ?? 0, 'booking'),
                ].join(', '),
                flag: s.stopped(f.id) == null ? null : 'On hold',
                go: true,
                onTap: () => context.push('/o/family/${f.id}'),
              ),
          ], indent: 74),
        if (all.length > show)
          Pad(
            top: 12,
            child: Btn(
              'Show more',
              () => setState(() => show += _shown),
              second: true,
            ),
          ),
      ],
    );
  }
}

class FamilyDeskPage extends StatelessWidget {
  const FamilyDeskPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final s = context.store, f = s.contact(id);
    if (f == null) return const Missing(home: '/o/families');
    final b = s.bookings.where((x) => x.familyId == id).toList()
      ..sort((x, y) => y.start.compareTo(x.start));
    final o = s.orders.where((x) => x.familyId == id).toList();
    final t = s.tickets.where((x) => x.from == 'f:$id').toList();
    final r = s.reports
        .where((x) => x.from == 'f:$id' || x.about == 'f:$id')
        .toList();
    final hold = s.stopped(id);
    return Screen(
      home: '/o/families',
      width: deskWidth,
      tone: ToneName.plain,
      title: f.name,
      lead: [f.city, f.state].where((x) => x != '').join(', '),
      children: [
        if (hold != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Note(
              'On hold since ${When.full(hold.at)}. ${hold.why}',
              icon: Ph.warning,
              tone: ToneName.alert,
            ),
          ),
        Figures([
          Figure('${b.length}', 'bookings'),
          Figure(
            '${b.where((x) => x.status == BookingStatus.missed).length}',
            'missed',
          ),
          Figure('${o.length}', 'orders'),
        ]),
        Cols([
          Side(
            Section(
              'Contact',
              children: [
                Rows([PhoneRow(f.phone, f.name, '/o/family/$id')], indent: 78),
              ],
            ),
          ),
          if (b.isNotEmpty)
            Section(
              'Bookings',
              children: [
                Rows([
                  for (final x in b.take(12)) DeskBookingRow(x),
                ], indent: 84),
              ],
            ),
          if (t.isNotEmpty && s.sees(Area.support))
            Side(
              Section(
                'Questions',
                children: [
                  Rows([
                    for (final x in t)
                      Item(
                        title: x.text,
                        sub: When.ago(x.at, s.now),
                        trail: Tag(x.open ? 'Open' : 'Answered'),
                        onTap: () => context.push('/o/ticket/${x.id}'),
                      ),
                  ]),
                ],
              ),
            ),
          if (r.isNotEmpty && s.sees(Area.safety))
            Side(
              Section(
                'Reports',
                children: [
                  Rows([
                    for (final x in r)
                      Item(
                        title: x.why,
                        sub: x.about == 'f:$id'
                            ? 'About them, from ${x.fromName}'
                            : 'From them, about ${x.aboutName}',
                        trail: Tag(x.open ? 'Open' : 'Closed'),
                        onTap: () => context.push('/o/report/${x.id}'),
                      ),
                  ]),
                ],
              ),
            ),
          if (s.can(Area.safety))
            Side(
              Pad(
                top: 16,
                child: hold == null
                    ? Btn(
                        'Put this account on hold',
                        () => writeSheet(
                          context,
                          title: 'Stop new bookings?',
                          label: 'Reason, sent to the family',
                          yes: 'Put on hold',
                          help:
                              'They keep their records and visits already booked. They cannot book or order.',
                          danger: true,
                          done: (t) => context.act.stopFamily(id, t),
                        ),
                        second: true,
                        danger: true,
                      )
                    : Btn('Let them book again', () async {
                        final s = context.act;
                        if (await confirm(
                          context,
                          title: 'End the hold?',
                          text: '${f.name} can book and order again.',
                          yes: 'End the hold',
                        )) {
                          s.restartFamily(id);
                        }
                      }),
              ),
            ),
        ]),
      ],
    );
  }
}
