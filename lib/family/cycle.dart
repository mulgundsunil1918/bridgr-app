import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/cycle.dart';
import '../domain/models.dart';
import 'shared.dart';
import '../domain/lessons.dart';
import 'learn.dart';

Color dayColor(Palette c, DayKind k) => switch (k) {
  DayKind.period => c.ink,
  DayKind.expected => c.ink.withValues(alpha: .4),
  DayKind.fertile => c.woman.bold,
  DayKind.peak => c.woman.mark,
  DayKind.plain => c.band,
};

/// Her cycle as a string of beads, one for each day.
class CycleRing extends StatelessWidget {
  const CycleRing(this.y, {super.key, this.size = 250, required this.child});
  final Cycle y;
  final double size;
  final Widget child;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(
      painter: _Beads(y, context.base),
      child: Center(
        child: SizedBox(
          width: size * .6,
          child: FittedBox(fit: BoxFit.scaleDown, child: child),
        ),
      ),
    ),
  );
}

class _Beads extends CustomPainter {
  _Beads(this.y, this.c);
  final Cycle y;
  final Palette c;
  @override
  void paint(Canvas canvas, Size z) {
    final n = math.max(y.length, math.min(y.today, 60));
    final mid = z.center(Offset.zero), r = z.width / 2 - 14;
    canvas.drawCircle(
      mid,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 27
        ..color = c.surface,
    );
    final bead = math.min(10.0, r * math.pi / n * .84);
    for (var i = 0; i < n; i++) {
      final a = -math.pi / 2 + math.pi * 2 * i / n;
      final o = mid + Offset(math.cos(a), math.sin(a)) * r;
      final d = addDays(y.last!, i), k = y.kindOf(d);
      final now = i + 1 == y.today;
      if (now) {
        canvas.drawCircle(o, bead + 7, Paint()..color = c.ink);
        canvas.drawCircle(o, bead + 3.5, Paint()..color = c.surface);
      }
      canvas.drawCircle(o, bead, Paint()..color = dayColor(c, k));
      if (k == DayKind.peak) {
        canvas.drawCircle(o, bead * .42, Paint()..color = c.surface);
      }
    }
  }

  @override
  bool shouldRepaint(_Beads o) => true;
}

/// Today's answer, in one line.
String cycleLine(Cycle y, DateTime now) {
  if (y.stale) return 'No period for a while';
  if (y.late > 0) return 'Period is ${count(y.late, 'day')} late';
  if (y.bleeding) return 'Period, day ${y.today}';
  if (y.fertileNow) return 'Fertile days';
  return y.toNext == 0
      ? 'Period may start today'
      : 'Period in ${count(y.toNext, 'day')}';
}

/// The picture at the top of Today for a woman following her cycle.
class CycleHero extends StatelessWidget {
  const CycleHero(this.m, {super.key});
  final Member m;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final y = Cycle.of(s.measures, m, s.now);
    final wide = context.isWide;
    if (!y.known) {
      return Stack(
        children: [
          if (MediaQuery.sizeOf(context).width >= 1200)
            const Positioned.fill(
              child: Doodles([
                (Dood.flower, .64, .3),
                (Dood.leaf, .73, .62),
              ], size: 44),
            ),
          Positioned(
            right: wide ? 40 : -8,
            bottom: 0,
            child: MemberArt(m, s.now, width: wide ? 176 : 140),
          ),
          Container(
            width: double.infinity,
            // Tall enough for the whole head.
            constraints: BoxConstraints(minHeight: wide ? 220 : 176),
            padding: wide
                ? const EdgeInsets.fromLTRB(32, 32, 300, 24)
                : const EdgeInsets.fromLTRB(gutter, 16, 136, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hello ${m.name}', style: T.strong.copyWith(color: c.ink)),
                gap(4),
                Text(
                  'When did your last period start?',
                  style: T.title.copyWith(color: c.ink),
                ),
                gap(16),
                Btn(
                  'Add the date',
                  () => periodSheet(context, m),
                  small: true,
                  icon: Ph.calendarBlank,
                ),
              ],
            ),
          ),
        ],
      );
    }
    return Semantics(
      button: true,
      label: '${m.name}. Day ${y.today} of your cycle. ${cycleLine(y, s.now)}',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => context.push('/f/period'),
        child: wide
            ? Padding(
                padding: const EdgeInsets.fromLTRB(32, 16, 56, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello ${m.name}',
                            style: T.strong.copyWith(color: c.ink),
                          ),
                          gap(4),
                          Text(
                            cycleLine(y, s.now),
                            style: T.display.copyWith(
                              fontSize: 34,
                              height: 1.1,
                              color: c.ink,
                            ),
                          ),
                          if (!y.stale && y.late == 0) ...[
                            gap(4),
                            Text(
                              'Next period around ${When.date(y.next)}',
                              style: T.small.copyWith(color: c.ink),
                            ),
                          ],
                          gap(16),
                          Btn(
                            'My periods',
                            () => context.push('/f/period'),
                            small: true,
                            icon: Ph.calendarBlank,
                          ),
                        ],
                      ),
                    ),
                    CycleRing(
                      y,
                      size: 206,
                      child: _RingWords(y, s.now, line: 'of about ${y.length}'),
                    ),
                  ],
                ),
              )
            : Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Center(
                  child: CycleRing(
                    y,
                    size: 206,
                    child: _RingWords(y, s.now, over: 'Hello ${m.name}'),
                  ),
                ),
              ),
      ),
    );
  }
}

