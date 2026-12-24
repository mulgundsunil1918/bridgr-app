import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/content.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import '../family/care.dart';
import '../family/shared.dart';
import '../practice/money.dart';

/// The five measures the plan says the business must prove.
class Pulse {
  Pulse(Store s, [int days = 56]) {
    final from = addDays(day(s.now), -days);
    final b = s.bookings
        .where((b) => !b.start.isBefore(from) && !b.start.isAfter(s.now))
        .toList();
    done = b.where((x) => x.status == BookingStatus.completed).toList();
    final settled = b.where((x) => !x.status.isOpen).length;
    completion = settled == 0 ? 0 : done.length / settled;
    final orders = s.orders
        .where(
          (o) =>
              !o.createdAt.isBefore(from) && o.status != OrderStatus.cancelled,
        )
        .toList();
    final by = <String, int>{};
    for (final x in done) {
      by[x.familyId] = (by[x.familyId] ?? 0) + 1;
    }
    active = {...by.keys, ...orders.map((o) => o.familyId)}.length;
    repeat = by.isEmpty ? 0 : by.values.where((v) => v > 1).length / by.length;
    buyers = active == 0
        ? 0
        : orders.map((o) => o.familyId).toSet().length / active;
    bookable = s.providers
        .where(
          (p) =>
              p.isLive &&
              p.services.isNotEmpty &&
              p.kind != ProviderKind.shop &&
              s.nextSlot(p) != null,
        )
        .length;
    care = done.fold(0, (a, x) => a + x.total);
    goods = orders.fold(0, (a, o) => a + o.goods);
    share =
        done.fold(0, (a, x) => a + x.commission) +
        orders.fold(0, (a, o) => a + o.commission);
  }
  late final List<Booking> done;
  late final double completion, repeat, buyers;
  late final int active, bookable, care, goods, share;
}

String pct(double v) => '${(v * 100).round()}%';

