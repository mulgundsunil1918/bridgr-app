import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/content.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import '../family/guard.dart';
import '../family/shared.dart';
import 'dayline.dart';
import 'sales.dart';

export 'dayline.dart';

/// Whose bookings this workspace covers: a clinic sees its whole team.
Set<String> desk(Store s) => s.me.kind == ProviderKind.clinic
    ? {
        for (final p in s.providers)
          if (p.clinicId == s.me.id) p.id,
        s.me.id,
      }
    : {s.me.id};

class WorkdayPage extends StatelessWidget {
  const WorkdayPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.store, me = s.me;
    if (me.kind == ProviderKind.shop) return const SellerHome();
    final ids = desk(s);
    final mine = s.bookings.where((b) => ids.contains(b.providerId)).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    final today = mine
        .where(
          (b) =>
              daysBetween(s.now, b.start) == 0 &&
              b.status != BookingStatus.requested &&
              b.status != BookingStatus.cancelled &&
              b.status != BookingStatus.declined,
        )
        .toList();
    final asks = mine
        .where(
          (b) =>
              b.status == BookingStatus.requested && !b.start.isBefore(s.now),
        )
        .toList();
    final loose = mine
        .where(
          (b) =>
              daysBetween(b.start, s.now) > 0 &&
                  (b.status == BookingStatus.confirmed ||
                      b.status == BookingStatus.started) ||
              // Its time is over today, and nobody closed it.
              daysBetween(b.start, s.now) == 0 &&
                  b.status == BookingStatus.confirmed &&
                  !b.end.isAfter(s.now),
        )
        .toList();
    final left = loose.where((b) => daysBetween(b.start, s.now) == 0).toList();
    final next =
        today.where((b) => b.status == BookingStatus.started).firstOrNull ??
        today
            .where(
              (b) =>
                  b.status == BookingStatus.confirmed && b.end.isAfter(s.now),
            )
            .firstOrNull;
    final done = today.where((b) => b.status == BookingStatus.completed).length;
    final clinic = me.kind == ProviderKind.clinic;
    final lab = me.kind == ProviderKind.lab;
    final earned = today
        .where((b) => b.status == BookingStatus.completed)
        .fold(0, (a, b) => a + b.net);
    final open = mine.where((b) => b.status == BookingStatus.confirmed);
    final tomorrow = open
        .where((b) => daysBetween(s.now, b.start) == 1)
        .toList();
    final coming = open.where((b) => daysBetween(s.now, b.start) > 0).toList();
    final tone = needOf(me.specialty).tone;
    final hour = s.now.hour;
    final stars = s.rating(me.id), said = s.reviewsOf(me.id).length;
    return Screen(
      back: false,
      width: deskWidth,
      tone: tone,
      title: hour < 12
          ? 'Good morning'
          : (hour < 17 ? 'Good afternoon' : 'Good evening'),
      lead: '${When.full(s.now)}, ${me.name}',
      actions: [
        IconAct(
          Ph.chatCircle,
          tr('Messages'),
          () => context.push('/p/messages'),
          badge: s.unread,
          round: true,
        ),
        IconAct(
          Ph.bell,
          'Alerts',
          () => context.push('/p/alerts'),
          badge: s.myAlerts.where((a) => !a.read).length,
          round: true,
        ),
      ],
      top: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: next == null
            ? _Free(today.isEmpty, coming.firstOrNull, left, lab: lab)
            : _Next(next, tone, who: clinic),
      ),
      seam: OneCard([
        Choice(
          Ph.check,
          lab ? 'Collected today' : 'Seen today',
          () => context.go('/p/calendar'),
          sub: today.isEmpty ? 'Nobody booked' : '$done of ${today.length}',
          tone: tone,
        ),
        Choice(
          Ph.wallet,
          'Earned today',
          () => context.go('/p/earnings'),
          sub: earned == 0 && today.isNotEmpty
              ? 'Counts as visits finish'
              : money(earned),
          tone: tone,
        ),
        Choice(
          Ph.clock,
          'My hours',
          () => context.push('/p/hours'),
          sub: _hours(me, s.now),
          tone: tone,
        ),
        Choice(
          Ph.star,
          'Reviews',
          () => context.push('/p/reviews'),
          sub: stars == null
              ? 'None yet'
              : '${stars.toStringAsFixed(1)} from ${count(said, 'family', 'families')}',
          tone: tone,
        ),
      ]),
      children: [
        const NoticeCard(),
        const StatusBanner(),
        Cols(flex: 5, [
          if (asks.isNotEmpty)
            Side(
              Section(
                asks.length == 1
                    ? '1 request to answer'
                    : '${asks.length} requests to answer',
                top: 12,
                children: [for (final b in asks) RequestCard(b, who: clinic)],
              ),
            ),
          if (today.isNotEmpty)
            Section(
              lab ? 'Collections today' : 'Your day',
              top: 12,
              action: tr('Calendar'),
              onAction: () => context.go('/p/calendar'),
              children: [DayLine(today, who: clinic, on: s.now)],
            )
          else
            Section(
              'Coming up',
              top: 12,
              action: tr('Calendar'),
              onAction: () => context.go('/p/calendar'),
              children: [
                if (coming.isEmpty)
                  Blank(
                    'No bookings yet',
                    me.isLive
                        ? 'Families book the times you keep open.'
                        : 'Families can book once you are listed.',
                    doodle: Dood.kite,
                  )
                else
                  Rows([
                    for (final b in coming.take(6))
                      Item(
                        lead: BookedFace(b, size: 48),
                        title: patient(s, b),
                        sub: '${When.both(b.start, s.now)}. ${b.what}',
                        note: clinic ? s.provider(b.providerId)?.name : null,
                        go: true,
                        onTap: () => context.push('/p/booking/${b.id}'),
                      ),
                  ], indent: 78),
              ],
            ),
          if (loose.isNotEmpty)
            Side(
              Section(
                lab ? 'Reports still to send' : 'Notes still to write',
                top: asks.isEmpty ? 12 : 18,
                children: [
                  Rows([
                    for (final b in loose.reversed.take(5))
                      Item(
                        lead: BookedFace(b, size: 48),
                        flag: daysBetween(b.start, s.now) == 0
                            ? When.both(b.start, s.now)
                            : When.date(b.start),
                        title: patient(s, b),
                        sub: b.what,
                        go: true,
                        onTap: () => context.push('/p/booking/${b.id}'),
                      ),
                  ], indent: 78),
                ],
              ),
            ),
          if (today.isNotEmpty)
            Side(
              Section(
                'Tomorrow',
                top: asks.isEmpty && loose.isEmpty ? 12 : 18,
                children: [
                  Rows([
                    if (tomorrow.isEmpty)
                      const Item(
                        lead: Glyph(Ph.calendarBlank),
                        title: 'Nothing booked yet',
                      ),
                    for (final b in tomorrow.take(4)) AgendaRow(b, who: clinic),
                    if (tomorrow.length > 4)
                      Item(
                        title: '${tomorrow.length - 4} more',
                        go: true,
                        onTap: () => context.go('/p/calendar'),
                      ),
                  ], indent: tomorrow.isEmpty ? gutter : 104),
                ],
              ),
            ),
        ]),
      ],
    );
  }
}

