import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/desk.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import '../domain/team.dart';
import '../family/booking.dart';
import '../family/paper.dart';
import '../family/shared.dart';
import 'onboard.dart';
import 'parts.dart';

class PaymentsPage extends StatefulWidget {
  const PaymentsPage({super.key, this.bills = false});
  final bool bills;
  @override
  State<PaymentsPage> createState() => _PaymentsPageState();
}

class _PaymentsPageState extends State<PaymentsPage> {
  late bool bills = widget.bills;
  DateTime? month;
  BillState? st;

  @override
  Widget build(BuildContext context) {
    final s = context.store;
    return Screen(
      back: false,
      width: deskWidth,
      tone: ToneName.plain,
      title: 'Payments',
      lead:
          'Families pay providers directly. You agree refunds, and bill providers for Bridgr’s share.',
      children: [
        PickRow([
          Pick(
            'Refunds ${s.refundsDue.length + _asked(s).length}',
            !bills,
            () => setState(() => bills = false),
          ),
          Pick(
            'Monthly bills ${s.bills.where((b) => b.state == BillState.due || b.state == BillState.said).length}',
            bills,
            () => setState(() => bills = true),
          ),
        ]),
        gap(12),
        if (bills) ..._bills(context, s) else ..._refunds(context, s),
      ],
    );
  }

  static List<Report> _asked(Store s) =>
      s.reports.where((r) => r.open && r.area == Area.money).toList();

  List<Widget> _refunds(BuildContext context, Store s) {
    final asked = _asked(s), due = s.refundsDue;
    final back =
        s.bookings
            .where((b) => b.refunded && daysBetween(b.start, s.now) < 90)
            .toList()
          ..sort((a, b) => b.start.compareTo(a.start));
    int sum(List<Booking> l) => l.fold(0, (a, b) => a + b.refund);
    return [
      Figures([
        Figure('${asked.length}', 'asked for'),
        Figure(money(sum(due)), 'to be sent'),
        Figure(money(sum(back)), 'settled, 90 days'),
      ]),
      Cols([
        Section(
          'Asked for',
          children: [
            if (asked.isEmpty)
              Pad(
                child: Text(
                  'No family is waiting for an answer.',
                  style: T.body.copyWith(color: context.c.soft),
                ),
              )
            else
              Rows([
                for (final r in asked)
                  Item(
                    lead: const Glyph(Ph.chatText, size: 44),
                    title: r.why,
                    sub: '${r.fromName}, about ${r.aboutName}',
                    note: When.ago(r.at, s.now),
                    go: true,
                    onTap: () => context.push('/o/report/${r.id}'),
                  ),
              ], indent: 74),
          ],
        ),
        Side(
          Section(
            'Agreed, not sent yet',
            children: [
              if (due.isEmpty)
                Pad(
                  child: Text(
                    'Every refund has been sent.',
                    style: T.body.copyWith(color: context.c.soft),
                  ),
                )
              else
                Rows([
                  for (final b in due)
                    Item(
                      lead: DateBlock(b.start),
                      title:
                          '${money(b.refund)} to ${s.familyName(b.familyId)}',
                      sub: 'From ${s.provider(b.providerId)?.name ?? ''}',
                      note: b.what,
                      go: true,
                      onTap: () => context.push('/o/booking/${b.id}'),
                    ),
                ], indent: 84),
            ],
          ),
        ),
        if (back.isNotEmpty)
          Section(
            'Settled',
            children: [
              Rows([
                for (final b in back.take(12))
                  Item(
                    lead: DateBlock(b.start),
                    title: '${money(b.refund)} to ${s.familyName(b.familyId)}',
                    sub: 'From ${s.provider(b.providerId)?.name ?? ''}',
                    onTap: () => context.push('/o/booking/${b.id}'),
                  ),
              ], indent: 84),
            ],
          ),
      ]),
      gap(16),
      const Note(
        'To agree a refund nobody asked for, open the appointment and choose “Agree a refund”.',
        icon: Ph.info,
      ),
    ];
  }

