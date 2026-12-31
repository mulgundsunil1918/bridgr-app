import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/lessons.dart';
import '../domain/models.dart';
import '../domain/prices.dart' hide Choice;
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
      people.where((m) => m.id == widget.who).firstOrNull ??
      people.where((m) => m.id == context.act.member.id).firstOrNull ??
      people.firstOrNull;
  DateTime? date;
  late bool centre = context.act.family.governmentSchedule;
  final fee = TextEditingController();

  @override
  void initState() {
    super.initState();
    fee.text = context.act.brands['fee'] ?? '';
  }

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
      name: m == null
          ? 'This child'
          : m.isChild
          ? m.name
          : 'Your baby',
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
    final m = on, coming = plan?.coming ?? const <PriceVisit>[];
    final left = coming.isNotEmpty || (plan?.missed.isNotEmpty ?? false);
    return Screen(
      home: '/f/tools',
      width: deskWidth,
      tone: ToneName.child,
      doodles: const [Dood.drops, Dood.star],
      title: 'Vaccine prices',
      lead: m == null
          ? 'For any child, by birthday.'
          : m.isChild
          ? 'What is still to come for ${m.name}.'
          : 'From the birth on.',
      seam: OneCard([
        if (m != null && m.isChild)
          Choice(
            Ph.calendarCheck,
            'Vaccine card',
            () => context.push('/f/vaccines/${m.id}'),
            sub: 'Tick what is given',
          )
        else
          Choice(
            Ph.bookOpen,
            'Read first',
            () => context.push('/f/vaccine'),
            sub: 'About each vaccine',
          ),
        Choice(
          Ph.syringe,
          'Book a visit',
          () => context.push('/f/find?need=vaccine'),
          sub: 'Doctors near you',
        ),
        if (plan != null && coming.isNotEmpty)
          Choice(
            Ph.filePdf,
            'Save as PDF',
            () => _pdf(context, plan),
            sub: 'To take with you',
          ),
      ]),
      children: [
        if (people.isNotEmpty)
          Pad(
            top: 8,
            bottom: 12,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final x in people)
                  Pick(
                    x.isChild
                        ? x.name
                        : switch (x.babies) {
                            1 => 'Baby on the way',
                            2 => 'Twins on the way',
                            final n => '$n babies on the way',
                          },
                    m == x,
                    () => setState(() => on = x),
                  ),
                Pick(
                  'Someone else',
                  m == null,
                  () => setState(() => on = null),
                ),
              ],
            ),
          ),
        if (m == null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Tile(
              child: Labelled(
                'Birthday, or due date',
                DateField(
                  date,
                  (d) => setState(() => date = d),
                  first: DateTime(today.year - 18, today.month, today.day),
                  last: addDays(today, 280),
                  show: When.full,
                ),
              ),
            ),
          ),
        if (plan == null)
          const Blank(
            'Choose a date first',
            'The vaccines and their prices then show here.',
            doodle: Dood.drops,
          )
        else
          Cols([
            if (left)
              Side(
                Tile(
                  pad: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Totals(plan),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          gutter,
                          gutter,
                          gutter,
                          0,
                        ),
                        child: _settings(context),
                      ),
                    ],
                  ),
                ),
              )
            else
              const Blank(
                'Nothing left to buy',
                'Every vaccine on the plan is ticked.',
                doodle: Dood.star,
              ),
            if (coming.isNotEmpty) ...[
              _Brands(plan, key: ValueKey(m?.id)),
              _visits(context, plan),
            ],
            gap(12),
            if (plan.missed.isNotEmpty)
              More(
                'Earlier ones, not ticked',
                '${count(plan.missed.length, 'visit')}, not in the totals',
                icon: Ph.clock,
                tone: ToneName.child,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Pad(
                      top: 12,
                      bottom: 4,
                      child: Text(
                        'If they were given, tick them on the vaccine card. If not, ask your doctor which ones to catch up on.',
                        style: T.small.copyWith(color: c.soft),
                      ),
                    ),
                    for (final v in plan.missed) _VisitRow(plan, v),
                  ],
                ),
              ),
            if (m != null && m.isPregnant) const Side(_ForHer()),
            if (m != null && m.isPregnant) Side(gap(12)),
            if (m != null && m.isChild)
              Side(
                Padding(
                  padding: EdgeInsets.only(top: twoCols(context) ? 8 : 0),
                  child: _Extras(m),
                ),
              ),
            Side(
              Padding(
                padding: EdgeInsets.only(
                  top: m == null && twoCols(context) ? 8 : 0,
                ),
                child: const _Every(),
              ),
            ),
            const Side(_About()),
          ]),
      ],
    );
  }

  /// Where the vaccines are given and what the clinic adds: both change the
  /// total they stand under.
  Widget _settings(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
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
            ? 'Nothing to pay for vaccines on the government list. The total is for the ones that are not on it, such as flu and chickenpox.'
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
  );

  /// The year ahead in full, and what is further off behind one row.
  Widget _visits(BuildContext context, PricePlan p) {
    final t = p.today;
    final soon = p.before(DateTime(t.year + 1, t.month, t.day)).length;
    final n = soon < 3 ? 3 : soon;
    final near = p.coming.take(n).toList(), far = p.coming.skip(n).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Section(
          'Visit by visit',
          children: [
            Tile(
              pad: 0,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: _Years(p, near),
              ),
            ),
          ],
        ),
        if (far.isNotEmpty) ...[
          gap(8),
          More(
            'Later visits',
            '${far.first.item.from.year == far.last.item.from.year ? 'In ${far.first.item.from.year}' : '${far.first.item.from.year} to ${far.last.item.from.year}'}, ${span(p.total(far))}',
            icon: Ph.calendarBlank,
            tone: ToneName.child,
            child: _Years(p, far),
          ),
        ],
      ],
    );
  }
}

