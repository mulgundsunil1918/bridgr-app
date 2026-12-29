import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/content.dart';
import '../domain/cycle.dart';
import '../domain/growth.dart';
import '../domain/models.dart';
import '../domain/pregnancy.dart';
import '../domain/store.dart';
import '../domain/vaccines.dart';
import 'also.dart';
import 'shared.dart';
import 'growth_chart.dart';
import 'keeps.dart';
import 'learn.dart';

class VaccinesPage extends StatelessWidget {
  const VaccinesPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final s = context.store, m = s.family.member(id), c = context.c;
    if (m == null) return const Missing(home: '/f/today');
    final card = s.planFor(m).where((i) => i.onCard).toList();
    final list = card.where((i) => i.kind == PlanKind.vaccine);
    final done = list.where((i) => i.doneOn != null).length;
    final skipped = list.where((i) => i.stateAt(s.now) == PlanState.skipped);
    final passed = list
        .where((i) => i.skippedOn == null && !i.from.isAfter(s.now))
        .length;
    // What needs doing comes first; the rest opens when it is wanted.
    final given = card.where((i) => i.doneOn != null).toList();
    final left = card.where((i) => i.doneOn == null).toList();
    final waiting = left
        .where((i) => i.stateAt(s.now) != PlanState.later)
        .toList();
    final ahead = left
        .where((i) => i.stateAt(s.now) == PlanState.later)
        .toList();
    final now = [...waiting, ...ahead.take(waiting.isEmpty ? 2 : 1)];
    final after = ahead.skip(waiting.isEmpty ? 2 : 1).toList();
    Widget line(PlanItem i) => Item(
      lead: Icon(
        i.doneOn != null
            ? PhFill.checkCircle
            : i.skippedOn != null
            ? Ph.question
            : switch (i.stateAt(s.now)) {
                PlanState.later => Ph.circleDashed,
                PlanState.overdue => Ph.clock,
                _ => Ph.circle,
              },
        size: 28,
        color: i.doneOn != null
            ? c.action
            : (i.stateAt(s.now) == PlanState.overdue ? c.ink : c.faint),
      ),
      title: i.title,
      sub: i.why,
      note: window(i, s.now),
      onTap: () => openPlanItem(context, m, i),
      go: true,
    );
    return Screen(
      home: '/f/today',
      tone: ToneName.child,
      doodles: const [Dood.star, Dood.balloon, Dood.heart, Dood.spark],
      title: '${m.name}’s vaccines',
      top: Builder(
        builder: (context) {
          final c = context.c;
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            child: SpanHero(
              maxWidth: 300,
              progress: list.isEmpty ? 0 : done / list.length,
              tone: c.tone(ToneName.child),
              child: Column(
                children: [
                  Text(
                    '$done of ${list.length}',
                    style: T.title.copyWith(fontSize: 29.5, color: c.ink),
                  ),
                  Text(
                    [
                      if (done < passed)
                        '${passed - done} to catch up'
                      else if (skipped.isEmpty)
                        'Up to date',
                      if (skipped.isNotEmpty) '${skipped.length} skipped',
                    ].join(', '),
                    style: T.small.copyWith(
                      color: c.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  gap(12),
                ],
              ),
            ),
          );
        },
      ),
      children: [
        CardCopy(m),
        if (now.isNotEmpty)
          Section(
            'Next',
            top: 10,
            children: [
              Rows([for (final i in now) line(i)], indent: 62),
            ],
          ),
        gap(12),
        if (given.isNotEmpty)
          More(
            'Already given',
            '${given.length} done, with dates',
            icon: Ph.check,
            tone: ToneName.child,
            child: Column(children: [for (final i in given.reversed) line(i)]),
          ),
        if (after.isNotEmpty)
          More(
            'Later on',
            'Next is ${after.first.title.toLowerCase()}',
            icon: Ph.calendarBlank,
            tone: ToneName.child,
            child: Column(children: [for (final i in after) line(i)]),
          ),
        More(
          'Which schedule?',
          s.family.governmentSchedule ? 'Government (NIS)' : 'IAP, 2025',
          icon: Ph.calendarCheck,
          tone: ToneName.child,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Pad(
              child: Labelled(
                'Which schedule?',
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Pick(
                      'IAP, 2025',
                      !s.family.governmentSchedule,
                      () => context.act.change(
                        () => s.family.governmentSchedule = false,
                      ),
                    ),
                    Pick(
                      'Government (NIS)',
                      s.family.governmentSchedule,
                      () => context.act.change(
                        () => s.family.governmentSchedule = true,
                      ),
                    ),
                  ],
                ),
                help: s.family.governmentSchedule
                    ? 'The National Immunisation Schedule, given at government centres. It leaves out flu, typhoid, mumps, hepatitis A and chickenpox. Ask a paediatrician about those.'
                    : 'Used by most private paediatricians. It has everything on the government list, and more.',
              ),
            ),
          ),
        ),
        More(
          'Only for some children',
          'Extra vaccines a doctor may advise',
          icon: Ph.question,
          tone: ToneName.child,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Pad(
                  bottom: 8,
                  child: Text(
                    'Switch one on if a doctor or health worker advises it. Its doses and reminders then join the plan.',
                    style: T.small.copyWith(color: c.soft),
                  ),
                ),
                for (final x in extraVaccines)
                  x.hasDates
                      ? SwitchListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: gutter,
                          ),
                          value: m.extras.contains(x.id),
                          onChanged: (v) => context.act.change(
                            () =>
                                v ? m.extras.add(x.id) : m.extras.remove(x.id),
                          ),
                          title: Text(
                            x.name,
                            style: T.strong.copyWith(color: c.ink),
                          ),
                          subtitle: _some(context, x),
                        )
                      : Pad(
                          top: 8,
                          bottom: 8,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                x.name,
                                style: T.strong.copyWith(color: c.ink),
                              ),
                              _some(context, x),
                            ],
                          ),
                        ),
              ],
            ),
          ),
        ),
        Section(
          'Questions about vaccines?',
          top: 18,
          children: [
            Rows([
              Item(
                lead: const Glyph(Ph.bookOpen, tone: ToneName.child),
                title: 'About each vaccine',
                sub: 'Why, side effects, how it is given, cost',
                go: true,
                onTap: () => context.push('/f/vaccine'),
              ),
              Item(
                lead: const Glyph(Ph.wallet, tone: ToneName.child),
                title: 'Vaccine prices',
                sub: 'Pick brands and see the total',
                go: true,
                onTap: () => context.push('/f/prices?m=${m.id}'),
              ),
              Item(
                lead: const Glyph(Ph.thermometer, tone: ToneName.child),
                title: 'Fever after a vaccine?',
                sub: 'How much paracetamol, by weight',
                go: true,
                onTap: () => context.push('/f/calc/fever'),
              ),
            ], indent: 78),
          ],
        ),
        LearnMore([
          'after-vaccine',
          if (m.sex != Sex.boy &&
              m.dob != null &&
              daysBetween(m.dob!, s.now) > 3200)
            'hpv',
        ]),
      ],
    );
  }
}

