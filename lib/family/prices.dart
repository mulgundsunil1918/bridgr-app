import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/lessons.dart';
import '../domain/models.dart';
import '../domain/prices.dart';
import '../domain/vaccines.dart';
import 'learn.dart';
import 'paper.dart';
import 'shared.dart';

/// What the vaccines still to come are likely to cost, brand by brand.
class PricesPage extends StatefulWidget {
  const PricesPage({super.key, this.who});

  /// Member to open on.
  final String? who;
  @override
  State<PricesPage> createState() => _PricesPageState();
}

class _PricesPageState extends State<PricesPage> {
  late final List<Member> people = [
    ...context.act.family.children.where((k) => k.dob != null),
    ...context.act.family.members.where((m) => m.isPregnant),
  ];
  late Member? on =
      people.where((m) => m.id == widget.who).firstOrNull ?? people.firstOrNull;
  DateTime? date;
  late bool centre = context.act.family.governmentSchedule;
  late final fee = TextEditingController(text: context.act.brands['fee'] ?? '');

  @override
  void dispose() {
    fee.dispose();
    super.dispose();
  }

  Member? get child {
    final m = on, d = m == null ? date : (m.isChild ? m.dob : m.edd);
    if (d == null) return null;
    return Member(
      id: '-',
      name: m == null || !m.isChild ? 'Your baby' : m.name,
      role: MemberRole.child,
      dob: d,
      sex: m != null && m.isChild ? m.sex : Sex.unset,
      extras: m != null && m.isChild ? m.extras : null,
      done: m != null && m.isChild ? m.done : null,
      skipped: m != null && m.isChild ? m.skipped : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, k = child;
    final today = day(s.now);
    final plan = k == null
        ? null
        : PricePlan(
            k,
            s.now,
            government: centre,
            chosen: s.brands,
            fee: int.tryParse(s.brands['fee'] ?? '') ?? 0,
            babies: on != null && !on!.isChild ? on!.babies : 1,
          );
    return Screen(
      home: '/f/tools',
      width: 960,
      tone: ToneName.child,
      doodles: const [Dood.drops, Dood.star, Dood.rattle],
      title: 'Vaccine prices',
      lead: 'Pick brands, see what is coming, and what to keep ready.',
      children: [
        Columns(
          at: 760,
          left: [
            Tile(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (people.isNotEmpty)
                    Labelled(
                      'For whom?',
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final m in people)
                            Pick(
                              m.isChild
                                  ? m.name
                                  : switch (m.babies) {
                                      1 => 'Baby on the way',
                                      2 => 'Twins on the way',
                                      final n => '$n babies on the way',
                                    },
                              on == m,
                              () => setState(() => on = m),
                            ),
                          Pick(
                            'Someone else',
                            on == null,
                            () => setState(() => on = null),
                          ),
                        ],
                      ),
                    ),
                  if (on == null)
                    Labelled(
                      'Birthday, or due date',
                      DateField(
                        date,
                        (d) => setState(() => date = d),
                        first: DateTime(
                          today.year - 18,
                          today.month,
                          today.day,
                        ),
                        last: addDays(today, 280),
                        show: When.full,
                      ),
                    ),
                  Labelled(
                    'Where?',
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Pick(
                          'Private clinic',
                          !centre,
                          () => setState(() => centre = false),
                        ),
                        Pick(
                          'Government (NIS)',
                          centre,
                          () => setState(() => centre = true),
                        ),
                      ],
                    ),
                    help: centre
                        ? 'Nothing to pay for vaccines on the government list. The total below is for flu, typhoid, hepatitis A and chickenpox, which are not on it.'
                        : null,
                  ),
                  Labelled(
                    'Clinic’s fee for each visit',
                    Input(
                      fee,
                      label: 'Clinic’s fee for each visit',
                      hint: 'If you know it',
                      prefix: '₹ ',
                      max: 5,
                      type: TextInputType.number,
                      onChanged: (v) => context.act.change(() {
                        final n = int.tryParse(v.trim());
                        n == null || n <= 0
                            ? context.act.brands.remove('fee')
                            : context.act.brands['fee'] = '$n';
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ],
          right: plan == null
              ? [
                  const Blank(
                    'Choose a date first',
                    'The vaccines and their prices then show here.',
                    doodle: Dood.drops,
                  ),
                ]
              : plan.coming.isEmpty && plan.missed.isEmpty
              ? [
                  const Blank(
                    'Nothing left to buy',
                    'Every vaccine on the plan is ticked.',
                    doodle: Dood.star,
                  ),
                ]
              : [gap(8), _Totals(plan), gap(8), _Brands(plan)],
        ),
        if (plan != null) ...[
          if (plan.coming.isNotEmpty)
            Section(
              'Visit by visit',
              children: [
                for (final y in {
                  for (final v in plan.coming) v.item.from.year,
                }) ...[
                  Pad(
                    top: 8,
                    bottom: 8,
                    child: Text('$y', style: T.label.copyWith(color: c.soft)),
                  ),
                  Rows([
                    for (final v in plan.coming)
                      if (v.item.from.year == y) _VisitRow(plan, v),
                  ], indent: 84),
                ],
              ],
            ),
          if (plan.missed.isNotEmpty) ...[
            gap(8),
            Fold(
              'Earlier ones, not ticked',
              count: plan.missed.length,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Pad(
                    bottom: 8,
                    child: Text(
                      'Not in the totals. If they were given, tick them on the vaccine card. If not, ask your doctor which ones to catch up on.',
                      style: T.small.copyWith(color: c.soft),
                    ),
                  ),
                  Rows([
                    for (final v in plan.missed) _VisitRow(plan, v),
                  ], indent: 84),
                ],
              ),
            ),
          ],
          if (on != null && on!.isChild)
            Section(
              'Only if a doctor advises',
              children: [
                Pad(
                  bottom: 4,
                  child: Text(
                    'Switch one on and it joins the plan, the reminders and the total.',
                    style: T.small.copyWith(color: c.soft),
                  ),
                ),
                Rows([
                  for (final x in extraVaccines)
                    if (x.hasDates)
                      SwitchListTile(
                        contentPadding: const EdgeInsets.fromLTRB(16, 2, 16, 2),
                        value: on!.extras.contains(x.id),
                        onChanged: (v) => context.act.change(
                          () => v
                              ? on!.extras.add(x.id)
                              : on!.extras.remove(x.id),
                        ),
                        title: Text(
                          x.name,
                          style: T.strong.copyWith(color: c.ink),
                        ),
                        subtitle: Text(
                          '${x.who}\n${_rangeOf(x.id)} a dose',
                          style: T.small.copyWith(color: c.soft),
                        ),
                      ),
                ], indent: 18),
              ],
            ),
          if (on != null && on!.isPregnant) const _ForHer(),
          gap(12),
          const _Every(),
          gap(12),
          const Note(
            'Prices are approximate. They are the printed prices ($pricesRead) for one dose, and shops often charge less. Ask the clinic before you go. The brand names are for comparing. Your doctor helps you choose.',
          ),
          gap(12),
          if (plan.coming.isNotEmpty)
            Pad(
              child: Btn(
                'Save as PDF',
                () => _pdf(context, plan),
                icon: Ph.filePdf,
                second: true,
              ),
            ),
          Section(
            'Where the prices come from',
            top: 18,
            children: [
              Rows([
                for (final x in [
                  'priceA',
                  'priceB',
                  'priceC',
                  'priceD',
                  'priceE',
                  'priceF',
                ])
                  RefRow(refs[x]!),
              ]),
            ],
          ),
        ],
      ],
    );
  }
}

