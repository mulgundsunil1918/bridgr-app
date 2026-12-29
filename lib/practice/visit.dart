import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/photo.dart';
import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/content.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import '../family/booking.dart';
import '../family/more.dart';
import '../family/records.dart';
import '../family/shared.dart';
import 'workday.dart';

/// Starting points for a note, so nothing important is left out.
const _shapes = [
  ('Usual visit', 'What I found:\n\nWhat to do:\n\nCome back sooner if:\n'),
  (
    'With medicines',
    'What I found:\n\nMedicines, how much, how often, how many days:\n\nCome back sooner if:\n',
  ),
  (
    'Vaccine',
    'Given today:\nBatch number:\nWhere on the body:\n\nWhat to expect:\n\nNext one due:\n',
  ),
];

class VisitPage extends StatefulWidget {
  const VisitPage(this.id, {super.key});
  final String id;
  @override
  State<VisitPage> createState() => _VisitPageState();
}

class _VisitPageState extends State<VisitPage> {
  final note = TextEditingController();
  // Keeps a half-typed link when the page changes around it.
  final link = GlobalKey();
  int? weeks;
  String? photo;
  bool sent = false;

  /// Notes not sent yet, kept while the app is open, so a look at another page
  /// does not lose them. Told apart by the visit.
  static final _drafts = <String, (String, int?, String?)>{};

  @override
  void initState() {
    super.initState();
    if (_drafts[widget.id] case (final words, final w, final x)) {
      note.text = words;
      weeks = w;
      photo = x;
    }
  }

