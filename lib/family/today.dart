import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../app/welcome.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/content.dart';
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
import 'learn.dart';
import 'people.dart';
import 'guard.dart';
import 'shared.dart';
import 'tracking.dart';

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
                  b.status.isOpen &&
                  !b.end.isBefore(now),
            )
            .toList()
          ..sort((a, b) => a.start.compareTo(b.start));
    final review = s.bookings
        .where(
          (b) =>
              b.familyId == s.familyId &&
              b.status == BookingStatus.completed &&
              now.difference(b.start).inDays < 14 &&
              s.reviewFor(b.id) == null,
        )
        .firstOrNull;
    final cards = <Widget>[
      if (next != null) _NextCard(m, next, more: due.length - 1),
      for (final b in upcoming.take(3)) _VisitCard(b),
      for (final r in s.referrals.where(
        (r) => r.familyId == s.familyId && !r.closed,
      ))
        if (s.provider(r.toId) case final p?) _ReferralCard(r, p),
      if (review != null) _ReviewCard(review),
    ];

    final late = next != null && next.stateAt(now) == PlanState.overdue;
    final ahead = [
      if (cards.isNotEmpty) ...[_Head('Next for ${m.name}'), Deck(cards)],
    ];

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.only(
          bottom: 24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          _Hero(m, plan),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1040),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  gap(14),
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
                  _HelpPill(m),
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
                  if (!s.grieving(m)) RoadCard(m),
                  if (m.isChild || m.isPregnant) MemoryCard(m),
                  // Something overdue comes before everything else.
                  if (late) ...ahead,
                  _Head(tr('At a glance')),
                  Bento(_cells(context, s, m).take(4).toList()),
                  if (!late) ...ahead,
                  _Daily(m),
                  _Everyone(m),
                  _GoodToKnow(m),
                  if (!s.live && isSample(s.familyId)) const _Exploring(),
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
    padding: const EdgeInsets.fromLTRB(gutter, 14, 12, 4),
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

class _Hero extends StatelessWidget {
  const _Hero(this.m, this.plan);
  final Member m;
  final List<PlanItem> plan;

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
                constraints: const BoxConstraints(maxWidth: 1040),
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
                              : _Scene(m, plan, t),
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
      padding: const EdgeInsets.fromLTRB(12, 4, 10, 0),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final x in s.family.members)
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
                            width: 44,
                            height: 44,
                            margin: const EdgeInsets.only(right: 6),
                            padding: const EdgeInsets.all(3),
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
                                        ink: x.id == m.id ? c.onAction : c.ink,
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
                  IconAct(
                    Ph.usersThree,
                    tr('Family'),
                    () => context.go('/f/family'),
                    round: true,
                  ),
                ],
              ),
            ),
          ),
          gap(6),
          IconAct(
            Ph.chatCircle,
            tr('Messages'),
            () => context.push('/f/messages'),
            badge: s.unread,
            round: true,
          ),
          gap(6),
          IconAct(
            Ph.bell,
            'Alerts',
            () => context.push('/f/alerts'),
            badge: s.myAlerts.where((a) => !a.read).length,
            round: true,
          ),
        ],
      ),
    );
  }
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
  const _Scene(this.m, this.plan, this.t);
  final Member m;
  final List<PlanItem> plan;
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
      final n = plan
          .where((i) => i.isOpen && !i.to.isBefore(day(now)))
          .firstOrNull;
      final wait = n == null ? 0 : daysBetween(now, n.from);
      small = n == null
          ? 'All caught up'
          : (wait > 0
                ? '${n.title} in ${wait > 60 ? '${wait ~/ 30} months' : count(wait, 'day')}'
                : '${n.title}: due now');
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
          constraints: const BoxConstraints(minHeight: 200),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _Hills(c.surface.withValues(alpha: .34)),
                ),
              ),
              Positioned.fill(
                child: Doodles([
                  (dood[0], .42, .93),
                  (dood[3], .52, .06),
                ], size: 40),
              ),
              Positioned(
                right: m.isPregnant ? 4 : -6,
                bottom: m.isPregnant ? 10 : 0,
                child: Opacity(opacity: k > 1.4 ? .35 : 1, child: art),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(gutter, 12, gutter, 20),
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
                      gap(10),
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
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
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

// ---- The deck ---------------------------------------------------------------

class _Card extends StatelessWidget {
  const _Card({
    required this.tone,
    required this.over,
    required this.title,
    required this.text,
    required this.foot,
    this.face,
    this.onTap,
    this.doodle,
  });
  final ToneName tone;
  final String over, title, text;
  final Widget foot;
  final Widget? face;
  final VoidCallback? onTap;
  final Dood? doodle;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Tile(
      margin: EdgeInsets.zero,
      color: c.tone(tone).bold,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(over, style: T.label.copyWith(color: c.ink)),
                    gap(4),
                    Text(
                      title,
                      style: T.head.copyWith(fontSize: 19, color: c.ink),
                    ),
                  ],
                ),
              ),
              if (face != null) ...[gap(10), face!],
              if (doodle != null) ...[
                gap(10),
                Doodle(doodle!, size: 42, turn: .1),
              ],
            ],
          ),
          gap(6),
          Text(text, style: T.small.copyWith(color: c.ink)),
          const Spacer(),
          gap(14),
          foot,
        ],
      ),
    );
  }
}