Widget _some(BuildContext context, ExtraVaccine x) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(
      '${x.why} ${x.who}\n${x.when}',
      style: T.small.copyWith(color: context.c.soft),
    ),
    if (vaccineOf(x.id) != null)
      Transform.translate(
        offset: const Offset(-8, 0),
        child: Quiet('Read about it', () => context.push('/f/vaccine/${x.id}')),
      ),
  ],
);

/// For a family that joins with an older child: copy the paper card once,
/// so past vaccines are not mistaken for missed ones.
class CardCopy extends StatelessWidget {
  const CardCopy(this.m, {super.key});
  final Member m;

  static List<PlanItem> open(Store s, Member m) => [
    if (m.isChild)
      for (final i in s.planFor(m))
        if (i.kind == PlanKind.vaccine && i.stateAt(s.now) == PlanState.overdue)
          i,
  ];

  @override
  Widget build(BuildContext context) {
    final list = open(context.store, m), c = context.c;
    if (list.length < 3) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Panel(
        tone: ToneName.child,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Have ${m.name}’s vaccine card?',
              style: T.head.copyWith(color: c.ink),
            ),
            gap(4),
            Text(
              'Tick the ones already given. Only what is left will show as due.',
              style: T.body.copyWith(color: c.ink),
            ),
            gap(12),
            Btn('Copy from the card', () => _copy(context, list), small: true),
          ],
        ),
      ),
    );
  }

  void _copy(BuildContext context, List<PlanItem> list) {
    final s = context.act;
    final on = <String>{};
    sheet(
      context,
      title: 'Which has ${m.name} had?',
      body: (ctx, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Each is saved with the date it was due. Open one later to put in the real date.',
            style: T.small.copyWith(color: ctx.c.soft),
          ),
          gap(8),
          Align(
            alignment: Alignment.centerLeft,
            child: Pick(
              'All of these',
              on.length == list.length,
              () => set(
                () => on.length == list.length
                    ? on.clear()
                    : on.addAll(list.map((i) => i.id)),
              ),
            ),
          ),
          for (final i in list)
            CheckboxListTile(
              value: on.contains(i.id),
              onChanged: (v) => set(() => v! ? on.add(i.id) : on.remove(i.id)),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              activeColor: ctx.c.action,
              checkColor: ctx.c.onAction,
              title: Text(i.title, style: T.strong.copyWith(color: ctx.c.ink)),
              subtitle: Text(i.why, style: T.small.copyWith(color: ctx.c.soft)),
            ),
          gap(8),
          Btn(
            tr('Save'),
            on.isEmpty
                ? null
                : () {
                    s.change(() {
                      for (final i in list) {
                        if (on.contains(i.id)) m.done[i.id] = i.from;
                      }
                    });
                    Navigator.pop(ctx);
                  },
          ),
        ],
      ),
    );
  }
}

