import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/content.dart';
import '../domain/cycle.dart';
import '../domain/growth.dart';
import '../domain/models.dart';
import '../domain/nudge.dart';
import '../domain/pregnancy.dart';
import '../domain/vaccines.dart';
import 'cycle.dart';
import 'extras.dart';
import 'journey.dart';
import 'keeps.dart';
import 'memory.dart';
import 'shared.dart';
import 'tracking.dart';

/// Everything a family follows for one person: a big button for what is used
/// often, and the rest in named groups that open.
class TrackPage extends StatelessWidget {
  const TrackPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.store, now = s.now, m = s.member;
    final tone = toneOf(m, now);
    VoidCallback to(String x) =>
        () => context.push(x);
    Choice big(IconData i, String label, String sub, String path) =>
        Choice(i, label, to(path), sub: sub, tone: tone);
    Widget row(
      IconData i,
      String title,
      String sub,
      String path, [
      ToneName? t,
    ]) => Item(
      lead: Glyph(i, tone: t ?? tone),
      title: title,
      sub: sub,
      go: true,
      onTap: to(path),
    );
    Measure? last(String k) => s.measures
        .where((x) => x.memberId == m.id && x.kind == k)
        .fold<Measure?>(
          null,
          (a, b) => a == null || b.at.isAfter(a.at) ? b : a,
        );
    int kept(KeepKind k) =>
        keepsOf(s, k).where((x) => x.memberId == m.id).length;
    final often = <Choice>[], ready = <Widget>[], rest = <Widget>[];
    // Under each name, how it stands today, not what the page is for.
    String ago(DateTime at) => MedicinesPage.since(now.difference(at));
    final (did, steps) = roadSteps(context, m);
    final road = big(
      Ph.path,
      tr('Roadmap'),
      m.isChild || !cyclic(m, now)
          ? '$did of $steps steps done'
          : 'Your months ahead',
      '/f/journey',
    );
    final pages = memoriesOf(s, m).length;
    final book = big(
      m.isChild ? Ph.star : Ph.heart,
      tr('Memory book'),
      pages > 0
          ? count(pages, 'memory', 'memories')
          : (m.isChild ? 'Firsts and photos' : 'Letters and photos'),
      '/f/memories/${m.id}',
    );

