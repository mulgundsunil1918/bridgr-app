import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/models.dart';
import '../family/booking.dart';
import 'workday.dart';

class EarningsPage extends StatefulWidget {
  const EarningsPage({super.key});
  @override
  State<EarningsPage> createState() => _EarningsPageState();
}

class _EarningsPageState extends State<EarningsPage> {
  int? pick;

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, ids = desk(s);
    final parts = [for (final id in ids) s.weekly(id)];
    final weeks = [
      for (var i = 0; i < 8; i++)
        (parts.first[i].$1, parts.fold<int>(0, (a, p) => a + p[i].$2)),
    ];
    final i = pick ?? 7;
    final from = weeks[i].$1, to = addDays(from, 7);
    bool within(DateTime d) => !d.isBefore(from) && d.isBefore(to);
    final visits = [
      for (final id in ids) ...s.earned(id).where((b) => within(b.start)),
    ]..sort((a, b) => b.start.compareTo(a.start));
    final sales = [
      for (final id in ids) ...s.sold(id).where((o) => within(o.createdAt)),
    ];
    final gross =
        visits.fold<int>(0, (a, b) => a + b.total) +
        sales.fold<int>(0, (a, o) => a + o.total);
    final fee =
        visits.fold<int>(0, (a, b) => a + b.commission) +
        sales.fold<int>(0, (a, o) => a + o.commission);
    final cash = visits
        .where((b) => b.pay == PayWith.atVisit)
        .fold<int>(0, (a, b) => a + b.total);
    final eight = weeks.fold<int>(0, (a, w) => a + w.$2);
    return Screen(
      back: false,
      width: 820,
      title: tr('Earnings'),
      children: [
        Pad(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                i == 7 ? 'This week so far' : 'Week of ${When.date(from)}',
                style: T.body.copyWith(color: c.soft),
              ),
              Text(money(weeks[i].$2), style: T.display.copyWith(color: c.ink)),
              Text(
                '${money(eight)} in eight weeks',
                style: T.small.copyWith(color: c.soft),
              ),
            ],
          ),
        ),
        gap(20),
        Pad(child: WeekBars(weeks, i, (x) => setState(() => pick = x))),
        Section(
          'How it adds up',
          children: [
            Pad(
              child: Column(
                children: [
                  MoneyRow('Charged to families', gross),
                  MoneyRow('Bridgr’s share', fee, minus: true),
                  MoneyRow('You keep', gross - fee, strong: true),
                  if (cash > 0)
                    MoneyRow('Already collected by you', cash, minus: true),
                  if (cash > 0)
                    MoneyRow(
                      gross - fee - cash >= 0
                          ? 'To be paid to you on Monday'
                          : 'You owe Bridgr',
                      (gross - fee - cash).abs(),
                      strong: true,
                    ),
                ],
              ),
            ),
          ],
        ),
        Section(
          sales.isEmpty ? 'Visits' : 'Sales',
          children: [
            if (visits.isEmpty && sales.isEmpty)
              Pad(
                child: Text(
                  'Nothing this week.',
                  style: T.body.copyWith(color: c.soft),
                ),
              ),
            Rows([
              for (final b in visits.take(20))
                Item(
                  title: patient(s, b),
                  sub: '${b.what}, ${When.nearIn(b.start, s.now)}',
                  trail: Text(
                    money(b.net),
                    style: T.strong.copyWith(color: c.ink),
                  ),
                  onTap: () => context.push('/p/booking/${b.id}'),
                ),
              for (final o in sales)
                Item(
                  title: o.lines.map((l) => l.name).join(', '),
                  sub: When.near(o.createdAt, s.now),
                  trail: Text(
                    money(o.net),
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

/// One series, so no legend; the chosen week is dark and labelled.
class WeekBars extends StatelessWidget {
  const WeekBars(this.weeks, this.on, this.onPick, {super.key});
  final List<(DateTime, int)> weeks;
  final int on;
  final ValueChanged<int> onPick;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final top = weeks.map((w) => w.$2).fold(1, (a, b) => b > a ? b : a);
    return SizedBox(
      height: 180,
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
                    onTap: () => onPick(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          height: (v / top * 140).clamp(0, 140),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: i == on
                                ? c.action
                                : c.teal.withValues(alpha: .4),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                          ),
                        ),
                        Container(height: 2, color: c.line),
                        gap(6),
                        Text(
                          When.date(d),
                          maxLines: 1,
                          overflow: TextOverflow.fade,
                          softWrap: false,
                          textScaler: TextScaler.noScaling,
                          style: T.label.copyWith(
                            fontSize: 12,
                            color: i == on ? c.ink : c.faint,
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
  }
}