class GrowthPage extends StatefulWidget {
  const GrowthPage(this.id, {super.key});
  final String id;
  @override
  State<GrowthPage> createState() => _GrowthPageState();
}

const _kinds = {
  'weight': ('Weight', 'kg', .5, 45.0),
  'length': ('Height', 'cm', 30.0, 140.0),
  'head': ('Head', 'cm', 22.0, 60.0),
};

class _GrowthPageState extends State<GrowthPage> {
  String kind = 'weight';

  /// Null until somebody chooses: then true for Fenton, false for WHO.
  bool? picked;

  @override
  Widget build(BuildContext context) {
    final s = context.store, m = s.family.member(widget.id), c = context.c;
    if (m == null || m.dob == null) return const Missing(home: '/f/today');
    final (label, unit, _, _) = _kinds[kind]!;
    final pts =
        s.measures.where((x) => x.memberId == m.id && x.kind == kind).toList()
          ..sort((a, b) => a.at.compareTo(b.at));
    final last = pts.lastOrNull;
    final early = m.pretermWeeks != null;
    final fenton = early && (picked ?? Growth.onFenton(m, s.now));
    final where = last == null
        ? null
        : Growth.read(kind, m, last.at, last.value, early: fenton);
    final fall = kind == 'weight' ? Growth.fall(m.dob!, pts) : null;
    Widget line(Measure x) => Item(
      title: '${x.value} $unit',
      sub: daysBetween(m.dob!, x.at) == 0
          ? '${When.full(x.at)}, the day of birth'
          : '${When.full(x.at)}, at ${ageInWords(m.dob!, x.at).toLowerCase()}',
      trail: IconAct(Ph.trash, 'Remove', () {
        context.act.change(() => s.measures.remove(x));
        say(
          context,
          'Removed',
          undo: 'Undo',
          onUndo: () => s.change(() => s.measures.add(x)),
        );
      }),
    );
    return Screen(
      home: '/f/today',
      tone: ToneName.child,
      art: Person(lookOf(m, s.now), width: 104),
      title: '${m.name}’s growth',
      bottom: Btn('Add a measurement', () => _add(context, m), icon: Ph.plus),
      children: [
        PickRow([
          for (final e in _kinds.entries)
            Pick(e.value.$1, kind == e.key, () => setState(() => kind = e.key)),
        ]),
        if (early && m.sex != Sex.unset)
          Pad(
            top: 16,
            bottom: 0,
            child: Labelled(
              'Which chart?',
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Pick(
                    'Fenton, for early babies',
                    fenton,
                    () => setState(() => picked = true),
                  ),
                  Pick('WHO', !fenton, () => setState(() => picked = false)),
                ],
              ),
              help:
                  'Fenton is used up to 10 weeks after the due date, then WHO.',
            ),
          ),
        if (fall != null)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Note(
              fall.long,
              tone: fall.alert ? ToneName.alert : ToneName.child,
            ),
          ),
        if (m.sex == Sex.unset)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Tile(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Is ${m.name} a girl or a boy?',
                    style: T.head.copyWith(color: c.ink),
                  ),
                  Text(
                    'The growth lines are different for each.',
                    style: T.small.copyWith(color: c.soft),
                  ),
                  gap(12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (x, t) in const [
                        (Sex.girl, 'Girl'),
                        (Sex.boy, 'Boy'),
                      ])
                        Pick(t, false, () {
                          s.change(() => m.sex = x);
                          say(
                            context,
                            'Saved in ${m.name}’s details',
                            undo: 'Undo',
                            onUndo: () => s.change(() => m.sex = Sex.unset),
                          );
                        }),
                    ],
                  ),
                ],
              ),
            ),
          )
        else if (!fenton && Growth.months(m.dob!, s.now) > 60)
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: Note(
              'These growth lines cover birth to 5 years. Your measurements are still kept, and your paediatrician uses the IAP charts from 5 to 18.',
            ),
          )
        else
          Tile(
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '$label for age, ${m.sex == Sex.boy ? 'boys' : 'girls'}',
                  style: T.head.copyWith(color: c.ink),
                ),
                Text(chartName(fenton), style: T.small.copyWith(color: c.soft)),
                gap(12),
                if (last != null) ...[
                  Text(
                    '${last.value} $unit',
                    style: T.title.copyWith(fontSize: 31.5, color: c.ink),
                  ),
                  Text(
                    'On ${When.full(last.at)}',
                    style: T.small.copyWith(color: c.soft),
                  ),
                  // A fall in weight is said above; “usual range” would undo it.
                  if (where != null && fall == null) ...[
                    gap(8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Tag(
                        where.text,
                        tone: where.alert ? ToneName.plain : ToneName.child,
                      ),
                    ),
                  ],
                  gap(12),
                ],
                Semantics(
                  label:
                      '$label chart for ${m.name} with ${pts.length} measurements against the ${fenton ? 'Fenton' : 'WHO'} lines',
                  child: SizedBox(
                    height: 320,
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: GrowthPainter(
                        kind,
                        m,
                        pts,
                        s.now,
                        c,
                        fenton: fenton,
                      ),
                    ),
                  ),
                ),
                gap(8),
                Text(
                  '${fenton ? 'The shaded band is where most babies born early are.' : 'The shaded band is where most healthy children are.'} Following a steady line matters more than which line it is.${earlyNote(m, fenton)}',
                  style: T.small.copyWith(color: c.soft),
                ),
              ],
            ),
          ),
        if (last != null &&
            (m.sex == Sex.unset || Growth.months(m.dob!, s.now) > 60))
          Pad(
            top: 16,
            child: Text(
              '${last.value} $unit on ${When.full(last.at)}',
              style: T.head.copyWith(color: c.ink),
            ),
          ),
        if (s.measures.any((x) => x.memberId == m.id && _kinds[x.kind] != null))
          Pad(
            top: 16,
            child: Btn(
              'Save all charts as a PDF',
              () => saveGrowthPdf(context, m),
              second: true,
              icon: Ph.filePdf,
            ),
          ),
        Section(
          'All measurements',
          children: [
            if (pts.isEmpty)
              const Blank('None yet', 'Add one after each clinic visit.')
            else
              Rows([for (final x in pts.reversed.take(3)) line(x)]),
            if (pts.length > 3) ...[
              gap(8),
              More(
                'Earlier ones',
                '${pts.length - 3} more',
                icon: Ph.clock,
                tone: ToneName.child,
                child: Column(
                  children: [for (final x in pts.reversed.skip(3)) line(x)],
                ),
              ),
            ],
          ],
        ),
        LearnMore(switch (Growth.months(m.dob!, s.now)) {
          < 6 => ['enough-milk', 'play-baby'],
          < 24 => ['solids', 'how-much'],
          < 60 => ['how-much', 'fussy'],
          _ => const [],
        }),
        gap(16),
        Pad(
          child: Text(
            early ? '$whoSource\n$fentonSource' : whoSource,
            style: T.small.copyWith(color: c.faint),
          ),
        ),
      ],
    );
  }

  void _add(BuildContext context, Member m, [DateTime? on]) {
    final (label, unit, lo, hi) = _kinds[kind]!;
    final v = TextEditingController();
    final s = context.act;
    var at = on ?? day(s.now);
    if (at.isBefore(m.dob!)) at = m.dob!;
    String? err;
    sheet(
      context,
      title:
          'Add ${label.toLowerCase()}${s.bornWith(m).isEmpty ? '' : ' for ${m.name}'}',
      body: (ctx, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Labelled(
            label,
            Input(
              v,
              label: label,
              suffix: unit,
              focus: true,
              error: err,
              type: const TextInputType.numberWithOptions(decimal: true),
            ),
          ),
          Labelled(
            'Measured on',
            DateField(
              at,
              (d) => set(() => at = d),
              first: m.dob!,
              last: day(s.now),
              show: When.full,
            ),
          ),
          Btn(tr('Save'), () {
            final x = double.tryParse(v.text.trim().replaceAll(',', '.'));
            if (x == null || x < lo || x > hi) {
              set(
                () => err =
                    'Enter a number between ${lo.toStringAsFixed(lo < 1 ? 1 : 0)} and ${hi.toStringAsFixed(0)} $unit',
              );
              return;
            }
            s.change(() => s.measures.add(Measure(m.id, kind, at, x)));
            Navigator.pop(ctx);
            // Each twin has their own number, so the next sheet is one tap away.
            final next = s
                .bornWith(m)
                .where(
                  (y) => !s.measures.any(
                    (z) =>
                        z.memberId == y.id &&
                        z.kind == kind &&
                        daysBetween(z.at, at) == 0,
                  ),
                )
                .firstOrNull;
            if (next != null) {
              say(
                context,
                'Saved for ${m.name}',
                undo: 'Now ${next.name}',
                onUndo: () {
                  if (context.mounted) _add(context, next, at);
                },
              );
            }
          }),
        ],
      ),
    );
  }
}

