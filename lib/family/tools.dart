import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/cycle.dart';
import '../domain/growth.dart';
import '../domain/models.dart';
import '../domain/pregnancy.dart';
import 'cycle.dart';
import 'shared.dart';

/// Write something down, follow something, or work something out.
class ToolsPage extends StatelessWidget {
  const ToolsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.store, now = s.now, c = context.c;
    final mum = s.family.mother;
    final kids = s.family.children.toList();
    final baby = kids
        .where((k) => k.dob != null && daysBetween(k.dob!, now) < 400)
        .firstOrNull;
    final kid =
        baby ??
        (s.member.isChild ? s.member : null) ??
        kids.where((k) => k.dob != null).firstOrNull;
    final w = mum != null && mum.isPregnant
        ? Pregnancy.weeksAt(mum.edd!, now)
        : 0;
    void to(String x) => context.push(x);
    final y = mum == null || mum.isPregnant
        ? null
        : Cycle.of(s.measures, mum, now);
    final logs = <Widget>[
      if (baby != null)
        Bubble(
          'Feed, sleep, nappy',
          Ph.notebook,
          ToneName.amber,
          () => to('/f/diary/${baby.id}'),
        ),
      if (kid != null)
        Bubble(
          '${kid.name}’s weight',
          Ph.scales,
          ToneName.blue,
          () => to('/f/growth/${kid.id}'),
        ),
      if (y != null)
        Bubble('Period', Ph.drop, ToneName.coral, () => to('/f/period')),
      if (mum != null)
        Bubble(
          'Blood pressure',
          Ph.heartbeat,
          ToneName.coral,
          () => to('/f/health'),
        ),
      if (w >= 34)
        Bubble(
          'Contractions',
          Ph.timer,
          ToneName.coral,
          () => to('/f/contractions'),
        ),
      if (mum != null)
        Bubble('My mood', Ph.smiley, ToneName.amber, () => to('/f/mood')),
      Bubble(
        'Photo of a report',
        Ph.camera,
        ToneName.teal,
        () => to('/f/records'),
      ),
      Bubble('Reminder', Ph.bell, ToneName.blue, () => to('/f/reminders')),
    ];
    Widget ask(String q, String sub, ToneName tone, Dood d, String path) =>
        Tile(
          margin: EdgeInsets.zero,
          color: c.tone(tone).bold,
          pad: 16,
          onTap: () => to(path),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: 128,
              minWidth: double.infinity,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Doodle(d, size: 40, color: c.ink, pen: 5.5, turn: -.08),
                gap(12),
                Text(
                  q,
                  style: T.head.copyWith(
                    fontSize: 18.5,
                    height: 1.18,
                    color: c.ink,
                  ),
                ),
                gap(4),
                Text(sub, style: T.small.copyWith(height: 1.3, color: c.ink)),
              ],
            ),
          ),
        );
    return Screen(
      back: false,
      width: 1040,
      tone: ToneName.coral,
      title: tr('Tools'),
      lead: 'Write it down, or work it out.',
      doodles: const [Dood.spark, Dood.star, Dood.heart],
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: logs,
          ),
        ),
        gap(12),
        Tile(
          color: c.surface,
          onTap: () => to('/f/period'),
          child: Row(
            children: [
              if (y != null && y.known && !y.stale)
                CycleRing(
                  y,
                  size: 116,
                  child: Text(
                    '${y.today}',
                    style: T.display.copyWith(color: c.ink),
                  ),
                )
              else
                Container(
                  width: 104,
                  height: 104,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.coralBold,
                    shape: BoxShape.circle,
                  ),
                  child: Doodle(Dood.flower, size: 64, color: c.ink),
                ),
              gap(16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Period tracker',
                      style: T.head.copyWith(fontSize: 22, color: c.ink),
                    ),
                    gap(3),
                    Text(
                      y != null && y.known
                          ? '${cycleLine(y, now)}. Private to you.'
                          : 'Next period, fertile days, and days with a lower chance of pregnancy. Private to you.',
                      style: T.small.copyWith(color: c.soft),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Section(
          'Quick answers',
          top: 20,
          children: [
            Bento([
              ask(
                'When is my baby due?',
                'And how many weeks am I?',
                ToneName.coral,
                Dood.balloon,
                '/f/calc/due',
              ),
              ask(
                'Which vaccines, when?',
                'All the dates from the birthday',
                ToneName.teal,
                Dood.drops,
                '/f/calc/vaccines',
              ),
              ask(
                'Is my child growing well?',
                'Check weight and height',
                ToneName.blue,
                Dood.duck,
                '/f/calc/growth',
              ),
              ask(
                'When can I get pregnant?',
                'Fertile days, and lower-chance days',
                ToneName.amber,
                Dood.flower,
                '/f/calc/fertile',
              ),
              ask(
                'How much weight should I gain?',
                'For your height, in pregnancy',
                ToneName.plain,
                Dood.leaf,
                '/f/calc/weight',
              ),
              ask(
                'Is it time to go to hospital?',
                'Time your contractions',
                ToneName.coral,
                Dood.sun,
                '/f/contractions',
              ),
              ask(
                'My baby came early',
                'Find the age to judge progress by',
                ToneName.amber,
                Dood.feet,
                '/f/calc/early',
              ),
              ask(
                'How tall will my child be?',
                'A guess from the parents',
                ToneName.teal,
                Dood.kite,
                '/f/calc/height',
              ),
            ]),
          ],
        ),
        Pad(
          top: 18,
          child: Text(
            'These are guides, not a diagnosis. Your doctor knows your full story.',
            style: T.small.copyWith(color: c.faint),
          ),
        ),
      ],
    );
  }
}