class _NextCard extends StatelessWidget {
  const _NextCard(this.m, this.i, {required this.more});
  final Member m;
  final PlanItem i;
  final int more;
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final late = i.stateAt(s.now) == PlanState.overdue;
    return _Card(
      tone: toneOf(m, s.now),
      over: '${late ? tr('Overdue') : tr('Next')}. ${window(i, s.now)}',
      title: i.title,
      text: more > 0 ? '${i.why}\n$more more due around now.' : i.why,
      doodle: switch (i.kind) {
        PlanKind.scan => Dood.spiral,
        PlanKind.vaccine => Dood.drops,
        PlanKind.prepare => Dood.star,
        PlanKind.test => Dood.drops,
        _ => Dood.heart,
      },
      onTap: () => openPlanItem(context, m, i),
      foot: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (i.need != null)
            Btn(
              tr('Book'),
              () => context.push('/f/find?need=${i.need}&plan=${i.id}'),
              small: true,
            ),
          Btn(
            i.need == null ? 'See details' : tr('Mark as done'),
            () => openPlanItem(context, m, i),
            small: true,
            second: true,
          ),
        ],
      ),
    );
  }
}

class _VisitCard extends StatelessWidget {
  const _VisitCard(this.b);
  final Booking b;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final p = s.provider(b.providerId);
    return _Card(
      tone: ToneName.care,
      over: When.both(b.start, s.now),
      title: b.what,
      text:
          '${p?.name ?? ''}\nFor ${s.family.member(b.memberId)?.name ?? ''}, ${b.mode.label.toLowerCase()}',
      face: p == null ? null : ProviderFace(p, size: 70),
      onTap: () => context.push('/f/booking/${b.id}'),
      foot: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: c.surface.withValues(alpha: .75),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          bookingTag(b.status).$1,
          style: T.label.copyWith(color: c.ink),
        ),
      ),
    );
  }
}

class _ReferralCard extends StatelessWidget {
  const _ReferralCard(this.r, this.p);
  final Referral r;
  final Provider p;
  @override
  Widget build(BuildContext context) => _Card(
    tone: ToneName.care,
    over:
        'Suggested by ${context.store.provider(r.fromId)?.name ?? 'your doctor'}',
    title: p.name,
    text: '${needOf(p.specialty).label}. ${r.reason}',
    face: ProviderFace(p, size: 70),
    onTap: () => context.push('/f/provider/${p.id}'),
    foot: Btn(
      'See details',
      () => context.push('/f/provider/${p.id}'),
      small: true,
    ),
  );
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard(this.b);
  final Booking b;
  @override
  Widget build(BuildContext context) => _Card(
    tone: ToneName.plain,
    over: 'How was it?',
    title: b.what,
    text:
        'Tell other parents about ${context.store.provider(b.providerId)?.name}.',
    doodle: Dood.star,
    onTap: () => context.push('/f/booking/${b.id}'),
    foot: const Stars(0, size: 26),
  );
}