/// Steps most children have reached by this age that nobody has ticked.
List<Milestone> behind(Store s, Member m) {
  final age = Growth.ageOf(m, s.now);
  return [
    for (final x in milestones)
      if (x.month < age - 1 && !s.reached.contains('${m.id}/${x.id}')) x,
  ];
}

class MilestonesPage extends StatelessWidget {
  const MilestonesPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final s = context.store, m = s.family.member(id), c = context.c;
    if (m == null || m.dob == null) return const Missing(home: '/f/today');
    // Babies born early are given until their corrected age, up to 2 years.
    final age = Growth.ageOf(m, s.now);
    final groups = {for (final x in milestones) x.month}.toList();
    final current = groups.where((g) => g >= age).firstOrNull ?? groups.last;
    final missing = behind(s, m);
    // The step ahead and the last one are open. Older ones fold away.
    final past = groups.where((g) => g <= current).toList().reversed.toList();
    final shown = past.take(2), older = past.skip(2);
    String named(int g) => g < 24 ? 'By $g months' : 'By ${g ~/ 12} years';
    List<Widget> steps(int g) => [
      for (final x in milestones.where((x) => x.month == g))
        Builder(
          builder: (_) {
            final k = '${m.id}/${x.id}', on = s.reached.contains(k);
            return MergeSemantics(
              child: Semantics(
                checked: on,
                child: Item(
                  lead: Icon(
                    on ? PhFill.checkCircle : Ph.circle,
                    size: 28,
                    color: on ? c.action : c.faint,
                  ),
                  title: x.text,
                  sub: x.area,
                  onTap: () {
                    s.change(() {
                      if (on) {
                        s.reached.remove(k);
                        return;
                      }
                      for (final y in [m, ...AlsoBar.of(s, m, 'milestone')]) {
                        s.reached.add('${y.id}/${x.id}');
                      }
                    });
                    if (!on) {
                      say(
                        context,
                        'Lovely. Keep the day too?',
                        undo: 'Add a photo',
                        onUndo: () {
                          if (context.mounted) {
                            addMoment(context, m, text: x.text);
                          }
                        },
                      );
                    }
                  },
                ),
              ),
            );
          },
        ),
    ];
    return Screen(
      home: '/f/today',
      tone: ToneName.child,
      art: Person(lookOf(m, s.now), width: 104),
      title: '${m.name}’s milestones',
      lead: 'Tick what you have seen. Children reach these at different times.',
      children: [
        AlsoBar(m, 'milestone'),
        if (missing.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Panel(
              tone: ToneName.child,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Worth asking about',
                    style: T.strong.copyWith(color: c.ink),
                  ),
                  gap(4),
                  Text(
                    '${missing.length == 1 ? 'One earlier step is' : '${missing.length} earlier steps are'} not ticked. If ${m.name} is not doing ${missing.length == 1 ? 'it' : 'them'} yet, a check now is better than waiting.',
                    style: T.small.copyWith(color: c.ink),
                  ),
                  gap(8),
                  // Which ones, so nobody has to hunt for them.
                  for (final x in missing.take(4))
                    Text('• ${x.text}', style: T.small.copyWith(color: c.ink)),
                  if (missing.length > 4)
                    Text(
                      '• and ${missing.length - 4} more below',
                      style: T.small.copyWith(color: c.ink),
                    ),
                  gap(12),
                  Btn(
                    'Book a check',
                    () => context.push(
                      '/f/find?need=${age < 12 ? 'paediatrician' : 'development'}',
                    ),
                    small: true,
                  ),
                ],
              ),
            ),
          ),
        for (final g in shown)
          Section(named(g), top: 14, children: [Rows(steps(g), indent: 62)]),
        gap(12),
        for (final g in older)
          More(
            named(g),
            '${milestones.where((x) => x.month == g && s.reached.contains('${m.id}/${x.id}')).length} of ${milestones.where((x) => x.month == g).length} ticked',
            icon: Ph.puzzlePiece,
            tone: ToneName.child,
            child: Column(children: steps(g)),
          ),
        gap(20),
        const Note(
          'At any age, see a doctor soon if your child loses words or skills they had, or does not respond to sound.',
          tone: ToneName.alert,
        ),
        LearnMore(age < 12 ? ['play-baby', 'talking'] : ['talking', 'screens']),
        gap(16),
        Pad(
          child: Text(
            'Adapted from the AIIMS child neurology milestone card.',
            style: T.small.copyWith(color: c.faint),
          ),
        ),
      ],
    );
  }
}

