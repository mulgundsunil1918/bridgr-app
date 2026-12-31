import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/content.dart';
import '../domain/models.dart';
import '../ops/onboard.dart';
import '../family/booking.dart';
import '../family/paper.dart';
import '../family/shared.dart';
import 'papers.dart';
import 'workday.dart';

class EarningsPage extends StatefulWidget {
  const EarningsPage({super.key});
  @override
  State<EarningsPage> createState() => _EarningsPageState();
}

class _EarningsPageState extends State<EarningsPage> {
  int? pick;
  var most = 20;

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, ids = desk(s);
    final parts = [for (final id in ids) s.weekly(id)];
    final weeks = [
      for (var i = 0; i < 8; i++)
        (parts.first[i].$1, parts.fold<int>(0, (a, p) => a + p[i].$2)),
    ];
    // Early in a week there is nothing to see yet, so the last week with
    // earnings opens first.
    final i =
        pick ??
        (weeks.any((w) => w.$2 > 0)
            ? weeks.lastIndexWhere((w) => w.$2 > 0)
            : 7);
    final from = weeks[i].$1, to = addDays(from, 7);
    bool within(DateTime d) => !d.isBefore(from) && d.isBefore(to);
    final visits = [
      for (final id in ids) ...s.earned(id).where((b) => within(b.start)),
    ]..sort((a, b) => b.start.compareTo(a.start));
    final sales = [
      for (final id in ids) ...s.sold(id).where((o) => within(o.createdAt)),
    ];
    final charged =
        visits.fold<int>(0, (a, b) => a + b.total) +
        sales.fold<int>(0, (a, o) => a + o.total);
    // What was refunded is not earned, and Bridgr takes no share of it.
    final back = visits.fold<int>(0, (a, b) => a + b.total - b.kept);
    final gross = charged - back;
    final fee =
        visits.fold<int>(0, (a, b) => a + b.commission) +
        sales.fold<int>(0, (a, o) => a + o.commission);
    final cash = visits
        .where((b) => b.pay == PayWith.atVisit)
        .fold<int>(0, (a, b) => a + b.kept);
    final shop = s.me.kind == ProviderKind.shop,
        lab = s.me.kind == ProviderKind.lab,
        clinic = s.me.kind == ProviderKind.clinic;
    final tone = needOf(s.me.specialty).tone;
    int month(DateTime m) {
      bool same(DateTime d) => d.year == m.year && d.month == m.month;
      return [
        for (final id in ids) ...[
          for (final b in s.earned(id))
            if (same(b.start)) b.net,
          for (final o in s.sold(id))
            if (same(o.createdAt)) o.net,
        ],
      ].fold(0, (a, b) => a + b);
    }