/// What families can book today.
String _hours(Provider p, DateTime now) {
  final h = p.hours[now.weekday] ?? const <int>[];
  if (h.isEmpty || p.blocked.contains(dayKey(now))) return 'Off today';
  final at = now.hour * 60 + now.minute;
  return at < h.last ? 'Until ${When.minutes(h.last)}' : 'Finished for today';
}

/// "in 55 minutes", "in 2 hours", or nothing once it is time.
String _wait(DateTime at, DateTime now) {
  final n = at.difference(now).inMinutes;
  if (n < 1) return 'now';
  if (n < 60) return 'in ${count(n, 'minute')}';
  return 'in ${n % 60 < 10 ? '' : 'about '}${count((n / 60).round(), 'hour')}';
}

/// Whoever comes next, why, and the two things a doctor opens first.
class _Next extends StatelessWidget {
  const _Next(this.b, this.tone, {required this.who});
  final Booking b;
  final ToneName tone;
  final bool who;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, m = personOf(s, b);
    final here = b.status == BookingStatus.started;
    final sees = m != null && desk(s).any((p) => s.canSee(p, m.id));
    final before = s.bookings
        .where(
          (x) =>
              x.memberId == b.memberId &&
              x.providerId == b.providerId &&
              x.status == BookingStatus.completed,
        )
        .length;
    final large = MediaQuery.textScalerOf(context).scale(16) > 20;
    void open() => context.push('/p/booking/${b.id}');
    return Tile(
      pad: 0,
      color: context.isWide ? context.base.tone(tone).tint : null,
      onTap: open,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(context.isWide ? 24 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    here ? 'With you now' : 'Next, ${_wait(b.start, s.now)}',
                    style: T.strong.copyWith(color: c.tone(tone).deep),
                  ),
                  Text(
                    patient(s, b),
                    style: T.display.copyWith(
                      fontSize: T.title.fontSize! + 6,
                      color: c.ink,
                    ),
                  ),
                  gap(4),
                  Text(
                    [
                      When.time(b.start),
                      b.what,
                      if (b.mode != Mode.clinic) b.mode.label.toLowerCase(),
                      if (who) ?s.provider(b.providerId)?.name,
                    ].join(', '),
                    style: T.body.copyWith(color: c.ink),
                  ),
                  Text(
                    [
                      if (b.reason.isNotEmpty) b.reason,
                      if (m != null)
                        before == 0
                            ? 'First visit with you'
                            : '${count(before, 'visit')} with you before',
                    ].join('. '),
                    style: T.small.copyWith(color: c.soft),
                  ),
                  gap(16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Btn(
                        here ? 'Go on with the visit' : 'Open visit',
                        open,
                        small: true,
                        wide: false,
                      ),
                      if (sees)
                        Btn(
                          'Records',
                          () => context.push('/p/patient/${m.id}'),
                          small: true,
                          wide: false,
                          second: true,
                          icon: Ph.folderOpen,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (m != null && !large)
            Padding(
              padding: EdgeInsets.only(right: context.isWide ? 32 : 8),
              child: MemberArt(
                m,
                s.now,
                width: context.isWide ? 150 : 108,
                photo: s.canSee(s.me.id, m.id),
              ),
            ),
        ],
      ),
    );
  }
}