    final been = visitsOf(s, m).length;
    final visits = row(
      Ph.hospital,
      'Hospital visits',
      been == 0
          ? 'Write them down, with the papers'
          : '${count(been, 'visit')} written down',
      '/f/visits/${m.id}',
    );
    if (m.isChild) {
      final age = m.dob == null ? 0 : daysBetween(m.dob!, now);
      final kg = last('weight');
      final vac = s
          .planFor(m)
          .where((i) => i.kind == PlanKind.vaccine)
          .toList();
      final seen = milestones
          .where((x) => s.reached.contains('${m.id}/${x.id}'))
          .length;
      final missed = behind(s, m).length;
      // Counted as the vaccine page counts them.
      final due = vac
          .where((i) => i.onCard && i.skippedOn == null && i.doneOn == null)
          .where((i) => !i.from.isAfter(now))
          .length;
      DateTime? newest(Iterable<DateTime> x) =>
          x.isEmpty ? null : x.reduce((a, b) => a.isAfter(b) ? a : b);
      final fed = newest(
        s.diary
            .where((x) => x.memberId == m.id && x.kind == DiaryKind.feed)
            .map((x) => x.start),
      );
      final dose = newest(
        keepsOf(
          s,
          KeepKind.medicine,
        ).where((x) => x.memberId == m.id).map((x) => x.at),
      );
      final food = age > 150 && age < 1100, diary = age < 400;
      final foods = kept(KeepKind.food);
      often.addAll([
        big(
          Ph.chartLineUp,
          tr('Growth'),
          kg == null
              ? 'Add the first weight'
              : '${kg.value} kg on ${When.date(kg.at)}',
          '/f/growth/${m.id}',
        ),
        big(
          Ph.syringe,
          tr('Vaccines'),
          due > 0 ? '$due to catch up' : 'Up to date',
          '/f/vaccines/${m.id}',
        ),
        big(
          Ph.puzzlePiece,
          tr('Milestones'),
          missed > 0
              ? '$missed to check'
              : (seen == 0 ? 'Smiling, sitting, talking' : '$seen ticked'),
          '/f/milestones/${m.id}',
        ),
        if (diary)
          big(
            Ph.notebook,
            tr('Baby diary'),
            fed == null ? 'Feeds, sleep, nappies' : 'Fed ${ago(fed)}',
            '/f/diary/${m.id}',
          )
        else
          big(
            Ph.pill,
            tr('Medicines'),
            dose == null ? 'What was given, and when' : 'Last one ${ago(dose)}',
            '/f/medicines/${m.id}',
          ),
        book,
        road,
      ]);
      rest.addAll([
        visits,
        if (food)
          row(
            Ph.carrot,
            'Meal planner',
            age < 183
                ? 'Food starts at 6 months. Look ahead'
                : 'What to cook, how much, how thick',
            '/f/meals/${m.id}',
          ),
        if (food)
          row(
            Ph.bowlFood,
            'First foods',
            foods == 0
                ? 'What was tried, and how it went'
                : '$foods tried so far',
            '/f/foods/${m.id}',
          ),
        if (diary)
          row(
            Ph.pill,
            'Medicines given',
            dose == null
                ? 'So nobody gives the same dose twice'
                : 'Last one ${ago(dose)}',
            '/f/medicines/${m.id}',
          ),
        if (vac.any((i) => i.isOpen))
          row(
            Ph.wallet,
            'Vaccine prices',
            'Brands, and what to keep ready',
            '/f/prices?m=${m.id}',
          ),
        if (age > 90 && age < 2400)
          row(
            Ph.tooth,
            'Milk teeth',
            '${kept(KeepKind.tooth)} of 20 so far',
            '/f/teeth/${m.id}',
          ),
      ]);
    } else {
      final bp = last('bp'), kg = last('mumWeight');
      final w = m.isPregnant ? Pregnancy.weeksAt(m.edd!, now) : 0;
      final y = Cycle.of(s.measures, m, now);
      final periods = cyclic(m, now);
      Iterable<Measure> today(String k) => s.measures.where(
        (x) => x.memberId == m.id && x.kind == k && daysBetween(x.at, now) == 0,
      );
      final signs = today('sign').length;
      final water = today('water').firstOrNull?.value.round() ?? 0;
      often.addAll([
        if (periods)
          big(
            Ph.calendarBlank,
            tr('My periods'),
            y.known && !y.stale
                ? 'Day ${y.today}. ${cycleLine(y, now)}'
                : 'Add your last one',
            '/f/period',
          ),
        if (w >= 34)
          big(
            Ph.timer,
            tr('Time my pains'),
            'Know when to go in',
            '/f/contractions',
          ),
        if (m.isPregnant)
          big(
            Ph.babyCarriage,
            tr('My baby this week'),
            'Week $w',
            '/f/week/${w.clamp(4, 42)}',
          ),
        big(
          Ph.heartbeat,
          tr('Pressure and weight'),
          [
            if (bp != null) '${bp.value.round()}/${bp.value2!.round()}',
            if (kg != null) '${kg.value} kg',
          ].join(', ').ifEmpty('From home or the clinic'),
          '/f/health',
        ),
        big(
          Ph.personArmsSpread,
          tr('My body today'),
          signs + water > 0
              ? [
                  if (signs > 0) count(signs, 'thing noted', 'things noted'),
                  if (water > 0) count(water, 'glass', 'glasses'),
                ].join(', ')
              : (periods ? 'Cramps, sleep, water' : 'What you notice, water'),
          '/f/body',
        ),
        big(Ph.smiley, tr('How I feel'), 'Only you see it', '/f/mood'),
        if (m.isPregnant || kept(KeepKind.letter) > 0) book,
        if (periods)
          big(
            Ph.flower,
            tr('Infertility'),
            'Tests, treatment and help',
            '/f/fertility',
          ),
        if (w < 34) road,
      ]);
      if (m.isPregnant) {
        final packed = keepsOf(s, KeepKind.bag).where((x) => x.done).length;
        final names = keepsOf(s, KeepKind.name).length;
        ready.addAll([
          row(
            Ph.suitcaseSimple,
            'Hospital bag',
            packed == 0 ? 'A list to pack from' : '$packed packed',
            '/f/bag',
          ),
          row(
            Ph.note,
            'Birth wishes',
            'What matters to you, on one page',
            '/f/wishes',
          ),
          row(
            Ph.wallet,
            'Money for the birth',
            'What to keep ready, and government help',
            '/f/money',
          ),
          row(
            Ph.star,
            'Baby names',
            names == 0
                ? 'With meanings, and a shortlist'
                : '${count(names, 'name')} you like',
            '/f/names',
          ),
        ]);
      }
      if (w >= 34) {
        rest.add(
          row(
            Ph.path,
            tr('Roadmap'),
            '$did of $steps steps done',
            '/f/journey',
          ),
        );
      }
      rest.addAll([
        visits,
        row(
          Ph.leaf,
          'Breathing and pelvic floor',
          'Two minutes, guided',
          '/f/breathe',
        ),
        if (!periods && !m.isPregnant)
          row(
            Ph.drop,
            'Period tracker',
            'For when your periods come back',
            '/f/period',
          ),
      ]);
    }
    final jobs = keepsOf(s, KeepKind.task).where((x) => !x.done).length;
    final asks = keepsOf(s, KeepKind.ask, m.id).where((x) => !x.done).length;
    // What is inside, in its own words.
    Widget group(IconData i, String title, List<Widget> list, [ToneName? t]) =>
        list.length == 1
        ? Tile(
            pad: 0,
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: list.single,
          )
        : More(
            title,
            [
              for (final (n, x) in list.whereType<Item>().indexed)
                n == 0
                    ? x.title
                    : x.title[0].toLowerCase() + x.title.substring(1),
            ].join(', '),
            icon: i,
            tone: t ?? tone,
            roomy: true,
            child: Column(children: list),
          );
    return Screen(
      back: false,
      width: 760,
      tone: tone,
      title: tr('Track'),
      doodles: const [Dood.kite],
      top: const Align(alignment: Alignment.centerLeft, child: WhoRow()),
      children: [
        gap(12),
        Cols([
          Choices(often, most: often.length % 3 == 0 ? 3 : 4),
          gap(16),
          if (ready.isNotEmpty)
            group(Ph.suitcaseSimple, tr('Getting ready for the birth'), ready),
          if (rest.isNotEmpty)
            group(Ph.listBullets, 'More for ${m.name}', rest),
          Side(
            group(Ph.usersThree, tr('For the whole family'), [
              row(
                Ph.bellRinging,
                tr('Reminders'),
                'Tablets, visits, vaccines and periods',
                '/f/reminders',
                ToneName.plain,
              ),
              row(
                Ph.question,
                'Questions for the doctor',
                asks == 0 ? 'Write them as they come' : '$asks waiting',
                '/f/ask',
                ToneName.plain,
              ),
              row(
                Ph.usersThree,
                'Helping hands',
                jobs == 0
                    ? 'For fathers, grandparents and friends'
                    : count(jobs, 'job'),
                '/f/helpers',
                ToneName.plain,
              ),
              row(
                Ph.compassTool,
                'Quick answers',
                'Due date, vaccine dates, fertile days and more',
                '/f/answers',
                ToneName.plain,
              ),
            ], ToneName.plain),
          ),
        ]),
      ],
    );
  }
}

