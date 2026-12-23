import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/content.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import '../family/shared.dart';
import 'sales.dart';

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
    return Screen(
      back: false,
      width: 1040,
      title: 'Today, ${When.date(s.now)}',
      actions: [
        IconAct(
          Ph.chatCircle,
          tr('Messages'),
          () => context.push('/p/messages'),
          badge: s.unread,
        ),
        IconAct(
          Ph.bell,
          'Alerts',
          () => context.push('/p/alerts'),
          badge: s.myAlerts.where((a) => !a.read).length,
        ),
      ],
      children: [
        const StatusBanner(),
        Figures([
          Figure('${today.length}', lab ? 'collections' : 'visits today'),
          Figure('$done', 'finished'),
          Figure(
            '${asks.length}',
            'waiting for a reply',
            tone: asks.isEmpty ? null : ToneName.coral,
          ),
          Figure(
            money(
              today
                  .where((b) => b.status == BookingStatus.completed)
                  .fold(0, (a, b) => a + b.net),
            ),
            'earned today',
          ),
        ]),
        Columns(
          left: [
            if (next != null)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Panel(
                  tone: ToneName.teal,
                  onTap: () => context.push('/p/booking/${next.id}'),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              next.status == BookingStatus.started
                                  ? 'With you now'
                                  : 'Next, ${When.time(next.start)}',
                              style: T.label.copyWith(
                                fontSize: 15,
                                color: c.tealDeep,
                              ),
                            ),
                            gap(3),
                            Text(
                              patient(s, next),
                              style: T.title.copyWith(
                                fontSize: 26,
                                color: c.ink,
                              ),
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
                          ],
                        ),
                      ),
                      Icon(Ph.arrowRight, color: c.tealDeep),
                    ],
                  ),
                ),
              ),
            Section(
              lab ? 'Collections' : 'Visits',
              action: tr('Calendar'),
              onAction: () => context.go('/p/calendar'),
              children: [
                if (today.isEmpty)
                  Pad(
                    child: Text(
                      'Nothing booked today.',
                      style: T.body.copyWith(color: c.soft),
                    ),
                  )
                else
                  Rows([
                    for (final b in today) AgendaRow(b, who: clinic),
                  ], indent: 104),
              ],
            ),
          ],
          right: [
            Section(
              'Requests',
              children: [
                if (asks.isEmpty)
                  Pad(
                    child: Text(
                      'You have answered everyone.',
                      style: T.body.copyWith(color: c.soft),
                    ),
                  )
                else
                  for (final b in asks) RequestCard(b, who: clinic),
              ],
            ),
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

String patient(Store s, Booking b) =>
    s.familyBy(b.familyId)?.member(b.memberId)?.name ?? 'Removed';

class StatusBanner extends StatelessWidget {
  const StatusBanner({super.key});
  @override
  Widget build(BuildContext context) {
    final me = context.store.me;
    final (String, ToneName)? x = switch (me.status) {
      Verification.live => null,
      Verification.submitted || Verification.draft => (
        'Bridgr is checking your details. Families cannot see you yet. You can set up your services and hours while you wait.',
        ToneName.amber,
      ),
      Verification.changes => (
        'Bridgr needs something: ${me.reviewNote}',
        ToneName.coral,
      ),
      Verification.paused => (
        'Your listing is paused. ${me.reviewNote}',
        ToneName.coral,
      ),
    };
    if (x == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Note(x.$1, tone: x.$2, icon: Ph.sealWarning),
          if (me.status == Verification.changes)
            Pad(
              top: 10,
              child: Btn(
                'Fix and send again',
                () => context.push('/p/profile'),
                small: true,
              ),
            ),
          if (me.status == Verification.submitted && !context.store.live)
            Pad(
              child: Quiet('Preview: approve yourself as the Bridgr team', () {
                context.act.enterOps();
                context.go('/o/verify');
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
            fontSize: 16,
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
    return Pad(
      top: 6,
      bottom: 10,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: c.line, width: 1.2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              When.both(b.start, s.now),
              style: T.strong.copyWith(color: c.ink),
            ),
            Text(
              '${patient(s, b)}, ${b.what}${who ? ', with ${s.provider(b.providerId)?.name}' : ''}',
              style: T.body.copyWith(color: c.soft),
            ),
            if (b.reason.isNotEmpty)
              Text(b.reason, style: T.small.copyWith(color: c.faint)),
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
                    'Open',
                    () => context.push('/p/booking/${b.id}'),
                    small: true,
                    second: true,
                  ),
                ),
              ],
            ),
          ],
        ),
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
    final ids = desk(s);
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
      title: tr('Patients'),
      children: [
        Pad(
          bottom: 8,
          child: Input(
            q,
            label: 'Search patients',
            hint: 'Search by name or parent',
            onChanged: (_) => setState(() {}),
          ),
        ),
        if (list.isEmpty)
          const Blank(
            'No patients yet',
            'People appear here after their first booking with you.',
          )
        else
          Rows([
            for (final b in list)
              Item(
                lead: ArchPortrait(
                  name: patient(s, b),
                  tone: c.tone(
                    s.familyBy(b.familyId)?.member(b.memberId)?.isChild == true
                        ? ToneName.amber
                        : ToneName.teal,
                  ),
                  size: 50,
                ),
                title: patient(s, b),
                sub: s.familyBy(b.familyId)?.member(b.memberId)?.isChild == true
                    ? 'Child of ${s.familyBy(b.familyId)!.name}'
                    : s.familyBy(b.familyId)?.name,
                note: (visits[b.memberId] ?? 0) == 0
                    ? 'First visit ${When.nearIn(b.start, s.now)}'
                    : '${count(visits[b.memberId]!, 'visit')}, ${b.start.isAfter(s.now) ? 'next' : 'last'} ${When.nearIn(b.start, s.now)}',
                trail: ids.any((p) => s.canSee(p, b.memberId))
                    ? const Tag('Shared', tone: ToneName.teal)
                    : null,
                go: true,
                onTap: () => context.push('/p/patient/${b.memberId}'),
              ),
          ], indent: 78),
      ],
    );
  }
}

String specialtyOf(Provider p) => needOf(p.specialty).label;