  List<Widget> _bills(BuildContext context, Store s) {
    final months = {
      for (var i = 1; i < 7; i++) DateTime(s.now.year, s.now.month - i),
    }.toList();
    final on = month ?? months.first;
    final all =
        s.bills
            .where((b) => b.month.year == on.year && b.month.month == on.month)
            .toList()
          ..sort((a, b) => b.owes.abs().compareTo(a.owes.abs()));
    final list = [
      for (final b in all)
        if (st == null || b.state == st) b,
    ];
    final ready = s.can(Area.money) ? s.billsToMake(on) : const <Bill>[];
    int sum(Iterable<Bill> l) => l.fold(0, (a, b) => a + b.owes);
    return [
      ListHead(
        filters: [
          DropPick('Month', on, {
            for (final m in months) m: monthName(m),
          }, (m) => setState(() => (month = m, st = null))),
        ],
      ),
      Figures([
        Figure(money(sum(all.where((b) => b.owes > 0))), 'billed'),
        Figure(
          money(sum(all.where((b) => b.owes > 0 && b.state == BillState.paid))),
          'settled',
        ),
        Figure(
          money(
            sum(
              all.where(
                (b) =>
                    b.owes > 0 &&
                    (b.state == BillState.due || b.state == BillState.said),
              ),
            ),
          ),
          'still to come',
        ),
      ]),
      if (ready.isNotEmpty)
        Pad(
          top: 16,
          child: Btn(
            'Make ${count(ready.length, 'bill')} for ${monthName(on)}',
            () async {
              final s = context.act;
              if (await confirm(
                context,
                title: 'Make ${count(ready.length, 'bill')}?',
                text:
                    'They come to ${money(sum(ready))}. Each provider is told, and the date to pay is the 10th.',
                yes: 'Make them',
              )) {
                s.makeBills(on);
              }
            },
            icon: Ph.receipt,
          ),
        ),
      gap(16),
      if (all.isNotEmpty) ...[
        PickRow([
          Pick(
            'All ${all.length}',
            st == null,
            () => setState(() => st = null),
          ),
          for (final x in BillState.values)
            if (all.where((b) => b.state == x).length case final n when n > 0)
              Pick('${x.label} $n', st == x, () => setState(() => st = x)),
        ]),
        gap(8),
        Rows([
          for (final b in list)
            Item(
              lead: s.provider(b.providerId) == null
                  ? const Glyph(Ph.receipt, size: 44)
                  : ProviderFace(s.provider(b.providerId)!, size: 44),
              title: s.provider(b.providerId)?.name ?? 'Provider',
              sub:
                  '${b.owes < 0 ? 'Bridgr pays ' : ''}${money(b.owes.abs())} on ${money(b.sales)} earned',
              note: b.ref.isEmpty ? null : 'Reference ${b.ref}',
              flag: b.lateAt(s.now) ? 'Late' : null,
              trail: Tag(b.state.label),
              onTap: () => context.push('/o/bill/${b.id}'),
            ),
        ], indent: 74),
        Pad(
          top: 8,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Quiet(
              'Copy this month for a spreadsheet',
              () => copyTable(
                context,
                const [
                  'Provider',
                  'City',
                  'Month',
                  'Earned',
                  'Bridgr share',
                  'Paid through Bridgr',
                  'To pay',
                  'State',
                  'Reference',
                ],
                [
                  for (final b in list)
                    [
                      s.provider(b.providerId)?.name ?? '',
                      s.provider(b.providerId)?.city ?? '',
                      monthName(b.month),
                      b.sales,
                      b.fee,
                      b.held,
                      b.owes,
                      b.state.label,
                      b.ref,
                    ],
                ],
              ),
            ),
          ),
        ),
      ] else if (ready.isEmpty)
        const Blank(
          'No bills for this month',
          'Bills are made from completed visits and delivered orders.',
        ),
    ];
  }
}