class _RingWords extends StatelessWidget {
  const _RingWords(this.y, this.now, {this.over, this.line});
  final Cycle y;
  final DateTime now;
  final String? over, line;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          over ?? 'Your cycle',
          style: T.small.copyWith(fontWeight: FontWeight.w400, color: c.ink),
        ),
        Text(
          'Day ${y.today}',
          style: T.display.copyWith(fontSize: 40, height: 1.1, color: c.ink),
        ),
        Text(
          line ?? cycleLine(y, now),
          textAlign: TextAlign.center,
          style: T.strong.copyWith(color: c.ink),
        ),
      ],
    );
  }
}

/// Asks for one date and saves it.
Future<void> periodSheet(
  BuildContext context,
  Member m, {
  DateTime? on,
  bool ending = false,
}) {
  final s = context.act;
  final y = Cycle.of(s.measures, m, s.now);
  final today = day(s.now);
  var at = on ?? today;
  int? usual = y.usual;
  return sheet(
    context,
    title: ending ? 'Last day of bleeding' : 'First day of your period',
    body: (ctx, set) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (n, w) in [
              (0, 'Today'),
              (1, 'Yesterday'),
              (2, '2 days ago'),
              (3, '3 days ago'),
            ])
              if (!ending || daysBetween(y.last!, addDays(today, -n)) >= 0)
                Pick(
                  w,
                  daysBetween(at, today) == n,
                  () => set(() => at = addDays(today, -n)),
                ),
          ],
        ),
        gap(12),
        DateField(
          at,
          (d) => set(() => at = d),
          first: ending ? y.last! : addDays(today, -400),
          last: today,
          show: When.full,
        ),
        if (!ending && !y.known) ...[
          gap(20),
          Labelled(
            'How far apart are your periods, usually?',
            CycleLength(usual ?? 28, (v) => set(() => usual = v)),
            help:
                'Count from the first day of one to the first day of the next. Leave it at 28 if you are not sure.',
          ),
        ],
        gap(16),
        Btn(tr('Save'), () {
          if (ending) {
            s.logPeriod(m, y.last!, daysBetween(y.last!, at) + 1);
          } else {
            s.logPeriod(m, at);
            if (!y.known) s.setCycle(m, usual: usual ?? 28);
          }
          Navigator.pop(ctx);
        }),
      ],
    ),
  );
}

/// A length in days, moved one at a time.
class CycleLength extends StatelessWidget {
  const CycleLength(this.value, this.onChange, {super.key});
  final int value;
  final ValueChanged<int> onChange;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconAct(
        Ph.minus,
        'One day less',
        value > 20 ? () => onChange(value - 1) : null,
        round: true,
      ),
      Expanded(
        child: Text(
          '$value days',
          textAlign: TextAlign.center,
          style: T.title.copyWith(color: context.c.ink),
        ),
      ),
      IconAct(
        Ph.plus,
        'One day more',
        value < 45 ? () => onChange(value + 1) : null,
        round: true,
      ),
    ],
  );
}