Widget _price(BuildContext context, String text, [double most = 140]) =>
    ConstrainedBox(
      constraints: BoxConstraints(maxWidth: most),
      child: Text(
        text,
        textAlign: TextAlign.end,
        style: T.strong.copyWith(color: context.c.ink),
      ),
    );

/// The spans that matter for this child, each with its visits.
List<(String, List<PriceVisit>)> _spans(PricePlan p) {
  final b = p.member.dob!;
  final year = DateTime(p.today.year + 1, p.today.month, p.today.day);
  final five = DateTime(b.year + 5, b.month, b.day);
  bool pays(PriceVisit v) => !v.centre;
  return [
    if (p.coming.where(pays).firstOrNull case final v?) ('Next visit', [v]),
    if (p.before(year).any(pays)) ('Next 12 months', p.before(year)),
    if (five.isAfter(year) && p.before(five).any(pays))
      ('Until 5 years', p.before(five)),
    if (p.coming.any(pays)) ('Until 18 years', p.coming),
  ];
}

/// The higher end over a year, a month at a time, in round fifties.
int _monthly(Span s) => (s.$2 / 12 / 50).ceil() * 50;

/// The cheapest to the dearest brand of one vaccine.
String _rangeOf(String id) {
  final b = vaccineOf(id)?.brands ?? const [];
  if (b.isEmpty) return 'Ask for the price';
  return rupees(
    b.map((x) => x.low).reduce((a, x) => a < x ? a : x),
    b.map((x) => x.high).reduce((a, x) => a > x ? a : x),
  );
}

