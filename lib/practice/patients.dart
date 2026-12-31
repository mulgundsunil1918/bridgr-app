import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/content.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import '../family/chat.dart';
import '../family/more.dart';
import '../family/people.dart';
import '../family/shared.dart';
import 'visit.dart';
import 'workday.dart';

/// Someone this practice sees, and what matters about them in a list.
class Seen {
  Seen(this.family, this.member, this.all, DateTime now)
    : next = all
          .where((b) => b.status.isOpen && !b.start.isBefore(day(now)))
          .firstOrNull,
      last = all.where((b) => b.status == BookingStatus.completed).lastOrNull,
      visits = all.where((b) => b.status == BookingStatus.completed).length;
  final Family family;
  final Member member;

  /// Every booking with this practice, the oldest first.
  final List<Booking> all;
  final Booking? next, last;
  final int visits;

  /// When they were asked to come back, if nothing is booked for it.
  DateTime? get back => next == null ? last?.followUp : null;

  /// Asked back by now or within two weeks.
  bool due(DateTime now) => back != null && daysBetween(now, back!) <= 14;

  /// “Kavya Bellad” for a grown-up, “Aarav” for a child.
  String get name =>
      !member.isChild && family.name.split(' ').first == member.name
      ? family.name
      : member.name;
}

/// Everyone who has booked with this workspace.
List<Seen> seenBy(Store s) {
  final ids = desk(s), by = <String, List<Booking>>{};
  for (final b in s.bookings) {
    if (ids.contains(b.providerId)) (by[b.memberId] ??= []).add(b);
  }
  return [
    for (final list in by.values)
      if (s.familyBy(list.first.familyId) case final f?)
        if (f.member(list.first.memberId) case final m?)
          Seen(f, m, list..sort((a, b) => a.start.compareTo(b.start)), s.now),
  ];
}

/// The last day the family lets this workspace see the records of [id].
DateTime? sharedUntil(Store s, String id) {
  final ids = desk(s);
  DateTime? out;
  for (final g in s.grants) {
    if (g.memberId != id || !ids.contains(g.providerId)) continue;
    if (!s.canSee(g.providerId, id)) continue;
    if (out == null || g.until.isAfter(out)) out = g.until;
  }
  return out;
}

class PatientsPage extends StatefulWidget {
  const PatientsPage({super.key});
  @override
  State<PatientsPage> createState() => _PatientsPageState();
}

class _PatientsPageState extends State<PatientsPage> {
  final q = TextEditingController();
  var most = 20;
  @override
  void dispose() {
    q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, now = s.now, kids = minds(s.me);
    final everyone = seenBy(s);
    final t = q.text.trim().toLowerCase();
    final digits = t.replaceAll(RegExp(r'[^0-9]'), '');
    bool fits(Seen x) =>
        x.member.name.toLowerCase().contains(t) ||
        x.family.name.toLowerCase().contains(t) ||
        digits.length > 3 &&
            x.family.phone.replaceAll(RegExp(r'[^0-9]'), '').contains(digits);
    int late(Seen a, Seen b) => b.all.last.start.compareTo(a.all.last.start);
    final coming = everyone.where((x) => x.next != null).toList()
      ..sort((a, b) => a.next!.start.compareTo(b.next!.start));
    final due = everyone.where((x) => x.due(now)).toList()
      ..sort((a, b) => a.back!.compareTo(b.back!));
    final before = everyone.where((x) => x.next == null && !x.due(now)).toList()
      ..sort(late);
    final found = [if (t.isNotEmpty) ...everyone.where(fits)]..sort(late);
    Widget rows(Iterable<Seen> list) =>
        Rows([for (final x in list) _Person(x)], indent: 78);
    return Screen(
      back: false,
      width: deskWidth,
      tone: needOf(s.me.specialty).tone,
      title: tr(kids ? 'Children' : 'Patients'),
      lead: everyone.isEmpty
          ? null
          : [
              count(
                everyone.length,
                kids ? 'child' : 'person',
                kids ? 'children' : 'people',
              ),
              if (coming.isNotEmpty) '${coming.length} coming up',
              if (due.isNotEmpty) '${due.length} due back',
            ].join(', '),
      top: everyone.isEmpty
          ? null
          : Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              child: Input(
                q,
                label: kids ? 'Search children' : 'Search patients',
                hint: 'Name, parent or phone number',
                onChanged: (_) => setState(() {}),
              ),
            ),
      children: [
        if (everyone.isEmpty)
          Blank(
            kids ? 'No children yet' : 'No patients yet',
            '${kids ? 'Children' : 'People'} appear here after their first booking with you.',
            doodle: Dood.heart,
          )
        else if (t.isNotEmpty)
          found.isEmpty
              ? Blank(
                  'Nobody found',
                  'Try the first letters of the name, or the parent’s name.',
                  action: 'Clear the search',
                  onAction: () => setState(q.clear),
                  doodle: Dood.cloud,
                )
              : Section(
                  '${found.length} found',
                  top: 12,
                  children: [rows(found.take(40))],
                )
        else
          Cols(flex: 5, [
            if (due.isNotEmpty)
              Side(Section('Due back', top: 12, children: [rows(due)])),
            if (coming.isNotEmpty)
              Section('Coming up', top: 12, children: [rows(coming)]),
            if (before.isNotEmpty)
              Section(
                'Seen before',
                top: coming.isEmpty ? 12 : 18,
                children: [
                  rows(before.take(most)),
                  if (before.length > most)
                    Center(
                      child: Quiet(
                        'Show ${(before.length - most).clamp(1, 20)} more',
                        () => setState(() => most += 20),
                      ),
                    ),
                ],
              ),
          ]),
      ],
    );
  }
}