class PeriodPage extends StatefulWidget {
  const PeriodPage({super.key});
  @override
  State<PeriodPage> createState() => _PeriodPageState();
}

class _PeriodPageState extends State<PeriodPage> {
  int shift = 0;

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, now = s.now;
    final m = s.mother;
    if (m == null) {
      return Screen(
        home: '/f/tools',
        tone: ToneName.cycle,
        title: 'Period tracker',
        doodles: const [Dood.flower, Dood.star],
        children: [
          Blank(
            'Who is this for?',
            'Add yourself to your family first. Only your family account can see it.',
            action: 'Add myself',
            onAction: () => context.push('/f/add?who=woman'),
            doodle: Dood.flower,
          ),
        ],
      );
    }
    if (m.isPregnant) {
      return Screen(
        home: '/f/tools',
        tone: ToneName.cycle,
        title: 'Period tracker',
        doodles: const [Dood.flower, Dood.star],
        children: [
          Blank(
            'Resting while you are pregnant',
            'Your dates are kept. The tracker wakes up again after the birth. For any bleeding now, call your doctor.',
            action: tr('Get help now'),
            onAction: () => context.push('/f/help'),
            doodle: Dood.flower,
          ),
        ],
      );
    }
    final y = Cycle.of(s.measures, m, now);
    final open = y.known && y.bleeds.last == 0 && y.today <= 10;
    final fresh = m.birthDate != null && daysBetween(m.birthDate!, now) <= 180;
    return Screen(
      home: '/f/tools',
      width: deskWidth,
      tone: ToneName.cycle,
      title: 'Period tracker',
      doodles: const [Dood.flower, Dood.star],
      bottom: Row(
        children: [
          Expanded(
            child: Btn(
              open ? 'My period ended' : 'My period started',
              () => periodSheet(context, m, ending: open),
              icon: Ph.drop,
            ),
          ),
        ],
      ),
      children: [
        if (fresh)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Note(
              'Periods can take months to come back after a birth, longer if you breastfeed. You can get pregnant before the first one.',
              tone: ToneName.cycle,
            ),
          ),
        if (!y.known)
          Blank(
            'Start with one date',
            'Add the first day of your last period. You will see your next period and your fertile days.',
            action: 'Add the date',
            onAction: () => periodSheet(context, m),
            doodle: Dood.flower,
          )
        else
          Columns(
            at: 760,
            left: [
              Tile(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 270),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: LayoutBuilder(
                        builder: (_, box) => CycleRing(
                          y,
                          size: box.maxWidth,
                          child: _RingWords(y, now),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              gap(8),
              if (y.late > 0 && !y.stale) _Late(m, y),
              _Goal(m, y),
              gap(8),
              _Answer(y, now),
            ],
            right: [
              // Level with the ring when they stand side by side.
              if (!context.isWide) gap(8),
              _Month(m, y, shift, (v) => setState(() => shift = v)),
              gap(8),
              if (y.flags.isNotEmpty) ...[
                Panel(
                  tone: ToneName.cycle,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Worth a talk with a doctor',
                        style: T.head.copyWith(color: c.ink),
                      ),
                      for (final f in y.flags) ...[
                        gap(8),
                        Text(f, style: T.small.copyWith(color: c.ink)),
                      ],
                      gap(12),
                      Btn(
                        'Find a women’s doctor',
                        () => context.push(
                          linkTo('/f/find', {
                            'need': 'women',
                            'about': 'My periods have changed.',
                          }),
                        ),
                        small: true,
                      ),
                    ],
                  ),
                ),
                gap(8),
              ],
              _Past(m, y),
            ],
          ),
        LearnMore([
          ...lessonsFor(s, m).where((l) => l.cond != null).map((l) => l.id),
          'normal-period',
          'pads',
          'irregular',
        ]),
        gap(12),
        const Note(
          'Private. Doctors never see this, even when you share your records with them.',
          icon: Ph.lock,
        ),
        Pad(
          top: 16,
          child: Text(
            'Dates are estimates. Fertile days are the 5 days before an egg is released, and that day. They can move by days or weeks from one month to the next.',
            style: T.small.copyWith(color: c.faint),
          ),
        ),
      ],
    );
  }
}