/// Visits under the year they fall in.
class _Years extends StatelessWidget {
  const _Years(this.p, this.l);
  final PricePlan p;
  final List<PriceVisit> l;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final y in {for (final v in l) v.item.from.year}) ...[
        Pad(
          top: 12,
          bottom: 4,
          child: Text('$y', style: T.label.copyWith(color: context.c.soft)),
        ),
        for (final (i, v) in l.where((v) => v.item.from.year == y).indexed) ...[
          if (i > 0) const Rule(indent: 84),
          _VisitRow(p, v),
        ],
      ],
    ],
  );
}

/// The vaccines a doctor may add, with what each would cost.
class _Extras extends StatelessWidget {
  const _Extras(this.m);
  final Member m;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return More(
      'Only if a doctor advises',
      'JE, meningococcal and others',
      icon: Ph.question,
      tone: ToneName.child,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Pad(
            top: 12,
            bottom: 4,
            child: Text(
              'Switch one on and it joins the plan, the reminders and the total.',
              style: T.small.copyWith(color: c.soft),
            ),
          ),
          for (final x in extraVaccines)
            if (x.hasDates)
              SwitchListTile(
                contentPadding: const EdgeInsets.fromLTRB(16, 2, 16, 2),
                value: m.extras.contains(x.id),
                onChanged: (v) => context.act.change(
                  () => v ? m.extras.add(x.id) : m.extras.remove(x.id),
                ),
                title: Text(x.name, style: T.strong.copyWith(color: c.ink)),
                subtitle: Text(
                  '${x.who}\n${_rangeOf(x.id)} a dose',
                  style: T.small.copyWith(color: c.soft),
                ),
              ),
        ],
      ),
    );
  }
}

/// How the prices were found.
class _About extends StatelessWidget {
  const _About();
  @override
  Widget build(BuildContext context) => More(
    'Where the prices come from',
    'Printed prices, $pricesRead',
    icon: Ph.info,
    tone: ToneName.child,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Pad(
          top: 12,
          bottom: 4,
          child: Text(
            'These are the printed prices for one dose, and shops often charge less. Ask the clinic before you go. The brand names are for comparing. Your doctor helps you choose.',
            style: T.small.copyWith(color: context.c.soft),
          ),
        ),
        for (final x in [
          'priceA',
          'priceB',
          'priceC',
          'priceD',
          'priceE',
          'priceF',
        ])
          RefRow(refs[x]!),
      ],
    ),
  );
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