/// One person: who they are, then when they come or came.
class _Person extends StatelessWidget {
  const _Person(this.x);
  final Seen x;
  @override
  Widget build(BuildContext context) {
    final s = context.store, now = s.now, until = sharedUntil(s, x.member.id);
    final next = x.next,
        about = until == null ? '' : FamilyPage.about(x.member, s);
    final clinic = s.me.kind == ProviderKind.clinic;
    final b = next ?? x.last ?? x.all.last;
    return Item(
      lead: BookedFace(b, size: 52),
      flag: x.due(now)
          ? 'Due back ${When.nearIn(x.back!, now)}'
          : next?.status == BookingStatus.requested
          ? 'Waiting for your answer'
          : null,
      title: x.name,
      sub: next != null
          ? '${When.both(next.start, now)}. ${next.what}'
          : x.last != null
          ? 'Last visit ${When.nearIn(x.last!.start, now)}. ${x.last!.what}'
          : '${bookingTag(b.status).$1}, ${When.nearIn(b.start, now)}',
      note: [
        if (x.member.isChild) 'Child of ${x.family.name}',
        if (about.isNotEmpty) about,
        if (x.visits > 0)
          '${count(x.visits, 'visit')} so far'
        else if (next != null)
          'New to you'
        else
          'Not seen yet',
        if (clinic) ?s.provider(b.providerId)?.name,
        if (until != null) 'Records shared',
      ].join('. '),
      go: true,
      onTap: () => context.push('/p/patient/${x.member.id}'),
    );
  }
}

/// One person: what to be careful about, what is next, and what came before.
class PatientPage extends StatelessWidget {
  const PatientPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, now = s.now;
    final x = seenBy(s).where((x) => x.member.id == id).firstOrNull;
    if (x == null) return const Missing(home: '/p/patients');
    final f = x.family, m = x.member, next = x.next;
    final sees = sharedUntil(s, id) != null;
    final about = sees ? FamilyPage.about(m, s) : '';
    final clinic = s.me.kind == ProviderKind.clinic;
    final past = x.all.reversed.where((b) => b != next).toList();
    final back = x.back;
    return Screen(
      home: '/p/patients',
      width: deskWidth,
      tone: toneOf(m, now),
      art: MemberArt(m, now, width: 116, photo: s.canSee(s.me.id, m.id)),
      title: x.name,
      lead: [
        if (about.isNotEmpty) about,
        m.isChild ? 'Child of ${f.name}, ${f.city}' : f.city,
      ].join('. '),
      seam: OneCard([
        Choice(
          Ph.chatCircle,
          'Message',
          () => context.push('/p/chat/${f.id}'),
          sub: 'The family',
        ),
        if (f.phone.isNotEmpty)
          Choice(
            Ph.phone,
            'Call',
            () => dial(context, f.phone),
            sub: phoneText(f.phone),
          ),
      ]),
      children: [
        Cols([
          if (sees && m.allergies.isNotEmpty)
            Tile(
              margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: Row(
                children: [
                  Icon(Ph.warning, size: 24, color: c.danger),
                  gap(12),
                  Expanded(
                    child: Text(
                      'Allergic to ${m.allergies}',
                      style: T.strong.copyWith(color: c.danger),
                    ),
                  ),
                ],
              ),
            ),
          if (next != null)
            Side(
              Section(
                next.status == BookingStatus.requested
                    ? 'Asked for a visit'
                    : next.status == BookingStatus.started
                    ? 'With you now'
                    : 'Next visit',
                top: 12,
                children: [
                  Rows([
                    Item(
                      lead: const Glyph(Ph.calendarBlank),
                      title: When.both(next.start, now),
                      sub: [
                        next.what,
                        if (next.mode != Mode.clinic) next.mode.label,
                        if (clinic) ?s.provider(next.providerId)?.name,
                      ].join(', '),
                      note: next.reason,
                      go: true,
                      onTap: () => context.push('/p/booking/${next.id}'),
                    ),
                  ], indent: 78),
                ],
              ),
            )
          else if (back != null)
            Side(
              Section(
                'Next visit',
                top: 12,
                children: [
                  Tile(
                    pad: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Due back ${When.nearIn(back, now)}',
                          style: T.strong.copyWith(color: c.ink),
                        ),
                        Text(
                          'Nothing is booked yet.',
                          style: T.small.copyWith(color: c.soft),
                        ),
                        gap(12),
                        Btn(
                          'Remind the family',
                          () => ChatPage.write(
                            context,
                            f.id,
                            '${m.isChild ? '${m.name} is' : 'You are'} due back with us ${When.nearIn(back, now)}. Please book a time that suits you.',
                          ),
                          icon: Ph.chatCircle,
                          small: true,
                          wide: false,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          // A nanny is never shown health records.
          if (!minds(s.me)) SharedRecords(f, m),
          if (past.isNotEmpty)
            Side(
              Section(
                'Visits with you',
                top: next == null && back == null ? 12 : 18,
                children: [
                  Rows([
                    for (final b in past)
                      Item(
                        title: b.what,
                        sub: [
                          When.both(b.start, now),
                          if (clinic) ?s.provider(b.providerId)?.name,
                        ].join('. '),
                        note: b.visitNote.isNotEmpty ? b.visitNote : b.reason,
                        noteLines: 3,
                        trail: b.status == BookingStatus.completed
                            ? null
                            : Tag(
                                bookingTag(b.status).$1,
                                tone: bookingTag(b.status).$2,
                              ),
                        go: b.status == BookingStatus.completed,
                        onTap: () => context.push('/p/booking/${b.id}'),
                      ),
                  ]),
                ],
              ),
            ),
        ]),
      ],
    );
  }
}