// ---- Shared parts -----------------------------------------------------------

class _Calc extends StatelessWidget {
  const _Calc({
    required this.title,
    required this.tone,
    required this.doodles,
    required this.ask,
    required this.answer,
    this.source,
  });
  final String title;
  final ToneName tone;
  final List<Dood> doodles;
  final List<Widget> ask, answer;
  final String? source;
  @override
  Widget build(BuildContext context) => Screen(
    home: '/f/tools',
    width: 960,
    tone: tone,
    title: title,
    doodles: doodles,
    children: [
      Columns(
        at: 760,
        left: [
          Tile(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: ask,
            ),
          ),
          gap(12),
        ],
        right: [
          AnimatedSize(
            alignment: Alignment.topCenter,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: answer.isEmpty
                  ? [
                      Padding(
                        padding: const EdgeInsets.all(28),
                        child: Text(
                          'Your answer shows here.',
                          textAlign: TextAlign.center,
                          style: T.body.copyWith(color: context.c.faint),
                        ),
                      ),
                    ]
                  : answer,
            ),
          ),
        ],
      ),
      if (source != null)
        Pad(
          top: 16,
          child: Text(source!, style: T.small.copyWith(color: context.c.faint)),
        ),
    ],
  );
}

/// The answer itself: one bold card.
class _Says extends StatelessWidget {
  const _Says(
    this.over,
    this.big, {
    this.text,
    required this.tone,
    this.doodle = Dood.spark,
    this.child,
  });
  final String over, big;
  final String? text;
  final ToneName tone;
  final Dood doodle;
  final Widget? child;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Tile(
        color: c.tone(tone).bold,
        doodle: doodle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(over, style: T.strong.copyWith(color: c.ink)),
            gap(2),
            Text(
              big,
              style: T.display.copyWith(
                fontSize: 34,
                height: 1.08,
                color: c.ink,
              ),
            ),
            if (text != null) ...[
              gap(8),
              Text(text!, style: T.body.copyWith(color: c.ink)),
            ],
            if (child != null) ...[gap(14), child!],
          ],
        ),
      ),
    );
  }
}

Widget _left(Widget w) => Align(alignment: Alignment.centerLeft, child: w);

class _SexPick extends StatelessWidget {
  const _SexPick(this.value, this.onPick);
  final Sex value;
  final ValueChanged<Sex> onPick;
  @override
  Widget build(BuildContext context) => Labelled(
    'Girl or boy',
    Wrap(
      spacing: 8,
      children: [
        Pick('Girl', value == Sex.girl, () => onPick(Sex.girl)),
        Pick('Boy', value == Sex.boy, () => onPick(Sex.boy)),
      ],
    ),
  );
}

double? _number(TextEditingController x, double lo, double hi) {
  final v = double.tryParse(x.text.trim().replaceAll(',', '.'));
  return v == null || v < lo || v > hi ? null : v;
}

String? _range(TextEditingController x, double lo, double hi, String unit) =>
    x.text.trim().isEmpty || _number(x, lo, hi) != null
    ? null
    : '${lo.toStringAsFixed(0)} to ${hi.toStringAsFixed(0)} $unit';

const _decimal = TextInputType.numberWithOptions(decimal: true);