/// The mother’s own vaccines, apart from the baby’s.
class _ForHer extends StatelessWidget {
  const _ForHer();
  @override
  Widget build(BuildContext context) => Section(
    'For you, in this pregnancy',
    children: [
      Rows([
        for (final (id, title, sub, price) in [
          (
            'tdap',
            'Whooping cough (Tdap)',
            'One dose, between 27 and 36 weeks. Adacel or Boostrix',
            '₹1,320 to ₹1,690',
          ),
          ('flu', 'Flu', 'One dose, at any stage', _rangeOf('flu')),
          (
            'tdap',
            'Tetanus and diphtheria (Td)',
            'Government (NIS), at any health centre',
            '₹0',
          ),
        ])
          Item(
            lead: const Glyph(Ph.syringe, tone: ToneName.mother),
            title: title,
            sub: sub,
            trail: _price(context, price),
            onTap: () => context.push('/f/vaccine/$id'),
          ),
      ], indent: 78),
      Pad(
        top: 8,
        child: Quiet(
          'Read: vaccines in pregnancy',
          () => context.push('/f/learn/mother-vaccines'),
        ),
      ),
    ],
  );
}

/// The whole price list, for anyone who only wants to look something up.
class _Every extends StatelessWidget {
  const _Every();
  @override
  Widget build(BuildContext context) => More(
    'Every vaccine and brand',
    '${vaccineInfo.length} vaccines, with the price of one dose',
    icon: Ph.listBullets,
    tone: ToneName.child,
    child: Column(
      children: [
        for (final v in vaccineInfo)
          Item(
            title: v.name,
            sub: v.brands.isEmpty
                ? v.cost
                : v.brands.map((b) => '${b.name}: ${b.price}').join('\n'),
            go: true,
            onTap: () => context.push('/f/vaccine/${v.id}'),
          ),
      ],
    ),
  );
}