class _Late extends StatelessWidget {
  const _Late(this.m, this.y);
  final Member m;
  final Cycle y;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Tile(
        color: c.woman.bold,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your period is ${count(y.late, 'day')} late',
              style: T.head.copyWith(color: c.ink),
            ),
            gap(4),
            Text(
              'A few days is common. If you could be pregnant, a home test works from the day your period was due.',
              style: T.small.copyWith(color: c.ink),
            ),
            gap(16),
            Btn(
              'I’m pregnant',
              () => pregnantSheet(context, m, y),
              small: true,
            ),
          ],
        ),
      ),
    );
  }
}

/// From a late period to a pregnancy plan, without starting again.
Future<void> pregnantSheet(BuildContext context, Member m, Cycle y) {
  final s = context.act;
  var due = y.known
      ? Sums.dueFromPeriod(y.last!, y.length)
      : addDays(day(s.now), 250);
  return sheet(
    context,
    title: 'Your baby may arrive around',
    body: (ctx, set) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DateField(
          due,
          (d) => set(() => due = d),
          first: day(s.now),
          last: addDays(day(s.now), 290),
          show: When.full,
        ),
        gap(8),
        Text(
          'Worked out from your last period. Your first scan will give a better date, and you can change this any time.',
          style: T.small.copyWith(color: ctx.c.soft),
        ),
        gap(16),
        Btn('Start my pregnancy plan', () {
          Navigator.pop(ctx);
          s.startPregnancy(m, due);
          context.go('/f/today');
        }),
      ],
    ),
  );
}

class _Goal extends StatelessWidget {
  const _Goal(this.m, this.y);
  final Member m;
  final Cycle y;
  @override
  Widget build(BuildContext context) => PickRow([
    for (final (g, w) in [
      (CycleGoal.track, 'Just tracking'),
      (CycleGoal.baby, 'Trying for a baby'),
      (CycleGoal.avoid, 'Avoiding pregnancy'),
    ])
      Pick(w, y.goal == g, () => context.act.setCycle(m, goal: g)),
  ]);
}

/// What the dates mean for what she wants.
class _Answer extends StatelessWidget {
  const _Answer(this.y, this.now);
  final Cycle y;
  final DateTime now;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    if (y.stale || y.late > 0) return const SizedBox.shrink();
    String range((DateTime, DateTime) f) =>
        '${When.date(f.$1)} to ${When.date(f.$2)}';
    Widget box(ToneName tone, Dood dood, List<Widget> kids) => Tile(
      color: c.tone(tone).bold,
      doodle: dood,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: kids,
      ),
    );
    Text head(String x) => Text(x, style: T.label.copyWith(color: c.ink));
    Text big(String x) =>
        Text(x, style: T.title.copyWith(fontSize: 23.5, color: c.ink));
    Text small(String x) => Text(x, style: T.small.copyWith(color: c.ink));
    return switch (y.goal) {
      CycleGoal.track => box(ToneName.cycle, Dood.leaf, [
        head('Next period'),
        big('Around ${When.near(y.next, now)}'),
        gap(12),
        head('Fertile days'),
        big(range(y.fertileNext)),
      ]),
      CycleGoal.baby => box(ToneName.cycle, Dood.feet, [
        head(y.fertileNow ? 'Now is a good time' : 'Best days to try'),
        big(range(y.fertileNext)),
        gap(4),
        small(
          'Having sex every 2 or 3 days all month works just as well as counting. Start folic acid before you get pregnant; ask your doctor which one.',
        ),
        gap(8),
        small(
          'See a doctor if you have tried for a year, or for 6 months if you are 35 or older.',
        ),
        gap(12),
        Align(
          alignment: Alignment.centerLeft,
          child: Btn(
            'Talk to a doctor before pregnancy',
            () => context.push(
              linkTo('/f/find', {
                'need': 'women',
                'about': 'We are planning a baby.',
              }),
            ),
            small: true,
          ),
        ),
      ]),
      CycleGoal.avoid => LowerDays(y),
    };
  }
}