/// Children already in the family, to save typing.
class _KidPick extends StatelessWidget {
  const _KidPick(this.on, this.onPick);
  final Member? on;
  final ValueChanged<Member?> onPick;
  @override
  Widget build(BuildContext context) {
    final kids = context.store.family.children
        .where((k) => k.dob != null)
        .toList();
    if (kids.isEmpty) return const SizedBox.shrink();
    return Labelled(
      'Who?',
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final k in kids) Pick(k.name, on?.id == k.id, () => onPick(k)),
          Pick('Someone else', on == null, () => onPick(null)),
        ],
      ),
    );
  }
}

// ---- Due date ---------------------------------------------------------------

class DueCalc extends StatefulWidget {
  const DueCalc({super.key});
  @override
  State<DueCalc> createState() => _DueCalcState();
}

class _DueCalcState extends State<DueCalc> {
  int way = 0, cycle = 28, weeks = 12, days = 0, embryo = 5;
  DateTime? on;

  @override
  void initState() {
    super.initState();
    final s = context.act, m = s.family.mother;
    if (m != null && !m.isPregnant) {
      final y = Cycle.of(s.measures, m, s.now);
      if (y.known && !y.stale) {
        on = y.last;
        cycle = y.length;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, today = day(s.now);
    final m = s.family.mother;
    final due = on == null
        ? null
        : switch (way) {
            0 => Sums.dueFromPeriod(on!, cycle),
            1 => Sums.dueFromScan(on!, weeks, days),
            _ => Sums.dueFromTransfer(on!, embryo),
          };
    final at = due == null ? 0 : Pregnancy.daysAt(due, today);
    final ok = due != null && at >= 0 && at <= 301;
    String span(int a, int b) =>
        '${When.date(Pregnancy.dateOf(due!, a))} to ${When.date(Pregnancy.dateOf(due, b, 6))}';
    return _Calc(
      title: 'When is my baby due?',
      tone: ToneName.coral,
      doodles: const [Dood.balloon, Dood.heart, Dood.star],
      source:
          'Counted as 40 weeks from the last period. A scan before 14 weeks gives the best date.',
      ask: [
        Labelled(
          'What do you know?',
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, w) in [
                'My last period',
                'A scan report',
                'IVF transfer date',
              ].indexed)
                Pick(w, way == i, () => setState(() => (way = i, on = null))),
            ],
          ),
        ),
        Labelled(
          const [
            'First day of your last period',
            'Date of the scan',
            'Date of the transfer',
          ][way],
          DateField(
            on,
            (d) => setState(() => on = d),
            key: ValueKey(way),
            first: addDays(today, -300),
            last: today,
            show: When.full,
          ),
        ),
        if (way == 0)
          Labelled(
            'Days from one period to the next',
            CycleLength(cycle, (v) => setState(() => cycle = v)),
            help: 'Leave it at 28 if you are not sure.',
          ),
        if (way == 1)
          Labelled(
            'The scan said',
            Row(
              children: [
                Expanded(
                  child: _Step(
                    weeks,
                    'weeks',
                    5,
                    41,
                    (v) => setState(() => weeks = v),
                  ),
                ),
                gap(8),
                Expanded(
                  child: _Step(
                    days,
                    'days',
                    0,
                    6,
                    (v) => setState(() => days = v),
                  ),
                ),
              ],
            ),
          ),
        if (way == 2)
          Labelled(
            'Age of the embryo',
            Wrap(
              spacing: 8,
              children: [
                for (final d in [3, 5])
                  Pick('Day $d', embryo == d, () => setState(() => embryo = d)),
              ],
            ),
          ),
      ],
      answer: [
        if (due != null && !ok)
          const Note(
            'That does not add up to a pregnancy today. Please check the date.',
            tone: ToneName.coral,
          )
        else if (due != null) ...[
          _Says(
            'Your baby may arrive around',
            When.full(due),
            tone: ToneName.coral,
            doodle: Dood.balloon,
            text:
                'You are ${count(at ~/ 7, 'week')}${at % 7 > 0 ? ' and ${count(at % 7, 'day')}' : ''} pregnant.',
            child: _Thirds(at / 280),
          ),
          Rows([
            for (final (t, a, b, tone, icon) in [
              ('First detailed scan', 11, 13, ToneName.blue, Ph.waveform),
              ('Baby’s body check scan', 18, 20, ToneName.teal, Ph.waveform),
              ('Sugar test', 24, 28, ToneName.amber, Ph.testTube),
              ('Baby can come any day', 37, 41, ToneName.coral, Ph.baby),
            ])
              Item(
                lead: Glyph(icon, tone: tone),
                title: t,
                sub: '${span(a, b)}${at > b * 7 + 6 ? '. Already past' : ''}',
              ),
          ]),
          gap(12),
          if (m == null || !m.isPregnant)
            Pad(
              child: Btn('Start my pregnancy plan', () {
                if (m == null) {
                  context.push('/f/add?who=pregnancy');
                } else {
                  context.act.startPregnancy(m, due);
                  context.go('/f/today');
                }
              }),
            )
          else if (daysBetween(m.edd!, due) != 0)
            Pad(
              child: Btn('Use this as ${m.name}’s due date', () {
                context.act.change(() => m.edd = due);
                say(context, 'Your plan has moved to the new date');
              }, second: true),
            ),
          gap(8),
          Pad(
            child: Btn(
              'Find a pregnancy doctor',
              () => context.push('/f/find?need=obgyn'),
              second: true,
            ),
          ),
        ],
        if (due != null && ok)
          Pad(
            top: 10,
            child: Text(
              'Only about 1 baby in 20 comes on the exact day.',
              style: T.small.copyWith(color: c.faint),
            ),
          ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step(this.value, this.unit, this.lo, this.hi, this.onChange);
  final int value, lo, hi;
  final String unit;
  final ValueChanged<int> onChange;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      children: [
        Text('$value', style: T.title.copyWith(color: c.ink)),
        Text(unit, style: T.small.copyWith(color: c.soft)),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconAct(
              Ph.minus,
              'Fewer $unit',
              value > lo ? () => onChange(value - 1) : null,
            ),
            IconAct(
              Ph.plus,
              'More $unit',
              value < hi ? () => onChange(value + 1) : null,
            ),
          ],
        ),
      ],
    );
  }
}