/// Mother's weight and blood pressure.
class HealthPage extends StatelessWidget {
  const HealthPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final m = s.mother;
    if (m == null) return const Missing(home: '/f/today');
    List<Measure> of(String k) =>
        s.measures.where((x) => x.memberId == m.id && x.kind == k).toList()
          ..sort((a, b) => b.at.compareTo(a.at));
    final bp = of('bp'), w = of('mumWeight');
    final high =
        bp.isNotEmpty && (bp.first.value >= 140 || bp.first.value2! >= 90);
    final severe =
        bp.isNotEmpty && (bp.first.value >= 160 || bp.first.value2! >= 110);
    return Screen(
      home: '/f/today',
      tone: toneOf(m, s.now),
      doodles: const [Dood.heart, Dood.star, Dood.flower],
      width: 920,
      title: tr('Your health'),
      lead: 'Readings you take at home, ready for your next visit.',
      children: [
        if (high)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Panel(
              tone: ToneName.alert,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    severe
                        ? 'This reading is very high. Go to hospital now.'
                        : 'This reading is high',
                    style: T.head.copyWith(color: c.danger),
                  ),
                  gap(4),
                  Text(
                    severe
                        ? 'Do not wait to take it again. Call 108 if you have no transport, or if you have a headache, blurred sight or pain under the ribs.'
                        : 'Rest for 15 minutes and take it again. If it is still 140/90 or more, call your doctor today. With a headache, blurred sight or pain under the ribs, go in now.',
                    style: T.body.copyWith(color: c.ink),
                  ),
                  gap(12),
                  Btn(
                    tr('Get help now'),
                    () => context.push('/f/help'),
                    danger: true,
                    small: true,
                  ),
                ],
              ),
            ),
          ),
        if (bp.isNotEmpty || w.isNotEmpty)
          Bento([
            if (bp.isNotEmpty)
              Cell(
                'Blood pressure',
                icon: Ph.heartbeat,
                tone: high ? ToneName.alert : ToneName.mother,
                value: '${bp.first.value.round()}/${bp.first.value2!.round()}',
                sub: high ? 'High' : 'In range',
                child: bp.length < 2
                    ? null
                    : SizedBox(
                        height: 40,
                        child: Spark([
                          for (final x in bp.take(8).toList().reversed) x.value,
                        ], tone: high ? ToneName.alert : ToneName.mother),
                      ),
              ),
            if (w.isNotEmpty)
              Cell(
                'Weight',
                icon: Ph.scales,
                tone: ToneName.mother,
                value: '${w.first.value} kg',
                sub: w.length < 2
                    ? null
                    : '${_diff(w.first.value - w.last.value)} since ${When.date(w.last.at)}',
                child: w.length < 2
                    ? null
                    : SizedBox(
                        height: 40,
                        child: Spark([
                          for (final x in w.take(8).toList().reversed) x.value,
                        ], tone: ToneName.mother),
                      ),
              ),
          ]),
        Cols(flex: 4, [
          Section(
            'Blood pressure',
            action: bp.isEmpty ? null : 'Add',
            onAction: () => _addBp(context, m),
            top: 16,
            children: [
              if (bp.isEmpty)
                _First(
                  m.birthDate != null
                      ? 'It can still rise in the weeks after birth, so a reading is worth taking.'
                      : 'From a machine at home, the clinic or a chemist.',
                  'Add blood pressure',
                  () => _addBp(context, m),
                )
              else
                Rows([
                  for (final x in bp.take(6))
                    Item(
                      title: '${x.value.round()}/${x.value2!.round()}',
                      sub: When.near(x.at, s.now),
                      trail: x.value >= 140 || x.value2! >= 90
                          ? const Tag('High', tone: ToneName.alert)
                          : const Tag('In range', tone: ToneName.plain),
                    ),
                ]),
            ],
          ),
          Side(
            Section(
              'Weight',
              top: 16,
              action: w.isEmpty ? null : 'Add',
              onAction: () => _addWeight(context, m),
              children: [
                if (w.isEmpty)
                  _First(
                    'Once a week is enough, at the same time of day.',
                    'Add weight',
                    () => _addWeight(context, m),
                  )
                else
                  Rows([
                    for (final (i, x) in w.take(6).indexed)
                      Item(
                        title: '${x.value} kg',
                        sub: When.near(x.at, s.now),
                        trail: i + 1 < w.length
                            ? Text(
                                _diff(x.value - w[i + 1].value),
                                style: T.small.copyWith(color: c.soft),
                              )
                            : null,
                      ),
                  ]),
              ],
            ),
          ),
        ]),
        LearnMore(
          m.isPregnant
              ? const ['pressure', 'eating', 'exercise']
              : (cyclic(m, s.now)
                    ? const ['checks', 'low-blood']
                    : const ['recovery']),
        ),
      ],
    );
  }

  static String _diff(double d) => d.abs() < .05
      ? 'No change'
      : '${d > 0 ? '+' : '−'}${d.abs().toStringAsFixed(1)} kg';

  void _addBp(BuildContext context, Member m) {
    final a = TextEditingController(), b = TextEditingController();
    String? err;
    final s = context.act;
    sheet(
      context,
      title: 'Add blood pressure',
      body: (ctx, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Labelled(
                  'Top number',
                  Input(
                    a,
                    label: 'Top number',
                    hint: '120',
                    focus: true,
                    type: TextInputType.number,
                  ),
                ),
              ),
              gap(12),
              Expanded(
                child: Labelled(
                  'Bottom number',
                  Input(
                    b,
                    label: 'Bottom number',
                    hint: '80',
                    type: TextInputType.number,
                  ),
                ),
              ),
            ],
          ),
          if (err != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(err!, style: T.small.copyWith(color: ctx.c.danger)),
            ),
          Btn(tr('Save'), () {
            final x = double.tryParse(a.text), y = double.tryParse(b.text);
            if (x == null ||
                y == null ||
                x < 60 ||
                x > 260 ||
                y < 30 ||
                y > 160 ||
                y >= x) {
              set(
                () => err =
                    'Check the two numbers. The top one is always bigger, like 120 and 80.',
              );
              return;
            }
            final one = Measure(m.id, 'bp', s.now, x, y);
            s.change(() => s.measures.add(one));
            Navigator.pop(ctx);
            if (context.mounted) {
              kept(context, s, () => s.measures.remove(one));
            }
          }),
        ],
      ),
    );
  }

  void _addWeight(BuildContext context, Member m) {
    final a = TextEditingController();
    String? err;
    final s = context.act;
    sheet(
      context,
      title: 'Add weight',
      body: (ctx, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Labelled(
            'Weight',
            Input(
              a,
              label: 'Weight',
              suffix: 'kg',
              focus: true,
              error: err,
              type: const TextInputType.numberWithOptions(decimal: true),
            ),
          ),
          Btn(tr('Save'), () {
            final x = double.tryParse(a.text.trim());
            if (x == null || x < 25 || x > 250) {
              set(() => err = 'Enter a weight in kilograms');
              return;
            }
            final one = Measure(m.id, 'mumWeight', s.now, x);
            s.change(() => s.measures.add(one));
            Navigator.pop(ctx);
            if (context.mounted) {
              kept(context, s, () => s.measures.remove(one));
            }
          }),
        ],
      ),
    );
  }
}