/// Days with a lower chance of pregnancy: shown only when the rule behind it
/// fits her, and always with how often it fails.
class LowerDays extends StatelessWidget {
  const LowerDays(this.y, {super.key});
  final Cycle y;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final ok = y.steady, risky = y.riskyDay(y.today);
    final from = addDays(y.last!, Cycle.unsafeFrom - 1),
        to = addDays(y.last!, Cycle.unsafeTo - 1);
    Text p(String x) => Text(x, style: T.small.copyWith(color: c.ink));
    return Column(
      children: [
        Tile(
          color: c.tone(ok && !risky ? ToneName.cycle : ToneName.cycle).bold,
          doodle: Dood.cloud,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (ok) ...[
                Text(
                  risky ? 'Higher chance today' : 'Lower chance today',
                  style: T.title.copyWith(fontSize: 23.5, color: c.ink),
                ),
                gap(8),
                p(
                  'This month pregnancy is most likely from ${When.date(from)} to ${When.date(to)}. The other days have a lower chance, never zero.',
                ),
              ] else ...[
                Text(
                  'Counting days will not protect you',
                  style: T.head.copyWith(color: c.ink),
                ),
                gap(8),
                p(
                  y.lengths.length < 3
                      ? 'Counting only works for very regular periods, 26 to 32 days apart. Add at least 4 periods to find out if yours are. Until then, use protection on every day.'
                      : 'Your periods are not regular enough for it. It needs every gap to be 26 to 32 days. Use protection on every day.',
                ),
              ],
            ],
          ),
        ),
        gap(8),
        Panel(
          tone: ToneName.plain,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Please know this first',
                style: T.strong.copyWith(color: c.ink),
              ),
              gap(4),
              p(
                'About 1 in 8 women who rely on counting days get pregnant within a year. Pills, injections and a copper-T protect far better. Only condoms also protect you from infections.',
              ),
              gap(8),
              p(
                'Had sex without protection? An emergency pill works best straight away, and up to 5 days at most. A copper-T fitted within 5 days works even better.',
              ),
              gap(16),
              Btn(
                'Talk to a doctor about protection',
                () => context.push(
                  linkTo('/f/find', {
                    'need': 'women',
                    'about': 'I want to talk about birth control.',
                  }),
                ),
                small: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Month extends StatelessWidget {
  const _Month(this.m, this.y, this.shift, this.onShift);
  final Member m;
  final Cycle y;
  final int shift;
  final ValueChanged<int> onShift;
  @override
  Widget build(BuildContext context) {
    final c = context.c, now = y.now;
    final first = DateTime(now.year, now.month + shift);
    final days = DateTime(first.year, first.month + 1, 0).day;
    final lead = first.weekday - 1;
    return Tile(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconAct(
                Ph.caretLeft,
                'Month before',
                shift > -12 ? () => onShift(shift - 1) : null,
              ),
              Expanded(
                child: Text(
                  '${_months[first.month - 1]} ${first.year}',
                  textAlign: TextAlign.center,
                  style: T.head.copyWith(color: c.ink),
                ),
              ),
              IconAct(
                Ph.caretRight,
                'Month after',
                shift < 3 ? () => onShift(shift + 1) : null,
              ),
            ],
          ),
          gap(8),
          Row(
            children: [
              for (final d in ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                Expanded(
                  child: ExcludeSemantics(
                    child: Text(
                      d,
                      textAlign: TextAlign.center,
                      style: T.label.copyWith(color: c.faint),
                    ),
                  ),
                ),
            ],
          ),
          for (var w = 0; w < (lead + days + 6) ~/ 7; w++)
            Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: switch (w * 7 + i - lead + 1) {
                      final n when n >= 1 && n <= days => _Day(
                        m,
                        y,
                        DateTime(first.year, first.month, n),
                      ),
                      _ => const SizedBox(),
                    },
                  ),
              ],
            ),
          gap(8),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              for (final (k, w) in const [
                (DayKind.period, 'Period'),
                (DayKind.expected, 'Period expected'),
                (DayKind.fertile, 'Fertile'),
                (DayKind.peak, 'Most fertile'),
              ])
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: dayColor(c, k),
                        shape: BoxShape.circle,
                      ),
                    ),
                    gap(8),
                    Text(w, style: T.small.copyWith(color: c.soft)),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June', 'July', //
    'August', 'September', 'October', 'November', 'December',
  ];
}

