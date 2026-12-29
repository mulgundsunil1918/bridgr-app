import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../app/welcome.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/cycle.dart';
import '../domain/growth.dart';
import '../domain/lessons.dart';
import '../domain/desk.dart';
import '../domain/models.dart';
import '../domain/pregnancy.dart';
import '../domain/store.dart';
import 'babies.dart';
import 'cycle.dart';
import 'journey.dart';
import 'memory.dart';
import 'feeding.dart';
import 'learn.dart';
import 'prices.dart';
import 'guard.dart';
import 'shared.dart';
import 'tracking.dart';
import 'visits.dart';

/// One person, one picture, and what to do next.
class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.store, now = s.now;
    final m = s.member;
    final plan = s.planFor(m);
    final booked = {
      for (final b in s.bookings)
        if (b.familyId == s.familyId && b.status.isOpen && b.memberId == m.id)
          b.planItem,
    };
    final due = CarePlan.due(
      plan,
      now,
    ).where((i) => !booked.contains(i.id)).toList();
    final next =
        due.firstOrNull ??
        plan
            .where(
              (i) =>
                  i.stateAt(now) == PlanState.later && !booked.contains(i.id),
            )
            .firstOrNull;
    final upcoming =
        s.bookings
            .where(
              (b) =>
                  b.familyId == s.familyId &&
                  b.memberId == m.id &&
                  b.status.isOpen &&
                  !b.end.isBefore(now),
            )
            .toList()
          ..sort((a, b) => a.start.compareTo(b.start));
    final review = s.bookings
        .where(
          (b) =>
              b.familyId == s.familyId &&
              b.memberId == m.id &&
              b.status == BookingStatus.completed &&
              now.difference(b.start).inDays < 14 &&
              s.reviewFor(b.id) == null,
        )
        .firstOrNull;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.only(
          bottom: 24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          _Hero(m, _nextLine(s, next, upcoming.firstOrNull)),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: deskWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  gap(16),
                  const NoticeCard(),
                  if (s.stopped(s.familyId) != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Note(
                        cannotBook(s)!,
                        tone: ToneName.alert,
                        icon: Ph.warning,
                      ),
                    ),
                  if (!context.isWide) ...[const _Ask(), gap(8), _HelpPill(m)],
                  Cols([
                    if (s.grieving(m))
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Tile(
                          onTap: () => context.push('/f/learn/after-loss'),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Take your time',
                                style: T.strong.copyWith(color: context.c.ink),
                              ),
                              Text(
                                'Nothing here needs doing. When you are ready, this explains what your body does now, and who you can talk to.',
                                style: T.small.copyWith(color: context.c.soft),
                              ),
                            ],
                          ),
                        ),
                      ),
                    CardCopy(m),
                    _ToDo(
                      m,
                      next: next,
                      more: due.length - 1,
                      visits: upcoming.take(2).toList(),
                      review: review,
                    ),
                    Side(
                      Padding(
                        padding: EdgeInsets.only(top: context.isWide ? 0 : 8),
                        child: Choices(
                          _choices(context, s, m),
                          most: context.isWide ? 2 : 4,
                        ),
                      ),
                    ),
                    // Someone with no memory book has the road beside the list,
                    // so that neither side of a wide screen stands empty.
                    if (!s.grieving(m))
                      if (m.isChild || m.isPregnant)
                        Side(RoadCard(m))
                      else
                        RoadCard(m),
                    if (m.isChild) Side(MealsCard(m)),
                    if (!s.grieving(m) && (m.isChild || m.isPregnant))
                      Side(PriceAhead(m)),
                    if (m.isChild || m.isPregnant) MemoryCard(m),
                    Side(_GoodToKnow(m)),
                    if (!s.live && isSample(s.familyId))
                      if (m.isChild || m.isPregnant)
                        const _Exploring()
                      else
                        const Side(_Exploring()),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Head extends StatelessWidget {
  const _Head(this.text, {this.action, this.onAction});
  final String text;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(gutter, 16, 12, 4),
    child: Row(
      children: [
        Flexible(
          fit: action == null ? FlexFit.loose : FlexFit.tight,
          child: Semantics(
            header: true,
            child: Text(text, style: T.head.copyWith(color: context.c.ink)),
          ),
        ),
        if (action != null) Quiet(action!, onAction),
      ],
    ),
  );
}