/// What the payments team can do about one booking's refund.
class RefundActions extends StatelessWidget {
  const RefundActions(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final s = context.store, b = s.booking(id);
    if (b == null) return const SizedBox.shrink();
    if (b.owed) {
      return Pad(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Btn('Remind the provider', () {
              final x = context.act.booking(id);
              if (x != null) context.act.remindRefund(x);
              say(context, 'Reminder sent');
            }, icon: Ph.bell),
            gap(8),
            Btn(
              'It has reached the family',
              () => writeSheet(
                context,
                title: 'Settle this refund',
                label: 'How do you know?',
                help: 'For example the UPI reference, or who confirmed it.',
                yes: 'Mark as settled',
                done: (t) {
                  final x = context.act.booking(id);
                  if (x != null) context.act.settleRefund(x, t);
                },
              ),
              second: true,
            ),
            gap(4),
            Quiet(
              'Withdraw the refund',
              () => writeSheet(
                context,
                title: 'Withdraw this refund?',
                label: 'Reason, sent to both sides',
                yes: 'Withdraw it',
                danger: true,
                done: (t) {
                  final x = context.act.booking(id);
                  if (x != null) context.act.dropRefund(x, t);
                },
              ),
              danger: true,
            ),
          ],
        ),
      );
    }
    if (!s.canRefund(b)) return const SizedBox.shrink();
    return Pad(
      child: Btn(
        'Agree a refund',
        () => refundSheet(context, id),
        second: true,
        icon: Ph.arrowUUpLeft,
      ),
    );
  }
}

Future<void> refundSheet(
  BuildContext context,
  String id, {
  void Function(int)? after,
}) {
  final s = context.act, b = s.booking(id)!;
  final amount = TextEditingController(text: '${b.total}'),
      why = TextEditingController();
  return sheet(
    context,
    title: 'Agree a refund',
    body: (ctx, set) {
      final n = int.tryParse(amount.text) ?? 0;
      final ok = n > 0 && n <= b.total && why.text.trim().isNotEmpty;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${s.familyName(b.familyId)} paid ${money(b.total)} to ${s.provider(b.providerId)?.name}. The provider sends the money back.',
            style: T.body.copyWith(color: ctx.c.soft),
          ),
          gap(16),
          Labelled(
            'How much goes back',
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    for (final (part, t) in const [
                      (1.0, 'All of it'),
                      (.5, 'Half'),
                      (.25, 'A quarter'),
                    ])
                      Pick(
                        t,
                        n == (b.total * part).round(),
                        () => set(
                          () => amount.text = '${(b.total * part).round()}',
                        ),
                      ),
                  ],
                ),
                gap(8),
                Input(
                  amount,
                  label: 'Amount',
                  prefix: '₹ ',
                  type: TextInputType.number,
                  max: 7,
                  error: n > b.total ? 'More than was paid' : null,
                  onChanged: (_) => set(() {}),
                ),
              ],
            ),
          ),
          Labelled(
            'Reason, sent to both sides',
            Input(
              why,
              label: 'Reason',
              lines: 2,
              max: 300,
              onChanged: (_) => set(() {}),
            ),
          ),
          Btn(
            ok ? 'Agree to ${money(n)}' : 'Agree',
            ok
                ? () {
                    Navigator.pop(ctx);
                    final x = s.booking(id);
                    if (x != null) s.approveRefund(x, n, why.text.trim());
                    after?.call(n);
                    say(context, 'Agreed. Both sides are told.');
                  }
                : null,
          ),
        ],
      );
    },
  );
}