/// Nobody is waiting: says so, what of today is still to finish, and when the
/// next person comes.
class _Free extends StatelessWidget {
  const _Free(this.empty, this.later, this.left, {required this.lab});
  final bool empty, lab;
  final Booking? later;
  final List<Booking> left;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final go = left.firstOrNull ?? later;
    return Tile(
      pad: 16,
      onTap: go == null ? null : () => context.push('/p/booking/${go.id}'),
      child: Row(
        children: [
          const Doodle(Dood.sun, size: 48),
          gap(16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  left.isNotEmpty
                      ? '${count(left.length, 'visit')} still to finish'
                      : empty
                      ? 'Nothing booked today'
                      : 'That was everyone for today',
                  style: T.head.copyWith(color: c.ink),
                ),
                Text(
                  left.isNotEmpty
                      ? '${left.map((b) => patient(s, b)).join(', ')}. ${lab ? 'Send the reports' : 'Add the notes'}, or say they did not come.'
                      : later == null
                      ? 'New bookings show up here on their own.'
                      : 'Next: ${patient(s, later!)}, ${When.bothIn(later!.start, s.now)}',
                  style: T.small.copyWith(color: c.soft),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class StatusBanner extends StatelessWidget {
  const StatusBanner({super.key});
  @override
  Widget build(BuildContext context) {
    final me = context.store.me;
    final (String, ToneName)? x = switch (me.status) {
      Verification.live when recheckDue(me, context.store.now) =>
        recheckSent(me, context.store.papers)
            ? (
                'Your new police verification is in. We are checking it. Families can still book you.',
                ToneName.plain,
              )
            : (
                'Your police verification is about a year old. Add a new one under Practice, Papers, so families can keep booking you.',
                ToneName.alert,
              ),
      Verification.live => null,
      Verification.draft => (
        'Your listing is not sent yet. Complete your profile and send it, so we can check it.',
        ToneName.alert,
      ),
      Verification.submitted => (
        me.kind == ProviderKind.shop
            ? 'Bridgr is checking your details. Families cannot see you yet. You can add your products while you wait.'
            : 'Bridgr is checking your details. Families cannot see you yet. You can set up your services and hours while you wait.',
        ToneName.plain,
      ),
      Verification.changes => (
        'Bridgr needs something: ${me.reviewNote}',
        ToneName.alert,
      ),
      Verification.paused => (
        'Your listing is paused. ${me.reviewNote}',
        ToneName.alert,
      ),
    };
    if (x == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Note(x.$1, tone: x.$2, icon: Ph.sealWarning),
          if (me.status == Verification.changes ||
              me.status == Verification.draft)
            Pad(
              top: 8,
              child: Btn(
                me.status == Verification.draft
                    ? 'Complete my profile'
                    : 'Fix and send again',
                () => context.push('/p/profile'),
                small: true,
              ),
            ),
          if (me.status == Verification.submitted &&
              !context.store.papers.any((p) => p.providerId == me.id))
            Pad(
              top: 8,
              child: Btn(
                'Add your certificates',
                () => context.push('/p/papers'),
                small: true,
                icon: Ph.camera,
              ),
            ),
          if (me.status == Verification.submitted && !context.store.live)
            Pad(
              child: Quiet('Preview: approve yourself as the Bridgr team', () {
                context.act.enterOps();
                context.go('/o/onboard');
              }),
            ),
        ],
      ),
    );
  }
}

class AgendaRow extends StatelessWidget {
  const AgendaRow(this.b, {super.key, this.who = false, this.date = false});
  final Booking b;
  final bool who, date;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final (label, tone) = bookingTag(b.status);
    return Item(
      lead: SizedBox(
        width: 70,
        child: Text(
          date ? When.date(b.start) : When.time(b.start),
          style: T.strong.copyWith(
            fontSize: 14,
            color: b.status == BookingStatus.completed ? c.faint : c.ink,
          ),
        ),
      ),
      title: patient(s, b),
      sub: b.what,
      note: [
        if (who) s.provider(b.providerId)?.name ?? '',
        if (b.mode != Mode.clinic) b.mode.label,
        b.reason,
      ].where((x) => x.isNotEmpty).join('. '),
      trail: b.status == BookingStatus.confirmed
          ? null
          : Tag(label, tone: tone),
      go: b.status == BookingStatus.confirmed,
      onTap: () => context.push('/p/booking/${b.id}'),
    );
  }
}

class RequestCard extends StatelessWidget {
  const RequestCard(this.b, {super.key, this.who = false});
  final Booking b;
  final bool who;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    return Tile(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              BookedFace(b, size: 56),
              gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(patient(s, b), style: T.head.copyWith(color: c.ink)),
                    Text(
                      When.both(b.start, s.now),
                      style: T.body.copyWith(color: c.ink),
                    ),
                  ],
                ),
              ),
            ],
          ),
          gap(8),
          Text(
            [
              b.what,
              if (b.mode != Mode.clinic) b.mode.label.toLowerCase(),
              money(b.total),
              if (who) 'with ${s.provider(b.providerId)?.name}',
            ].join(', '),
            style: T.small.copyWith(color: c.ink),
          ),
          if (b.reason.isNotEmpty)
            Text(b.reason, style: T.small.copyWith(color: c.soft)),
          gap(12),
          Row(
            children: [
              Expanded(
                child: Btn('Accept', () {
                  context.act.accept(b);
                  say(context, 'Accepted');
                }, small: true),
              ),
              gap(8),
              Expanded(
                child: Btn(
                  'Look first',
                  () => context.push('/p/booking/${b.id}'),
                  small: true,
                  second: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PatientsPage extends StatefulWidget {
  const PatientsPage({super.key});
  @override
  State<PatientsPage> createState() => _PatientsPageState();
}

class _PatientsPageState extends State<PatientsPage> {
  final q = TextEditingController();
  @override
  void dispose() {
    q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final ids = desk(s), kids = minds(s.me);
    final last = <String, Booking>{};
    final visits = <String, int>{};
    for (final b in s.bookings.where((b) => ids.contains(b.providerId))) {
      if (b.status == BookingStatus.completed)
        visits[b.memberId] = (visits[b.memberId] ?? 0) + 1;
      if (last[b.memberId] == null || b.start.isAfter(last[b.memberId]!.start))
        last[b.memberId] = b;
    }
    final t = q.text.trim().toLowerCase();
    final list =
        last.values
            .where(
              (b) =>
                  patient(s, b).toLowerCase().contains(t) ||
                  (s.familyBy(b.familyId)?.name.toLowerCase().contains(t) ??
                      false),
            )
            .toList()
          ..sort((a, b) => b.start.compareTo(a.start));
    return Screen(
      back: false,
      width: 1040,
      tone: ToneName.care,
      doodles: const [Dood.heart],
      title: tr(kids ? 'Children' : 'Patients'),
      top: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: Input(
          q,
          label: kids ? 'Search children' : 'Search patients',
          hint: 'Search by name or parent',
          onChanged: (_) => setState(() {}),
        ),
      ),
      children: [
        if (list.isEmpty)
          Blank(
            kids ? 'No children yet' : 'No patients yet',
            '${kids ? 'Children' : 'People'} appear here after their first booking with you.',
            doodle: Dood.heart,
          )
        else
          Bento([
            for (final b in list)
              Tile(
                margin: EdgeInsets.zero,
                pad: 16,
                onTap: () => context.push('/p/patient/${b.memberId}'),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          BookedFace(b, size: 70),
                          const Spacer(),
                          if (ids.any((p) => s.canSee(p, b.memberId)))
                            Semantics(
                              label: 'Records shared with you',
                              child: const Glyph(Ph.folderOpen, size: 34),
                            ),
                        ],
                      ),
                      gap(8),
                      Text(patient(s, b), style: T.head.copyWith(color: c.ink)),
                      Text(
                        (personOf(s, b)?.isChild ?? false)
                            ? 'Child of ${s.familyBy(b.familyId)!.name}'
                            : (s.familyBy(b.familyId)?.name ?? ''),
                        style: T.small.copyWith(height: 1.3, color: c.soft),
                      ),
                      gap(4),
                      Text(
                        (visits[b.memberId] ?? 0) == 0
                            ? 'First visit ${When.nearIn(b.start, s.now)}'
                            : '${count(visits[b.memberId]!, 'visit')}, ${b.start.isAfter(s.now) ? 'next' : 'last'} ${When.nearIn(b.start, s.now)}',
                        style: T.small.copyWith(
                          fontSize: T.least,
                          height: 1.3,
                          color: c.faint,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ]),
      ],
    );
  }
}

String specialtyOf(Provider p) => needOf(p.specialty).label;