  @override
  void dispose() {
    sent || (note.text.trim().isEmpty && photo == null)
        ? _drafts.remove(widget.id)
        : _drafts[widget.id] = (note.text, weeks, photo);
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, b = s.booking(widget.id);
    if (b == null || !desk(s).contains(b.providerId))
      return const Missing(home: '/p/today');
    final f = s.familyBy(b.familyId),
        m = f?.member(b.memberId),
        p = s.provider(b.providerId)!;
    final (label, tone) = bookingTag(b.status);
    final lab = p.kind == ProviderKind.lab, childcare = minds(p);
    final writing = b.status == BookingStatus.started;
    final refer =
        !lab && !childcare && (b.status == BookingStatus.completed || writing);
    final facts = Section(
      'This visit',
      children: [
        Tile(
          child: Column(
            children: [
              if (b.reason.isNotEmpty) FactRow(Ph.note, b.reason),
              FactRow(
                b.mode == Mode.video ? Ph.videoCamera : Ph.mapPin,
                b.mode != Mode.home
                    ? b.mode.label
                    : (b.address.isEmpty
                          ? 'At home. Ask the family for the address'
                          : b.address),
              ),
              FactRow(
                Ph.wallet,
                '${money(b.total)}, ${b.refunded ? 'refunded' : (b.paid ? 'paid' : (b.told ? 'they say it is paid' : 'collect at the visit'))}. You receive ${money(b.net)} after ${b.commissionPct}% to Bridgr.',
              ),
            ],
          ),
        ),
      ],
    );
    final shared = m != null && f != null && !childcare;
    return Screen(
      home: '/p/today',
      width: deskWidth,
      tone: m == null ? ToneName.plain : toneOf(m, s.now),
      art: m == null
          ? null
          : MemberArt(m, s.now, width: 116, photo: s.canSee(s.me.id, m.id)),
      title: m?.name ?? 'Removed',
      lead: '${b.what}, ${When.bothIn(b.start, s.now)}',
      top: Padding(
        padding: const EdgeInsets.fromLTRB(gutter, 0, gutter, 20),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Tag(label, tone: tone),
        ),
      ),
      seam: OneCard([
        Choice(
          Ph.chatCircle,
          'Message',
          () => context.push('/p/chat/${b.familyId}'),
          sub: f == null ? 'The family' : 'Family of ${f.name}',
        ),
        if (f != null && f.phone.isNotEmpty)
          Choice(
            Ph.phone,
            'Call',
            () => dial(context, f.phone),
            sub: phoneText(f.phone),
          ),
        if (b.status == BookingStatus.confirmed)
          Choice(
            Ph.clockClockwise,
            'Change the time',
            () => moveSheet(context, b, byFamily: false),
            sub: 'The family is told',
          ),
        if (refer)
          Choice(
            Ph.shareFat,
            'Refer',
            () => _refer(context, b),
            sub: 'To someone else',
          ),
      ]),
      bottom: switch (b.status) {
        BookingStatus.requested => Row(
          children: [
            Expanded(child: Btn('Accept', () => context.act.accept(b))),
            gap(8),
            Expanded(
              child: Btn('Decline', () => _decline(context, b), second: true),
            ),
          ],
        ),
        BookingStatus.confirmed => Btn(
          lab ? 'Sample collected' : 'Start visit',
          () => context.act.begin(b),
        ),
        BookingStatus.started => Btn(
          lab ? 'Send report' : 'Finish and send notes',
          note.text.trim().isEmpty
              ? null
              : () {
                  context.act.complete(
                    b,
                    note: note.text.trim(),
                    image: photo,
                    followUp: weeks == null
                        ? null
                        : addDays(day(s.now), weeks! * 7),
                  );
                  // Refused: keep what was written. The reason is on screen.
                  if (s.booking(b.id)?.status != BookingStatus.completed) {
                    return;
                  }
                  sent = true;
                  _drafts.remove(widget.id);
                  say(
                    context,
                    childcare
                        ? 'Sent to the family'
                        : m == null
                        ? 'Added to their records'
                        : 'Added to ${m.name}’s records',
                  );
                },
        ),
        _ => null,
      },
      children: [
        Cols([
          if (writing)
            Section(
              lab ? 'Write the report' : 'Write the visit',
              children: [
                Tile(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Labelled(
                        lab ? 'Results' : 'Notes for the family',
                        Input(
                          note,
                          label: 'Notes',
                          lines: 5,
                          onChanged: (_) => setState(() {}),
                          hint: childcare
                              ? 'Meals, naps, play, and anything to tell the parents'
                              : lab
                              ? 'Values, ranges and a plain summary'
                              : 'What you found, what to do, and when to come back sooner',
                        ),
                        help: childcare
                            ? 'The family reads this on the booking.'
                            : 'The family reads this, and it is saved to their records.',
                      ),
                      if (!lab && !childcare && note.text.trim().isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final (name, words) in _shapes)
                                Pick(
                                  name,
                                  false,
                                  () => setState(() => note.text = words),
                                  icon: Ph.note,
                                ),
                            ],
                          ),
                        ),
                      if (photo != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(R.md),
                            child: Image.memory(
                              base64Decode(photo!),
                              height: 150,
                              fit: BoxFit.cover,
                              semanticLabel: 'Photo to send',
                            ),
                          ),
                        ),
                      if (!childcare)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Btn(
                            photo != null
                                ? 'Change the photo'
                                : (lab
                                      ? 'Add a photo of the report'
                                      : 'Add a photo of the prescription'),
                            () async {
                              final x = await pickPhoto(context, paper: true);
                              if (x != null && mounted)
                                setState(() => photo = x);
                            },
                            second: true,
                            small: true,
                            icon: Ph.camera,
                          ),
                        ),
                      if (!lab && !childcare)
                        Labelled(
                          'Follow-up',
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              Pick(
                                'None',
                                weeks == null,
                                () => setState(() => weeks = null),
                              ),
                              for (final (w, t) in [
                                (1, '1 week'),
                                (2, '2 weeks'),
                                (4, '4 weeks'),
                                (12, '3 months'),
                              ])
                                Pick(
                                  t,
                                  weeks == w,
                                  () => setState(() => weeks = w),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          if (b.visitNote.isNotEmpty)
            Section(
              'Notes sent to the family',
              children: [
                Tile(
                  pad: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Pad(
                        top: 16,
                        child: SelectableText(
                          b.visitNote,
                          style: T.body.copyWith(color: c.ink),
                        ),
                      ),
                      if (b.followUp != null)
                        Pad(
                          top: 8,
                          child: Text(
                            'Follow-up around ${When.nearIn(b.followUp!, s.now)}',
                            style: T.small.copyWith(color: c.soft),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Quiet('Save as PDF', () => visitPdf(context, b)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          if ((b.told && !b.paid && b.status.isOpen) || b.owed)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Panel(
                tone: ToneName.care,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      b.owed
                          ? 'Please send ${money(b.refund)} back'
                          : 'Did ${money(b.total)} reach you?',
                      style: T.strong.copyWith(color: c.ink),
                    ),
                    gap(4),
                    Text(
                      b.owed
                          ? b.status == BookingStatus.completed
                                ? 'Bridgr agreed this refund with the family. Return it from your own UPI app or in cash.'
                                : 'This visit was cancelled after the family paid you. Return it from your own UPI app or in cash.'
                          : 'The family says they paid by UPI. Look in your own UPI or bank app, not at a screenshot.',
                      style: T.small.copyWith(color: c.ink),
                    ),
                    gap(12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: b.owed
                          ? [
                              Btn(
                                'I have sent it back',
                                () => context.act.sentBack(b),
                                small: true,
                              ),
                            ]
                          : [
                              Btn(
                                'Money received',
                                () => context.act.gotMoney(b),
                                small: true,
                              ),
                              Btn(
                                'It has not arrived',
                                () => context.act.noMoney(b),
                                small: true,
                                second: true,
                              ),
                            ],
                    ),
                  ],
                ),
              ),
            ),
          if (b.mode == Mode.video && b.status.isOpen) ...[
            gap(16),
            VideoLink(b, key: link),
          ],
          facts,
          if (shared) Side(SharedRecords(f, m)),
          if (b.status == BookingStatus.confirmed)
            Pad(
              top: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (b.start.isBefore(s.now)) ...[
                    Btn(
                      'They did not come',
                      () => context.act.missed(b),
                      second: true,
                      icon: Ph.userMinus,
                    ),
                    gap(8),
                  ],
                  Btn(
                    'Cancel this visit',
                    () async {
                      if (await confirm(
                        context,
                        title: 'Cancel this visit?',
                        text:
                            'The family is told straight away.${b.paid || b.told ? ' They get their money back in full.' : ''}',
                        yes: 'Cancel visit',
                        no: 'Keep it',
                        danger: true,
                      ))
                        s.cancel(b, byFamily: false);
                    },
                    second: true,
                    danger: true,
                  ),
                ],
              ),
            ),
        ]),
      ],
    );
  }

  void _decline(BuildContext context, Booking b) {
    final s = context.act;
    sheet(
      context,
      title: 'Why does this not work?',
      body: (ctx, _) => Column(
        children: [
          for (final x in [
            'I am not free at that time',
            'This needs a different specialist',
            'Please come in person instead',
            'This cannot wait: go to a hospital now',
          ])
            Item(
              title: x,
              go: true,
              onTap: () {
                s.decline(b, '$x.');
                Navigator.pop(ctx);
              },
            ),
        ],
      ),
    );
  }

  void _refer(BuildContext context, Booking b) {
    final s = context.act;
    final why = TextEditingController();
    final list =
        s.providers
            .where(
              (p) => p.isLive && p.id != b.providerId && p.services.isNotEmpty,
            )
            .toList()
          ..sort((x, y) {
            final f = s.familyBy(b.familyId);
            int near(Provider p) => Store.farness(p, f?.city, f?.state);
            final n = near(x).compareTo(near(y));
            return n != 0
                ? n
                : needOf(
                    x.specialty,
                  ).label.compareTo(needOf(y.specialty).label);
          });
    sheet(
      context,
      title: 'Refer ${patient(s, b)}',
      body: (ctx, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Labelled(
            'Reason, for the family',
            Input(why, label: 'Reason', lines: 2),
          ),
          Text('To', style: T.label.copyWith(fontSize: 14, color: ctx.c.ink)),
          for (final p in list)
            Item(
              title: p.name,
              sub: '${needOf(p.specialty).label}, ${p.city}',
              go: true,
              onTap: () {
                s.refer(b, p.id, why.text.trim());
                Navigator.pop(ctx);
                say(context, 'The family can now book ${p.name}');
              },
            ),
        ],
      ),
    );
  }
}

