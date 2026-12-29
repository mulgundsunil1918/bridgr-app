import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/cycle.dart';
import '../domain/lessons.dart';
import '../domain/models.dart';
import '../domain/pregnancy.dart';
import 'cycle.dart';
import 'learn.dart';
import 'babies.dart';
import 'shared.dart';
import 'visits.dart';

/// One place on the road.
class _Stop {
  const _Stop(
    this.title,
    this.sub,
    this.state,
    this.stage,
    this.icon,
    this.tap, [
    this.from,
  ]);
  final String title, sub;
  final PlanState state;

  /// The stretch of land it stands on.
  final (String, ToneName) stage;
  final IconData icon;
  final VoidCallback? tap;

  /// When this step opens. Periods leave it empty.
  final DateTime? from;
}

/// The plan as a road: what is behind, where we stand, and what lies ahead.
class JourneyPage extends StatefulWidget {
  const JourneyPage({super.key});
  @override
  State<JourneyPage> createState() => _JourneyPageState();
}

class _JourneyPageState extends State<JourneyPage> {
  ScrollController? road;
  String? of;

  @override
  void dispose() {
    road?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, now = s.now, c = context.c;
    final m = s.member;
    final stops = _stopsOf(context, m), here = _hereOf(stops);
    final k = (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1.0, 2.2);
    final step = 142 * k;
    final to = math.max(0.0, (here - 1.15) * step);
    if (of != m.id) {
      of = m.id;
      road?.dispose();
      road = ScrollController(initialScrollOffset: to);
    }
    final t = c.tone(toneOf(m, now));
    wearTone(context, toneOf(m, now));
    final safe = MediaQuery.paddingOf(context);
    return Scaffold(
      body: Column(
        children: [
          WhiteClock(
            child: Material(
              color: t.solid,
              child: OnColour(
                toneOf(m, now),
                child: Padding(
                  padding: EdgeInsets.only(top: safe.top + 16),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 0, 20, 12),
                            child: Row(
                              children: [
                                IconAct(
                                  Ph.arrowLeft,
                                  'Back',
                                  () => context.canPop()
                                      ? context.pop()
                                      : context.go('/f/today'),
                                  round: true,
                                ),
                                gap(12),
                                Expanded(
                                  child: Semantics(
                                    header: true,
                                    child: Text(
                                      '${m.name}’s roadmap',
                                      style: T.title.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                Doodle(
                                  cyclic(m, now) ? Dood.flower : Dood.kite,
                                  size: 38,
                                  turn: .15,
                                ),
                              ],
                            ),
                          ),
                          const WhoRow(),
                          if (!cyclic(m, now))
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                              child: Btn(
                                'Add a hospital visit',
                                () => visitSheet(context, m),
                                icon: Ph.plus,
                                small: true,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: ColoredBox(
              color: t.solid,
              child: ClipRRect(
                borderRadius: InFrame.of(context)
                    ? const BorderRadius.only(topLeft: Radius.circular(24))
                    : const BorderRadius.vertical(top: Radius.circular(24)),
                child: ColoredBox(
                  color: c.ground,
                  child: stops.isEmpty
                      ? Center(
                          child: SingleChildScrollView(
                            child: Blank(
                              'Your road starts with one date',
                              cyclic(m, now)
                                  ? 'Add the first day of your last period to see the months ahead.'
                                  : 'Add a due date or a date of birth to see visits, tests and vaccines.',
                              action: 'Add the date',
                              onAction: () => cyclic(m, now)
                                  ? periodSheet(context, m)
                                  : context.push('/f/member/${m.id}'),
                              doodle: Dood.boat,
                            ),
                          ),
                        )
                      : Stack(
                          children: [
                            SingleChildScrollView(
                              key: ValueKey(m.id),
                              controller: road,
                              child: _Road(stops, here, step, m),
                            ),
                            Positioned(
                              right: 14,
                              bottom: safe.bottom + 14,
                              child: AnimatedBuilder(
                                animation: road!,
                                builder: (_, w) {
                                  final far =
                                      road!.hasClients &&
                                      road!.position.hasContentDimensions &&
                                      (road!.offset -
                                                  math.min(
                                                    to,
                                                    road!
                                                        .position
                                                        .maxScrollExtent,
                                                  ))
                                              .abs() >
                                          step * 2.5;
                                  return far ? w! : const SizedBox.shrink();
                                },
                                child: Material(
                                  color: c.ink,
                                  shape: const StadiumBorder(),
                                  elevation: 3,
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: () => road!.animateTo(
                                      math.min(
                                        to,
                                        road!.position.maxScrollExtent,
                                      ),
                                      duration: const Duration(
                                        milliseconds: 420,
                                      ),
                                      curve: Curves.easeInOutCubic,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                      child: Text(
                                        'Back to now',
                                        style: T.label.copyWith(
                                          fontSize: 14,
                                          color: c.surface,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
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

List<_Stop> _stopsOf(BuildContext context, Member m) =>
    cyclic(m, context.act.now) ? _months(context, m) : _plan(context, m);

/// Where today falls, not the oldest thing left undone: the newest step that
/// has opened and still needs doing, or else the next one to come.
int _hereOf(List<_Stop> stops) {
  var here = -1;
  for (final (i, x) in stops.indexed) {
    if (x.state != PlanState.now) continue;
    if (here < 0 ||
        (x.from != null && x.from!.isAfter(stops[here].from ?? x.from!))) {
      here = i;
    }
  }
  if (here < 0) here = stops.indexWhere((x) => x.state == PlanState.later);
  return here < 0 ? stops.length - 1 : here;
}

List<_Stop> _plan(BuildContext context, Member m) {
  final s = context.act, now = s.now;
  final plan = s.planFor(m);
  final due = CarePlan.due(plan, now);
  final booked = {
    for (final b in s.bookings)
      if (b.familyId == s.familyId && b.status.isOpen && b.memberId == m.id)
        b.planItem: b,
  };
  (String, ToneName) land(Stage x) =>
      (tr(x == Stage.birth ? 'Birth' : x.label), stageTone(x));
  final born = m.isChild ? m.dob : m.birthDate;
  final road = <_Stop>[
    if (born != null && !m.isPregnant)
      _Stop(
        m.isChild ? '${m.name} was born' : 'Your baby was born',
        When.full(born),
        PlanState.done,
        land(m.isChild ? Stage.newborn : Stage.birth),
        Ph.baby,
        () => context.push('/f/member/${m.id}'),
        born,
      ),
    for (final i in plan)
      () {
        final b = booked[i.id], st = i.stateAt(now);
        final missed = st == PlanState.overdue && !due.contains(i);
        return _Stop(
          i.title,
          b != null
              ? 'Booked for ${When.bothIn(b.start, now)}'
              : (missed ? 'Not marked as done' : window(i, now)),
          b != null && st != PlanState.done && !i.from.isAfter(now)
              ? PlanState.now
              : st,
          land(i.stage),
          planIcon(i.kind),
          () => b == null
              ? openPlanItem(context, m, i)
              : context.push('/f/booking/${b.id}'),
          i.from,
        );
      }(),
    if (m.isPregnant)
      _Stop(
        'Has your baby arrived?',
        'Tap here when the day comes. Your records come with you.',
        PlanState.later,
        land(Stage.birth),
        Ph.babyCarriage,
        () => context.push('/f/arrived'),
      ),
  ];

  /// Puts something that happened, or will, at its own date on the road. It
  /// wears the colour of the stretch it lands in.
  void place(DateTime at, _Stop Function((String, ToneName)) stop) {
    var i = road.indexWhere((x) => x.from != null && x.from!.isAfter(at));
    if (i < 0) {
      i = road.indexWhere((x) => x.from == null);
      if (i < 0) i = road.length;
    }
    final stage = road.isEmpty
        ? land(stageOn(m, at))
        : road[math.max(0, i - 1)].stage;
    road.insert(i, stop(stage));
  }

  for (final v in roadVisits(s, m)) {
    final r = v.main;
    if (r.date.isAfter(now)) continue;
    place(
      day(r.date),
      (stage) => _Stop(
        r.title,
        [
          if (r.type == RecordType.hospital) stayText(r) else When.full(r.date),
          if (r.from.isNotEmpty) r.from,
          if (v.papers > 0) 'with ${count(v.papers, 'paper')}',
        ].join(', '),
        PlanState.done,
        stage,
        recordIcon(r.type),
        () => context.push('/f/record/${r.id}'),
        day(r.date),
      ),
    );
  }
  for (final r in followUps(s, m)) {
    final left = daysBetween(now, r.again!);
    place(
      r.again!,
      (stage) => _Stop(
        'Follow-up: ${r.title}',
        left < 0
            ? 'Was on ${When.date(r.again!)}. Tap when you have been.'
            : [
                When.near(r.again!, now),
                if (r.from.isNotEmpty) r.from,
              ].join(', '),
        left <= 0 ? PlanState.now : PlanState.later,
        stage,
        Ph.hospital,
        () => left <= 0
            ? visitSheet(context, m, again: r)
            : context.push('/f/record/${r.id}'),
        r.again,
      ),
    );
  }
  final known = {for (final i in plan) i.id};
  for (final b in s.bookings) {
    if (b.familyId != s.familyId ||
        b.memberId != m.id ||
        !b.status.isOpen ||
        b.start.isBefore(day(now)) ||
        known.contains(b.planItem)) {
      continue;
    }
    place(
      day(b.start),
      (stage) => _Stop(
        s.provider(b.providerId)?.name ?? 'Visit',
        'Booked for ${When.bothIn(b.start, now)}',
        daysBetween(now, b.start) == 0 ? PlanState.now : PlanState.later,
        stage,
        Ph.calendarCheck,
        () => context.push('/f/booking/${b.id}'),
        day(b.start),
      ),
    );
  }
  return road;
}

List<_Stop> _months(BuildContext context, Member m) {
  final s = context.act, y = Cycle.of(s.measures, m, s.now);
  if (!y.known) return const [];
  void open() => context.push('/f/period');
  String span(DateTime a, DateTime b) => '${When.date(a)} to ${When.date(b)}';
  final n = y.starts.length;
  return [
    for (var i = math.max(0, n - 4); i < n; i++)
      _Stop(
        'Period',
        span(
          y.starts[i],
          addDays(y.starts[i], (y.bleeds[i] > 0 ? y.bleeds[i] : y.bleed) - 1),
        ),
        PlanState.done,
        ('Behind you', ToneName.cycle),
        Ph.drop,
        open,
      ),
    if (!y.stale && y.late == 0)
      for (var k = 0; k < 4; k++) ...[
        if (!y.fertile(k).$2.isBefore(y.now))
          _Stop(
            'Fertile days',
            span(y.fertile(k).$1, y.fertile(k).$2),
            k == 0 && y.fertileNow ? PlanState.now : PlanState.later,
            ('Ahead', ToneName.cycle),
            Ph.leaf,
            open,
          ),
        _Stop(
          'Period expected',
          'Around ${When.date(addDays(y.last!, y.length * (k + 1)))}',
          PlanState.later,
          ('Ahead', ToneName.cycle),
          Ph.drop,
          open,
        ),
      ]
    else
      _Stop(
        'Waiting for your next period',
        'Tap to add it when it starts',
        PlanState.now,
        ('Now', ToneName.cycle),
        Ph.drop,
        open,
      ),
  ];
}

/// Steps done and steps in all, the same count wherever it is shown.
(int, int) roadSteps(BuildContext context, Member m) {
  final stops = _stopsOf(context, m);
  return (stops.where((x) => x.state == PlanState.done).length, stops.length);
}

/// The road on the overview: how far along we are and what comes next, big
/// enough that nobody has to look for it.
class RoadCard extends StatelessWidget {
  const RoadCard(this.m, {super.key});
  final Member m;
  @override
  Widget build(BuildContext context) {
    final s = context.store, tone = toneOf(m, s.now), c = context.c;
    final stops = _stopsOf(context, m);
    void open() => context.push('/f/journey');
    final here = stops.isEmpty ? 0 : _hereOf(stops);
    // Where you are and what comes after, leaving out what is already done.
    // The whole road is one tap away.
    final show = [
      ...stops.skip(here).take(1),
      ...stops.skip(here + 1).where((x) => x.state != PlanState.done).take(1),
    ];
    final done = stops.where((x) => x.state == PlanState.done).length;
    final t = c.tone(tone);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
      child: Material(
        color: t.solid,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: open,
          child: OnColour(
            tone,
            child: Builder(
              builder: (context) {
                final c = context.c;
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Semantics(
                                  header: true,
                                  child: Text(
                                    tr('Roadmap'),
                                    style: T.title.copyWith(color: c.ink),
                                  ),
                                ),
                                Text(
                                  stops.isEmpty
                                      ? 'Every step ahead, in order'
                                      : (cyclic(m, s.now)
                                            ? 'Your months ahead, in order'
                                            : '$done of ${stops.length} steps done for ${m.name}'),
                                  style: T.small.copyWith(color: c.ink),
                                ),
                              ],
                            ),
                          ),
                          gap(12),
                          const Doodle(Dood.kite, size: 44, turn: .12),
                        ],
                      ),
                      if (stops.isNotEmpty && !cyclic(m, s.now)) ...[
                        gap(12),
                        ExcludeSemantics(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: LinearProgressIndicator(
                              value: done / stops.length,
                              minHeight: 9,
                              color: c.ink,
                              backgroundColor: c.ink.withValues(alpha: .28),
                            ),
                          ),
                        ),
                      ],
                      if (stops.isNotEmpty) ...[
                        gap(12),
                        for (final (i, x) in show.indexed)
                          _Milestone(
                            x,
                            here: i == 0,
                            first: i == 0,
                            last: i == show.length - 1,
                            tone: tone,
                          ),
                      ],
                      gap(8),
                      Material(
                        color: c.surface,
                        shape: const StadiumBorder(),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Ph.path, size: 20, color: c.ink),
                              gap(8),
                              Flexible(
                                child: Text(
                                  tr('Open the roadmap'),
                                  style: T.strong.copyWith(color: c.ink),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// The road across the top of the overview on a wide screen: the last step
/// done, where we stand, and what comes after.
class RoadStrip extends StatelessWidget {
  const RoadStrip(this.m, {super.key});
  final Member m;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final stops = _stopsOf(context, m);
    if (stops.isEmpty) return const SizedBox.shrink();
    final here = _hereOf(stops);
    final past = stops
        .take(here)
        .where((x) => x.state == PlanState.done)
        .lastOrNull;
    final done = stops.where((x) => x.state == PlanState.done).length;
    final solid = c.tone(toneOf(m, s.now)).solid;
    return LayoutBuilder(
      builder: (context, box) {
        final roomy = box.maxWidth >= 860;
        final show = [
          if (roomy) ?past,
          stops[here],
          ...stops
              .skip(here + 1)
              .where((x) => x.state != PlanState.done)
              .take(roomy ? 2 : 1),
        ];
        final at = show.indexOf(stops[here]);
        Widget cell(
          Widget dot,
          List<Widget> words,
          VoidCallback? tap,
          bool end,
        ) => Expanded(
          child: Semantics(
            button: tap != null,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: tap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SizedBox(height: 32, child: Center(child: dot)),
                      if (!end)
                        Expanded(
                          child: Container(
                            height: 3,
                            color: c.ink.withValues(alpha: .45),
                          ),
                        ),
                    ],
                  ),
                  gap(8),
                  Padding(
                    padding: const EdgeInsets.only(right: 16, bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: words,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, x) in show.indexed)
              cell(
                Container(
                  width: i == at ? 32 : 24,
                  height: i == at ? 32 : 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i <= at ? c.ink : null,
                    border: Border.all(color: c.ink, width: 2.5),
                  ),
                  child: i == at
                      ? Icon(Ph.mapPin, size: 18, color: solid)
                      : i < at
                      ? Icon(Ph.check, size: 14, color: solid)
                      : null,
                ),
                [
                  Text(
                    i == at
                        ? tr('You are here')
                        : i < at
                        ? 'Done'
                        : i == at + 1
                        ? 'Next'
                        : 'Later',
                    style: T.small.copyWith(color: c.soft),
                  ),
                  Text(
                    x.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: T.strong.copyWith(color: c.ink),
                  ),
                  if (i >= at)
                    Text(
                      x.sub,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: T.small.copyWith(color: c.soft),
                    ),
                ],
                x.tap,
                false,
              ),
            cell(
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.surface,
                ),
                child: Icon(Ph.path, size: 18, color: c.ink),
              ),
              [
                Text(tr('Roadmap'), style: T.small.copyWith(color: c.soft)),
                Text(
                  tr('Open the roadmap'),
                  style: T.strong.copyWith(color: c.ink),
                ),
                Text(
                  cyclic(m, s.now)
                      ? 'Your months ahead'
                      : '$done of ${stops.length} steps done',
                  style: T.small.copyWith(color: c.soft),
                ),
              ],
              () => context.push('/f/journey'),
              true,
            ),
          ],
        );
      },
    );
  }
}

class _Milestone extends StatelessWidget {
  const _Milestone(
    this.x, {
    required this.here,
    required this.first,
    required this.last,
    required this.tone,
  });
  final _Stop x;
  final bool here, first, last;
  final ToneName tone;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final done = x.state == PlanState.done;
    Widget rail(bool on) => Expanded(
      child: Container(
        width: 3,
        color: on ? c.ink.withValues(alpha: .45) : Colors.transparent,
      ),
    );
    return IntrinsicHeight(
      child: Row(
        children: [
          SizedBox(
            width: 34,
            child: Column(
              children: [
                rail(!first),
                Container(
                  width: here ? 30 : 22,
                  height: here ? 30 : 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: here || done ? c.ink : Colors.transparent,
                    border: Border.all(color: c.ink, width: 2.5),
                  ),
                  child: here
                      ? Icon(Ph.mapPin, size: 17, color: _solid(context))
                      : (done
                            ? Icon(Ph.check, size: 13, color: _solid(context))
                            : null),
                ),
                rail(!last),
              ],
            ),
          ),
          gap(12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (here)
                    Text(
                      tr('You are here'),
                      style: T.label.copyWith(color: c.ink),
                    ),
                  Text(
                    x.title,
                    style: (here ? T.head : T.strong).copyWith(color: c.ink),
                  ),
                  Text(x.sub, style: T.small.copyWith(color: c.ink)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _solid(BuildContext context) => context.c.tone(tone).solid;
}

class _Road extends StatelessWidget {
  const _Road(this.stops, this.here, this.step, this.m);
  final List<_Stop> stops;
  final int here;
  final double step;
  final Member m;

  static const _scenery = [
    Dood.flower, Dood.cloud, Dood.butterfly, Dood.leaf, Dood.duck, //
    Dood.star, Dood.kite, Dood.balloon, Dood.boat, Dood.sun,
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final h = step * stops.length + 60 + bottom;
    // The stretches of land, and where each begins.
    final lands = <(int, (String, ToneName))>[
      for (var i = 0; i < stops.length; i++)
        if (i == 0 || stops[i].stage != stops[i - 1].stage) (i, stops[i].stage),
    ];
    return LayoutBuilder(
      builder: (_, box) {
        final w = math.min(box.maxWidth, 620.0), x0 = (box.maxWidth - w) / 2;
        double px(int i) => x0 + w * (i.isEven ? .17 : .83);
        double py(int i) => step * i + step * .5 + 26;
        return SizedBox(
          height: h,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _RoadPainter(
                    [for (final (i, _) in stops.indexed) Offset(px(i), py(i))],
                    here,
                    [
                      for (final (i, (_, tone)) in lands)
                        (i == 0 ? 0 : step * i + 26, c.tone(tone).tint),
                    ],
                    c,
                  ),
                ),
              ),
              for (var i = 0; i < stops.length - 1; i++)
                Positioned(
                  left: (i.isEven ? x0 + 8 : x0 + w - 42),
                  top: py(i) + step * .5 - 17,
                  child: Doodle(
                    _scenery[(i * 3 + m.name.length) % _scenery.length],
                    size: 34,
                    turn: i % 4 < 2 ? -.12 : .14,
                  ),
                ),
              for (final (i, (name, tone)) in lands)
                Positioned(
                  left: x0,
                  width: w,
                  top: i == 0 ? 8 : step * i + 13,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: c.tone(tone).bold,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(name, style: T.label.copyWith(color: c.ink)),
                    ),
                  ),
                ),
              for (final (i, x) in stops.indexed)
                Positioned(
                  left: x0 + 6,
                  width: w - 12,
                  top: py(i) - step * .5,
                  height: step,
                  child: _StopRow(x, i.isEven, i == here, w, m),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _StopRow extends StatelessWidget {
  const _StopRow(this.x, this.left, this.here, this.w, this.m);
  final _Stop x;
  final bool left, here;
  final double w;
  final Member m;
  @override
  Widget build(BuildContext context) {
    final c = context.c, t = c.tone(x.stage.$2);
    final done = x.state == PlanState.done,
        missed = x.state == PlanState.overdue,
        skipped = x.state == PlanState.skipped;
    final size = here ? 74.0 : 52.0;
    final node = SizedBox(
      width: w * .34 - 12,
      child: Center(
        child: Container(
          width: size,
          height: size,
          clipBehavior: Clip.antiAlias,
          alignment: here ? Alignment.bottomCenter : Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done
                ? t.mark
                : (here ? t.bold : (skipped ? c.line : c.surface)),
            border: Border.all(
              width: here ? 4 : 3.5,
              color: here
                  ? c.ink
                  : (missed ? t.deep : (done || skipped ? c.surface : t.mark)),
            ),
          ),
          child: here
              ? ClipOval(child: MemberDot(m, context.store.now, size: 60))
              : skipped
              ? Text(
                  '?',
                  textScaler: TextScaler.noScaling,
                  style: T.head.copyWith(color: c.soft, height: 1),
                )
              : Icon(
                  done ? Ph.check : x.icon,
                  size: 23,
                  color: done ? c.surface : c.ink,
                ),
        ),
      ),
    );
    final ink = here ? c.surface : c.ink;
    final card = Expanded(
      child: Align(
        alignment: left ? Alignment.centerLeft : Alignment.centerRight,
        child: Material(
          color: here
              ? c.ink
              : c.surface.withValues(alpha: done || skipped ? .72 : 1),
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: x.tap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (here)
                    Text(
                      'You are here',
                      style: T.label.copyWith(
                        fontSize: T.least,
                        color: c.plain.bold,
                      ),
                    ),
                  Text(
                    x.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: T.strong.copyWith(
                      fontSize: 14,
                      height: 1.2,
                      color: ink,
                    ),
                  ),
                  gap(2),
                  Text(
                    x.sub,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: T.small.copyWith(
                      fontSize: T.least,
                      height: 1.22,
                      color: here ? c.surface : (missed ? c.ink : c.soft),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return MergeSemantics(
      child: Row(children: left ? [node, card] : [card, node]),
    );
  }
}

class _RoadPainter extends CustomPainter {
  _RoadPainter(this.at, this.here, this.lands, this.c);
  final List<Offset> at;
  final int here;
  final List<(double, Color)> lands;
  final Palette c;

  Path _path(int from, int to) {
    final p = Path()..moveTo(at[from].dx, at[from].dy);
    for (var i = from + 1; i <= to; i++) {
      final mid = (at[i - 1].dy + at[i].dy) / 2;
      p.cubicTo(at[i - 1].dx, mid, at[i].dx, mid, at[i].dx, at[i].dy);
    }
    return p;
  }

  @override
  void paint(Canvas canvas, Size z) {
    for (final (i, (y, color)) in lands.indexed) {
      final p = Path()..moveTo(0, y);
      if (i > 0) {
        p.cubicTo(z.width * .3, y - 26, z.width * .6, y + 26, z.width, y - 6);
      } else {
        p.lineTo(z.width, y);
      }
      p
        ..lineTo(z.width, z.height)
        ..lineTo(0, z.height)
        ..close();
      canvas.drawPath(p, Paint()..color = color);
    }
    Paint pen(double w, Color x) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..color = x;
    final all = _path(0, at.length - 1);
    canvas.drawPath(all, pen(34, c.surface));
    if (here > 0) canvas.drawPath(_path(0, here), pen(34, c.plain.bold));
    for (final part in all.computeMetrics()) {
      for (var d = 0.0; d < part.length; d += 24) {
        canvas.drawPath(
          part.extractPath(d, d + 10),
          pen(3, c.faint.withValues(alpha: .5)),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_RoadPainter o) => true;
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
    final edd = s.mother?.edd;
    return Screen(
      home: '/f/today',
      tone: ToneName.mother,
      title: 'Week $w',
      lead: edd == null
          ? 'Part ${Pregnancy.trimester(w)} of 3'
          : 'From ${When.date(Pregnancy.dateOf(edd, w))}',
      doodles: const [Dood.heart, Dood.star, Dood.cloud],
      top: Builder(
        builder: (context) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Center(
              child: Womb(w, size: 250, count: s.mother?.babies ?? 1),
            ),
          );
        },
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
          gap(8),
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
        Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'About the size of ${n.like}',
                style: T.head.copyWith(fontSize: 19, color: c.ink),
              ),
              if (size != null) ...[
                gap(4),
                Text(
                  'Around ${size.$1} cm ${w < 20 ? 'from head to bottom' : 'from head to heel'}, and ${size.$2} g',
                  style: T.small.copyWith(color: c.soft),
                ),
              ],
            ],
          ),
        ),
        gap(8),
        Bento(min: 280, [
          Cell(
            'Your baby',
            icon: Ph.baby,
            tone: ToneName.child,
            doodle: Dood.feet,
            child: Text(n.baby, style: T.body.copyWith(color: c.ink)),
          ),
          Cell(
            'You',
            icon: Ph.heart,
            tone: ToneName.mother,
            doodle: Dood.flower,
            child: Text(n.you, style: T.body.copyWith(color: c.ink)),
          ),
        ]),
        Pad(
          top: 16,
          child: Text(
            (s.mother?.babies ?? 1) > 1
                ? 'Sizes are for one baby. ${together(s.mother!.babies).capital} are often smaller in the last three months, and that is expected.'
                : 'Sizes are averages. Healthy babies are smaller and bigger than this.',
            style: T.small.copyWith(color: c.faint),
          ),
        ),
        LearnMore([
          for (final l in lessons)
            if (l.stage == 'pregnancy' &&
                l.from != null &&
                l.cond == null &&
                w >= l.from! &&
                w <= l.to!)
              l.id,
        ]),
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
  late final Member? mother = _who();
  late final babies = Babies()..count = mother?.babies ?? 1;
  DateTime? get on => babies.date;
  bool checked = false;

  Member? _who() {
    final s = context.act, m = s.mother;
    return m != null && m.isPregnant
        ? m
        : s.family.members.where((m) => m.isPregnant).firstOrNull;
  }

  @override
  void dispose() {
    babies.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = context.store.now, mother = this.mother;
    if (mother == null || !mother.isPregnant) {
      return const Missing(home: '/f/journey');
    }
    final many = babies.count > 1;
    return Screen(
      home: '/f/journey',
      width: 560,
      tone: ToneName.child,
      art: Swaddle(size: 136, count: babies.count),
      title: many ? 'Hello, little ones' : 'Hello, little one',
      lead: many
          ? 'Each baby gets a plan of their own, and yours moves on to recovery.'
          : 'Your baby gets a plan of their own, and yours moves on to recovery.',
      bottom: Btn(
        'Start the next part',
        on == null
            ? null
            : () {
                if (!babies.weighed) {
                  setState(() => checked = true);
                  return;
                }
                final b = context.act.recordBirths(
                  mother,
                  on: on!,
                  babies: [
                    for (final x in babies.list)
                      Newborn(
                        name: x.name.text,
                        sex: x.sex,
                        kg: x.kg,
                        on: x.on,
                        at: x.at,
                        photo: x.photo,
                      ),
                  ],
                );
                context.go('/f/today');
                say(
                  context,
                  many
                      ? '${count(b.length, 'plan')} are ready, one for each baby'
                      : '${b.first.name}’s plan is ready',
                );
              },
      ),
      children: [
        Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!many)
                Labelled(
                  'Date of birth',
                  DateField(
                    on,
                    (d) => setState(() => babies.date = d),
                    first: addDays(day(now), -60),
                    last: day(now),
                    show: When.full,
                  ),
                ),
              HowMany(babies.count, (n) => setState(() => babies.count = n)),
              BabiesFields(
                babies,
                () => setState(() {}),
                first: addDays(day(now), -60),
                last: day(now),
                weights: true,
                optional: true,
                checked: checked,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