    final prior = DateTime(s.now.year, s.now.month - 1);
    final ahead = [
      for (final b in s.bookings)
        if (ids.contains(b.providerId) &&
            b.status == BookingStatus.confirmed &&
            b.end.isAfter(s.now))
          b.net,
      for (final o in s.orders)
        if (ids.contains(o.sellerId) &&
            o.status != OrderStatus.delivered &&
            o.status != OrderStatus.cancelled)
          o.net,
    ].fold<int>(0, (a, b) => a + b);
    final before = i == 0 ? null : weeks[i - 1].$2;
    return Screen(
      back: false,
      width: deskWidth,
      tone: tone,
      title: tr('Earnings'),
      lead: 'What you keep, after Bridgr’s share.',
      actions: [
        IconAct(
          Ph.filePdf,
          'Save a statement',
          () => _statement(context),
          round: true,
        ),
      ],
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Figures([
            Figure(money(month(s.now)), 'This month'),
            Figure(money(month(prior)), monthName(prior).split(' ').first),
            Figure(money(ahead), shop ? 'On the way' : 'Booked ahead'),
          ]),
        ),
        Cols(flex: 5, [
          Section(
            i == 7
                ? 'This week so far'
                : i == 6
                ? 'Last week'
                : 'Week of ${When.date(from)}',
            children: [
              Tile(
                pad: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      money(weeks[i].$2),
                      style: T.display.copyWith(color: c.ink),
                    ),
                    Text(
                      before == null
                          ? 'Tap a week to see it.'
                          : '${money(before)} the week before',
                      style: T.small.copyWith(color: c.soft),
                    ),
                    gap(16),
                    WeekBars(weeks, i, (x) => setState(() => pick = x)),
                  ],
                ),
              ),
            ],
          ),
          Side(
            Section(
              'How it adds up',
              children: [
                Tile(
                  pad: 16,
                  child: visits.isEmpty && sales.isEmpty
                      ? Text(
                          shop
                              ? 'Nothing sold that week.'
                              : lab
                              ? 'No tests finished that week.'
                              : 'No visits finished that week.',
                          style: T.body.copyWith(color: c.soft),
                        )
                      : Column(
                          children: [
                            MoneyRow('Charged to families', charged),
                            if (back > 0)
                              MoneyRow('Given back', back, minus: true),
                            MoneyRow('Bridgr’s share', fee, minus: true),
                            MoneyRow('You keep', gross - fee, strong: true),
                            if (cash > 0)
                              MoneyRow(
                                'Already paid to you',
                                cash,
                                minus: true,
                              ),
                            if (cash > 0)
                              MoneyRow(
                                gross - fee - cash >= 0
                                    ? 'Bridgr still owes you'
                                    : 'Goes on the monthly bill',
                                (gross - fee - cash).abs(),
                                strong: true,
                              ),
                          ],
                        ),
                ),
              ],
            ),
          ),
          if (clinic && visits.isNotEmpty)
            Side(
              Section(
                'By person',
                children: [
                  Rows([
                    for (final id in ids)
                      if (visits.where((b) => b.providerId == id).toList()
                          case final own when own.isNotEmpty)
                        Item(
                          lead: ProviderFace(s.provider(id)!, size: 48),
                          title: s.provider(id)!.name,
                          sub: count(own.length, 'visit'),
                          trail: Text(
                            money(own.fold(0, (a, b) => a + b.net)),
                            style: T.strong.copyWith(color: c.ink),
                          ),
                        ),
                  ], indent: 78),
                ],
              ),
            ),
          if (visits.isNotEmpty || sales.isNotEmpty)
            Section(
              shop
                  ? 'Orders that week'
                  : lab
                  ? 'Tests that week'
                  : 'Visits that week',
              children: [
                Rows([
                  for (final b in visits.take(most))
                    Item(
                      lead: BookedFace(b),
                      title: patient(s, b),
                      sub: '${b.what}, ${When.nearIn(b.start, s.now)}',
                      note: b.pay == PayWith.atVisit ? 'Paid to you' : null,
                      trail: Text(
                        money(b.net),
                        style: T.strong.copyWith(color: c.ink),
                      ),
                      onTap: () => context.push('/p/booking/${b.id}'),
                    ),
                  for (final o in sales.take(most))
                    Item(
                      lead: const Glyph(Ph.package),
                      title: o.lines.map((l) => l.name).join(', '),
                      sub: When.near(o.createdAt, s.now),
                      trail: Text(
                        money(o.net),
                        style: T.strong.copyWith(color: c.ink),
                      ),
                      onTap: () => context.push('/p/order/${o.id}'),
                    ),
                ], indent: 78),
                if (math.max(visits.length, sales.length) > most)
                  Center(
                    child: Quiet('Show more', () => setState(() => most += 20)),
                  ),
              ],
            ),
          if (s.bills.any((b) => b.providerId == s.providerId))
            const Side(BillRows()),
        ]),
      ],
    );
  }

  /// Everything earned in the eight weeks shown, for an accountant.
  Future<void> _statement(BuildContext context) {
    final s = context.act, ids = desk(s);
    final from = s.weekly(ids.first).first.$1;
    final rows = [
      for (final id in ids) ...[
        for (final b in s.earned(id))
          if (!b.start.isBefore(from)) (b.start, b.what, b.kept, b.commission),
        for (final o in s.sold(id))
          if (!o.createdAt.isBefore(from))
            (
              o.createdAt,
              o.lines.map((l) => l.name).join(', '),
              o.total,
              o.commission,
            ),
      ],
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    int sum(int Function((DateTime, String, int, int)) f) =>
        rows.fold(0, (a, r) => a + f(r));
    final lines = [
      for (final r in rows)
        (
          '${When.date(r.$1)}  ${r.$2}',
          '${money(r.$3)}, you keep ${money(r.$3 - r.$4)}',
        ),
    ];
    return savePages(context, 'Bridgr statement ${When.full(s.now)}', [
      [
        PaperHead(
          'Statement of earnings',
          '${s.me.name}, ${When.full(from)} to ${When.full(s.now)}',
        ),
        PaperPart('In all', [
          ('Charged to families', money(sum((r) => r.$3))),
          ('Bridgr’s share', money(sum((r) => r.$4))),
          ('You keep', money(sum((r) => r.$3 - r.$4))),
        ]),
        PaperPart('One by one', lines.take(20).toList()),
      ],
      for (var i = 20; i < lines.length; i += 28)
        [PaperPart('One by one', lines.skip(i).take(28).toList())],
    ]);
  }
}

/// One series, so no legend; the chosen week is dark and named above.
class WeekBars extends StatelessWidget {
  const WeekBars(this.weeks, this.on, this.onPick, {super.key});
  final List<(DateTime, int)> weeks;
  final int on;
  final ValueChanged<int> onPick;
  @override
  Widget build(BuildContext context) {
    final c = context.c, tone = c.tone(Wearing.of(context));
    final top = weeks.map((w) => w.$2).fold(1, (a, b) => b > a ? b : a);
    return LayoutBuilder(
      builder: (_, box) {
        // The month goes under the day when they do not fit side by side.
        final narrow = box.maxWidth / weeks.length < 52;
        return SizedBox(
          height: narrow ? 188 : 172,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, (d, v)) in weeks.indexed)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == on,
                    label: 'Week of ${When.date(d)}, ${money(v)}',
                    excludeSemantics: true,
                    child: Tooltip(
                      message: '${When.date(d)}: ${money(v)}',
                      child: InkWell(
                        borderRadius: R.all,
                        onTap: () => onPick(i),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              height: v == 0
                                  ? 0
                                  : (v / top * 130).clamp(4, 130),
                              constraints: const BoxConstraints(maxWidth: 48),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              decoration: BoxDecoration(
                                color: i == on ? c.action : tone.bold,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(R.sm),
                                ),
                              ),
                            ),
                            Container(height: 1, color: c.line),
                            gap(8),
                            Text(
                              narrow
                                  ? When.date(d).replaceFirst(' ', '\n')
                                  : When.date(d),
                              textAlign: TextAlign.center,
                              textScaler: TextScaler.noScaling,
                              style: T.label.copyWith(
                                fontSize: T.least,
                                height: 1.3,
                                color: i == on ? c.ink : c.soft,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