/// The provider's own meeting link, from whichever service they use.
class VideoLink extends StatefulWidget {
  const VideoLink(this.b, {super.key});
  final Booking b;
  @override
  State<VideoLink> createState() => _VideoLinkState();
}

class _VideoLinkState extends State<VideoLink> {
  late final t = TextEditingController(text: widget.b.link);
  @override
  void dispose() {
    t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final x = t.text.trim(), u = Uri.tryParse(x);
    final ok = u != null && u.scheme == 'https' && u.host.contains('.');
    void send() {
      context.act.setLink(widget.b, x);
      say(context, 'The family can now join from the booking');
    }

    return Pad(
      bottom: 8,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Labelled(
            'Video link',
            Input(
              t,
              label: 'Video link',
              hint: 'https://meet.google.com/…',
              type: TextInputType.url,
              max: 300,
              error: x.isEmpty || ok || x.length < 9
                  ? null
                  : 'Paste the full link, starting with https://',
              onChanged: (_) => setState(() {}),
              onDone: (_) {
                if (ok && x != widget.b.link) send();
              },
            ),
            help:
                'Paste a link from the meeting app you use. Only this family sees it.',
          ),
          if (x != widget.b.link)
            Btn('Send the link', ok ? send : null, small: true)
          else if (ok)
            Btn(
              'Open the video visit',
              () => openLink(context, x),
              small: true,
              icon: Ph.videoCamera,
            ),
        ],
      ),
    );
  }
}