/// The visits and orders behind one bill.
List<(DateTime, String, int, int)> billLines(Store s, Bill b) {
  bool within(DateTime d) => d.year == b.month.year && d.month == b.month.month;
  return [
    for (final x in s.earned(b.providerId))
      if (within(x.start)) (x.start, x.what, x.kept, x.commission),
    for (final x in s.sold(b.providerId))
      if (within(x.createdAt))
        (
          x.createdAt,
          x.lines.map((l) => l.name).join(', '),
          x.total,
          x.commission,
        ),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
}

Future<void> billPdf(BuildContext context, Store s, Bill b) {
  final lines = billLines(s, b), p = s.provider(b.providerId);
  (String, String) row((DateTime, String, int, int) x) =>
      ('${When.date(x.$1)}  ${x.$2}', '${money(x.$3)}, share ${money(x.$4)}');
  return savePages(
    context,
    'Bridgr bill ${p?.name ?? ''} ${monthName(b.month)}',
    [
      [
        PaperHead('Bill for ${monthName(b.month)}', p?.name ?? ''),
        PaperPart('Summary', [
          ('Earned through Bridgr', money(b.sales)),
          ('Bridgr’s share', money(b.fee)),
          if (b.held != 0) ('Already with Bridgr', money(b.held)),
          (
            b.owes >= 0 ? 'To pay to Bridgr' : 'Bridgr pays you',
            money(b.owes.abs()),
          ),
          ('Pay by', When.full(b.due)),
          if (s.config.upi.isNotEmpty) ('Pay to', s.config.upi),
          ('Bill number', b.id.toUpperCase()),
          ('State', b.state.label),
        ]),
        PaperPart('Visits and orders', [
          for (final x in lines.take(14)) row(x),
        ]),
      ],
      for (var i = 14; i < lines.length; i += 26)
        [
          PaperPart('Visits and orders', [
            for (final x in lines.skip(i).take(26)) row(x),
          ]),
        ],
    ],
  );
}

class BillFacts extends StatelessWidget {
  const BillFacts(this.b, {super.key, this.mine = false});
  final Bill b;

  /// The provider is reading it.
  final bool mine;
  @override
  Widget build(BuildContext context) => Tile(
    child: Column(
      children: [
        MoneyRow('Earned through Bridgr', b.sales),
        MoneyRow('Bridgr’s share', b.fee),
        if (b.held != 0) MoneyRow('Already with Bridgr', b.held, minus: true),
        MoneyRow(
          b.owes >= 0
              ? 'To pay to Bridgr'
              : (mine ? 'Bridgr pays you' : 'Bridgr pays the provider'),
          b.owes.abs(),
          strong: true,
        ),
      ],
    ),
  );
}

class BillDeskPage extends StatelessWidget {
  const BillDeskPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, b = s.bill(id);
    if (b == null) return const Missing(home: '/o/money');
    final p = s.provider(b.providerId), lines = billLines(s, b);
    final open = b.state == BillState.due || b.state == BillState.said;
    return Screen(
      home: '/o/money',
      width: deskWidth,
      tone: ToneName.plain,
      title: p?.name ?? 'Bill',
      lead: 'Bill for ${monthName(b.month)}',
      actions: [
        IconAct(Ph.filePdf, 'Save as PDF', () => billPdf(context, s, b)),
      ],
      children: [
        Pad(
          bottom: 8,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Tag(b.state.label),
              if (b.lateAt(s.now))
                Tag.late(dueText(b.due, s.now))
              else if (open)
                Tag(dueText(b.due, s.now)),
            ],
          ),
        ),
        Cols([
          Side(
            Section(
              'The bill',
              top: 12,
              children: [
                BillFacts(b),
                if (b.ref.isNotEmpty) ...[
                  gap(8),
                  Rows([
                    Item(
                      lead: const Glyph(Ph.receipt),
                      title: 'Reference ${b.ref}',
                      sub: b.state == BillState.said
                          ? 'Look for it in your bank or UPI app'
                          : (b.paidOn == null
                                ? null
                                : 'Settled ${When.full(b.paidOn!)}'),
                    ),
                  ], indent: 66),
                ],
                if (s.can(Area.money))
                  Pad(
                    top: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (open) ...[
                          Btn(
                            b.owes < 0
                                ? 'We have sent it'
                                : 'The money arrived',
                            () => writeSheet(
                              context,
                              title: 'Settle this bill',
                              label: 'Reference',
                              yes: 'Mark as settled',
                              start: b.ref,
                              done: (t) => _set(context, BillState.paid, t),
                            ),
                            icon: Ph.check,
                          ),
                          gap(8),
                          if (b.owes < 0)
                            const SizedBox.shrink()
                          else if (b.state == BillState.said)
                            Btn(
                              'I cannot find it',
                              () => _set(context, BillState.due),
                              second: true,
                            )
                          else
                            Btn(
                              'Remind them',
                              () {
                                final x = context.act.bill(id);
                                if (x != null) context.act.remindBill(x);
                                say(context, 'Reminder sent');
                              },
                              second: true,
                              icon: Ph.bell,
                            ),
                          gap(4),
                          if (b.owes > 0)
                            Quiet('Waive this bill', () async {
                              if (await confirm(
                                    context,
                                    title: 'Waive ${money(b.owes)}?',
                                    text:
                                        '${p?.name ?? 'The provider'} does not have to pay it.',
                                    yes: 'Waive it',
                                    danger: true,
                                  ) &&
                                  context.mounted) {
                                _set(context, BillState.waived);
                              }
                            }, danger: true),
                        ] else
                          Quiet(
                            'Open it again',
                            () => _set(context, BillState.due),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Section(
            'What it is for',
            top: 12,
            children: [
              if (lines.isEmpty)
                Pad(
                  child: Text(
                    'These visits are older than the list kept here.',
                    style: T.body.copyWith(color: c.soft),
                  ),
                )
              else
                Rows([
                  for (final (d, what, sum, fee) in lines)
                    Item(
                      title: what,
                      sub: When.full(d),
                      trail: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            money(sum),
                            style: T.strong.copyWith(color: c.ink),
                          ),
                          Text(
                            'share ${money(fee)}',
                            style: T.small.copyWith(color: c.soft),
                          ),
                        ],
                      ),
                    ),
                ]),
            ],
          ),
          Side(
            CaseCard(
              Area.money,
              id,
              title: 'Bill: ${p?.name}, ${monthName(b.month)}',
              route: '/o/bill/$id',
            ),
          ),
        ]),
      ],
    );
  }

  void _set(BuildContext context, BillState to, [String ref = '']) {
    final x = context.act.bill(id);
    if (x != null) context.act.setBill(x, to, ref);
  }
}