/// A row with its price at the end, or under the name on a phone, where long
/// names need the room.
Widget _priced(
  BuildContext context,
  String title,
  String sub,
  String price, {
  Widget? lead,
  VoidCallback? onTap,
}) => context.isWide
    ? Item(
        lead: lead,
        title: title,
        sub: sub,
        trail: _price(context, price, 180),
        go: onTap != null,
        onTap: onTap,
      )
    : Item(
        lead: lead,
        title: title,
        sub: '$price\n$sub',
        go: onTap != null,
        onTap: onTap,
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
        Item(
          lead: const Glyph(Ph.bookOpen, tone: ToneName.mother),
          title: 'Vaccines in pregnancy',
          sub: 'What each one does, and when',
          go: true,
          onTap: () => context.push('/f/learn/mother-vaccines'),
        ),
      ], indent: 78),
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
Widget? priceRow(BuildContext context, Member m) {
  final s = context.store;
  final born = m.isChild ? m.dob : m.edd;
  if (born == null) return null;
  final p = PricePlan(
    m.isChild
        ? m
        : Member(id: '-', name: 'Your baby', role: MemberRole.child, dob: born),
    s.now,
    government: s.family.governmentSchedule,
    chosen: s.brands,
    fee: int.tryParse(s.brands['fee'] ?? '') ?? 0,
    babies: m.isChild ? 1 : m.babies,
  );
  final l = _spans(p);
  if (l.isEmpty) return null;
  final next = l.first.$2.first;
  final when = next.item.from.isAfter(s.now)
      ? 'Next, ${When.nearIn(next.item.from, s.now)}'
      : 'Due now';
  return Item(
    lead: const Glyph(Ph.wallet, tone: ToneName.child, size: 52),
    title: 'Vaccine price planner',
    sub: '$when: ${span(next.cost)}',
    go: true,
    onTap: () => context.push('/f/prices?m=${m.id}'),
  );
}

class _Totals extends StatelessWidget {
  const _Totals(this.p);
  final PricePlan p;
  @override
  Widget build(BuildContext context) {
    final c = context.c, l = _spans(p);
    Widget top(List<Widget> l) => ColoredBox(
      color: c.tone(ToneName.child).bold,
      child: Padding(
        padding: const EdgeInsets.all(gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: l,
        ),
      ),
    );
    if (l.isEmpty) {
      return top([
        Text(
          'Nothing to pay for the vaccines that are left.',
          style: T.strong.copyWith(color: c.ink),
        ),
      ]);
    }
    final main = l.where((x) => x.$1 == 'Next 12 months').firstOrNull ?? l.last;
    final n = main.$2.where((x) => !x.centre).length;
    return top([
      Text(main.$1, style: T.strong.copyWith(color: c.ink)),
      gap(4),
      Text(span(p.total(main.$2)), style: T.title.copyWith(color: c.ink)),
      gap(4),
      Text(
        '${count(n, 'visit')}${p.babies > 1 ? ', for ${p.babies} babies' : ''}, ${p.fee > 0 ? 'with' : 'without'} the clinic’s fee. Prices are approximate.',
        style: T.small.copyWith(color: c.ink),
      ),
      if (main.$1 == 'Next 12 months') ...[
        gap(8),
        Text(
          'Keep about ₹${thousands(_monthly(p.total(main.$2)))} aside each month to be ready.',
          style: T.small.copyWith(color: c.ink),
        ),
      ],
      gap(4),
      for (final (name, v) in l)
        if (name != main.$1)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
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
          ),
    ]);
  }
}

/// The vaccines still to buy, the next one first, and the rest on request.
class _Brands extends StatefulWidget {
  const _Brands(this.p, {super.key});
  final PricePlan p;
  @override
  State<_Brands> createState() => _BrandsState();
}