/// An empty list that says what goes in it, with the button to begin.
class _First extends StatelessWidget {
  const _First(this.text, this.button, this.onTap);
  final String text, button;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Tile(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(text, style: T.body.copyWith(color: context.c.soft)),
        gap(12),
        Btn(button, onTap, small: true, icon: Ph.plus),
      ],
    ),
  );
}

/// PHQ-2. Free to use; a score of 3 or more means "talk to someone".
class MoodPage extends StatefulWidget {
  const MoodPage({super.key});
  @override
  State<MoodPage> createState() => _MoodPageState();
}

class _MoodPageState extends State<MoodPage> {
  final a = <int?>[null, null];
  bool shown = false;
  static const q = [
    'Little interest or pleasure in doing things',
    'Feeling down, depressed or hopeless',
  ];
  static const o = [
    'Not at all',
    'Several days',
    'More than half the days',
    'Nearly every day',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.c, s = context.store;
    final mother = s.mother;
    final tone = mother == null ? ToneName.mother : toneOf(mother, s.now);
    final score = (a[0] ?? 0) + (a[1] ?? 0);
    if (shown) {
      final low = score >= 3;
      return Screen(
        home: '/f/today',
        width: 560,
        tone: tone,
        doodles: const [Dood.heart, Dood.flower, Dood.sun],
        title: low
            ? 'Please talk to someone soon'
            : 'Thank you for checking in',
        lead: low
            ? 'Your answers suggest you may be depressed. It is common, it is not your fault, and treatment works.'
            : 'Your answers do not suggest depression today. Check again in two weeks, or sooner if things change.',
        children: [
          if (low) ...[
            Item(
              lead: Glyph(Ph.phone, tone: tone),
              title: 'Call Tele-MANAS, 14416',
              sub: 'Free, 24 hours, in Kannada, Hindi and English',
              go: true,
              onTap: () => context.push('/f/help'),
            ),
            Item(
              lead: const Glyph(Ph.chatsCircle),
              title: 'Book a counsellor',
              sub: 'By video or in person',
              go: true,
              onTap: () => context.push('/f/find?need=counsellor'),
            ),
          ],
          gap(16),
          const Note(
            'If you ever think of harming yourself or your baby, call 14416 or 112 now, and stay with someone you trust.',
            tone: ToneName.alert,
            icon: Ph.heart,
          ),
          gap(20),
          Pad(
            child: Btn(
              tr('Done'),
              () => context.canPop() ? context.pop() : context.go('/f/today'),
              second: true,
            ),
          ),
        ],
      );
    }
    return Screen(
      home: '/f/today',
      width: 560,
      tone: tone,
      doodles: const [Dood.cloud, Dood.sun, Dood.heart, Dood.flower],
      title: 'How are you feeling?',
      lead: 'Over the last two weeks, how often have you had these?',
      bottom: Btn(
        'See what this means',
        a.contains(null)
            ? null
            : () {
                if (mother != null) {
                  context.act.change(() {
                    s.measures.add(
                      Measure(mother.id, 'mood', s.now, score.toDouble()),
                    );
                    if (mother.birthDate != null)
                      mother.done['m.mood'] = day(s.now);
                  });
                }
                setState(() => shown = true);
              },
      ),
      children: [
        for (final (i, x) in q.indexed)
          Tile(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(x, style: T.head.copyWith(color: c.ink)),
                gap(8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (j, y) in o.indexed)
                      Pick(y, a[i] == j, () => setState(() => a[i] = j)),
                  ],
                ),
              ],
            ),
          ),
        Pad(
          child: Text(
            'No doctor or Bridgr team member can open this. Questions: PHQ-2.',
            style: T.small.copyWith(color: c.faint),
          ),
        ),
        LearnMore(
          mother?.isPregnant ?? false
              ? const ['mood-preg']
              : mother != null && cyclic(mother, s.now)
              ? const ['pms']
              : const ['mood', 'crying'],
        ),
      ],
    );
  }
}

