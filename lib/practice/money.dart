import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/models.dart';
import '../family/booking.dart';
import '../family/paper.dart';
import 'papers.dart';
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
      tone: ToneName.plain,
      doodles: const [Dood.star],
      title: tr('Earnings'),
      actions: [
        IconAct(
          Ph.filePdf,
          'Save a statement',
          () => _statement(context),
          round: true,
        ),
      ],
      top: Builder(
        builder: (context) {
          final c = context.c;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Pad(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      i == 7
                          ? 'This week so far'
                          : 'Week of ${When.date(from)}',
                      style: T.body.copyWith(color: c.ink),
                    ),
                    Text(
                      money(weeks[i].$2),
                      style: T.display.copyWith(color: c.ink),
                    ),
                    Text(
                      '${money(eight)} in eight weeks',
                      style: T.small.copyWith(color: c.ink),
                    ),
                  ],
                ),
              ),
              gap(16),
              Pad(
                bottom: 16,
                child: WeekBars(
                  weeks,
                  i,
                  (x) => setState(() => pick = x),
                  bold: true,
                ),
              ),
            ],
          );
        },
      ),
      children: [
        Section(
          'How it adds up',
          top: 4,
          children: [
            Tile(
              child: Column(
                children: [
                  if (gross > 0)
                    ExcludeSemantics(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              flex: gross - fee,
                              child: Container(
                                height: 16,
                                decoration: BoxDecoration(
                                  color: c.plain.mark,
                                  borderRadius: const BorderRadius.horizontal(
                                    left: Radius.circular(R.sm),
                                    right: Radius.circular(3),
                                  ),
                                ),
                              ),
                            ),
                            if (fee > 0) ...[
                              gap(2),
                              Expanded(
                                flex: fee,
                                child: Container(
                                  height: 16,
                                  decoration: BoxDecoration(
                                    color: c.plain.bold,
                                    borderRadius: const BorderRadius.horizontal(
                                      left: Radius.circular(3),
                                      right: Radius.circular(R.sm),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  MoneyRow('Charged to families', gross),
                  MoneyRow('Bridgr’s share', fee, minus: true),
                  MoneyRow('You keep', gross - fee, strong: true),
                  if (cash > 0)
                    MoneyRow('Already paid to you', cash, minus: true),
                  if (cash > 0)
                    MoneyRow(
                      gross - fee - cash >= 0
                          ? 'Bridgr still owes you'
                          : 'Goes on this month’s bill',
                      (gross - fee - cash).abs(),
                      strong: true,
                    ),
                ],
              ),
            ),
          ],
        ),
        Section(
          s.me.kind == ProviderKind.shop
              ? 'Orders'
              : (s.me.kind == ProviderKind.lab ? 'Tests' : 'Visits'),
          children: [
            if (visits.isEmpty && sales.isEmpty)
              Pad(
                child: Text(
                  s.me.kind == ProviderKind.shop
                      ? 'Nothing sold this week.'
                      : (s.me.kind == ProviderKind.lab
                            ? 'No tests finished this week.'
                            : 'No visits finished this week.'),
                  style: T.body.copyWith(color: c.soft),
                ),
              ),
            Rows([
              for (final b in visits.take(20))
                Item(
                  lead: BookedFace(b),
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
        const BillRows(),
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

/// One series, so no legend; the chosen week is dark and labelled.
class WeekBars extends StatelessWidget {
  const WeekBars(
    this.weeks,
    this.on,
    this.onPick, {
    super.key,
    this.bold = false,
  });

  /// Standing on a full colour.
  final bool bold;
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
                                ? (bold ? c.ink : c.action)
                                : (bold
                                      ? c.surface.withValues(alpha: .75)
                                      : c.plain.mark.withValues(alpha: .4)),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(R.sm),
                            ),
                          ),
                        ),
                        Container(
                          height: 2,
                          color: bold ? c.ink.withValues(alpha: .3) : c.line,
                        ),
                        gap(8),
                        Text(
                          When.date(d),
                          maxLines: 1,
                          overflow: TextOverflow.fade,
                          softWrap: false,
                          textScaler: TextScaler.noScaling,
                          style: T.label.copyWith(
                            fontSize: T.least,
                            color: i == on || bold ? c.ink : c.faint,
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