class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, x = Pulse(s);
    final monday = addDays(day(s.now), 1 - s.now.weekday);
    final weeks = [
      for (var i = 7; i >= 0; i--)
        (
          addDays(monday, -7 * i),
          x.done
              .where(
                (b) =>
                    !b.start.isBefore(addDays(monday, -7 * i)) &&
                    b.start.isBefore(addDays(monday, -7 * i + 7)),
              )
              .fold(0, (a, b) => a + b.total),
        ),
    ];
    final waiting = s.providers
        .where((p) => p.status == Verification.submitted)
        .length;
    final tickets = s.tickets.where((t) => t.open).length;
    final slow = s.bookings
        .where(
          (b) =>
              b.status == BookingStatus.requested &&
              s.now.difference(b.createdAt).inHours > 24 &&
              b.start.isAfter(s.now),
        )
        .length;
    return Screen(
      back: false,
      width: 1040,
      tone: ToneName.plain,
      doodles: const [Dood.spark],
      title: 'Overview',
      lead: 'The last eight weeks, calculated from bookings and orders.',
      children: [
        Section(
          'Needs you',
          top: 4,
          children: [
            Bento([
              for (final (n, what, icon, tone, go) in [
                (
                  waiting,
                  'Providers to check',
                  Ph.sealCheck,
                  ToneName.care,
                  () => context.go('/o/verify'),
                ),
                (
                  tickets,
                  'Open questions',
                  Ph.chatText,
                  ToneName.care,
                  () => context.push('/o/support'),
                ),
                (
                  slow,
                  'Requests over a day old',
                  Ph.hourglass,
                  ToneName.care,
                  () => context.go('/o/activity'),
                ),
                (
                  s.reviews.length,
                  'Reviews to read',
                  Ph.star,
                  ToneName.care,
                  () => context.push('/o/reviews'),
                ),
              ])
                Cell(
                  what,
                  icon: icon,
                  tone: n == 0 ? null : tone,
                  value: '$n',
                  sub: n == 0 ? 'All clear' : null,
                  onTap: go,
                ),
            ]),
          ],
        ),
        gap(20),
        Figures([
          Figure('${x.active}', 'active families'),
          Figure('${x.bookable}', 'bookable providers'),
          Figure('${x.done.length}', 'completed bookings'),
        ]),
        gap(12),
        Tile(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (v, what, tone) in [
                (x.completion, 'bookings completed', ToneName.care),
                (x.repeat, 'families came back', ToneName.care),
                (x.buyers, 'families bought', ToneName.care),
              ])
                Expanded(
                  child: Column(
                    children: [
                      Ring(
                        v,
                        size: 86,
                        tone: tone,
                        child: Text(
                          pct(v),
                          textScaler: TextScaler.noScaling,
                          style: T.head.copyWith(color: c.ink),
                        ),
                      ),
                      gap(8),
                      Text(
                        what,
                        textAlign: TextAlign.center,
                        style: T.small.copyWith(height: 1.25, color: c.ink),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Columns(
          left: [
            Section(
              'Completed care each week',
              children: [Tile(child: WeekBars(weeks, 7, (_) {}))],
            ),
          ],
          right: [
            Section(
              'Money',
              children: [
                Rows([
                  Item(
                    title: 'Care and services',
                    trail: Text(
                      money(x.care),
                      style: T.strong.copyWith(color: c.ink),
                    ),
                  ),
                  Item(
                    title: 'Shop',
                    trail: Text(
                      money(x.goods),
                      style: T.strong.copyWith(color: c.ink),
                    ),
                  ),
                  Item(
                    title: 'Bridgr’s share',
                    sub: x.care + x.goods == 0
                        ? null
                        : '${(x.share / (x.care + x.goods) * 100).toStringAsFixed(1)}% overall',
                    trail: Text(
                      money(x.share),
                      style: T.head.copyWith(color: c.plain.deep),
                    ),
                  ),
                ]),
              ],
            ),
          ],
        ),
        gap(20),
        if (!context.isWide)
          Pad(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Quiet('Back to the start page', () {
                context.act.leave();
                context.go('/');
              }),
            ),
          ),
      ],
    );
  }
}

class VerifyPage extends StatelessWidget {
  const VerifyPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    List<Provider> of(Verification v) =>
        s.providers.where((p) => p.status == v).toList()..sort(
          (a, b) => (a.submittedAt ?? s.now).compareTo(b.submittedAt ?? s.now),
        );
    Widget row(Provider p) => Item(
      lead: ProviderFace(p, size: 56),
      title: p.name,
      sub: '${needOf(p.specialty).label}, ${p.city}',
      note: p.status == Verification.submitted && p.submittedAt != null
          ? 'Sent ${When.ago(p.submittedAt!, s.now)}'
          : null,
      go: true,
      onTap: () => context.push('/o/provider/${p.id}'),
    );
    final wait = of(Verification.submitted);
    return Screen(
      back: false,
      width: 820,
      tone: ToneName.plain,
      doodles: const [Dood.star],
      title: 'Verify',
      children: [
        if (wait.isEmpty)
          const Blank(
            'Nobody is waiting',
            'New listings appear here before families can see them.',
          )
        else
          Rows([for (final p in wait) row(p)], indent: 80),
        if (of(Verification.changes).isNotEmpty)
          Section(
            'Waiting for the provider',
            children: [
              Rows([
                for (final p in of(Verification.changes)) row(p),
              ], indent: 80),
            ],
          ),
        if (of(Verification.paused).isNotEmpty)
          Section(
            'Paused',
            children: [
              Rows([
                for (final p in of(Verification.paused)) row(p),
              ], indent: 80),
            ],
          ),
        Section(
          'Live',
          children: [
            Rows([for (final p in of(Verification.live)) row(p)], indent: 80),
          ],
        ),
      ],
    );
  }
}

class VerifyOnePage extends StatefulWidget {
  const VerifyOnePage(this.id, {super.key});
  final String id;
  @override
  State<VerifyOnePage> createState() => _VerifyOnePageState();
}

class _VerifyOnePageState extends State<VerifyOnePage> {
  final ok = <String>{};

