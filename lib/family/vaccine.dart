import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../design/kit.dart';
import '../domain/lessons.dart';
import '../domain/vaccines.dart';
import 'learn.dart';
import 'shared.dart';

/// Every vaccine, each with its own page.
class VaccineListPage extends StatelessWidget {
  const VaccineListPage({super.key});
  @override
  Widget build(BuildContext context) {
    Widget rows(Iterable<VaccineInfo> l) =>
        Rows([for (final v in l) VaccineRow(v)], indent: 78);
    const some = {'je', 'mcv', 'ppsv', 'cholera', 'rabies', 'yellow', 'rsv'};
    return Screen(
      home: '/f/learn',
      width: 640,
      tone: ToneName.child,
      doodles: const [Dood.star],
      title: 'About each vaccine',
      lead:
          'Why it is given, what to expect after it, how it goes in, and what it costs.',
      children: [
        rows(vaccineInfo.where((v) => !some.contains(v.id))),
        Section(
          'Only for some people',
          children: [rows(vaccineInfo.where((v) => some.contains(v.id)))],
        ),
        gap(12),
        const PricesCard(),
        gap(10),
        const FeverCard(),
      ],
    );
  }
}

class VaccineRow extends StatelessWidget {
  const VaccineRow(this.v, {super.key});
  final VaccineInfo v;
  @override
  Widget build(BuildContext context) => Item(
    lead: Glyph(
      v.way == Way.mouth ? Ph.drop : Ph.syringe,
      tone: ToneName.child,
    ),
    title: v.name,
    sub: v.way.label,
    go: true,
    onTap: () => context.push('/f/vaccine/${v.id}'),
  );
}

/// The way in to the fever dose, shown wherever fever is mentioned.
class FeverCard extends StatelessWidget {
  const FeverCard({super.key});
  @override
  Widget build(BuildContext context) => Rows([
    Item(
      lead: const Glyph(Ph.thermometer, tone: ToneName.child),
      title: 'Fever after a vaccine?',
      sub: 'How much paracetamol, by weight',
      go: true,
      onTap: () => context.push('/f/calc/fever'),
    ),
  ], indent: 78);
}

/// The way in to the price planner.
class PricesCard extends StatelessWidget {
  const PricesCard({super.key});
  @override
  Widget build(BuildContext context) => Rows([
    Item(
      lead: const Glyph(Ph.wallet, tone: ToneName.child),
      title: 'Vaccine prices',
      sub: 'Pick brands and see the total',
      go: true,
      onTap: () => context.push('/f/prices'),
    ),
  ], indent: 78);
}

class VaccinePage extends StatelessWidget {
  const VaccinePage(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context) {
    final v = vaccineOf(id), c = context.c;
    if (v == null) return const Missing(home: '/f/vaccine');
    Widget fact(IconData i, String head, String text) => Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(i, size: 22, color: c.tone(ToneName.child).deep),
          ),
          gap(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(head, style: T.strong.copyWith(color: c.ink)),
                gap(2),
                Text(text, style: T.body.copyWith(color: c.soft)),
              ],
            ),
          ),
        ],
      ),
    );
    Widget card(List<Widget> l) => Tile(
      pad: 4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, w) in l.indexed) ...[
            if (i > 0) const Rule(indent: 48),
            w,
          ],
        ],
      ),
    );
    return Screen(
      home: '/f/vaccine',
      width: 640,
      tone: ToneName.child,
      doodles: const [Dood.star],
      title: v.name,
      children: [
        card([
          fact(Ph.info, 'Why it is given', v.why),
          fact(Ph.heart, 'Is it safe?', v.safe),
        ]),
        Section(
          'How it is given',
          top: 14,
          children: [
            card([
              fact(
                v.way == Way.mouth ? Ph.drop : Ph.syringe,
                v.way.label,
                v.where,
              ),
              if (v.way != Way.mouth) fact(Ph.ruler, 'Needle', v.way.needle),
            ]),
          ],
        ),
        Section(
          'What to expect after',
          top: 14,
          children: [
            card([
              fact(Ph.check, 'Common and harmless', v.expect),
              fact(Ph.thermometer, 'Fever', v.fever),
            ]),
            gap(8),
            const FeverCard(),
          ],
        ),
        Section(
          'What it costs',
          top: 14,
          children: [
            if (v.brands.isNotEmpty)
              Rows([
                for (final b in v.brands)
                  Item(
                    title: b.name,
                    sub: b.note.isEmpty ? null : b.note,
                    trail: Text(
                      b.price,
                      style: T.strong.copyWith(color: c.ink),
                    ),
                  ),
              ]),
            Pad(
              top: 8,
              child: Text(
                v.brands.isEmpty
                    ? v.cost
                    : 'Printed price for one dose, $pricesRead. The clinic’s fee is extra. Prices change, so ask before you go.',
                style: T.small.copyWith(color: c.soft),
              ),
            ),
            if (v.brands.isNotEmpty) ...[gap(8), const PricesCard()],
          ],
        ),
        Section(
          'Tell the doctor first',
          top: 14,
          children: [
            Pad(
              child: Text(v.wait, style: T.body.copyWith(color: c.ink)),
            ),
            if (v.also.isNotEmpty) ...[gap(10), Note(v.also)],
          ],
        ),
        gap(14),
        Panel(
          tone: ToneName.alert,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('When to get help', style: T.head.copyWith(color: c.danger)),
              gap(4),
              Text(
                'Go to hospital for trouble breathing, a swollen face, a fit, limpness, or crying for more than 3 hours. See a doctor for fever beyond 2 days.',
                style: T.body.copyWith(color: c.ink),
              ),
            ],
          ),
        ),
        Section(
          'Where this comes from',
          top: 18,
          children: [
            Rows([
              for (final k in [...v.sources, if (v.way != Way.mouth) 'needles'])
                RefRow(refs[k]!),
            ]),
            Pad(
              top: 12,
              child: Text(
                'General information, not advice for your child. Waiting for a doctor’s review.',
                style: T.small.copyWith(color: c.faint),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