class RatesPage extends StatelessWidget {
  const RatesPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, mine = s.can(Area.money);
    const what = {
      'visit': ('Clinic and video visits', 'On completed visits'),
      'home': ('Home visits and care', 'On completed visits at home'),
      'test': ('Lab tests', 'On completed tests'),
      'shop': ('Shop', 'On items, not delivery'),
    };
    return Screen(
      back: false,
      width: deskWidth,
      tone: ToneName.plain,
      title: 'Rates',
      lead:
          'What Bridgr keeps from each sale. A change applies to new bookings and orders only.',
      children: [
        Cols([
          Rows([
            for (final e in what.entries)
              Item(
                title: e.value.$1,
                sub: '${e.value.$2}. ₹${s.rates[e.key]} of every ₹100',
                trail: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (mine)
                      IconAct(
                        Ph.minus,
                        'Lower ${e.value.$1}',
                        s.rates[e.key]! <= 0
                            ? null
                            : () => context.act.setRate(
                                e.key,
                                s.rates[e.key]! - 1,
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
                    if (mine)
                      IconAct(
                        Ph.plus,
                        'Raise ${e.value.$1}',
                        s.rates[e.key]! >= 30
                            ? null
                            : () => context.act.setRate(
                                e.key,
                                s.rates[e.key]! + 1,
                              ),
                      ),
                  ],
                ),
              ),
          ]),
          if (!twoCols(context)) gap(16),
          const Side(
            Note(
              'Never pay or charge for a doctor-to-doctor referral. Medical council rules do not allow it, and Bridgr referrals are always free.',
              icon: Ph.scales,
            ),
          ),
        ]),
      ],
    );
  }
}