// ---- The picture at the top -------------------------------------------------

/// The same next thing the list below starts with, so the two never disagree.
String _nextLine(Store s, PlanItem? i, Booking? visit) {
  final state = i?.stateAt(s.now);
  if (i != null && state == PlanState.overdue) return '${i.title}: overdue';
  if (i != null && state == PlanState.now) return '${i.title}: due now';
  if (visit != null) return '${visit.what}: ${When.both(visit.start, s.now)}';
  if (i == null) return 'All caught up';
  final wait = daysBetween(s.now, i.from);
  return '${i.title} in ${wait > 60 ? '${wait ~/ 30} months' : count(wait, 'day')}';
}

class _Hero extends StatelessWidget {
  const _Hero(this.m, this.line);
  final Member m;

  /// What comes next, in one line.
  final String line;

  @override
  Widget build(BuildContext context) {
    final s = context.store, now = s.now, c = context.c;
    final t = c.tone(toneOf(m, now));
    final all = s.family.members;
    final at = all.indexWhere((x) => x.id == m.id);
    void turn(int by) {
      final to = at + by;
      if (to >= 0 && to < all.length) {
        context.act.change(() => context.act.memberId = all[to].id);
      }
    }

    if (context.isWide) {
      return SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: deskWidth),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
                  child: _TopBar(m),
                ),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: t.solid,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: OnColour(
                    toneOf(m, now),
                    child: Builder(
                      builder: (_) =>
                          cyclic(m, now) ? CycleHero(m) : _Scene(m, line, t),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return WhiteClock(
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: t.solid,
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(26),
          ),
        ),
        child: OnColour(
          toneOf(m, now),
          child: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: deskWidth),
                child: Column(
                  children: [
                    _TopBar(m),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onHorizontalDragEnd: (d) {
                        final v = d.primaryVelocity ?? 0;
                        if (v.abs() > 200) turn(v < 0 ? 1 : -1);
                      },
                      child: AnimatedSwitcher(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 320),
                        switchInCurve: Curves.easeOutCubic,
                        transitionBuilder: (w, a) => FadeTransition(
                          opacity: a,
                          child: SlideTransition(
                            position: a.drive(
                              Tween(
                                begin: const Offset(.08, 0),
                                end: Offset.zero,
                              ),
                            ),
                            child: w,
                          ),
                        ),
                        child: KeyedSubtree(
                          key: ValueKey(m.id),
                          child: cyclic(m, now)
                              ? CycleHero(m)
                              : _Scene(m, line, t),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar(this.m);
  final Member m;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final x in s.family.members)
                    _Named(
                      x.name,
                      on: x.id == m.id,
                      Semantics(
                        button: true,
                        selected: x.id == m.id,
                        label: x.name,
                        excludeSemantics: true,
                        child: Tooltip(
                          message: x.name,
                          child: InkResponse(
                            onTap: () => context.act.change(
                              () => context.act.memberId = x.id,
                            ),
                            child: Container(
                              width: 48,
                              height: 48,
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  width: 2.5,
                                  color: x.id == m.id
                                      ? c.ink
                                      : c.ink.withValues(alpha: 0),
                                ),
                              ),
                              child: ClipOval(
                                child: Container(
                                  color: x.id == m.id ? c.action : c.surface,
                                  alignment: Alignment.bottomCenter,
                                  // Twins look alike, so they get a letter.
                                  child: s.bornWith(x).isEmpty
                                      ? Person(
                                          lookOf(x, s.now),
                                          width: 31,
                                          ink: x.id == m.id
                                              ? c.onAction
                                              : c.ink,
                                        )
                                      : Center(
                                          child: Text(
                                            _short(x, s.bornWith(x)),
                                            textScaler: TextScaler.noScaling,
                                            style: T.head.copyWith(
                                              color: x.id == m.id
                                                  ? c.onAction
                                                  : c.ink,
                                            ),
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  _Named(
                    tr('Family'),
                    IconAct(
                      Ph.usersThree,
                      tr('Family'),
                      () => context.go('/f/family'),
                      round: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (context.isWide) ...[
            const SizedBox(width: 400, child: _Ask()),
            gap(8),
          ],
          _Named(
            tr('Messages'),
            IconAct(
              Ph.chatCircle,
              tr('Messages'),
              () => context.push('/f/messages'),
              badge: s.unread,
              round: true,
            ),
          ),
          _Named(
            tr('Alerts'),
            IconAct(
              Ph.bell,
              tr('Alerts'),
              () => context.push('/f/alerts'),
              badge: s.myAlerts.where((a) => !a.read).length,
              round: true,
            ),
          ),
        ],
      ),
    );
  }
}

/// A picture button with its name under it, so nobody has to guess.
class _Named extends StatelessWidget {
  const _Named(this.name, this.child, {this.on = false});
  final String name;
  final Widget child;
  final bool on;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 60,
    child: Column(
      children: [
        child,
        ExcludeSemantics(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            textScaler: MediaQuery.textScalerOf(
              context,
            ).clamp(maxScaleFactor: 1.15),
            style: T.small.copyWith(
              fontSize: T.least,
              height: 1.2,
              fontWeight: on ? FontWeight.w600 : FontWeight.w400,
              color: context.c.ink,
            ),
          ),
        ),
      ],
    ),
  );
}

/// One letter, or two when twins share the first.
String _short(Member m, List<Member> with_) {
  final a = m.name.characters;
  // “Baby 1” and “Baby 2” differ only at the end.
  if (RegExp(r'^Baby \d$').hasMatch(m.name)) return a.last;
  return with_.any((x) => x.name.characters.first == a.first)
      ? a.take(2).toString()
      : a.first;
}

class _Scene extends StatelessWidget {
  const _Scene(this.m, this.line, this.t);
  final Member m;
  final String line;
  final Tone t;
  @override
  Widget build(BuildContext context) {
    final s = context.store, now = s.now, c = context.c;
    final w = m.isPregnant ? Pregnancy.weeksAt(m.edd!, now) : 0;
    final start = m.isChild ? m.dob : m.birthDate;
    final age = start == null ? 0 : daysBetween(start, now);
    final String over, big, small;
    final Widget art;
    final List<Dood> dood;
    VoidCallback? open;
    if (m.isPregnant) {
      final d = Pregnancy.daysAt(m.edd!, now), left = daysBetween(now, m.edd!);
      over = '${m.name} is';
      big = '$w weeks';
      small = left > 0
          ? '${d % 7 > 0 ? '${count(d % 7, 'day')} in. ' : ''}${count(left, 'day')} to go'
          : (left == 0 ? 'Due today' : '${count(-left, 'day')} past your date');
      art = Womb(w.clamp(4, 42), size: 176, count: m.babies);
      dood = const [Dood.heart, Dood.star, Dood.spark, Dood.cloud];
      open = () => context.push('/f/week/${w.clamp(4, 42)}');
    } else if (!m.isChild) {
      over = '${m.name} is healing';
      big = start == null ? m.name : 'Day $age';
      small = 'since birth. Go gently, and let people help.';
      art = Person(lookOf(m, now), width: 172);
      dood = const [Dood.flower, Dood.heart, Dood.leaf, Dood.star];
      open = () => context.push('/f/health');
    } else {
      over = '${m.name} is';
      big = start == null ? m.name : ageInWords(start, now);
      small = line;
      art = age < 120
          ? Swaddle(size: 162, count: s.bornWith(m).length + 1)
          : Person(lookOf(m, now), width: 166);
      dood = age < 700
          ? const [Dood.duck, Dood.rattle, Dood.star, Dood.cloud]
          : const [Dood.kite, Dood.balloon, Dood.star, Dood.plane];
      open = () => context.push('/f/milestones/${m.id}');
    }
    final k = MediaQuery.textScalerOf(context).scale(16) / 16;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: open,
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(minHeight: context.isWide ? 216 : 200),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _Hills(c.surface.withValues(alpha: .34)),
                ),
              ),
              // Only where there is empty ground between words and picture.
              if (context.isWide)
                Positioned.fill(
                  child: Doodles([
                    (dood[0], .62, .3),
                    (dood[3], .72, .62),
                  ], size: 44),
                ),
              Positioned(
                right: context.isWide ? 40 : (m.isPregnant ? 4 : -6),
                bottom: m.isPregnant ? 10 : 0,
                child: Opacity(opacity: k > 1.4 ? .35 : 1, child: art),
              ),
              Padding(
                padding: context.isWide
                    ? const EdgeInsets.fromLTRB(32, 32, 32, 24)
                    : const EdgeInsets.fromLTRB(gutter, 12, gutter, 20),
                child: FractionallySizedBox(
                  widthFactor: k > 1.4 ? 1 : .56,
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(over, style: T.strong.copyWith(color: c.ink)),
                      gap(2),
                      Text(
                        big,
                        style: T.display.copyWith(
                          fontSize: big.length > 9 ? 29 : 37,
                          height: 1,
                          color: c.ink,
                        ),
                      ),
                      gap(8),
                      Text(small, style: T.small.copyWith(color: c.ink)),
                      if (m.isPregnant) ...[
                        gap(16),
                        _Chip(
                          m.babies > 1
                              ? 'Expecting ${together(m.babies)}'
                              : 'Size of ${noteFor(w.clamp(4, 42)).like}',
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: context.c.surface,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(text, style: T.label.copyWith(color: context.c.ink)),
  );
}

/// Soft ground for the person in the picture to stand on.
class _Hills extends CustomPainter {
  _Hills(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size z) {
    final p = Path()
      ..moveTo(0, z.height * .9)
      ..cubicTo(
        z.width * .25,
        z.height * .7,
        z.width * .4,
        z.height * .98,
        z.width * .62,
        z.height * .84,
      )
      ..cubicTo(
        z.width * .8,
        z.height * .72,
        z.width * .92,
        z.height * .78,
        z.width,
        z.height * .7,
      )
      ..lineTo(z.width, z.height)
      ..lineTo(0, z.height)
      ..close();
    canvas.drawPath(p, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Hills o) => o.color != color;
}

class _HelpPill extends StatelessWidget {
  const _HelpPill(this.m);
  final Member m;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Tile(
      pad: 0,
      onTap: () => context.push('/f/help'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
        child: Row(
          children: [
            const Glyph(Ph.firstAid, tone: ToneName.alert, size: 46),
            gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('Get help now'),
                    style: T.strong.copyWith(color: c.ink),
                  ),
                  Text(
                    m.isPregnant
                        ? 'Baby moving less, or something feels wrong?'
                        : 'Something feels wrong?',
                    style: T.small.copyWith(color: c.soft),
                  ),
                ],
              ),
            ),
            Icon(Ph.caretRight, size: 18, color: c.faint),
          ],
        ),
      ),
    );
  }
}

// ---- To do ------------------------------------------------------------------

/// Everything that needs doing, in one list: the next step, visits, tablets.
class _ToDo extends StatelessWidget {
  const _ToDo(
    this.m, {
    required this.next,
    required this.more,
    required this.visits,
    required this.review,
  });
  final Member m;
  final PlanItem? next;
  final int more;
  final List<Booking> visits;
  final Booking? review;

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, now = s.now;
    void to(String x) => context.push(x);
    final daily =
        s.reminders
            .where(
              (r) => r.familyId == s.familyId && r.on && r.memberId == m.id,
            )
            .toList()
          ..sort((a, b) => a.minutes.compareTo(b.minutes));
    // Faces are narrower than icons; the words beside them still line up.
    Widget face(Provider p) =>
        SizedBox(width: 42, child: Center(child: ProviderFace(p, size: 42)));
    // A step months away is something to know, not something to do.
    final far = next != null && daysBetween(now, next!.from) > 30;
    final rows = <Widget>[
      if (next case final i? when !far) _Step(m, i),
      for (final b in visits)
        Item(
          lead: switch (s.provider(b.providerId)) {
            final p? => face(p),
            _ => const Glyph(Ph.calendarCheck, size: 42),
          },
          title: b.what,
          sub: [
            When.both(b.start, now),
            if (b.status == BookingStatus.requested) bookingTag(b.status).$1,
          ].where((x) => x != '').join(', '),
          go: true,
          onTap: () => to('/f/booking/${b.id}'),
        ),
      // A visit the doctor asked for, once it is near or has gone by.
      for (final r in followUps(s, m))
        if (daysBetween(now, r.again!) case final left when left <= 14)
          Item(
            lead: Glyph(Ph.hospital, tone: toneOf(m, now), size: 42),
            title: 'Follow-up: ${r.title}',
            sub: left < 0
                ? 'Was on ${When.date(r.again!)}. Tap when you have been.'
                : [
                    When.near(r.again!, now),
                    if (r.from.isNotEmpty) r.from,
                  ].join(', '),
            go: true,
            onTap: () => left <= 0
                ? visitSheet(context, m, again: r)
                : to('/f/record/${r.id}'),
          ),
      for (final r in s.referrals.where(
        (r) => r.familyId == s.familyId && !r.closed && r.memberId == m.id,
      ))
        if (s.provider(r.toId) case final p?)
          Item(
            lead: face(p),
            title: 'See ${p.name}',
            sub:
                '${kindLabel(p)}, suggested by ${s.provider(r.fromId)?.name ?? 'your doctor'}',
            go: true,
            onTap: () => to('/f/provider/${p.id}'),
          ),
      for (final r in daily) ReminderRow(r, name: false),
      if (review case final b?)
        Item(
          lead: const Glyph(Ph.star, size: 42),
          title: 'How was ${s.provider(b.providerId)?.name ?? b.what}?',
          sub: 'Your stars help other parents',
          go: true,
          onTap: () => to('/f/booking/${b.id}'),
        ),
      if (more > 0)
        Item(
          lead: const Glyph(Ph.path, size: 42),
          title: '$more more due around now',
          go: true,
          onTap: () => to('/f/journey'),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Head(
          tr('To do'),
          action: daily.isEmpty ? 'Add a reminder' : tr('Reminders'),
          onAction: () => to('/f/reminders'),
        ),
        rows.isEmpty
            ? Tile(
                pad: 12,
                child: Row(
                  children: [
                    Glyph(Ph.check, tone: toneOf(m, now), size: 42),
                    gap(12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Nothing to do right now',
                            style: T.body.copyWith(color: c.ink),
                          ),
                          if (next case final i? when far)
                            Text(
                              'Next is ${i.title}, ${window(i, now)}',
                              style: T.small.copyWith(color: c.soft),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            : Rows(rows, indent: 84),
        for (final x in s.family.members)
          if (x.id != m.id)
            if (_waiting(s, x) case final n when n > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Tile(
                  pad: 0,
                  child: Item(
                    lead: MemberFace(x, now, size: 42),
                    title: '${count(n, 'thing')} for ${x.name}',
                    go: true,
                    onTap: () =>
                        context.act.change(() => context.act.memberId = x.id),
                  ),
                ),
              ),
      ],
    );
  }
}

/// How much someone else in the family has to do now.
int _waiting(Store s, Member m) {
  final booked = {
    for (final b in s.bookings)
      if (b.memberId == m.id && b.status.isOpen) b.planItem,
  };
  final k = dayKey(s.now);
  return CarePlan.due(
        s.planFor(m),
        s.now,
      ).where((i) => !booked.contains(i.id)).length +
      followUps(s, m).where((r) => daysBetween(s.now, r.again!) <= 14).length +
      s.bookings
          .where(
            (b) =>
                b.memberId == m.id &&
                b.familyId == s.familyId &&
                b.status.isOpen &&
                !b.end.isBefore(s.now),
          )
          .length +
      s.reminders
          .where(
            (r) =>
                r.memberId == m.id &&
                r.familyId == s.familyId &&
                r.on &&
                !r.taken.contains(k),
          )
          .length;
}

/// The next step of the plan, with the one or two things to do about it.
class _Step extends StatelessWidget {
  const _Step(this.m, this.i);
  final Member m;
  final PlanItem i;
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final late = i.stateAt(s.now) == PlanState.overdue;
    void open() => openPlanItem(context, m, i);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Item(
          lead: Glyph(planIcon(i.kind), tone: toneOf(m, s.now), size: 42),
          title: i.title,
          sub: '${late ? '${tr('Overdue')}. ' : ''}${window(i, s.now)}',
          go: true,
          onTap: open,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(69, 0, 16, 8),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (i.need != null)
                Btn(
                  tr('Book'),
                  () => context.push('/f/find?need=${i.need}&plan=${i.id}'),
                  small: true,
                ),
              Btn(tr('Mark as done'), open, small: true, second: true),
            ],
          ),
        ),
      ],
    );
  }
}

// ---- Tablets and drops ------------------------------------------------------

class ReminderRow extends StatelessWidget {
  const ReminderRow(this.r, {super.key, this.trail, this.name = true});
  final Reminder r;
  final Widget? trail;

  /// Not needed on a page about one person.
  final bool name;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final k = dayKey(s.now), done = r.taken.contains(k);
    return MergeSemantics(
      child: Semantics(
        checked: done,
        child: Item(
          lead: Icon(
            done ? PhFill.checkCircle : Ph.circle,
            size: 42,
            color: done ? c.action : c.faint,
          ),
          title: r.title,
          sub:
              '${When.minutes(r.minutes)}${name ? ', ${s.family.member(r.memberId)?.name ?? ''}' : ''}',
          strike: done,
          trail: trail,
          onTap: () => context.act.change(
            () => done ? r.taken.remove(k) : r.taken.add(k),
          ),
        ),
      ),
    );
  }
}

// ---- One lesson -------------------------------------------------------------

class _GoodToKnow extends StatelessWidget {
  const _GoodToKnow(this.m);
  final Member m;
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final list = lessonsFor(s, m).take(3).toList();
    if (list.isEmpty) return const SizedBox.shrink();
    final l = list[s.now.day % list.length];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Head(
          'Good to know',
          action: 'More',
          onAction: () => context.go('/f/learn'),
        ),
        Rows([LessonRow(l)]),
      ],
    );
  }
}