class ContractionsPage extends StatefulWidget {
  const ContractionsPage({super.key});
  @override
  State<ContractionsPage> createState() => _ContractionsPageState();
}

class _ContractionsPageState extends State<ContractionsPage> {
  Timer? tick;
  @override
  void initState() {
    super.initState();
    tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    tick?.cancel();
    super.dispose();
  }

  static String clock(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final m = s.mother;
    if (m == null) return const Missing(home: '/f/today');
    final list =
        s.diary
            .where(
              (e) =>
                  e.memberId == m.id &&
                  e.kind == DiaryKind.contraction &&
                  s.now.difference(e.start).inHours < 12,
            )
            .toList()
          ..sort((a, b) => b.start.compareTo(a.start));
    final live = list.firstOrNull?.end == null ? list.firstOrNull : null;
    final w = m.isPregnant ? Pregnancy.weeksAt(m.edd!, s.now) : 40;
    final done = list.where((e) => e.end != null).toList();
    final near = contractionsClose(done, s.now);
    return Screen(
      home: '/f/today',
      width: 560,
      tone: ToneName.mother,
      doodles: const [Dood.heart, Dood.cloud, Dood.star, Dood.feet],
      title: 'Contraction timer',
      top: Builder(
        builder: (context) {
          final c = context.c;
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            child: SpanHero(
              progress: live == null
                  ? 0
                  : (s.now.difference(live.start).inSeconds / 60).clamp(0, 1),
              tone: c.tone(ToneName.mother),
              child: Column(
                children: [
                  Text(
                    live == null
                        ? (done.isEmpty
                              ? '0:00'
                              : clock(s.now.difference(done.first.start)))
                        : clock(s.now.difference(live.start)),
                    style: T.display.copyWith(
                      fontSize: 47,
                      color: c.ink,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    live == null
                        ? (done.isEmpty
                              ? 'Tap when one starts'
                              : 'since the last one began')
                        : 'Breathe slowly',
                    style: T.body.copyWith(color: c.ink),
                  ),
                  gap(12),
                ],
              ),
            ),
          );
        },
      ),
      bottom: Btn(
        live == null ? 'It is starting' : 'It has stopped',
        () => context.act.change(
          () => live == null
              ? s.diary.add(
                  DiaryEntry(
                    s.newId('e'),
                    m.id,
                    DiaryKind.contraction,
                    s.now,
                    null,
                    '',
                  ),
                )
              : live.end = s.now,
        ),
        danger: live != null,
      ),
      children: [
        if (near || (w < 37 && done.length >= 2))
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Panel(
              tone: ToneName.alert,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Time to go in',
                    style: T.head.copyWith(color: c.danger),
                  ),
                  gap(4),
                  Text(
                    w < 37
                        ? 'You are less than 37 weeks. Regular tightening this early needs to be checked now.'
                        : 'Your contractions are about 5 minutes apart or closer. Call your hospital and set off.',
                    style: T.body.copyWith(color: c.ink),
                  ),
                  gap(12),
                  Btn(
                    'Call an ambulance or your hospital',
                    () => context.push('/f/help'),
                    small: true,
                    danger: true,
                  ),
                ],
              ),
            ),
          ),
        const Note(
          'Go in straight away for bleeding, green or brown water, or less movement, whatever the timer says.',
          tone: ToneName.alert,
          icon: Ph.warning,
        ),
        if (done.isNotEmpty)
          Section(
            'Last 12 hours',
            action: 'Clear',
            onAction: () async {
              if (await confirm(
                context,
                title: 'Clear all timings?',
                text: 'This removes every contraction you have timed.',
                yes: 'Clear',
                danger: true,
              )) {
                s.change(
                  () => s.diary.removeWhere(
                    (e) =>
                        e.memberId == m.id && e.kind == DiaryKind.contraction,
                  ),
                );
              }
            },
            children: [
              Rows([
                for (final (i, e) in done.take(12).indexed)
                  Item(
                    title: 'Lasted ${clock(e.end!.difference(e.start))}',
                    sub: When.time(e.start),
                    trail: i + 1 < done.length
                        ? Text(
                            '${clock(e.start.difference(done[i + 1].start))} apart',
                            style: T.small.copyWith(color: c.soft),
                          )
                        : null,
                  ),
              ]),
            ],
          ),
        const LearnMore(['labour', 'ready']),
      ],
    );
  }
}

/// Newest first. Three or more in the last 20 minutes or so, each within six
/// minutes of the one before.
bool contractionsClose(List<DiaryEntry> list, DateTime now) {
  if (list.length < 4 || now.difference(list.first.start).inMinutes > 15)
    return false;
  for (var i = 0; i < 3; i++) {
    if (list[i].start.difference(list[i + 1].start).inSeconds > 360)
      return false;
  }
  return true;
}