class _BrandsState extends State<_Brands> {
  bool all = false;
  @override
  Widget build(BuildContext context) {
    final p = widget.p, l = p.toBuy;
    if (l.isEmpty) return const SizedBox.shrink();
    final some = l.any((x) => p.pick(x) != null);
    // One more is shown rather than a button that hides a single row.
    final shown = all || l.length <= 7 ? l : l.take(6).toList();
    return Section(
      'Pick the brands',
      action: some ? 'Clear' : null,
      onAction: () {
        final s = context.act, was = {...s.brands};
        s.change(() => s.brands.removeWhere((k, _) => k != 'fee'));
        say(
          context,
          'Brands cleared',
          undo: 'Undo',
          onUndo: () => s.change(
            () => s.brands
              ..clear()
              ..addAll(was),
          ),
        );
      },
      children: [
        Rows([
          for (final x in shown) _brand(context, x),
          if (shown.length < l.length)
            Item(
              title: 'Show all ${l.length} vaccines',
              trail: Icon(Ph.caretDown, size: 18, color: context.c.soft),
              onTap: () => setState(() => all = true),
            ),
        ]),
        Pad(
          top: 8,
          child: Text(
            'Price for one dose. Tap to compare and pick.',
            style: T.small.copyWith(color: context.c.soft),
          ),
        ),
      ],
    );
  }

  Widget _brand(BuildContext context, Shot x) {
    final p = widget.p;
    final on = p.pick(x), all = x.optionsFor(p.member.sex);
    final (few, many) = p.left(x);
    final doses = few == many ? count(few, 'dose') : '$few or $many doses';
    return Item(
      title: x.name,
      sub: on != null
          ? '${on.name}, $doses left'
          : all.length == 1
          ? '${all.first.name}, $doses left'
          : '${count(all.length, 'brand')}, $doses left',
      trail: _price(
        context,
        on?.price ??
            rupees(
              all.map((o) => o.low).reduce((a, b) => a < b ? a : b),
              all.map((o) => o.high).reduce((a, b) => a > b ? a : b),
            ),
      ),
      go: true,
      onTap: () => _choose(context, p, x),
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
          for (final o in [
            ...x.optionsFor(p.member.sex),
          ]..sort((a, b) => a.low.compareTo(b.low)))
            row(
              o.name,
              o.name,
              [
                o.note,
                if (p.dosesLeft(x, o) case final n when n > 1)
                  '${n == 2 ? 'Both doses' : 'All $n doses'}: ${rupees(o.low * n, o.high * n)}',
              ].join('\n'),
              o.price,
            ),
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
  Widget build(BuildContext context) => _priced(
    context,
    v.item.title,
    v.centre
        ? 'Government (NIS)'
        : v.shots.map((s) => p.pick(s)?.name ?? s.name).join(', '),
    span(v.cost),
    lead: DateBlock(v.item.from, tone: ToneName.child, year: false),
    onTap: v.centre ? null : () => _open(context),
  );

  /// What makes up the price of this visit.
  Future<void> _open(BuildContext context) async {
    final born = p.member.dob!.isBefore(p.today);
    final next = await sheet<Object>(
      context,
      title: v.item.title,
      body: (context, _) {
        final c = context.c;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(When.full(v.item.from), style: T.body.copyWith(color: c.soft)),
            gap(8),
            for (final s in v.shots)
              _priced(
                context,
                s.name,
                p.pick(s)?.name ??
                    switch (s.optionsFor(p.member.sex)) {
                      [final only] => only.name,
                      final l => 'Pick from ${l.length} brands',
                    },
                switch (p.priceAt(v.item, s)) {
                  (_, 0) => 'Not needed',
                  final x => span(x),
                },
                onTap: () => Navigator.pop(context, s),
              ),
            if (p.fee > 0 && v.cost.$2 > 0)
              Item(
                title: 'Clinic’s fee',
                trail: _price(context, '₹${thousands(p.fee)}'),
              ),
            const Rule(),
            Item(
              title: p.babies > 1 ? 'Total for ${p.babies} babies' : 'Total',
              trail: _price(context, span(v.cost), 180),
            ),
            // Clinics open their days about two weeks ahead.
            if (born && v.item.from.isBefore(addDays(p.today, 15))) ...[
              gap(12),
              Btn('Book this visit', () => Navigator.pop(context, true)),
            ],
          ],
        );
      },
    );
    if (!context.mounted) return;
    if (next is Shot) await _choose(context, p, next);
    if (next == true && context.mounted) {
      unawaited(context.push('/f/find?need=vaccine&plan=${v.item.id}'));
    }
  }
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
