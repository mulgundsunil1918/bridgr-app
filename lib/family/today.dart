import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/content.dart';
import '../domain/models.dart';
import '../domain/pregnancy.dart';
import '../domain/store.dart';
import 'shared.dart';
import 'tracking.dart';

/// Answers one question first: what comes next for us?
class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.store, now = s.now, c = context.c;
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
    final toReview = s.bookings
        .where(
          (b) =>
              b.familyId == s.familyId &&
              b.status == BookingStatus.completed &&
              now.difference(b.start).inDays < 14 &&
              s.reviewFor(b.id) == null,
        )
        .toList();
    final refs = s.referrals
        .where((r) => r.familyId == s.familyId && !r.closed)
        .toList();
    final stage = CarePlan.stageOf(m, now);

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _Hero(m, stage, plan),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1040),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: Columns(
                  left: [
                    CardCopy(m),
                    if (next != null) _Next(m, next, more: due.length - 1),
                    if (upcoming.isNotEmpty)
                      Section(
                        tr('Coming up'),
                        action: 'All bookings',
                        onAction: () => context.push('/f/bookings'),
                        children: [
                          Rows([
                            for (final b in upcoming.take(3)) BookingRow(b),
                          ], indent: 84),
                        ],
                      ),
                    if (refs.isNotEmpty)
                      Section(
                        'Suggested by your doctor',
                        children: [
                          for (final r in refs)
                            if (s.provider(r.toId) case final p?)
                              Item(
                                lead: ArchPortrait(
                                  name: p.name,
                                  tone: c.tone(needOf(p.specialty).tone),
                                  size: 54,
                                ),
                                title: p.name,
                                sub:
                                    '${needOf(p.specialty).label}. ${r.reason}',
                                note: 'From ${s.provider(r.fromId)?.name}',
                                go: true,
                                onTap: () =>
                                    context.push('/f/provider/${p.id}'),
                              ),
                        ],
                      ),
                    if (toReview.isNotEmpty)
                      Section(
                        'How was it?',
                        children: [
                          for (final b in toReview.take(1))
                            Item(
                              lead: const Glyph(Ph.star, tone: ToneName.amber),
                              title: b.what,
                              sub:
                                  'Tell other parents about ${s.provider(b.providerId)?.name}',
                              go: true,
                              onTap: () => context.push('/f/booking/${b.id}'),
                            ),
                        ],
                      ),
                    _Reminders(m),
                  ],
                  right: [
                    if (m.isPregnant)
                      _Week(m)
                    else if (m.isChild && m.dob != null)
                      _Ahead(m),
                    _Tools(m, stage),
                    _Reads(stage),
                    _Worth(stage),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero(this.m, this.stage, this.plan);
  final Member m;
  final Stage stage;
  final List<PlanItem> plan;

  @override
  Widget build(BuildContext context) {
    final s = context.store, now = s.now, c = context.c;
    final t = c.tone(stageTone(stage));
    String big, small;
    double progress;
    var notches = <double>[];
    if (m.isPregnant) {
      final d = Pregnancy.daysAt(m.edd!, now);
      final left = daysBetween(now, m.edd!);
      final w = d ~/ 7, r = d % 7;
      big = '$w weeks';
      small = left > 0
          ? '${r > 0 ? '${count(r, 'day')} in. ' : ''}${count(left, 'day')} to go'
          : (left == 0 ? 'Due today' : '${count(-left, 'day')} past your date');
      progress = d / 280;
      notches = [
        for (final i in plan)
          if (i.kind == PlanKind.scan || i.kind == PlanKind.visit)
            (280 - daysBetween(i.from, m.edd!)) / 280,
      ];
    } else {
      final start = m.isChild ? m.dob : m.birthDate;
      big = start == null
          ? m.name
          : (m.isChild
                ? ageInWords(start, now)
                : '${count(daysBetween(start, now), 'day')} since birth');
      final open = plan
          .where((i) => i.doneOn == null && !i.to.isBefore(day(now)))
          .toList();
      final n = open.firstOrNull;
      final age = start == null ? 0 : daysBetween(start, now);
      // How far through this part: the newborn month, the six weeks of
      // recovery, or this year of life.
      progress = m.isChild
          ? (age <= 28 ? age / 28 : (age % 365.25) / 365.25)
          : (age / 42).clamp(0, 1);
      final wait = n == null ? 0 : daysBetween(now, n.from);
      small = n == null
          ? 'All caught up'
          : (wait > 0
                ? '${n.title} in ${wait > 60 ? '${wait ~/ 30} months' : count(wait, 'day')}'
                : '${n.title}: due now');
    }
    final unread = s.unread, alerts = s.myAlerts.where((a) => !a.read).length;
    return ColoredBox(
      color: t.tint,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(gutter, 8, 8, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final x in s.family.members)
                                _Name(
                                  x.name,
                                  x.id == m.id,
                                  t,
                                  () => context.act.change(
                                    () => context.act.memberId = x.id,
                                  ),
                                ),
                              IconAct(
                                Ph.plus,
                                'Add someone',
                                () => context.push('/f/add'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      IconAct(
                        Ph.chatCircle,
                        tr('Messages'),
                        () => context.push('/f/messages'),
                        badge: unread,
                      ),
                      IconAct(
                        Ph.bell,
                        'Alerts',
                        () => context.push('/f/alerts'),
                        badge: alerts,
                      ),
                    ],
                  ),
                ),
                gap(10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SpanHero(
                    maxWidth: context.isWide ? 460 : 400,
                    progress: progress,
                    tone: t,
                    notches: notches,
                    child: Column(
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            big,
                            style: T.display.copyWith(color: c.ink),
                          ),
                        ),
                        gap(4),
                        Text(
                          small,
                          textAlign: TextAlign.center,
                          style: T.body.copyWith(
                            height: 1.25,
                            color: t.deep,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        gap(12),
                      ],
                    ),
                  ),
                ),
                // The deck of the bridge doubles as the way to urgent help.
                Material(
                  color: c.night,
                  child: InkWell(
                    onTap: () => context.push('/f/help'),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: gutter,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          Icon(Ph.firstAid, size: 22, color: c.coral),
                          gap(12),
                          Expanded(
                            child: Text(
                              m.isPregnant
                                  ? 'Baby moving less, or something feels wrong?'
                                  : 'Something feels wrong?',
                              style: T.small.copyWith(color: c.onNight),
                            ),
                          ),
                          gap(8),
                          Text(
                            tr('Get help now'),
                            style: T.label.copyWith(
                              fontSize: 15,
                              color: c.onNight,
                            ),
                          ),
                          gap(4),
                          Icon(Ph.caretRight, size: 16, color: c.onNight),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Name extends StatelessWidget {
  const _Name(this.name, this.on, this.t, this.onTap);
  final String name;
  final bool on;
  final Tone t;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    selected: on,
    button: true,
    child: InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        margin: const EdgeInsets.only(right: 18),
        alignment: Alignment.center,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                width: 3,
                color: on ? context.c.ink : Colors.transparent,
              ),
            ),
          ),
          child: Text(
            name,
            style: T.head.copyWith(color: on ? context.c.ink : t.deep),
          ),
        ),
      ),
    ),
  );
}