/// Shown while somebody is only looking around.
class _Exploring extends StatelessWidget {
  const _Exploring();
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Tile(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'You are exploring',
            style: T.head.copyWith(color: context.c.ink),
          ),
          gap(4),
          Text(
            'These are sample people. Start with your own family whenever you like.',
            style: T.small.copyWith(color: context.c.soft),
          ),
          gap(12),
          Btn('Start with my family', () => context.push('/start/family')),
        ],
      ),
    ),
  );
}

// ---- Big buttons ------------------------------------------------------------

/// The four things this person needs most, each with how it stands.
List<Choice> _choices(BuildContext context, Store s, Member m) {
  final now = s.now;
  VoidCallback to(String x) =>
      () => context.push(x);
  List<Measure> of(String k) =>
      s.measures.where((x) => x.memberId == m.id && x.kind == k).toList()
        ..sort((a, b) => a.at.compareTo(b.at));
  Choice see(String label, String need, ToneName tone) => Choice(
    Ph.stethoscope,
    label,
    to('/f/find?need=$need'),
    sub: 'Book a visit',
    tone: tone,
  );
  if (m.isChild) {
    const tone = ToneName.child;
    final kg = of('weight');
    final vac = s.planFor(m).where((i) => i.kind == PlanKind.vaccine).toList();
    final given = vac.where((i) => i.doneOn != null).length;
    final where = kg.isEmpty || m.dob == null
        ? null
        : Growth.read('weight', m, kg.last.at, kg.last.value);
    final fall = m.dob == null ? null : Growth.fall(m.dob!, kg);
    final baby = m.dob != null && daysBetween(m.dob!, now) < 400;
    return [
      Choice(
        Ph.chartLineUp,
        tr('Growth'),
        to('/f/growth/${m.id}'),
        sub: kg.isEmpty
            ? 'Add weight'
            : fall?.short ??
                  '${kg.last.value} kg. ${where == null
                      ? ''
                      : where.alert
                      ? 'Show this to your doctor'
                      : kg.length < 2
                      ? 'In the usual range'
                      : 'Growing well'}',
        tone: fall?.alert ?? false
            ? ToneName.alert
            : (fall != null || (where?.alert ?? false) ? ToneName.plain : tone),
      ),
      Choice(
        Ph.syringe,
        tr('Vaccines'),
        to('/f/vaccines/${m.id}'),
        sub: '$given of ${vac.length} given',
        tone: tone,
      ),
      baby
          ? Choice(
              Ph.notebook,
              tr('Baby diary'),
              to('/f/diary/${m.id}'),
              sub: 'Feeds, sleep, nappies',
              tone: tone,
            )
          : Choice(
              Ph.puzzlePiece,
              tr('Milestones'),
              to('/f/milestones/${m.id}'),
              sub: 'What may come next',
              tone: tone,
            ),
      see(tr('Child doctor'), 'paediatrician', tone),
    ];
  }

  final bp = of('bp');
  final w = m.isPregnant ? Pregnancy.weeksAt(m.edd!, now) : 0;
  final high =
      bp.isNotEmpty && (bp.last.value >= 140 || (bp.last.value2 ?? 0) >= 90);
  final pressure = Choice(
    Ph.heartbeat,
    tr('Blood pressure'),
    to('/f/health'),
    sub: bp.isEmpty
        ? 'Add one'
        : '${bp.last.value.round()}/${bp.last.value2!.round()}. ${high ? 'High. Please act on this' : 'In the usual range'}',
    tone: high ? ToneName.alert : ToneName.mother,
  );
  final mood = Choice(
    Ph.smiley,
    tr('How I feel'),
    to('/f/mood'),
    sub: 'Only you see it',
    tone: ToneName.mother,
  );
  if (cyclic(m, now)) {
    final y = Cycle.of(s.measures, m, now);
    return [
      Choice(
        Ph.calendarBlank,
        tr('My periods'),
        to('/f/period'),
        sub: y.known && !y.stale
            ? 'Usually every ${count(y.length, 'day')}'
            : 'Add your last one',
        tone: ToneName.cycle,
      ),
      Choice(
        Ph.personArmsSpread,
        tr('My body today'),
        to('/f/body'),
        sub: 'Cramps, sleep, water',
        tone: ToneName.cycle,
      ),
      mood,
      see(tr('Women’s doctor'), 'women', ToneName.cycle),
      Choice(
        Ph.flower,
        tr('Infertility'),
        to('/f/fertility'),
        sub: 'When a baby takes time',
        tone: ToneName.cycle,
      ),
    ];
  }
  return [
    if (m.isPregnant && w >= 34) ...[
      Choice(
        Ph.timer,
        tr('Time my pains'),
        to('/f/contractions'),
        sub: 'Know when to go in',
        tone: ToneName.mother,
      ),
      Choice(
        Ph.babyCarriage,
        tr('My baby is here'),
        to('/f/arrived'),
        sub: 'Start your baby’s plan',
        tone: ToneName.mother,
      ),
      pressure,
    ] else if (m.isPregnant) ...[
      Choice(
        Ph.babyCarriage,
        tr('My baby this week'),
        to('/f/week/${w.clamp(4, 42)}'),
        sub: 'Week $w',
        tone: ToneName.mother,
      ),
      pressure,
      mood,
    ] else ...[
      mood,
      pressure,
      Choice(
        Ph.leaf,
        tr('Gentle exercises'),
        to('/f/breathe'),
        sub: 'Breathing, pelvic floor',
        tone: ToneName.mother,
      ),
    ],
    see(tr('Pregnancy doctor'), 'obgyn', ToneName.mother),
  ];
}

/// One box that finds anything: a page, a doctor, a lesson.
class _Ask extends StatelessWidget {
  const _Ask();
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Tile(
      pad: 0,
      onTap: () => context.push('/f/search'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Icon(Ph.magnifyingGlass, size: 22, color: c.ink),
            gap(12),
            Expanded(
              child: Text(
                tr('What do you need?'),
                style: T.body.copyWith(color: c.soft),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
