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
    final s = context.store, c = context.c, me = s.me;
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
              (b.status == BookingStatus.confirmed ||
                  b.status == BookingStatus.started) &&
              daysBetween(b.start, s.now) > 0,
        )
        .toList();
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
    final tone = needOf(me.specialty).tone;
    final hour = s.now.hour;
    return Screen(
      back: false,
      width: 1040,
      tone: tone,
      title: hour < 12
          ? 'Good morning'
          : (hour < 17 ? 'Good afternoon' : 'Good evening'),
      lead: '${When.full(s.now)}, ${me.name}',
      doodles: const [Dood.sun],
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
      top: Builder(
        builder: (context) {
          final c = context.c;
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: next == null
                ? Tile(
                    child: Row(
                      children: [
                        const Doodle(Dood.sun, size: 44),
                        gap(16),
                        Expanded(
                          child: Text(
                            today.isEmpty
                                ? 'Nothing booked today.'
                                : 'That was everyone for today.',
                            style: T.head.copyWith(color: c.ink),
                          ),
                        ),
                      ],
                    ),
                  )
                : Tile(
                    pad: 0,
                    onTap: () => context.push('/p/booking/${next.id}'),
                    child: SizedBox(
                      width: double.infinity,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    next.status == BookingStatus.started
                                        ? 'With you now'
                                        : 'Next, ${When.time(next.start)}',
                                    style: T.label.copyWith(
                                      fontSize: 14,
                                      color: c.soft,
                                    ),
                                  ),
                                  gap(2),
                                  Text(
                                    patient(s, next),
                                    style: T.title.copyWith(color: c.ink),
                                  ),
                                  Text(
                                    next.what,
                                    style: T.body.copyWith(color: c.ink),
                                  ),
                                  if (next.reason.isNotEmpty)
                                    Text(
                                      next.reason,
                                      style: T.small.copyWith(color: c.soft),
                                    ),
                                  gap(12),
                                  Btn(
                                    'Open',
                                    () => context.push('/p/booking/${next.id}'),
                                    small: true,
                                    wide: false,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (personOf(s, next) case final m?)
                            Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: MemberArt(
                                m,
                                s.now,
                                width: 116,
                                photo: s.canSee(s.me.id, m.id),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
          );
        },
      ),
      children: [
        const NoticeCard(),
        const StatusBanner(),
        if (asks.isNotEmpty) ...[
          Section(
            'Requests',
            top: 4,
            children: [
              Deck([for (final b in asks) RequestCard(b, who: clinic)]),
            ],
          ),
          gap(16),
        ],
        Columns(
          left: [
            Section(
              lab ? 'Collections today' : 'Your day',
              top: 10,
              action: tr('Calendar'),
              onAction: () => context.go('/p/calendar'),
              children: [
                if (today.isEmpty)
                  const Blank(
                    'A free day',
                    'New bookings show up here on their own.',
                    doodle: Dood.kite,
                  )
                else
                  DayLine(today, who: clinic, on: s.now),
              ],
            ),
          ],
          right: [
            gap(16),
            Bento([
              Cell(
                'Finished',
                icon: Ph.check,
                tone: ToneName.plain,
                child: Ring(
                  today.isEmpty ? 0 : done / today.length,
                  size: 78,
                  child: Text(
                    '$done/${today.length}',
                    textScaler: TextScaler.noScaling,
                    style: T.strong.copyWith(color: c.ink),
                  ),
                ),
              ),
              Cell(
                'Earned today',
                icon: Ph.wallet,
                tone: ToneName.plain,
                value: money(earned),
                sub: earned == 0 ? 'Counts as visits finish' : null,
                doodle: Dood.star,
                onTap: () => context.go('/p/earnings'),
              ),
              if (asks.isEmpty)
                const Cell(
                  'Requests',
                  icon: Ph.hourglass,
                  sub: 'You have answered everyone.',
                  doodle: Dood.heart,
                ),
            ]),
            if (loose.isNotEmpty)
              Section(
                'Not closed yet',
                children: [
                  Rows([
                    for (final b in loose.reversed.take(5))
                      AgendaRow(b, who: clinic, date: true),
                  ], indent: 104),
                ],
              ),
          ],
        ),
      ],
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
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              BookedFace(b, size: 58),
              gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(patient(s, b), style: T.head.copyWith(color: c.ink)),
                    Text(
                      When.both(b.start, s.now),
                      style: T.small.copyWith(color: c.ink),
                    ),
                  ],
                ),
              ),
            ],
          ),
          gap(8),
          Text(
            '${b.what}${who ? ', with ${s.provider(b.providerId)?.name}' : ''}',
            style: T.strong.copyWith(fontSize: 14, color: c.ink),
          ),
          if (b.reason.isNotEmpty)
            Text(b.reason, style: T.small.copyWith(color: c.soft)),
          const Spacer(),
          gap(16),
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