  static List<String> checks(Provider p) => [
    switch (p.specialty) {
      'scan' => 'PCPNDT certificate is current and on display',
      'lab' => 'Laboratory registration and NABL or equivalent quality scheme',
      'shop' => 'GST or Udyam number matches the business',
      'clinic' => 'Clinic registration (KPME in Karnataka) is current',
      'obgyn' ||
      'paediatrician' ||
      'neonatologist' ||
      'specialist' => 'Name and number match the medical council register',
      _ => 'Certificate or registration is genuine and current',
    },
    'Identity matches the person or business',
    'Qualification documents seen',
    p.kind == ProviderKind.shop
        ? 'No formula, bottles or baby food in the catalogue'
        : 'Profile makes no promise of cure or guaranteed result',
  ];

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, p = s.provider(widget.id);
    if (p == null) return const Missing(home: '/o/verify');
    final list = checks(p);
    final all = list.every(ok.contains);
    return Screen(
      home: '/o/verify',
      tone: ToneName.care,
      doodles: const [Dood.star, Dood.heart, Dood.spark],
      title: p.name,
      lead: needOf(p.specialty).label,
      bottom: p.isLive
          ? Btn(
              'Pause this listing',
              () => _note(context, p, Verification.paused, 'Why is it paused?'),
              second: true,
              danger: true,
            )
          : Row(
              children: [
                Expanded(
                  child: Btn(
                    'Approve',
                    all
                        ? () {
                            s.verify(p, Verification.live);
                            say(context, '${p.name} is live');
                            context.canPop()
                                ? context.pop()
                                : context.go('/o/verify');
                          }
                        : null,
                  ),
                ),
                gap(10),
                Expanded(
                  child: Btn(
                    'Ask for changes',
                    () => _note(
                      context,
                      p,
                      Verification.changes,
                      'What is needed?',
                    ),
                    second: true,
                  ),
                ),
              ],
            ),
      children: [
        Pad(
          child: Column(
            children: [
              FactRow(Ph.graduationCap, p.qualification),
              FactRow(Ph.identificationCard, 'Registration: ${p.registration}'),
              FactRow(
                Ph.mapPin,
                [
                  p.place,
                  p.area,
                  p.city,
                  p.state,
                ].where((x) => x.isNotEmpty).join(', '),
              ),
              if (p.years > 0) FactRow(Ph.clock, count(p.years, 'year')),
              if (p.about.isNotEmpty) FactRow(Ph.textAlignLeft, p.about),
            ],
          ),
        ),
        if (p.services.isNotEmpty)
          Section(
            'Services',
            children: [
              Rows([
                for (final x in p.services)
                  Item(
                    title: x.name,
                    sub: x.mode.label,
                    trail: Text(
                      money(x.price),
                      style: T.strong.copyWith(color: c.ink),
                    ),
                  ),
              ]),
            ],
          ),
        if (!p.isLive)
          Section(
            'Before you approve',
            children: [
              for (final x in list)
                CheckboxListTile(
                  value: ok.contains(x),
                  onChanged: (v) =>
                      setState(() => v! ? ok.add(x) : ok.remove(x)),
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: c.action,
                  checkColor: c.onAction,
                  title: Text(x, style: T.body.copyWith(color: c.ink)),
                ),
            ],
          )
        else
          Section(
            'Record',
            children: [
              Figures([
                Figure('${s.earned(p.id).length}', 'completed'),
                Figure(
                  '${s.bookings.where((b) => b.providerId == p.id && b.status == BookingStatus.cancelled).length}',
                  'cancelled',
                ),
                Figure(s.rating(p.id)?.toStringAsFixed(1) ?? '–', 'rating'),
              ]),
            ],
          ),
      ],
    );
  }

  void _note(BuildContext context, Provider p, Verification to, String title) {
    final t = TextEditingController();
    final s = context.act;
    sheet(
      context,
      title: title,
      body: (ctx, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Labelled(
            'Message to ${p.name}',
            Input(
              t,
              label: 'Message',
              lines: 3,
              focus: true,
              onChanged: (_) => set(() {}),
            ),
          ),
          Btn(
            'Send',
            t.text.trim().isEmpty
                ? null
                : () {
                    s.verify(p, to, t.text.trim());
                    Navigator.pop(ctx);
                    say(context, 'Sent');
                  },
          ),
        ],
      ),
    );
  }
}

