import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../app/photo.dart';
import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/content.dart';
import '../domain/desk.dart';
import '../domain/team.dart';
import '../family/shared.dart';
import '../ops/onboard.dart' show monthName;
import '../ops/payments.dart' show BillFacts, billLines, billPdf;

/// Photos of certificates, so the Bridgr team can check a provider.
class PapersPage extends StatelessWidget {
  const PapersPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, me = s.me;
    return Screen(
      home: '/p/practice',
      width: 640,
      tone: ToneName.care,
      doodles: const [Dood.star, Dood.plane],
      title: 'Papers',
      lead: 'Only the Bridgr team sees these. Families never do.',
      children: [
        for (final kind in papersOf(me))
          Builder(
            builder: (_) {
              final x = s.papers
                  .where((p) => p.providerId == me.id && p.kind == kind)
                  .firstOrNull;
              Future<void> add() async {
                final image = await pickPhoto(context, paper: true);
                if (image == null || !context.mounted) return;
                final s = context.act;
                s.change(() {
                  s.papers.removeWhere((p) => p.id == x?.id);
                  s.papers.add(Paper(s.newId('w'), me.id, kind, image, s.now));
                });
              }

              return Tile(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            kind,
                            style: T.strong.copyWith(color: c.ink),
                          ),
                        ),
                        if (x == null)
                          Btn(
                            'Add',
                            add,
                            small: true,
                            wide: false,
                            icon: Ph.camera,
                          ),
                      ],
                    ),
                    if (x == null)
                      Text(switch (kind) {
                        'Clinic, lab or shop licence' =>
                          'If you run a place of your own',
                        'Police verification certificate' =>
                          'From your police station or your state’s police website, not older than a year',
                        'Childcare training certificate' =>
                          'For example from the Domestic Workers’ Sector Skill Council, or another recognised course',
                        'Letters from two families' =>
                          'Both letters in one photo, with their phone numbers. We call them',
                        'Photo identity' =>
                          'Council card, PAN card or driving licence. Cover your Aadhaar number if you use that',
                        _ => 'All four corners in the photo, easy to read',
                      }, style: T.small.copyWith(color: c.soft))
                    else ...[
                      gap(8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(R.md),
                        child: Image.memory(
                          base64Decode(x.image),
                          height: 170,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          gaplessPlayback: true,
                          semanticLabel: kind,
                          errorBuilder: (_, _, _) => Text(
                            'This photo does not open. Add it again.',
                            style: T.small.copyWith(color: c.danger),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Sent ${When.nearIn(x.at, s.now)}',
                              style: T.small.copyWith(color: c.soft),
                            ),
                          ),
                          Quiet('Replace', add),
                          Quiet(
                            'Remove',
                            () => context.act.change(
                              () => context.act.papers.removeWhere(
                                (p) => p.id == x.id,
                              ),
                            ),
                            danger: true,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}

/// One month's bill, from the provider's side.
class BillPage extends StatelessWidget {
  const BillPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, b = s.bill(id);
    if (b == null || b.providerId != s.providerId) {
      return const Missing(home: '/p/earnings');
    }
    final lines = billLines(s, b), upi = s.config.upi;
    return Screen(
      home: '/p/earnings',
      tone: ToneName.plain,
      doodles: const [Dood.star],
      title: 'Bill for ${monthName(b.month)}',
      lead: b.state == BillState.due && b.owes > 0
          ? 'Pay by ${When.full(b.due)}'
          : billTag(b).$1,
      actions: [
        IconAct(
          Ph.filePdf,
          'Save as PDF',
          () => billPdf(context, s, b),
          round: true,
        ),
      ],
      children: [
        BillFacts(b, mine: true),
        if (b.state == BillState.said)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Note(
              'You told us you paid, with reference ${b.ref}. We are checking our bank.',
            ),
          ),
        if (b.state == BillState.paid && b.paidOn != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Note(
              'Settled on ${When.full(b.paidOn!)}${b.ref.isEmpty ? '' : ', reference ${b.ref}'}.',
              icon: Ph.sealCheck,
            ),
          ),
        if (b.state == BillState.due && b.owes > 0)
          Pad(
            top: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (upi.isNotEmpty) ...[
                  Text(
                    'Pay from any UPI app to',
                    style: T.small.copyWith(color: c.soft),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: SelectableText(
                          upi,
                          style: T.head.copyWith(color: c.ink),
                        ),
                      ),
                      IconAct(Ph.copy, 'Copy the UPI ID', () {
                        Clipboard.setData(ClipboardData(text: upi));
                        say(context, 'Copied');
                      }),
                    ],
                  ),
                  gap(8),
                ] else ...[
                  Text(
                    'Write to Ask Bridgr for where to send it.',
                    style: T.small.copyWith(color: c.soft),
                  ),
                  gap(8),
                ],
                Btn('I have paid', () => _paid(context)),
              ],
            ),
          ),
        Section(
          'What it is for',
          children: [
            if (lines.isEmpty)
              Pad(
                child: Text(
                  'Nothing to show for this month.',
                  style: T.body.copyWith(color: c.soft),
                ),
              ),
            Rows([
              for (final (at, what, total, share) in lines)
                Item(
                  title: what,
                  sub: '${When.date(at)}, ${money(total)}',
                  trail: Text(
                    money(share),
                    style: T.strong.copyWith(color: c.ink),
                  ),
                ),
            ]),
          ],
        ),
        gap(8),
        Pad(
          child: Text(
            'Something looks wrong? Write to Ask Bridgr before you pay.',
            style: T.small.copyWith(color: c.faint),
          ),
        ),
      ],
    );
  }

  void _paid(BuildContext context) {
    final ref = TextEditingController();
    sheet(
      context,
      title: 'I have paid',
      body: (ctx, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Labelled(
            'UPI or bank reference',
            Input(
              ref,
              label: 'Reference',
              hint: '12 numbers from your UPI app',
              focus: true,
              max: 40,
              onChanged: (_) => set(() {}),
            ),
            help: 'So we can find your payment.',
          ),
          Btn(
            'Send',
            ref.text.trim().length < 4
                ? null
                : () {
                    final s = context.act, b = s.bill(id);
                    if (b != null) s.sayBillPaid(b, ref.text);
                    Navigator.pop(ctx);
                  },
          ),
        ],
      ),
    );
  }
}

(String, ToneName) billTag(Bill b) => switch (b.state) {
  BillState.due when b.owes < 0 => ('Bridgr pays you', ToneName.care),
  BillState.due when b.owes == 0 => ('Nothing to pay', ToneName.plain),
  BillState.due => ('To pay', ToneName.alert),
  BillState.said => ('Being checked', ToneName.plain),
  BillState.paid => ('Settled', ToneName.plain),
  BillState.waived => ('Nothing to pay', ToneName.plain),
};

/// The provider's monthly bills, newest first.
class BillRows extends StatelessWidget {
  const BillRows({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final list = s.bills.where((b) => b.providerId == s.providerId).toList()
      ..sort((a, b) => b.month.compareTo(a.month));
    if (list.isEmpty) return const SizedBox.shrink();
    return Section(
      'Monthly bills',
      children: [
        Rows([
          for (final b in list)
            Item(
              title: monthName(b.month),
              sub: billTag(b).$1,
              note: b.state == BillState.due && b.owes > 0
                  ? 'By ${When.full(b.due)}'
                  : null,
              trail: Text(
                money(b.owes.abs()),
                style: T.strong.copyWith(color: c.ink),
              ),
              go: true,
              onTap: () => context.push('/p/bill/${b.id}'),
            ),
        ]),
      ],
    );
  }
}