/// The three parts of a pregnancy with a marker for today.
class _Thirds extends StatelessWidget {
  const _Thirds(this.at);
  final double at;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      label: '${(at * 100).round()} percent of the way',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(right: 34),
        child: _Bar(
          at: at,
          parts: [
            (14 / 40, c.surface),
            (14 / 40, c.surface),
            (12 / 40, c.surface),
          ],
        ),
      ),
    );
  }
}

/// A bar in parts, with a pin on it.
class _Bar extends StatelessWidget {
  const _Bar({required this.at, required this.parts});
  final double at;
  final List<(double, Color)> parts;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) => SizedBox(
      height: 30,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            top: 8,
            bottom: 8,
            child: Row(
              children: [
                for (final (i, (w, col)) in parts.indexed) ...[
                  if (i > 0) gap(4),
                  Expanded(
                    flex: (w * 1000).round(),
                    child: Container(
                      decoration: BoxDecoration(
                        color: col,
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Positioned(
            left: (box.maxWidth - 26) * at.clamp(0, 1),
            top: 2,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: context.c.ink,
                shape: BoxShape.circle,
                border: Border.all(color: context.c.surface, width: 4),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

// ---- Vaccine dates ----------------------------------------------------------

class VaccineCalc extends StatefulWidget {
  const VaccineCalc({super.key});
  @override
  State<VaccineCalc> createState() => _VaccineCalcState();
}

class _VaccineCalcState extends State<VaccineCalc> {
  late Member? kid = context.act.family.children
      .where((k) => k.dob != null)
      .firstOrNull;
  late DateTime? dob = kid?.dob;
  late bool free = context.act.family.governmentSchedule;
  bool past = false;

  @override
  Widget build(BuildContext context) {
    final s = context.store, today = day(s.now);
    final list = dob == null
        ? <PlanItem>[]
        : CarePlan.forMember(
            Member(id: '-', name: '', role: MemberRole.child, dob: dob)
              ..done.addAll(kid?.done ?? {}),
            government: free,
          ).where((i) => i.kind == PlanKind.vaccine).toList();
    final next = list
        .where((i) => i.doneOn == null && !i.to.isBefore(today))
        .firstOrNull;
    final gone = list
        .where((i) => i.to.isBefore(today) || i.doneOn != null)
        .length;
    return _Calc(
      title: 'Which vaccines, when?',
      tone: ToneName.teal,
      doodles: const [Dood.drops, Dood.star, Dood.rattle],
      source: free
          ? 'From the national immunisation schedule. Free at government centres.'
          : 'From the Indian Academy of Pediatrics schedule, 2025.',
      ask: [
        _KidPick(kid, (k) => setState(() => (kid = k, dob = k?.dob))),
        if (kid == null)
          Labelled(
            'Birthday, or due date',
            DateField(
              dob,
              (d) => setState(() => dob = d),
              first: DateTime(today.year - 18, today.month, today.day),
              last: addDays(today, 280),
              show: When.full,
            ),
          ),
        Labelled(
          'Which list?',
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Pick(
                'Private doctors',
                !free,
                () => setState(() => free = false),
              ),
              Pick('Government, free', free, () => setState(() => free = true)),
            ],
          ),
        ),
      ],
      answer: [
        if (list.isNotEmpty) ...[
          _Says(
            next == null ? 'All done' : 'Next',
            next == null ? 'Nothing left to give' : next.title,
            tone: ToneName.teal,
            doodle: Dood.drops,
            text: next == null
                ? null
                : '${next.from.isAfter(today) ? 'From ${When.full(next.from)}' : 'Due now, best before ${When.full(next.to)}'}. ${next.why}',
            child: _left(
              Btn(
                'Find where to get it',
                () => context.push('/f/find?need=vaccine'),
                small: true,
              ),
            ),
          ),
          if (gone > 0)
            Pad(
              bottom: 8,
              child: _left(
                Pick(
                  past
                      ? 'Hide earlier ones'
                      : 'Show ${count(gone, 'earlier one')}',
                  past,
                  () => setState(() => past = !past),
                ),
              ),
            ),
          Rows([
            for (final i in list)
              if (past || (!i.to.isBefore(today) && i.doneOn == null))
                Item(
                  lead: DateBlock(
                    i.from,
                    tone: i == next ? ToneName.teal : ToneName.plain,
                  ),
                  title: i.title,
                  sub: i.why,
                  note: i.doneOn != null
                      ? 'Given'
                      : (i.to.isBefore(today)
                            ? 'If missed, it can still be given'
                            : 'Until ${When.full(i.to)}'),
                ),
          ], indent: 84),
          gap(12),
          Pad(
            child: kid != null
                ? Btn(
                    'Open ${kid!.name}’s vaccine card',
                    () => context.push('/f/vaccines/${kid!.id}'),
                    second: true,
                  )
                : Btn(
                    'Save my child and get these dates',
                    () => context.push('/f/add'),
                    second: true,
                  ),
          ),
        ],
      ],
    );
  }
}

// ---- Growth check -----------------------------------------------------------

class GrowthCalc extends StatefulWidget {
  const GrowthCalc({super.key});
  @override
  State<GrowthCalc> createState() => _GrowthCalcState();
}

class _GrowthCalcState extends State<GrowthCalc> {
  Member? kid;
  DateTime? dob;
  Sex sex = Sex.unset;
  final kg = TextEditingController(), cm = TextEditingController();

  @override
  void initState() {
    super.initState();
    _take(context.act.family.children.where((k) => k.dob != null).firstOrNull);
  }

  void _take(Member? k) => (kid = k, dob = k?.dob, sex = k?.sex ?? Sex.unset);

  @override
  void dispose() {
    kg.dispose();
    cm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, today = day(s.now), c = context.c;
    final mo = dob == null ? null : Growth.months(dob!, today);
    final old = mo != null && mo > 60;
    final w = _number(kg, .5, 45), h = _number(cm, 30, 140);
    final out = [
      if (mo != null && !old && sex != Sex.unset) ...[
        if (w != null) ('Weight', w, Growth.z('weight', sex, mo, w)!),
        if (h != null) ('Height', h, Growth.z('length', sex, mo, h)!),
      ],
    ];
    final worry = out.any((x) => x.$3.abs() > 1.88079);
    return _Calc(
      title: 'Is my child growing well?',
      tone: ToneName.blue,
      doodles: const [Dood.duck, Dood.star, Dood.blocks],
      source: 'Compared with the WHO Child Growth Standards, birth to 5 years.',
      ask: [
        _KidPick(kid, (k) => setState(() => _take(k))),
        if (kid == null)
          Labelled(
            'Birthday',
            DateField(
              dob,
              (d) => setState(() => dob = d),
              first: DateTime(today.year - 6, today.month, today.day),
              last: today,
              show: When.full,
            ),
          ),
        if (kid == null || kid!.sex == Sex.unset)
          _SexPick(sex, (v) => setState(() => sex = v)),
        Labelled(
          'Weight today',
          Input(
            kg,
            label: 'Weight today',
            suffix: 'kg',
            type: _decimal,
            error: _range(kg, 1, 45, 'kg'),
            onChanged: (_) => setState(() {}),
          ),
        ),
        Labelled(
          'Height or length today',
          Input(
            cm,
            label: 'Height or length today',
            suffix: 'cm',
            type: _decimal,
            error: _range(cm, 30, 140, 'cm'),
            onChanged: (_) => setState(() {}),
          ),
          help: 'You can fill in just one.',
        ),
      ],
      answer: [
        if (old)
          const Note(
            'This check is for children under 5. For older children, your child’s doctor uses a different chart.',
          )
        else if (out.isNotEmpty) ...[
          _Says(
            worry ? 'Show this to a doctor' : 'Looks fine',
            worry ? 'Outside the usual range' : 'In the usual range',
            tone: worry ? ToneName.coral : ToneName.blue,
            doodle: Dood.duck,
            text: worry
                ? 'This can be normal for some children. A doctor should check it.'
                : 'What matters most is a steady line over months, not one number.',
          ),
          Tile(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, (name, v, z)) in out.indexed) ...[
                  if (i > 0) gap(20),
                  Text(
                    '$name, $v ${name == 'Weight' ? 'kg' : 'cm'}',
                    style: T.strong.copyWith(color: c.ink),
                  ),
                  gap(4),
                  _Bar(
                    at: Growth.percentile(z) / 100,
                    parts: [
                      (.08, c.coralBold),
                      (.84, c.tealBold),
                      (.08, c.coralBold),
                    ],
                  ),
                  gap(2),
                  Text(_inTen(z), style: T.small.copyWith(color: c.soft)),
                ],
              ],
            ),
          ),
          gap(12),
          if (kid != null)
            Pad(
              bottom: 8,
              child: Btn('Save to ${kid!.name}’s growth', () {
                context.act.change(() {
                  if (kid!.sex == Sex.unset) kid!.sex = sex;
                  if (w != null) {
                    s.measures.add(Measure(kid!.id, 'weight', today, w));
                  }
                  if (h != null) {
                    s.measures.add(Measure(kid!.id, 'length', today, h));
                  }
                });
                context.pushReplacement('/f/growth/${kid!.id}');
              }),
            ),
          Pad(
            child: Btn(
              'Find a child doctor',
              () => context.push(
                linkTo('/f/find', {
                  'need': 'paediatrician',
                  if (worry) 'about': 'Please check my child’s growth.',
                }),
              ),
              second: true,
            ),
          ),
        ],
      ],
    );
  }

  static String _inTen(double z) {
    final p = Growth.percentile(z).round().clamp(1, 99);
    return 'Out of 100 children this age, about $p are smaller.';
  }
}

// ---- Fertile days -----------------------------------------------------------

class FertileCalc extends StatefulWidget {
  const FertileCalc({super.key});
  @override
  State<FertileCalc> createState() => _FertileCalcState();
}

class _FertileCalcState extends State<FertileCalc> {
  DateTime? on;
  int short = 28, long = 28;
  bool lower = false;

  @override
  void initState() {
    super.initState();
    final s = context.act, m = s.family.mother;
    if (m != null && !m.isPregnant) {
      final y = Cycle.of(s.measures, m, s.now);
      if (y.known && !y.stale) {
        on = y.last;
        short = y.shortest.clamp(20, 45);
        long = y.longest.clamp(20, 45);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, today = day(s.now), c = context.c;
    // Two made-up gaps carry her shortest and longest month.
    final y = on == null
        ? null
        : Cycle([
            (addDays(on!, -short - long), 0),
            (addDays(on!, -long), 0),
            (on!, 0),
          ], today);
    final old = y != null && y.late > 0;
    final regular = short >= 26 && long <= 32;
    return _Calc(
      title: 'When can I get pregnant?',
      tone: ToneName.amber,
      doodles: const [Dood.flower, Dood.heart, Dood.star],
      source:
          'An estimate. The egg can be released days earlier or later than expected, even with regular periods.',
      ask: [
        Labelled(
          'First day of your last period',
          DateField(
            on,
            (d) => setState(() => on = d),
            first: addDays(today, -90),
            last: today,
            show: When.full,
          ),
        ),
        Labelled(
          'Shortest gap between periods',
          CycleLength(
            short,
            (v) => setState(() => (short = v, long = long < v ? v : long)),
          ),
          help: 'From the first day of one to the first day of the next.',
        ),
        Labelled(
          'Longest gap between periods',
          CycleLength(
            long,
            (v) => setState(() => (long = v, short = short > v ? v : short)),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Pick('I want a baby', !lower, () => setState(() => lower = false)),
            Pick(
              'I don’t want to get pregnant',
              lower,
              () => setState(() => lower = true),
            ),
          ],
        ),
      ],
      answer: [
        if (y != null && old)
          Note(
            'Your next period was expected around ${When.date(y.next)}. If it is late and you could be pregnant, take a home test.',
            tone: ToneName.coral,
          )
        else if (y != null && !lower) ...[
          _Says(
            y.fertileNow ? 'Now is a good time' : 'Best days to try',
            '${When.date(y.fertileNext.$1)} to ${When.date(y.fertileNext.$2)}',
            tone: ToneName.teal,
            doodle: Dood.leaf,
            text:
                'Next period around ${When.date(y.next)}. Sex every 2 or 3 days all month works just as well as counting.',
          ),
        ] else if (y != null) ...[
          if (regular)
            _Says(
              'Higher chance of pregnancy',
              '${When.date(addDays(on!, Cycle.unsafeFrom - 1))} to ${When.date(addDays(on!, Cycle.unsafeTo - 1))}',
              tone: ToneName.coral,
              doodle: Dood.cloud,
              text:
                  'The other days before your next period have a lower chance, but never zero.',
            )
          else
            const _Says(
              'Counting days will not protect you',
              'No lower-chance days',
              tone: ToneName.coral,
              doodle: Dood.cloud,
              text:
                  'It only works when every gap is 26 to 32 days. Use protection on every day.',
            ),
          Panel(
            tone: ToneName.amber,
            child: Text(
              'About 1 in 8 women who rely on counting days get pregnant within a year. Pills, injections and a copper-T protect far better. Only condoms also protect you from infections. If protection failed, an emergency pill works best straight away, and up to 5 days at most.',
              style: T.small.copyWith(color: c.ink),
            ),
          ),
          gap(10),
        ],
        if (y != null) ...[
          Pad(
            child: Btn(
              'Follow it every month',
              () => context.push('/f/period'),
            ),
          ),
          gap(8),
          Pad(
            child: Btn(
              'Talk to a women’s doctor',
              () => context.push(
                linkTo('/f/find', {
                  'need': 'women',
                  'about': lower
                      ? 'I want to talk about birth control.'
                      : 'We are planning a baby.',
                }),
              ),
              second: true,
            ),
          ),
        ],
      ],
    );
  }
}

// ---- Weight in pregnancy ----------------------------------------------------

class GainCalc extends StatefulWidget {
  const GainCalc({super.key});
  @override
  State<GainCalc> createState() => _GainCalcState();
}

class _GainCalcState extends State<GainCalc> {
  final cm = TextEditingController(), kg = TextEditingController();
  late int week = switch (context.act.family.mother?.edd) {
    final d? => Pregnancy.weeksAt(d, context.act.now).clamp(4, 40),
    _ => 12,
  };

  @override
  void dispose() {
    cm.dispose();
    kg.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = _number(cm, 120, 200), w = _number(kg, 30, 180);
    final b = h == null || w == null ? null : Sums.bmi(w, h);
    String n(double v) =>
        v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);
    final all = b == null ? null : Sums.gain(b);
    final now = b == null ? null : Sums.gainBy(b, week);
    return _Calc(
      title: 'How much weight should I gain?',
      tone: ToneName.plain,
      doodles: const [Dood.leaf, Dood.heart],
      source:
          'For one baby, from the 2009 US Institute of Medicine ranges. Your doctor may use slightly different numbers for Indian women, for twins or for diabetes.',
      ask: [
        Labelled(
          'Your height',
          Input(
            cm,
            label: 'Your height',
            suffix: 'cm',
            type: _decimal,
            error: _range(cm, 120, 200, 'cm'),
            onChanged: (_) => setState(() {}),
          ),
        ),
        Labelled(
          'Your weight before pregnancy',
          Input(
            kg,
            label: 'Your weight before pregnancy',
            suffix: 'kg',
            type: _decimal,
            error: _range(kg, 30, 180, 'kg'),
            onChanged: (_) => setState(() {}),
          ),
        ),
        Labelled(
          'How far along?',
          _Step(week, 'weeks', 4, 40, (v) => setState(() => week = v)),
        ),
      ],
      answer: [
        if (b != null) ...[
          _Says(
            'By the end, aim to gain',
            '${n(all!.$1)} to ${n(all.$2)} kg',
            tone: ToneName.teal,
            doodle: Dood.leaf,
            text:
                'By week $week, about ${n(now!.$1)} to ${n(now.$2)} kg. That means weighing ${n(w! + now.$1)} to ${n(w + now.$2)} kg now.',
          ),
          const Note(
            'Do not try to lose weight while pregnant. If you are far outside this range, talk to your doctor.',
          ),
          gap(10),
          Pad(
            child: Btn(
              'Talk to a food expert',
              () => context.push('/f/find?need=nutrition'),
              second: true,
            ),
          ),
        ],
      ],
    );
  }
}

// ---- Born early -------------------------------------------------------------

class EarlyCalc extends StatefulWidget {
  const EarlyCalc({super.key});
  @override
  State<EarlyCalc> createState() => _EarlyCalcState();
}

class _EarlyCalcState extends State<EarlyCalc> {
  DateTime? dob;
  int weeks = 34, days = 0;

  @override
  Widget build(BuildContext context) {
    final s = context.store, today = day(s.now);
    final n = dob == null ? null : Sums.correctedDays(dob!, weeks, days, today);
    return _Calc(
      title: 'My baby came early',
      tone: ToneName.amber,
      doodles: const [Dood.feet, Dood.star, Dood.heart],
      ask: [
        Labelled(
          'Birthday',
          DateField(
            dob,
            (d) => setState(() => dob = d),
            first: addDays(today, -1100),
            last: today,
            show: When.full,
          ),
        ),
        Labelled(
          'Born at',
          Row(
            children: [
              Expanded(
                child: _Step(
                  weeks,
                  'weeks',
                  22,
                  36,
                  (v) => setState(() => weeks = v),
                ),
              ),
              Expanded(
                child: _Step(
                  days,
                  'days',
                  0,
                  6,
                  (v) => setState(() => days = v),
                ),
              ),
            ],
          ),
        ),
      ],
      answer: [
        if (n != null) ...[
          _Says(
            'Expect what a baby does at',
            n < 0
                ? 'Not yet at the due date'
                : ageInWords(addDays(today, -n), today),
            tone: ToneName.amber,
            doodle: Dood.feet,
            text: n < 0
                ? '${count(-n, 'day')} to go until the day your baby was due. Your baby is still doing the growing that would have happened inside you.'
                : 'Doctors call this corrected age. By the calendar, your baby is ${ageInWords(dob!, today).toLowerCase()}.',
          ),
          const Rows([
            Item(
              lead: Glyph(Ph.ruler, tone: ToneName.blue),
              title: 'Growth, sitting, walking, talking',
              sub: 'Use the corrected age until 2 years',
            ),
            Item(
              lead: Glyph(Ph.syringe),
              title: 'Vaccines',
              sub: 'Use the real birthday. Do not wait',
            ),
          ]),
          gap(12),
          Pad(
            child: Btn(
              'Find a newborn expert',
              () => context.push('/f/find?need=neonatologist'),
              second: true,
            ),
          ),
        ],
      ],
    );
  }
}

// ---- Height guess -----------------------------------------------------------

class HeightCalc extends StatefulWidget {
  const HeightCalc({super.key});
  @override
  State<HeightCalc> createState() => _HeightCalcState();
}

class _HeightCalcState extends State<HeightCalc> {
  Sex sex = Sex.unset;
  final a = TextEditingController(), b = TextEditingController();

  @override
  void dispose() {
    a.dispose();
    b.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final x = _number(a, 120, 200), y = _number(b, 130, 220);
    final h = x == null || y == null || sex == Sex.unset
        ? null
        : Sums.adultHeight(sex, x, y);
    String feet(double cm) {
      final i = (cm / 2.54).round();
      return '${i ~/ 12} ft ${i % 12} in';
    }

    return _Calc(
      title: 'How tall will my child be?',
      tone: ToneName.teal,
      doodles: const [Dood.kite, Dood.plane, Dood.star],
      source:
          'The middle of the parents’ heights. Food, sleep and health matter too.',
      ask: [
        _SexPick(sex, (v) => setState(() => sex = v)),
        for (final (c, w, lo, hi) in [
          (a, 'Mother’s height', 120.0, 200.0),
          (b, 'Father’s height', 130.0, 220.0),
        ])
          Labelled(
            w,
            Input(
              c,
              label: w,
              suffix: 'cm',
              type: _decimal,
              error: _range(c, lo, hi, 'cm'),
              onChanged: (_) => setState(() {}),
            ),
          ),
      ],
      answer: [
        if (h != null) ...[
          _Says(
            'As an adult, about',
            '${h.round()} cm',
            tone: ToneName.teal,
            doodle: Dood.kite,
            text:
                'That is ${feet(h)}. Most children end up between ${(h - 8.5).round()} and ${(h + 8.5).round()} cm.',
          ),
          Pad(
            child: Btn(
              'Check growth now',
              () => context.push('/f/calc/growth'),
              second: true,
            ),
          ),
        ],
      ],
    );
  }
}