/// On the overview: the next visit and the year ahead, in rupees.
class PriceAhead extends StatelessWidget {
  const PriceAhead(this.m, {super.key});
  final Member m;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final born = m.isChild ? m.dob : m.edd;
    if (born == null) return const SizedBox.shrink();
    final p = PricePlan(
      m.isChild
          ? m
          : Member(
              id: '-',
              name: 'Your baby',
              role: MemberRole.child,
              dob: born,
            ),
      s.now,
      government: s.family.governmentSchedule,
      chosen: s.brands,
      fee: int.tryParse(s.brands['fee'] ?? '') ?? 0,
      babies: m.isChild ? 1 : m.babies,
    );
    final l = _spans(p);
    if (l.isEmpty) return const SizedBox.shrink();
    final next = l.first.$2.first;
    final year = l.where((x) => x.$1 == 'Next 12 months').firstOrNull ?? l.last;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Tile(
        onTap: () => context.push('/f/prices?m=${m.id}'),
        pad: 16,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Glyph(Ph.wallet, tone: ToneName.child, size: 42),
                gap(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          'Vaccine price planner',
                          style: T.head.copyWith(color: c.ink),
                        ),
                      ),
                      Text(
                        'Compare brands and plan the year',
                        style: T.small.copyWith(color: c.soft),
                      ),
                    ],
                  ),
                ),
                Icon(Ph.caretRight, size: 18, color: c.faint),
              ],
            ),
            gap(12),
            for (final (a, b, v) in [
              (
                next.item.from.isAfter(s.now)
                    ? 'Next, ${When.nearIn(next.item.from, s.now)}'
                    : 'Due now',
                next.item.title,
                span(next.cost),
              ),
              (year.$1, count(year.$2.length, 'visit'), span(p.total(year.$2))),
            ])
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a, style: T.small.copyWith(color: c.soft)),
                          Text(b, style: T.small.copyWith(color: c.ink)),
                        ],
                      ),
                    ),
                    gap(12),
                    // Wide enough for both ends of the range on one line.
                    _price(context, v, 168),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Totals extends StatelessWidget {
  const _Totals(this.p);
  final PricePlan p;
  @override
  Widget build(BuildContext context) {
    final c = context.c, l = _spans(p);
    if (l.isEmpty) {
      return Tile(
        color: c.tone(ToneName.child).bold,
        doodle: Dood.star,
        child: Text(
          'Nothing to pay for the vaccines that are left.',
          style: T.strong.copyWith(color: c.ink),
        ),
      );
    }
    final main = l.where((x) => x.$1 == 'Next 12 months').firstOrNull ?? l.last;
    int visits(List<PriceVisit> v) => v.where((x) => !x.centre).length;
    return Tile(
      color: c.tone(ToneName.child).bold,
      doodle: Dood.drops,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(main.$1, style: T.strong.copyWith(color: c.ink)),
          gap(2),
          Text(span(p.total(main.$2)), style: T.title.copyWith(color: c.ink)),
          Text(
            '${count(visits(main.$2), 'visit')}${p.babies > 1 ? ', for ${p.babies} babies' : ''}${p.fee > 0 ? ', with the clinic’s fee' : ', without the clinic’s fee'}',
            style: T.small.copyWith(color: c.soft),
          ),
          if (main.$1 == 'Next 12 months') ...[
            gap(8),
            Text(
              'Keep about ₹${thousands(_monthly(p.total(main.$2)))} aside each month to be ready.',
              style: T.small.copyWith(color: c.ink),
            ),
          ],
          for (final (name, v) in l)
            if (name != main.$1) ...[
              gap(8),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                children: [
                  Text(name, style: T.small.copyWith(color: c.ink)),
                  Text(
                    span(p.total(v)),
                    style: T.small.copyWith(
                      color: c.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
        ],
      ),
    );
  }
}

class _Brands extends StatelessWidget {
  const _Brands(this.p);
  final PricePlan p;
  @override
  Widget build(BuildContext context) {
    final c = context.c, l = p.shotsIn(p.coming);
    if (l.isEmpty) return const SizedBox.shrink();
    final some = l.any((x) => p.pick(x) != null);
    return Section(
      'Pick the brands',
      top: 6,
      action: some ? 'Clear' : null,
      onAction: () => context.act.change(
        () => context.act.brands.removeWhere((k, _) => k != 'fee'),
      ),
      children: [
        Rows([
          for (final x in l)
            () {
              final on = p.pick(x), all = x.optionsFor(p.member.sex);
              final (few, many) = p.left(x);
              final doses = few == many
                  ? count(few, 'dose')
                  : '$few or $many doses';
              final low = all.map((o) => o.low).reduce((a, b) => a < b ? a : b);
              final high = all
                  .map((o) => o.high)
                  .reduce((a, b) => a > b ? a : b);
              return Item(
                title: x.name,
                sub: on != null
                    ? '${on.name}, $doses left'
                    : all.length == 1
                    ? '${all.first.name}, $doses left'
                    : '${count(all.length, 'brand')}, $doses left',
                trail: _price(context, on?.price ?? rupees(low, high)),
                go: true,
                onTap: () => _choose(context, p, x),
              );
            }(),
        ]),
        Pad(
          top: 8,
          child: Text(
            'Price for one dose. Tap to compare and pick.',
            style: T.small.copyWith(color: c.soft),
          ),
        ),
      ],
    );
  }
}

Future<void> _choose(BuildContext context, PricePlan p, Shot x) async {
  final about = await sheet<bool>(
    context,
    title: x.name,
    body: (context, set) {
      final c = context.c, s = context.act;
      Widget row(String? name, String title, String? sub, String? price) {
        final on = s.brands[x.id] == name;
        return Semantics(
          selected: on,
          child: Item(
            lead: Icon(
              on ? PhFill.checkCircle : Ph.circle,
              size: 26,
              color: on ? c.action : c.faint,
            ),
            title: title,
            sub: sub,
            trail: price == null ? null : _price(context, price),
            onTap: () {
              s.change(
                () => name == null
                    ? s.brands.remove(x.id)
                    : s.brands[x.id] = name,
              );
              Navigator.pop(context);
            },
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final o in x.optionsFor(p.member.sex))
            row(o.name, o.name, o.note, o.price),
          row(null, 'Not decided yet', 'Shows the lowest to the highest', null),
          gap(8),
          if (x.about != null)
            Quiet(
              'Read about this vaccine',
              () => Navigator.pop(context, true),
            ),
        ],
      );
    },
  );
  if (about == true && context.mounted) context.push('/f/vaccine/${x.about}');
}

class _VisitRow extends StatelessWidget {
  const _VisitRow(this.p, this.v);
  final PricePlan p;
  final PriceVisit v;
  @override
  Widget build(BuildContext context) => Item(
    lead: DateBlock(v.item.from, tone: ToneName.child),
    title: v.item.title,
    sub: v.centre
        ? 'Government (NIS)'
        : v.shots.map((s) => p.pick(s)?.name ?? s.name).join(', '),
    trail: _price(context, span(v.cost)),
  );
}

Future<void> _pdf(BuildContext context, PricePlan p) {
  final l = p.shotsIn(p.coming);
  final rows = [
    for (final v in p.coming)
      (
        When.full(v.item.from),
        '${v.item.title}: ${span(v.cost)}${v.centre ? ', Government (NIS)' : ''}',
      ),
  ];
  const per = 26;
  final short = l.length + rows.length <= 20;
  return savePages(
    context,
    'Vaccine prices, ${p.member.name} ${When.full(p.today)}',
    [
      [
        PaperHead('Vaccine prices', '${p.member.name}, ${When.full(p.today)}'),
        PaperPart('To keep ready', [
          for (final (name, v) in _spans(p)) (name, span(p.total(v))),
          if (p.fee > 0) ('Clinic’s fee, included', '₹${p.fee} a visit'),
          if (p.babies > 1) ('Babies', '${p.babies}'),
        ]),
        if (l.isNotEmpty)
          PaperPart('Brands, price for one dose', [
            for (final x in l)
              if (p.pick(x) case final o?)
                (x.name, '${o.name}, ${o.price}')
              else
                (
                  x.name,
                  x
                      .optionsFor(p.member.sex)
                      .map((o) => '${o.name} ${o.price}')
                      .join('; '),
                ),
          ]),
        if (short && rows.isNotEmpty) PaperPart('Visit by visit', rows),
        gap(16),
        Text(
          'Approximate printed prices, $pricesRead. Ask the clinic before you go. Your doctor helps you choose the brand.',
          style: T.small.copyWith(color: Palette.day.soft),
        ),
      ],
      if (!short)
        for (var i = 0; i < rows.length; i += per)
          [
            PaperHead('Visit by visit', p.member.name),
            PaperPart('', rows.skip(i).take(per).toList()),
          ],
    ],
  );
}