class _Next extends StatelessWidget {
  const _Next(this.m, this.i, {required this.more});
  final Member m;
  final PlanItem i;
  final int more;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final late = i.stateAt(s.now) == PlanState.overdue;
    return Pad(
      top: 26,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            late ? tr('Overdue') : tr('Next'),
            style: T.label.copyWith(
              fontSize: 15,
              color: late ? c.coralDeep : c.tealDeep,
            ),
          ),
          gap(4),
          Text(i.title, style: T.title.copyWith(color: c.ink)),
          gap(6),
          Text(i.why, style: T.body.copyWith(color: c.soft)),
          gap(10),
          Row(
            children: [
              Icon(Ph.calendarBlank, size: 20, color: c.ink),
              gap(8),
              Expanded(
                child: Text(
                  window(i, s.now),
                  style: T.small.copyWith(
                    fontWeight: FontWeight.w600,
                    color: c.ink,
                  ),
                ),
              ),
            ],
          ),
          gap(18),
          Row(
            children: [
              if (i.need != null) ...[
                Expanded(
                  child: Btn(
                    tr('Book'),
                    () => context.push('/f/find?need=${i.need}&plan=${i.id}'),
                  ),
                ),
                gap(10),
              ],
              Expanded(
                child: Btn(
                  i.need == null ? 'See details' : tr('Mark as done'),
                  () => openPlanItem(context, m, i),
                  second: true,
                ),
              ),
            ],
          ),
          if (more > 0)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Transform.translate(
                offset: const Offset(-8, 0),
                child: Quiet(
                  '$more more due around now',
                  () => context.go('/f/journey'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Week extends StatelessWidget {
  const _Week(this.m);
  final Member m;
  @override
  Widget build(BuildContext context) {
    final w = Pregnancy.weeksAt(m.edd!, context.store.now).clamp(4, 42);
    final n = noteFor(w);
    final size = fetalSize[w.clamp(8, 40)];
    final c = context.c;
    return Section(
      'Your baby this week',
      top: 28,
      children: [
        Panel(
          tone: ToneName.teal,
          onTap: () => context.push('/f/week/$w'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'About the size of ${n.like}',
                style: T.head.copyWith(color: c.tealDeep),
              ),
              if (w >= 8)
                Text(
                  'Around ${size!.$1} cm and ${size.$2} g',
                  style: T.small.copyWith(color: c.tealDeep),
                ),
              gap(10),
              Text(n.baby, style: T.body.copyWith(color: c.ink)),
              gap(6),
              Text(n.you, style: T.body.copyWith(color: c.ink)),
              gap(10),
              Text(
                'See every week',
                style: T.label.copyWith(fontSize: 15, color: c.tealDeep),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Ahead extends StatelessWidget {
  const _Ahead(this.m);
  final Member m;
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final mo = daysBetween(m.dob!, s.now) / 30.4375;
    final group = milestones.where((x) => x.month >= mo).firstOrNull?.month;
    if (group == null) return const SizedBox.shrink();
    return Section(
      'What ${m.name} may do next',
      action: 'All',
      onAction: () => context.push('/f/milestones/${m.id}'),
      top: 28,
      children: [
        Panel(
          tone: ToneName.amber,
          onTap: () => context.push('/f/milestones/${m.id}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'By ${group < 24 ? '$group months' : '${group ~/ 12} years'}',
                style: T.label.copyWith(color: context.c.amberDeep),
              ),
              gap(4),
              for (final x in milestones.where((x) => x.month == group))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Text(
                    x.text,
                    style: T.body.copyWith(color: context.c.ink),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Tools extends StatelessWidget {
  const _Tools(this.m, this.stage);
  final Member m;
  final Stage stage;
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final w = m.isPregnant ? Pregnancy.weeksAt(m.edd!, s.now) : 0;
    final tools = <(IconData, ToneName, String, String, String)>[
      if (m.isChild) ...[
        if (stage == Stage.newborn ||
            (m.dob != null && daysBetween(m.dob!, s.now) < 400))
          (
            Ph.notebook,
            ToneName.amber,
            tr('Baby diary'),
            'Feeds, sleep and nappies',
            '/f/diary/${m.id}',
          ),
        (
          Ph.syringe,
          ToneName.teal,
          tr('Vaccines'),
          'Given and still to come',
          '/f/vaccines/${m.id}',
        ),
        (
          Ph.ruler,
          ToneName.blue,
          tr('Growth'),
          'Weight, height and head size',
          '/f/growth/${m.id}',
        ),
        (
          Ph.puzzlePiece,
          ToneName.amber,
          tr('Milestones'),
          'Moving, talking, playing',
          '/f/milestones/${m.id}',
        ),
      ] else ...[
        if (w >= 34)
          (
            Ph.timer,
            ToneName.coral,
            'Contraction timer',
            'Know when to go in',
            '/f/contractions',
          ),
        (
          Ph.heartbeat,
          ToneName.coral,
          tr('Your health'),
          'Weight and blood pressure',
          '/f/health',
        ),
        (
          Ph.smiley,
          ToneName.teal,
          'How are you feeling?',
          'Two short questions',
          '/f/mood',
        ),
        if (m.isPregnant && w >= 34)
          (
            Ph.babyCarriage,
            ToneName.amber,
            'My baby is here',
            'Start your baby’s plan',
            '/f/arrived',
          ),
      ],
      (
        Ph.folderOpen,
        ToneName.blue,
        tr('Records'),
        'Scans, reports, prescriptions',
        '/f/records',
      ),
    ];
    return Section(
      'For ${m.name}',
      children: [
        Rows([
          for (final (icon, tone, title, sub, to) in tools)
            Item(
              lead: Glyph(icon, tone: tone),
              title: title,
              sub: sub,
              go: true,
              onTap: () => context.push(to),
            ),
        ], indent: 78),
      ],
    );
  }
}

class _Reminders extends StatelessWidget {
  const _Reminders(this.m);
  final Member m;
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final list =
        s.reminders.where((r) => r.familyId == s.familyId && r.on).toList()
          ..sort((a, b) => a.minutes.compareTo(b.minutes));
    return Section(
      tr('Reminders'),
      action: list.isEmpty ? 'Add' : 'Edit',
      onAction: () => context.push('/f/reminders'),
      children: [
        if (list.isEmpty)
          Pad(
            child: Text(
              'Set one for tablets, drops or anything daily.',
              style: T.body.copyWith(color: context.c.soft),
            ),
          )
        else
          Rows([for (final r in list) ReminderRow(r)], indent: 64),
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

class _Reads extends StatelessWidget {
  const _Reads(this.stage);
  final Stage stage;
  @override
  Widget build(BuildContext context) {
    final list = articles.where((a) => a.stage == stage.name).take(3).toList();
    return Section(
      'Good to know',
      action: tr('Learn'),
      onAction: () => context.push('/f/learn'),
      children: [
        Rows([
          for (final a in list)
            Item(
              title: a.title,
              sub: '${a.minutes} min read',
              go: true,
              onTap: () => context.push('/f/learn/${a.id}'),
            ),
        ]),
      ],
    );
  }
}

class _Worth extends StatelessWidget {
  const _Worth(this.stage);
  final Stage stage;
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final list =
        s.products
            .where(
              (p) => p.listed && p.stock > 0 && p.stages.contains(stage.name),
            )
            .toList()
          ..sort((a, b) => b.shelf.index.compareTo(a.shelf.index));
    if (list.isEmpty) return const SizedBox.shrink();
    return Section(
      'Useful at this stage',
      action: tr('Shop'),
      onAction: () => context.go('/f/shop'),
      children: [gap(6), ProductGrid(list.take(2).toList())],
    );
  }
}