class _Day extends StatelessWidget {
  const _Day(this.m, this.y, this.d);
  final Member m;
  final Cycle y;
  final DateTime d;
  @override
  Widget build(BuildContext context) {
    final c = context.c, k = y.kindOf(d);
    final today = daysBetween(d, y.now) == 0, ahead = d.isAfter(y.now);
    final word = switch (k) {
      DayKind.period => 'period',
      DayKind.expected => 'period expected',
      DayKind.fertile => 'fertile',
      DayKind.peak => 'most fertile',
      DayKind.plain => '',
    };
    return Semantics(
      button: !ahead,
      label:
          '${When.date(d)}${today ? ', today' : ''}${word.isEmpty ? '' : ', $word'}',
      excludeSemantics: true,
      child: InkResponse(
        onTap: ahead ? null : () => _open(context),
        child: SizedBox(
          height: 46,
          child: Center(
            child: Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: k == DayKind.plain ? null : dayColor(c, k),
                border: today ? Border.all(color: c.ink, width: 2.5) : null,
              ),
              child: Text(
                '${d.day}',
                textScaler: MediaQuery.textScalerOf(
                  context,
                ).clamp(maxScaleFactor: 1.3),
                style: T.strong.copyWith(
                  fontSize: 14.5,
                  height: 1,
                  color: k == DayKind.period || k == DayKind.peak
                      ? c.ground
                      : c.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context) {
    final s = context.act;
    final start = y.starts.where((x) => daysBetween(x, d) == 0).isNotEmpty;
    sheet(
      context,
      title: When.full(d),
      body: (ctx, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!start)
            Btn('My period started this day', () {
              s.logPeriod(m, d);
              Navigator.pop(ctx);
            })
          else
            Btn('This was not a period', () {
              s.dropPeriod(m, d);
              Navigator.pop(ctx);
            }, second: true),
          if (y.starts
                  .where(
                    (x) => daysBetween(x, d) >= 1 && daysBetween(x, d) < 15,
                  )
                  .lastOrNull
              case final x?) ...[
            gap(8),
            Btn('This was the last day', () {
              s.logPeriod(m, x, daysBetween(x, d) + 1);
              Navigator.pop(ctx);
            }, second: true),
          ],
        ],
      ),
    );
  }
}

/// Her last cycles, each as a bar.
class _Past extends StatelessWidget {
  const _Past(this.m, this.y);
  final Member m;
  final Cycle y;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final rows = <(DateTime, int, int)>[
      for (var i = y.starts.length - 1; i > 0 && i > y.starts.length - 7; i--)
        (
          y.starts[i - 1],
          daysBetween(y.starts[i - 1], y.starts[i]),
          y.bleeds[i - 1],
        ),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    final top = math.max(35, rows.map((r) => r.$2).reduce(math.max));
    return Tile(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Your last months', style: T.head.copyWith(color: c.ink)),
          gap(8),
          for (final (d, n, b) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  SizedBox(
                    width: MediaQuery.textScalerOf(context).scale(54),
                    child: Text(
                      When.date(d),
                      style: T.small.copyWith(color: c.soft),
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (_, box) => Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          height: 20,
                          width: box.maxWidth * math.min(1, n / top),
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: c.woman.bold,
                            borderRadius: BorderRadius.circular(R.md),
                          ),
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: b == 0 ? .01 : math.min(1, b / n),
                            child: Container(color: c.ink),
                          ),
                        ),
                      ),
                    ),
                  ),
                  gap(8),
                  Text(count(n, 'day'), style: T.label.copyWith(color: c.ink)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