extension on String {
  String ifEmpty(String other) => isEmpty ? other : this;
}

/// The calculators, named by the question they answer.
class AnswersPage extends StatelessWidget {
  const AnswersPage({super.key});

  static const _list = [
    (
      'Pregnancy',
      ToneName.mother,
      [
        ('When is my baby due?', 'And how many weeks am I?', 'calc/due'),
        (
          'How much weight should I gain?',
          'For your height, in pregnancy',
          'calc/weight',
        ),
        (
          'Is it time to go to hospital?',
          'Time your contractions',
          'contractions',
        ),
      ],
    ),
    (
      'Periods',
      ToneName.cycle,
      [
        (
          'When can I get pregnant?',
          'Fertile days, and lower-chance days',
          'calc/fertile',
        ),
      ],
    ),
    (
      'Children',
      ToneName.child,
      [
        (
          'Which vaccines, when?',
          'All the dates from the birthday',
          'calc/vaccines',
        ),
        (
          'What will the vaccines cost?',
          'Brands, prices and a total',
          'prices',
        ),
        (
          'Fever after a vaccine?',
          'How much paracetamol, by weight',
          'calc/fever',
        ),
        ('Is my child growing well?', 'Check weight and height', 'calc/growth'),
        (
          'My baby came early',
          'Find the age to judge progress by',
          'calc/early',
        ),
        (
          'How tall will my child be?',
          'A guess from the parents',
          'calc/height',
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) => Screen(
    home: '/f/tools',
    width: 760,
    tone: ToneName.plain,
    doodles: const [Dood.spark],
    title: 'Quick answers',
    lead: 'Pick the question. Nothing you type here is saved.',
    children: [
      for (final (title, tone, list) in _list)
        Section(
          title,
          top: 14,
          children: [
            Rows([
              for (final (q, sub, path) in list)
                Item(
                  lead: Glyph(Ph.compassTool, tone: tone),
                  title: q,
                  sub: sub,
                  go: true,
                  onTap: () => context.push('/f/$path'),
                ),
            ], indent: 78),
          ],
        ),
      Pad(
        top: 16,
        child: Text(
          'These are guides, not a diagnosis. Your doctor knows your full story.',
          style: T.small.copyWith(color: context.c.faint),
        ),
      ),
    ],
  );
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
    home: '/f/answers',
    width: deskWidth,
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
      padding: const EdgeInsets.only(bottom: 8),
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
                fontSize: 29.5,
                height: 1.08,
                color: c.ink,
              ),
            ),
            if (text != null) ...[
              gap(8),
              Text(text!, style: T.body.copyWith(color: c.ink)),
            ],
            if (child != null) ...[gap(16), child!],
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
  return v != null && v >= lo && v <= hi ? v : null;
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
    final s = context.act, m = s.mother;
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
    final m = s.mother;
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
      tone: ToneName.mother,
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
            tone: ToneName.alert,
          )
        else if (due != null) ...[
          _Says(
            'Your baby may arrive around',
            When.full(due),
            tone: ToneName.mother,
            doodle: Dood.balloon,
            text:
                'You are ${count(at ~/ 7, 'week')}${at % 7 > 0 ? ' and ${count(at % 7, 'day')}' : ''} pregnant.',
            child: _Thirds(at / 280),
          ),
          Rows([
            for (final (t, a, b, tone, icon) in [
              ('First detailed scan', 11, 13, ToneName.mother, Ph.waveform),
              ('Baby’s body check scan', 18, 20, ToneName.mother, Ph.waveform),
              ('Sugar test', 24, 28, ToneName.mother, Ph.testTube),
              ('Baby can come any day', 37, 41, ToneName.mother, Ph.baby),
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
            top: 8,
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
        padding: const EdgeInsets.only(right: 32),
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
            Member(
              id: '-',
              name: '',
              role: MemberRole.child,
              dob: dob,
              sex: kid?.sex ?? Sex.unset,
              extras: kid?.extras,
              done: kid?.done,
            ),
            government: free,
          ).where((i) => i.onCard).toList();
    final next = list
        .where((i) => i.doneOn == null && !i.to.isBefore(today))
        .firstOrNull;
    final gone = list
        .where((i) => i.to.isBefore(today) || i.doneOn != null)
        .length;
    return _Calc(
      title: 'Which vaccines, when?',
      tone: ToneName.child,
      doodles: const [Dood.drops, Dood.star, Dood.rattle],
      source: free
          ? 'From the National Immunisation Schedule, given at government centres.'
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
              Pick('Government (NIS)', free, () => setState(() => free = true)),
            ],
          ),
        ),
      ],
      answer: [
        if (list.isNotEmpty) ...[
          _Says(
            next == null ? 'All done' : 'Next',
            next == null ? 'Nothing left to give' : next.title,
            tone: ToneName.child,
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
                    tone: i == next ? ToneName.child : ToneName.child,
                  ),
                  title: i.title,
                  sub: i.why,
                  note: i.doneOn != null
                      ? 'Given'
                      : (i.to.isBefore(today)
                            ? 'If missed, it can still be given'
                            : '${When.full(i.from)} to ${When.full(i.to)}'),
                ),
          ], indent: 84),
          gap(12),
          const Note(
            'Some children also need Japanese encephalitis (JE), meningococcal (MCV) or yearly flu vaccines after 5. You can add these on the vaccine card.',
          ),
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
    final mo = dob == null
        ? null
        : (kid == null
              ? Growth.months(dob!, today)
              : Growth.ageOf(kid!, today));
    final old = mo != null && mo > 60;
    final w = _number(kg, .5, 45), h = _number(cm, 30, 140);
    final out = [
      if (mo != null && mo >= 0 && !old && sex != Sex.unset) ...[
        if (w != null) ('Weight', w, Growth.z('weight', sex, mo, w)!),
        if (h != null) ('Height', h, Growth.z('length', sex, mo, h)!),
      ],
    ];
    final worry = out.any((x) => x.$3.abs() > 1.88079);
    return _Calc(
      title: 'Is my child growing well?',
      tone: ToneName.child,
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
            tone: worry ? ToneName.alert : ToneName.child,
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
                    parts: [(.08, c.band), (.84, c.child.bold), (.08, c.band)],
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
    final s = context.act, m = s.mother;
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
      tone: ToneName.cycle,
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
            tone: ToneName.cycle,
          )
        else if (y != null && !lower) ...[
          _Says(
            y.fertileNow ? 'Now is a good time' : 'Best days to try',
            '${When.date(y.fertileNext.$1)} to ${When.date(y.fertileNext.$2)}',
            tone: ToneName.cycle,
            doodle: Dood.leaf,
            text:
                'Next period around ${When.date(y.next)}. Sex every 2 or 3 days all month works just as well as counting.',
          ),
        ] else if (y != null) ...[
          if (regular)
            _Says(
              'Higher chance of pregnancy',
              '${When.date(addDays(on!, Cycle.unsafeFrom - 1))} to ${When.date(addDays(on!, Cycle.unsafeTo - 1))}',
              tone: ToneName.cycle,
              doodle: Dood.cloud,
              text:
                  'The other days before your next period have a lower chance, but never zero.',
            )
          else
            const _Says(
              'Counting days will not protect you',
              'No lower-chance days',
              tone: ToneName.cycle,
              doodle: Dood.cloud,
              text:
                  'It only works when every gap is 26 to 32 days. Use protection on every day.',
            ),
          Panel(
            tone: ToneName.plain,
            child: Text(
              'About 1 in 8 women who rely on counting days get pregnant within a year. Pills, injections and a copper-T protect far better. Only condoms also protect you from infections. If protection failed, an emergency pill works best straight away, and up to 5 days at most. A copper-T fitted within 5 days works even better.',
              style: T.small.copyWith(color: c.ink),
            ),
          ),
          gap(8),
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
  late int week = switch (context.act.mother?.edd) {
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
      tone: ToneName.mother,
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
            tone: ToneName.mother,
            doodle: Dood.leaf,
            text:
                'By week $week, about ${n(now!.$1)} to ${n(now.$2)} kg. That means weighing ${n(w! + now.$1)} to ${n(w + now.$2)} kg now.',
          ),
          const Note(
            'Do not try to lose weight while pregnant. If you are far outside this range, talk to your doctor.',
          ),
          gap(8),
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
      tone: ToneName.child,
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
            tone: ToneName.child,
            doodle: Dood.feet,
            text: n < 0
                ? '${count(-n, 'day')} to go until the day your baby was due. Your baby is still doing the growing that would have happened inside you.'
                : 'Doctors call this corrected age. By the calendar, your baby is ${ageInWords(dob!, today).toLowerCase()}.',
          ),
          const Rows([
            Item(
              lead: Glyph(Ph.ruler, tone: ToneName.child),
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
      tone: ToneName.child,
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
            tone: ToneName.child,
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

// ---- Fever after a vaccine --------------------------------------------------

class FeverCalc extends StatefulWidget {
  const FeverCalc({super.key});
  @override
  State<FeverCalc> createState() => _FeverCalcState();
}

class _FeverCalcState extends State<FeverCalc> {
  final kg = TextEditingController();
  Member? kid;
  DateTime? weighed;

  /// Days old, for a child who is not in the family here.
  int? age;
  Strength? label;
  bool sure = false;

  @override
  void initState() {
    super.initState();
    final s = context.act, all = s.family.children.where((k) => k.dob != null);
    _take(all.where((k) => k.id == s.member.id).firstOrNull ?? all.firstOrNull);
  }

  void _take(Member? k) {
    kid = k;
    age = null;
    sure = false;
    weighed = null;
    kg.clear();
    if (k == null) return;
    final s = context.act;
    final last =
        s.measures
            .where((x) => x.memberId == k.id && x.kind == 'weight')
            .toList()
          ..sort((a, b) => b.at.compareTo(a.at));
    if (last.isEmpty) return;
    // A small baby’s weight from weeks ago is no longer the weight.
    final old = daysBetween(last.first.at, s.now);
    if (old > (daysBetween(k.dob!, s.now) < 365 ? 21 : 120)) return;
    weighed = last.first.at;
    kg.text = '${last.first.value}'.replaceFirst(RegExp(r'\.0$'), '');
  }

  @override
  void dispose() {
    kg.dispose();
    super.dispose();
  }

  /// A slip such as 75 for 7.5 would be a tenfold dose, so it is asked again.
  bool _odd(double w, int days) {
    if (days < 0) return false;
    final mo = days / 30.4375;
    if (mo > 60) return w < 11;
    final sex = kid == null || kid!.sex == Sex.unset ? Sex.boy : kid!.sex;
    final z = Growth.z('weight', sex, mo, w);
    return z != null && z.abs() > 3;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final days = kid?.dob == null ? age : daysBetween(kid!.dob!, s.now);
    final w = _number(kg, Paracetamol.lightest, Paracetamol.heaviest);
    final tiny = days != null && days < Paracetamol.fromDays;
    final small = days != null && !tiny && days < 91;
    // For a child not in the family only the age group is known.
    final odd =
        w != null &&
        days != null &&
        !tiny &&
        (kid == null
            ? (small && w > 9) || (age == 91 && w < 3.5)
            : _odd(w, days));
    final dose = days == null || tiny || w == null || label == null
        ? null
        : Paracetamol.dose(w, label!);
    final hold = kid == null
        ? null
        : Paracetamol.hold(
            s.keeps
                .where(
                  (k) =>
                      k.memberId == kid!.id &&
                      k.kind == KeepKind.medicine &&
                      Paracetamol.isIn(k.text),
                )
                .map((k) => k.at),
            s.now,
          );
    return _Calc(
      title: 'Fever after a vaccine',
      tone: ToneName.child,
      doodles: const [Dood.drops, Dood.heart],
      source:
          'The Health Ministry advises 10 to 15 mg of paracetamol for each kg, only once fever comes. This uses 15 mg, rounded down.',
      ask: [
        _KidPick(kid, (k) => setState(() => _take(k))),
        if (kid == null)
          Labelled(
            'How old?',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (t, d) in const [
                  ('Under 6 weeks', 0),
                  ('6 weeks to 3 months', 42),
                  ('Over 3 months', 91),
                ])
                  Pick(t, age == d, () => setState(() => age = d)),
              ],
            ),
          ),
        if (!tiny) ...[
          Labelled(
            'Weight now',
            Input(
              kg,
              label: 'Weight now',
              suffix: 'kg',
              type: _decimal,
              error: _range(
                kg,
                Paracetamol.lightest,
                Paracetamol.heaviest,
                'kg',
              ),
              onChanged: (_) => setState(() => (weighed = null, sure = false)),
            ),
            help: weighed == null
                ? 'Weigh today if you can.'
                : 'Weighed on ${When.full(weighed!)}. Change it if you have a newer one.',
          ),
          Labelled(
            'What does the bottle say?',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final x in Strength.values)
                  Pick(x.label, label == x, () => setState(() => label = x)),
              ],
            ),
            help:
                'Drops are much stronger than syrup. Read the label, and choose nothing if it does not match.',
          ),
        ],
      ],
      answer: [
        if (tiny)
          const _Says(
            'Under 6 weeks',
            'Call your doctor now',
            tone: ToneName.alert,
            doodle: Dood.heart,
            text:
                'Fever in a baby this young needs a doctor the same day. Do not give any fever medicine first.',
          )
        else if (hold != null)
          _Says(
            'Not yet',
            'Wait',
            tone: ToneName.alert,
            doodle: Dood.drops,
            text: hold,
            child: _left(
              Btn(
                'See the doses given',
                () => context.push('/f/medicines/${kid!.id}'),
                small: true,
              ),
            ),
          )
        else if (dose != null && odd && !sure)
          _Says(
            'Check the weight',
            '${kg.text.trim()} kg?',
            tone: ToneName.alert,
            doodle: Dood.duck,
            text:
                'That is unusual for this age. A wrong weight gives a wrong dose.',
            child: _left(
              Btn(
                'I checked, it is right',
                () => setState(() => sure = true),
                small: true,
              ),
            ),
          )
        else if (dose != null) ...[
          if (small)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Panel(
                tone: ToneName.alert,
                child: Text(
                  'Under 3 months: call your doctor before giving this. Fever this young can be more than the vaccine.',
                ),
              ),
            ),
          _Says(
            'One dose, only if there is fever',
            '${_ml(dose.ml)} ml',
            tone: ToneName.child,
            doodle: Dood.drops,
            text:
                '${dose.mg} mg of paracetamol. ${label == Strength.drops ? 'Use the dropper from this bottle.' : 'Use the cup or a syringe, not a kitchen spoon.'}',
            child: kid == null
                ? null
                : _left(
                    Btn('Given now, write it down', () {
                      final k = newKeep(
                        s,
                        KeepKind.medicine,
                        'Paracetamol, ${_ml(dose.ml)} ml (${dose.mg} mg)',
                        of: kid!.id,
                      );
                      context.act.change(() => s.keeps.add(k));
                      say(
                        context,
                        '${When.time(s.now)}. Written down.',
                        undo: 'Undo',
                        onUndo: () => s.change(() => s.keeps.remove(k)),
                      );
                    }, small: true),
                  ),
          ),
          Tile(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, (h, t)) in const [
                  (
                    'When',
                    'Only at 38°C (100.4°F) or more, or if your child feels hot. Never before a vaccine: it can weaken it.',
                  ),
                  (
                    'Again?',
                    'Wait 4 to 6 hours. No more than 4 doses in 24 hours.',
                  ),
                  (
                    'Not together',
                    'Many cold medicines also have paracetamol. Never give both. Ask first if your child has liver trouble.',
                  ),
                  (
                    'Also helps',
                    'Extra feeds, light clothes, and holding your baby close.',
                  ),
                ].indexed) ...[
                  if (i > 0) gap(12),
                  Text(h, style: T.strong.copyWith(color: c.ink)),
                  Text(t, style: T.body.copyWith(color: c.soft)),
                ],
              ],
            ),
          ),
          gap(8),
        ],
        if (days != null) ...[
          Panel(
            tone: ToneName.alert,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Go to hospital for',
                  style: T.head.copyWith(color: c.danger),
                ),
                gap(4),
                Text(
                  'A fit, fast or hard breathing, blue lips, bleeding spots, vomiting everything, not feeding, or a child who is hard to wake. Also for fever beyond 2 days.',
                  style: T.body.copyWith(color: c.ink),
                ),
              ],
            ),
          ),
          gap(12),
          Pad(
            child: Btn(
              'Find a child doctor',
              () => context.push('/f/find?need=paediatrician'),
              second: true,
            ),
          ),
        ],
      ],
    );
  }

  static String _ml(double v) => v == v.roundToDouble() ? '${v.round()}' : '$v';
}