// ---- Tablets and drops ------------------------------------------------------

class _Daily extends StatelessWidget {
  const _Daily(this.m);
  final Member m;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final list =
        s.reminders.where((r) => r.familyId == s.familyId && r.on).toList()
          ..sort((a, b) => a.minutes.compareTo(b.minutes));
    final k = dayKey(s.now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Head(
          tr('Reminders'),
          action: list.isEmpty ? 'Add' : 'Edit',
          onAction: () => context.push('/f/reminders'),
        ),
        if (list.isEmpty)
          Pad(
            child: Text(
              'Set one for tablets, drops or anything daily.',
              style: T.small.copyWith(color: c.soft),
            ),
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                for (final r in list)
                  Builder(
                    builder: (_) {
                      final done = r.taken.contains(k);
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: MergeSemantics(
                          child: Semantics(
                            enabled: true,
                            checked: done,
                            child: Material(
                              color: done ? c.plain.bold : c.surface,
                              borderRadius: BorderRadius.circular(26),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () => context.act.change(
                                  () =>
                                      done ? r.taken.remove(k) : r.taken.add(k),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    9,
                                    9,
                                    20,
                                    9,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 42,
                                        height: 42,
                                        decoration: BoxDecoration(
                                          color: done ? c.ink : c.band,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          done ? Ph.check : Ph.pill,
                                          size: 21,
                                          color: done ? c.surface : c.ink,
                                        ),
                                      ),
                                      gap(11),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            r.title,
                                            style: T.strong.copyWith(
                                              fontSize: 14,
                                              color: c.ink,
                                            ),
                                          ),
                                          Text(
                                            '${When.minutes(r.minutes)}, ${s.family.member(r.memberId)?.name ?? ''}',
                                            style: T.small.copyWith(
                                              color: done ? c.ink : c.soft,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class ReminderRow extends StatelessWidget {
  const ReminderRow(this.r, {super.key, this.trail});
  final Reminder r;
  final Widget? trail;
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
            size: 30,
            color: done ? c.action : c.faint,
          ),
          title: r.title,
          sub:
              '${When.minutes(r.minutes)}, ${s.family.member(r.memberId)?.name ?? ''}',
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

// ---- One lesson, one saying ---

class _GoodToKnow extends StatelessWidget {
  const _GoodToKnow(this.m);
  final Member m;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final list = lessonsFor(s, m).take(3).toList();
    final odd = mythsFor(s, m);
    if (list.isEmpty) return const SizedBox.shrink();
    final l = list[s.now.day % list.length];
    final x = odd.isEmpty ? null : odd[s.now.day % odd.length];
    final big = Tile(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      pad: 0,
      onTap: () => context.push('/f/learn/${l.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PhotoArt(l.id, height: 178, stage: l.stage),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.title, style: T.head.copyWith(color: c.ink)),
                gap(3),
                Text(
                  '${l.minutes} min read',
                  style: T.small.copyWith(color: c.soft),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Head(
          'Good to know',
          action: 'More',
          onAction: () => context.go('/f/learn'),
        ),
        Columns(
          at: 760,
          left: [big],
          right: [if (x != null) MythCard(x, key: ValueKey(x.id))],
        ),
      ],
    );
  }
}

/// Shown while somebody is only looking around.
class _Exploring extends StatelessWidget {
  const _Exploring();
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
    child: Tile(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'You are exploring',
            style: T.head.copyWith(color: context.c.ink),
          ),
          gap(3),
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

// ---- Everyone else ----------------------------------------------------------

/// The rest of the family, each with the next thing due.
class _Everyone extends StatelessWidget {
  const _Everyone(this.m);
  final Member m;
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final rest = s.family.members.where((x) => x.id != m.id).toList();
    if (rest.isEmpty) return const SizedBox.shrink();
    String line(Member x) {
      final n = s
          .planFor(x)
          .where((i) => i.isOpen && !i.to.isBefore(day(s.now)))
          .firstOrNull;
      final wait = n == null ? 0 : daysBetween(s.now, n.from);
      return [
        FamilyPage.about(x, s),
        if (n != null)
          '${n.title} ${wait <= 0 ? 'due now' : 'from ${When.date(n.from)}'}',
      ].where((t) => t.isNotEmpty).join('. ');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Head(
          'Everyone else',
          action: 'Profiles',
          onAction: () => context.push('/f/profiles'),
        ),
        Rows([
          for (final x in rest)
            Item(
              lead: MemberFace(x, s.now, size: 52),
              title: x.name,
              sub: line(x),
              go: true,
              onTap: () =>
                  context.act.change(() => context.act.memberId = x.id),
            ),
        ], indent: 78),
      ],
    );
  }
}

// ---- Living cards -----------------------------------------------------------

List<Widget> _cells(BuildContext context, Store s, Member m) {
  final now = s.now, c = context.c;
  void to(String x) => context.push(x);
  List<Measure> of(String k) =>
      s.measures.where((x) => x.memberId == m.id && x.kind == k).toList()
        ..sort((a, b) => a.at.compareTo(b.at));
  List<double> tail(List<Measure> v, [double Function(Measure)? f]) => [
    for (final x in v.skip(v.length > 8 ? v.length - 8 : 0))
      f?.call(x) ?? x.value,
  ];
  if (m.isChild) {
    final kg = of('weight');
    final vac = s.planFor(m).where((i) => i.kind == PlanKind.vaccine).toList();
    final given = vac.where((i) => i.doneOn != null).length;
    final mo = m.dob == null ? 0.0 : Growth.ageOf(m, now);
    final step = milestones
        .where((x) => x.month >= mo && !s.reached.contains('${m.id}/${x.id}'))
        .firstOrNull;
    final feed =
        s.diary
            .where(
              (e) =>
                  e.memberId == m.id &&
                  (e.kind == DiaryKind.feed || e.kind == DiaryKind.sleep),
            )
            .toList()
          ..sort((a, b) => b.start.compareTo(a.start));
    final where = kg.isEmpty || m.dob == null
        ? null
        : Growth.read('weight', m, kg.last.at, kg.last.value);
    final fall = m.dob == null ? null : Growth.fall(m.dob!, kg);
    return [
      Cell(
        tr('Growth'),
        icon: Ph.ruler,
        value: kg.isEmpty ? 'Add weight' : '${kg.last.value} kg',
        sub: fall != null
            ? fall.short
            : where == null
            ? 'See how your child is growing'
            : where.alert
            ? 'Show this to your doctor'
            : kg.length < 2
            ? 'In the usual range'
            : 'Growing well',
        onTap: () => to('/f/growth/${m.id}'),
        child: kg.length < 2 ? null : Spark(tail(kg), tone: ToneName.child),
      ),
      Cell(
        tr('Vaccines'),
        icon: Ph.syringe,
        tone: ToneName.child,
        onTap: () => to('/f/vaccines/${m.id}'),
        child: Center(
          child: Ring(
            vac.isEmpty ? 0 : given / vac.length,
            size: 92,
            tone: ToneName.child,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$given',
                  textScaler: TextScaler.noScaling,
                  style: T.title.copyWith(height: 1, color: c.ink),
                ),
                Text(
                  'of ${vac.length}',
                  textScaler: TextScaler.noScaling,
                  style: T.small.copyWith(fontSize: 12, color: c.ink),
                ),
              ],
            ),
          ),
        ),
      ),
      if (m.dob != null && daysBetween(m.dob!, now) < 400)
        Cell(
          tr('Baby diary'),
          icon: Ph.notebook,
          tone: ToneName.child,
          value: feed.isEmpty ? 'Start today' : When.ago(feed.first.start, now),
          sub: feed.isEmpty
              ? 'Feeds, sleep and nappies'
              : (feed.first.kind == DiaryKind.feed
                    ? 'Last feed'
                    : 'Last sleep'),
          doodle: Dood.duck,
          onTap: () => to('/f/diary/${m.id}'),
        ),
      if (step != null)
        Cell(
          'What may come next',
          icon: Ph.puzzlePiece,
          tone: ToneName.child,
          value: step.text,
          sub:
              'Often by ${step.month < 24 ? '${step.month} months' : '${step.month ~/ 12} years'}',
          doodle: Dood.blocks,
          onTap: () => to('/f/milestones/${m.id}'),
        ),
    ];
  }

  final bp = of('bp'), kg = of('mumWeight');
  final w = m.isPregnant ? Pregnancy.weeksAt(m.edd!, now) : 0;
  final size = fetalSize[w];
  final high =
      bp.isNotEmpty && (bp.last.value >= 140 || (bp.last.value2 ?? 0) >= 90);
  final mood = Cell(
    'How are you feeling?',
    icon: Ph.smiley,
    tone: ToneName.mother,
    sub: 'Two questions. Doctors never see it',
    doodle: Dood.sun,
    onTap: () => to('/f/mood'),
  );
  final pressure = Cell(
    'Blood pressure',
    icon: Ph.heartbeat,
    value: bp.isEmpty
        ? 'Add one'
        : '${bp.last.value.round()}/${bp.last.value2!.round()}',
    sub: bp.isEmpty
        ? 'From home or the clinic'
        : (high ? 'High. Please act on this' : 'In the usual range'),
    tone: high ? ToneName.alert : null,
    onTap: () => to('/f/health'),
    child: bp.length < 2
        ? null
        : Spark(
            tail(bp),
            low: tail(bp, (x) => x.value2!),
            tone: ToneName.mother,
          ),
  );
  final weight = Cell(
    'Weight',
    icon: Ph.scales,
    value: kg.isEmpty ? 'Add one' : '${kg.last.value} kg',
    sub: kg.length < 2
        ? 'Weigh once a month'
        : '${(kg.last.value - kg.first.value).toStringAsFixed(1)} kg since ${When.date(kg.first.at)}',
    onTap: () => to('/f/health'),
    child: kg.length < 2 ? null : Spark(tail(kg), tone: ToneName.mother),
  );

  if (cyclic(m, now)) {
    final y = Cycle.of(s.measures, m, now);
    return [
      if (y.known && !y.stale) ...[
        Cell(
          'Fertile days',
          icon: Ph.leaf,
          tone: ToneName.cycle,
          value: y.late > 0
              ? 'Not known'
              : '${When.date(y.fertileNext.$1)} to ${When.date(y.fertileNext.$2)}',
          sub: 'When pregnancy is most likely',
          doodle: Dood.leaf,
          onTap: () => to('/f/period'),
        ),
        Cell(
          'Your usual cycle',
          icon: Ph.arrowClockwise,
          value: count(y.length, 'day'),
          sub: y.guess
              ? 'Gets better as you add periods'
              : 'From your last ${count(y.lengths.length, 'cycle')}',
          onTap: () => to('/f/period'),
        ),
      ],
      Cell(
        'Women’s doctor',
        icon: Ph.stethoscope,
        tone: ToneName.cycle,
        sub: 'Periods, pain, planning, or anything you want to ask',
        doodle: Dood.heart,
        onTap: () => to('/f/find?need=women'),
      ),
      mood,
    ];
  }
  return [
    if (w >= 34)
      Cell(
        'Contraction timer',
        icon: Ph.timer,
        tone: ToneName.mother,
        sub: 'Know when to go in',
        doodle: Dood.drops,
        onTap: () => to('/f/contractions'),
      ),
    if (w >= 34)
      Cell(
        'My baby is here',
        icon: Ph.babyCarriage,
        tone: ToneName.mother,
        sub: 'Start your baby’s plan',
        doodle: Dood.feet,
        onTap: () => to('/f/arrived'),
      ),
    if (m.isPregnant)
      Cell(
        'Your baby this week',
        icon: Ph.heart,
        tone: ToneName.mother,
        value: size == null ? null : '${size.$1} cm',
        sub: noteFor(w.clamp(4, 42)).baby,
        onTap: () => to('/f/week/${w.clamp(4, 42)}'),
      )
    else
      mood,
    pressure,
    weight,
    if (m.isPregnant) mood,
    if (!m.isPregnant)
      Cell(
        'Period tracker',
        icon: Ph.calendarBlank,
        tone: ToneName.cycle,
        sub: 'For when your periods come back',
        doodle: Dood.flower,
        onTap: () => to('/f/period'),
      ),
  ];
}
