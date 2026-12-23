import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/models.dart';
import '../domain/pregnancy.dart';
import 'shared.dart';

class JourneyPage extends StatefulWidget {
  const JourneyPage({super.key});
  @override
  State<JourneyPage> createState() => _JourneyPageState();
}

class _JourneyPageState extends State<JourneyPage> {
  bool past = false;

  @override
  Widget build(BuildContext context) {
    final s = context.store, now = s.now, c = context.c;
    final m = s.member;
    final plan = s.planFor(m);
    final stage = CarePlan.stageOf(m, now);
    final due = CarePlan.due(plan, now);
    final later = plan.where((i) => i.stateAt(now) == PlanState.later).toList();
    final old = plan
        .where((i) => !due.contains(i) && !later.contains(i))
        .toList()
        .reversed
        .toList();
    final p = switch (stage) {
      Stage.pregnancy => Pregnancy.daysAt(m.edd!, now) / 280,
      Stage.birth =>
        m.birthDate == null ? 1.0 : daysBetween(m.birthDate!, now) / 42,
      Stage.newborn => daysBetween(m.dob!, now) / 28,
      Stage.childhood => daysBetween(m.dob!, now) / 1826,
      Stage.development => (daysBetween(m.dob!, now) - 1826) / (13 * 365.25),
    };
    final all = [c.teal, c.coral, c.amber, c.blue, c.teal];

    return Screen(
      back: false,
      title: tr('Journey'),
      children: [
        const WhoRow(),
        Pad(
          child: Column(
            children: [
              Viaduct(
                current: stage.index,
                progress: p.clamp(.04, 1),
                tones: all,
                height: 42,
              ),
              Container(height: 2, color: c.ink),
              gap(6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final x in Stage.values)
                    Expanded(
                      child: Text(
                        tr(x == Stage.birth ? 'Birth' : x.label),
                        textAlign: TextAlign.center,
                        style: T.label.copyWith(
                          fontSize: 12.5,
                          color: x == stage ? c.ink : c.faint,
                          fontWeight: x == stage
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (plan.isEmpty)
          const Blank(
            'Nothing planned',
            'Add a due date or a date of birth to see visits, tests and vaccines.',
          ),
        if (due.isNotEmpty) Section('Due now', children: [_Thread(due, m)]),
        if (m.isPregnant)
          Padding(
            padding: const EdgeInsets.only(top: 20),
            child: Panel(
              tone: ToneName.amber,
              onTap: () => context.push('/f/arrived'),
              child: Row(
                children: [
                  Icon(Ph.babyCarriage, size: 28, color: c.amberDeep),
                  gap(14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Has your baby arrived?',
                          style: T.strong.copyWith(color: c.ink),
                        ),
                        Text(
                          'Cross to the next span. Your records come with you.',
                          style: T.small.copyWith(color: c.ink),
                        ),
                      ],
                    ),
                  ),
                  Icon(Ph.arrowRight, color: c.amberDeep),
                ],
              ),
            ),
          ),
        if (later.isNotEmpty) Section('Ahead', children: [_Thread(later, m)]),
        if (old.isNotEmpty)
          Section(
            'Behind you',
            action: past ? 'Hide' : 'Show ${old.length}',
            onAction: () => setState(() => past = !past),
            children: [if (past) _Thread(old, m)],
          ),
        gap(20),
        Pad(
          child: Text(
            'A general plan. Your doctor may change the timing for you.',
            style: T.small.copyWith(color: c.faint),
          ),
        ),
      ],
    );
  }
}

/// Steps on one continuous line: solid behind you, hollow ahead.
class _Thread extends StatelessWidget {
  const _Thread(this.items, this.m);
  final List<PlanItem> items;
  final Member m;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final booked = {
      for (final b in s.bookings)
        if (b.familyId == s.familyId && b.status.isOpen && b.memberId == m.id)
          b.planItem: b,
    };
    return Column(
      children: [
        for (final (n, i) in items.indexed)
          Builder(
            builder: (_) {
              final st = i.stateAt(s.now);
              final b = booked[i.id];
              final t = c.tone(
                st == PlanState.overdue ? ToneName.coral : stageTone(i.stage),
              );
              return InkWell(
                onTap: () => b == null
                    ? openPlanItem(context, m, i)
                    : context.push('/f/booking/${b.id}'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: gutter),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: 34,
                          child: Stack(
                            alignment: Alignment.topCenter,
                            children: [
                              Positioned(
                                top: n == 0 ? 22 : 0,
                                bottom: n == items.length - 1 ? null : 0,
                                height: n == items.length - 1 ? 22 : null,
                                child: Container(
                                  width: 3,
                                  color: st == PlanState.done ? t.mark : c.line,
                                ),
                              ),
                              Positioned(
                                top: 14,
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: st == PlanState.done
                                        ? t.mark
                                        : c.ground,
                                    border: Border.all(
                                      color: st == PlanState.later
                                          ? c.faint
                                          : t.mark,
                                      width: st == PlanState.later ? 2 : 4,
                                    ),
                                  ),
                                  child: st == PlanState.done
                                      ? Icon(
                                          Ph.check,
                                          size: 15,
                                          color: c.ground,
                                        )
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                        gap(12),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  i.title,
                                  style: T.strong.copyWith(color: c.ink),
                                ),
                                gap(2),
                                Text(
                                  b != null
                                      ? 'Booked for ${When.bothIn(b.start, s.now)}'
                                      : (st == PlanState.overdue &&
                                                !CarePlan.due([
                                                  i,
                                                ], s.now).contains(i)
                                            ? 'Not marked as done'
                                            : window(i, s.now)),
                                  style: T.small.copyWith(
                                    color: b != null
                                        ? c.tealDeep
                                        : (st == PlanState.overdue
                                              ? c.coralDeep
                                              : c.soft),
                                    fontWeight: b != null
                                        ? FontWeight.w600
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        gap(8),
                        Align(
                          child: Icon(
                            planIcon(i.kind),
                            size: 22,
                            color: c.faint,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class WeekPage extends StatefulWidget {
  const WeekPage(this.week, {super.key});
  final int week;
  @override
  State<WeekPage> createState() => _WeekPageState();
}

class _WeekPageState extends State<WeekPage> {
  late int w = widget.week.clamp(4, 42);

  @override
  Widget build(BuildContext context) {
    final c = context.c, s = context.store;
    final n = noteFor(w), size = w >= 8 ? fetalSize[w.clamp(8, 40)] : null;
    final edd = s.family.mother?.edd;
    return Screen(
      home: '/f/today',
      header: ColoredBox(
        color: c.tealTint,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
          child: SpanHero(
            progress: w / 40,
            tone: c.tone(ToneName.teal),
            child: Column(
              children: [
                Text('Week $w', style: T.display.copyWith(color: c.ink)),
                Text(
                  edd == null
                      ? 'Trimester ${Pregnancy.trimester(w)}'
                      : 'From ${When.date(Pregnancy.dateOf(edd, w))}',
                  style: T.body.copyWith(color: c.tealDeep),
                ),
                gap(14),
              ],
            ),
          ),
        ),
      ),
      bottom: Row(
        children: [
          Expanded(
            child: Btn(
              'Week ${w - 1}',
              w > 4 ? () => setState(() => w--) : null,
              second: true,
              icon: Ph.arrowLeft,
            ),
          ),
          gap(10),
          Expanded(
            child: Btn(
              'Week ${w + 1}',
              w < 42 ? () => setState(() => w++) : null,
              second: true,
            ),
          ),
        ],
      ),
      children: [
        Pad(
          top: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'About the size of ${n.like}',
                style: T.title.copyWith(color: c.ink),
              ),
              if (size != null) ...[
                gap(6),
                Text(
                  'Around ${size.$1} cm ${w < 20 ? 'from head to bottom' : 'from head to heel'}, and ${size.$2} g',
                  style: T.body.copyWith(color: c.soft),
                ),
              ],
              gap(24),
              Text('Your baby', style: T.head.copyWith(color: c.tealDeep)),
              gap(4),
              Text(n.baby, style: T.body.copyWith(color: c.ink)),
              gap(18),
              Text('You', style: T.head.copyWith(color: c.coralDeep)),
              gap(4),
              Text(n.you, style: T.body.copyWith(color: c.ink)),
              gap(24),
              Text(
                'Sizes are averages. Healthy babies are smaller and bigger than this.',
                style: T.small.copyWith(color: c.faint),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ArrivedPage extends StatefulWidget {
  const ArrivedPage({super.key});
  @override
  State<ArrivedPage> createState() => _ArrivedPageState();
}

class _ArrivedPageState extends State<ArrivedPage> {
  final name = TextEditingController(), weight = TextEditingController();
  DateTime? on;
  Sex sex = Sex.unset;
  String? weightError;

  @override
  void dispose() {
    name.dispose();
    weight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, now = s.now;
    final mother = s.family.members.where((m) => m.isPregnant).firstOrNull;
    if (mother == null) return const Missing(home: '/f/journey');
    return Screen(
      home: '/f/journey',
      width: 560,
      title: 'Congratulations',
      lead:
          'Your baby gets a plan of their own, and yours moves on to recovery.',
      bottom: Btn(
        'Start the next span',
        on == null
            ? null
            : () {
                final w = double.tryParse(weight.text.trim());
                if (weight.text.trim().isNotEmpty &&
                    (w == null || w < .4 || w > 7)) {
                  setState(
                    () =>
                        weightError = 'Enter the weight in kilograms, like 3.1',
                  );
                  return;
                }
                final b = context.act.recordBirth(
                  mother,
                  on: on!,
                  name: name.text,
                  sex: sex,
                  weightKg: w,
                );
                context.go('/f/today');
                say(context, '${b.name}’s plan is ready');
              },
      ),
      children: [
        Pad(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Labelled(
                'Date of birth',
                DateField(
                  on,
                  (d) => setState(() => on = d),
                  first: addDays(day(now), -60),
                  last: day(now),
                  show: When.full,
                ),
              ),
              Labelled(
                'Name',
                Input(
                  name,
                  label: 'Name',
                  hint: 'Leave empty if you have not decided',
                ),
              ),
              Labelled(
                'Girl or boy',
                Wrap(
                  spacing: 8,
                  children: [
                    Pick(
                      'Girl',
                      sex == Sex.girl,
                      () => setState(() => sex = Sex.girl),
                    ),
                    Pick(
                      'Boy',
                      sex == Sex.boy,
                      () => setState(() => sex = Sex.boy),
                    ),
                  ],
                ),
                help: 'Growth charts are different for girls and boys.',
              ),
              Labelled(
                'Birth weight',
                Input(
                  weight,
                  label: 'Birth weight',
                  suffix: 'kg',
                  error: weightError,
                  type: const TextInputType.numberWithOptions(decimal: true),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