class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});
  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  BookingStatus? st;
  bool orders = false;
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final list = s.bookings.where((b) => st == null || b.status == st).toList()
      ..sort((a, b) => b.start.compareTo(a.start));
    final goods = [...s.orders]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Screen(
      back: false,
      width: 820,
      tone: ToneName.plain,
      doodles: const [Dood.plane],
      title: 'Activity',
      children: [
        PickRow([
          Pick('Bookings', !orders, () => setState(() => orders = false)),
          Pick('Orders', orders, () => setState(() => orders = true)),
        ]),
        if (!orders) ...[
          gap(10),
          PickRow([
            Pick('All', st == null, () => setState(() => st = null)),
            for (final x in BookingStatus.values)
              if (s.bookings.any((b) => b.status == x))
                Pick(
                  '${bookingTag(x).$1} ${s.bookings.where((b) => b.status == x).length}',
                  st == x,
                  () => setState(() => st = x),
                ),
          ]),
        ],
        gap(8),
        Rows([
          if (orders)
            for (final o in goods)
              Item(
                lead: DateBlock(o.createdAt, tone: ToneName.plain),
                title: s.provider(o.sellerId)?.name ?? '',
                sub: o.lines.map((l) => l.name).join(', '),
                note: '${money(o.total)}, Bridgr ${money(o.commission)}',
                trail: Tag(orderTag(o.status).$1, tone: orderTag(o.status).$2),
              )
          else
            for (final b in list.take(60))
              Item(
                lead: DateBlock(
                  b.start,
                  tone: b.status.isOpen ? ToneName.care : ToneName.care,
                ),
                title: s.provider(b.providerId)?.name ?? '',
                sub: '${b.what}, ${When.time(b.start)}',
                note: '${money(b.total)}, Bridgr ${money(b.commission)}',
                trail: Tag(
                  bookingTag(b.status).$1,
                  tone: bookingTag(b.status).$2,
                ),
              ),
        ], indent: 84),
        if (!orders && list.length > 60)
          Pad(
            top: 14,
            child: Text(
              'Showing the latest 60 of ${list.length}.',
              style: T.small.copyWith(color: context.c.faint),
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

/// Where a family could not find care. Empty cells are the work to do.
class SupplyPage extends StatelessWidget {
  const SupplyPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final kinds = needs
        .where((n) => n.group != 'Shop' && n.group != 'Clinics')
        .toList();
    int at(String n, String city) => s.providers
        .where((p) => p.isLive && p.city == city && s.offers(p, n))
        .length;
    final seen = <String, int>{};
    for (final p in s.providers.where((p) => p.isLive)) {
      seen[p.city] = (seen[p.city] ?? 0) + 1;
    }
    for (final f in s.families) {
      if (f.city != '') seen[f.city] ??= 0;
    }
    // The busiest places first. A table wider than this is hard to read.
    final cities =
        (seen.keys.toList()..sort((a, b) => seen[b]!.compareTo(seen[a]!)))
            .take(12)
            .toList();
    final gaps = [
      for (final city in cities)
        (city, kinds.where((n) => at(n.id, city) == 0).length),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    return Screen(
      back: false,
      width: 1040,
      tone: ToneName.plain,
      doodles: const [Dood.kite],
      title: 'Supply',
      lead:
          'Live providers in each city. Empty means a family there finds no one in person.',
      children: [
        Tile(
          pad: 0,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
            child: Table(
              defaultColumnWidth: const FixedColumnWidth(118),
              columnWidths: const {0: FixedColumnWidth(212)},
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              border: TableBorder(horizontalInside: BorderSide(color: c.line)),
              children: [
                TableRow(
                  children: [
                    const SizedBox(height: 44),
                    for (final x in cities)
                      Text(
                        x == 'Hubballi–Dharwad' ? 'Hubballi' : x,
                        textAlign: TextAlign.center,
                        style: T.label.copyWith(color: c.soft),
                      ),
                  ],
                ),
                for (final n in kinds)
                  TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        child: Text(
                          n.label,
                          style: T.small.copyWith(
                            fontWeight: FontWeight.w500,
                            color: c.ink,
                          ),
                        ),
                      ),
                      for (final x in cities)
                        Builder(
                          builder: (_) {
                            final v = at(n.id, x);
                            return Center(
                              child: Container(
                                width: 46,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: v == 0
                                      ? c.dangerTint
                                      : (v == 1 ? c.plain.tint : c.action),
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(16),
                                    bottom: Radius.circular(5),
                                  ),
                                ),
                                child: Text(
                                  v == 0 ? '0' : '$v',
                                  style: T.label.copyWith(
                                    color: v == 0
                                        ? c.danger
                                        : (v == 1 ? c.plain.deep : c.onAction),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        Section(
          'Closest to complete',
          children: [
            Rows([
              for (final (city, g) in gaps)
                Item(
                  title: city,
                  sub: g == 0
                      ? 'Every kind of care is covered'
                      : '${kinds.length - g} of ${kinds.length} kinds of care covered',
                  trail: Text(
                    g == 0 ? '' : '$g to find',
                    style: T.small.copyWith(color: c.danger),
                  ),
                ),
            ]),
          ],
        ),
      ],
    );
  }
}

class RatesPage extends StatelessWidget {
  const RatesPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    const what = {
      'visit': ('Clinic and video visits', 'On completed visits'),
      'home': ('Home visits and care', 'On completed visits at home'),
      'test': ('Lab tests', 'On completed tests'),
      'shop': ('Shop', 'On items, not delivery'),
    };
    return Screen(
      back: false,
      tone: ToneName.plain,
      doodles: const [Dood.star],
      title: 'Rates',
      lead:
          'What Bridgr keeps from each sale. A change applies to new bookings and orders only.',
      children: [
        Rows([
          for (final e in what.entries)
            Item(
              title: e.value.$1,
              sub: e.value.$2,
              trail: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconAct(
                    Ph.minus,
                    'Lower ${e.value.$1}',
                    s.rates[e.key]! <= 0
                        ? null
                        : () => context.act.change(
                            () => s.rates[e.key] = s.rates[e.key]! - 1,
                          ),
                  ),
                  SizedBox(
                    width: 52,
                    child: Text(
                      '${s.rates[e.key]}%',
                      textAlign: TextAlign.center,
                      style: T.head.copyWith(color: c.ink),
                    ),
                  ),
                  IconAct(
                    Ph.plus,
                    'Raise ${e.value.$1}',
                    s.rates[e.key]! >= 30
                        ? null
                        : () => context.act.change(
                            () => s.rates[e.key] = s.rates[e.key]! + 1,
                          ),
                  ),
                ],
              ),
            ),
        ]),
        gap(20),
        const Note(
          'Never pay or charge for a doctor-to-doctor referral. Medical council rules do not allow it, and Bridgr referrals are always free.',
          icon: Ph.scales,
        ),
      ],
    );
  }
}

class TicketsPage extends StatelessWidget {
  const TicketsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final list = [...s.tickets]
      ..sort(
        (a, b) => a.open == b.open ? b.at.compareTo(a.at) : (a.open ? -1 : 1),
      );
    return Screen(
      home: '/o/overview',
      tone: ToneName.plain,
      doodles: const [Dood.cloud, Dood.heart, Dood.star],
      title: 'Questions',
      children: [
        if (list.isEmpty)
          const Blank(
            'No questions',
            'Families and providers can write to you from their settings.',
          ),
        Rows([
          for (final t in list)
            Pad(
              top: 14,
              bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${t.fromName}, ${When.ago(t.at, s.now)}',
                    style: T.small.copyWith(color: c.soft),
                  ),
                  gap(2),
                  Text(t.text, style: T.strong.copyWith(color: c.ink)),
                  if (t.reply.isNotEmpty)
                    Text(t.reply, style: T.body.copyWith(color: c.soft)),
                  if (t.open) ...[
                    gap(10),
                    Btn(
                      'Reply',
                      () {
                        final r = TextEditingController();
                        sheet(
                          context,
                          title: 'Reply to ${t.fromName}',
                          body: (ctx, set) => Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Input(r, label: 'Reply', lines: 3, focus: true),
                              gap(12),
                              Btn('Send reply', () {
                                if (r.text.trim().isEmpty) return;
                                s.answer(t, r.text);
                                Navigator.pop(ctx);
                              }),
                            ],
                          ),
                        );
                      },
                      small: true,
                      second: true,
                    ),
                  ],
                ],
              ),
            ),
        ]),
      ],
    );
  }
}

class ModeratePage extends StatelessWidget {
  const ModeratePage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    return Screen(
      home: '/o/overview',
      title: 'Reviews',
      lead:
          'Hide a review only if it names a patient, abuses someone or is not about the visit. A low score is not a reason.',
      children: [
        Rows([
          for (final r in s.reviews.take(60))
            Opacity(
              opacity: r.hidden ? .55 : 1,
              child: ReviewRow(
                r,
                trail: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'About ${s.provider(r.providerId)?.name}',
                        style: T.small.copyWith(color: context.c.faint),
                      ),
                    ),
                    Quiet(
                      r.hidden ? 'Show again' : 'Hide',
                      () => s.change(() => r.hidden = !r.hidden),
                    ),
                  ],
                ),
              ),
            ),
        ]),
      ],
    );
  }
}