/// What this provider may see: nothing, until the family says so.
class SharedRecords extends StatelessWidget {
  const SharedRecords(this.f, this.m, {super.key});
  final Family f;
  final Member m;
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final ok = desk(s).any((p) => s.canSee(p, m.id));
    if (!ok) {
      return Section(
        'Records',
        children: [
          Note(
            '${m.name}’s family has not shared records with you. They can turn this on from your page or when they book.',
            icon: Ph.lock,
          ),
        ],
      );
    }
    final plan = s.planFor(m, f);
    final due = CarePlan.due(plan, s.now);
    final recs = s.records.where((r) => r.memberId == m.id).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Section('Summary', children: [FactTable(SummaryPage.facts(s, m, f))]),
        if (due.isNotEmpty)
          Section(
            'Due now',
            children: [
              Rows([
                for (final i in due.take(4))
                  Item(
                    lead: Glyph(planIcon(i.kind), tone: stageTone(i.stage)),
                    title: i.title,
                    sub: window(i, s.now),
                  ),
              ], indent: 78),
            ],
          ),
        if (recs.isNotEmpty)
          Section(
            'Records',
            children: [
              Rows([
                for (final r in recs.take(8))
                  r.image == null
                      ? Item(
                          lead: Glyph(recordIcon(r.type)),
                          title: r.title,
                          sub: [
                            When.full(r.date),
                            if (r.from.isNotEmpty) r.from,
                          ].join(', '),
                          note: r.note,
                        )
                      // The photo is why the family shared it.
                      : RecordRow(r, onTap: () => showPaper(context, r)),
              ], indent: 78),
            ],
          ),
      ],
    );
  }
}

class PatientPage extends StatelessWidget {
  const PatientPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final s = context.store, ids = desk(s);
    final mine =
        s.bookings
            .where((b) => b.memberId == id && ids.contains(b.providerId))
            .toList()
          ..sort((a, b) => b.start.compareTo(a.start));
    final f = mine.isEmpty ? null : s.familyBy(mine.first.familyId);
    final m = f?.member(id);
    if (f == null || m == null) return const Missing(home: '/p/patients');
    return Screen(
      home: '/p/patients',
      width: deskWidth,
      tone: toneOf(m, s.now),
      art: MemberArt(m, s.now, width: 116, photo: s.canSee(s.me.id, m.id)),
      title: m.name,
      lead: 'Family of ${f.name}, ${f.city}',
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
          SharedRecords(f, m),
          Side(
            Section(
              'Visits with you',
              children: [
                Rows([
                  for (final b in mine) AgendaRow(b, date: true),
                ], indent: 104),
              ],
            ),
          ),
        ]),
      ],
    );
  }
}
