import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/desk.dart';
import '../domain/models.dart';
import '../domain/team.dart';
import '../family/care.dart';
import '../family/shared.dart';
import 'onboard.dart';
import 'parts.dart';
import 'payments.dart';

class QuestionsPage extends StatefulWidget {
  const QuestionsPage({super.key});
  @override
  State<QuestionsPage> createState() => _QuestionsPageState();
}

class _QuestionsPageState extends State<QuestionsPage> {
  bool done = false;
  String topic = '';
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final list = [
      for (final t in s.tickets)
        if (t.open != done && (topic == '' || t.topic == topic)) t,
    ]..sort((a, b) => done ? b.at.compareTo(a.at) : a.at.compareTo(b.at));
    return Screen(
      back: false,
      width: deskWidth,
      tone: ToneName.plain,
      title: 'Questions',
      lead: 'The one that has waited longest comes first.',
      children: [
        ListHead(
          picks: [
            Pick(
              'Open ${s.tickets.where((t) => t.open).length}',
              !done,
              () => setState(() => done = false),
            ),
            Pick(
              'Answered ${s.tickets.where((t) => !t.open).length}',
              done,
              () => setState(() => done = true),
            ),
            DropPick(
              'Topic',
              topic == '' ? null : topic,
              {for (final x in Ticket.topics) x: x},
              (x) => setState(() => topic = x ?? ''),
              all: 'Every topic',
            ),
          ],
        ),
        if (list.isEmpty)
          Blank(
            done ? 'Nothing here' : 'No open questions',
            'Families and providers write to you from Ask Bridgr.',
          )
        else
          Rows([
            for (final t in list)
              Item(
                lead: Glyph(
                  t.from.startsWith('p') ? Ph.stethoscope : Ph.usersThree,
                  size: 44,
                ),
                title: t.turns.isEmpty ? t.text : t.turns.last.text,
                sub:
                    '${t.fromName}${t.topic.isEmpty ? '' : ', ${t.topic.toLowerCase()}'}',
                note: [
                  When.ago(t.at, s.now),
                  if (s.colleague(s.caseOf(Area.support, t.id)?.who ?? '')
                      case final x?)
                    'with ${x.name.split(' ').first}',
                ].join(', '),
                flag: t.open && s.now.difference(t.at).inHours > 24
                    ? 'Waiting over a day'
                    : null,
                go: true,
                onTap: () => context.push('/o/ticket/${t.id}'),
              ),
          ], indent: 74),
      ],
    );
  }
}

class QuestionPage extends StatefulWidget {
  const QuestionPage(this.id, {super.key});
  final String id;
  @override
  State<QuestionPage> createState() => _QuestionPageState();
}

class _QuestionPageState extends State<QuestionPage> {
  final reply = TextEditingController();
  static const ready = {
    'Looking into it':
        'Thank you for writing. We are looking into this and will answer within one working day.',
    'Asked the provider':
        'We have asked the provider about this and will write as soon as we hear back.',
    'Medical question':
        'We cannot give medical advice. Please ask your doctor, or call 108 if it is urgent.',
    'Solved':
        'This is sorted out now. Please write again if anything is still wrong.',
  };

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, t = s.ticket(widget.id);
    if (t == null) return const Missing(home: '/o/support');
    final mine = s.can(Area.support);
    final who = t.from.length > 2 ? t.from.substring(2) : '';
    final talk = [
      Turn(false, t.text, t.at),
      if (t.turns.isEmpty && t.reply.isNotEmpty) Turn(true, t.reply, t.at),
      ...t.turns,
    ];
    void send(bool close) {
      final x = context.act.ticket(widget.id);
      if (x == null || reply.text.trim().isEmpty) return;
      context.act.answer(x, reply.text, close: close);
      setState(reply.clear);
      say(context, close ? 'Answered' : 'Sent, and kept open');
    }

    return Screen(
      home: '/o/support',
      width: deskWidth,
      tone: ToneName.plain,
      title: t.fromName,
      lead: t.topic.isEmpty ? 'A question' : t.topic,
      children: [
        Cols([
          Side(
            Section(
              'From',
              top: 12,
              children: [
                Rows([
                  Item(
                    lead: Glyph(
                      t.from.startsWith('p') ? Ph.stethoscope : Ph.usersThree,
                      size: 44,
                    ),
                    title: t.fromName,
                    sub: t.from.startsWith('p') ? 'Provider' : 'Family',
                    go: true,
                    onTap: () => context.push(
                      t.from.startsWith('p')
                          ? '/o/provider/$who'
                          : '/o/family/$who',
                    ),
                  ),
                ], indent: 74),
              ],
            ),
          ),
          gap(16),
          for (final x in talk) TalkLine(x, mine: x.byTeam, name: t.fromName),
          if (mine)
            Pad(
              top: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final e in ready.entries)
                        Pick(
                          e.key,
                          reply.text == e.value,
                          () => setState(() => reply.text = e.value),
                        ),
                    ],
                  ),
                  gap(12),
                  Input(
                    reply,
                    label: 'Your answer',
                    hint: 'Write your answer',
                    lines: 3,
                    max: 1500,
                    onChanged: (_) => setState(() {}),
                  ),
                  gap(12),
                  Btn(
                    'Send and close',
                    reply.text.trim().isEmpty ? null : () => send(true),
                  ),
                  gap(8),
                  Btn(
                    'Send and keep open',
                    reply.text.trim().isEmpty ? null : () => send(false),
                    second: true,
                  ),
                ],
              ),
            )
          else if (!t.open)
            Pad(
              child: Text('Closed', style: T.small.copyWith(color: c.faint)),
            ),
          Side(
            CaseCard(
              Area.support,
              t.id,
              title:
                  '${t.fromName}: ${t.topic.isEmpty ? 'question' : t.topic.toLowerCase()}',
              route: '/o/ticket/${t.id}',
            ),
          ),
        ]),
      ],
    );
  }
}

/// One thing said in a conversation with the Bridgr team.
class TalkLine extends StatelessWidget {
  const TalkLine(this.x, {super.key, required this.mine, required this.name});
  final Turn x;

  /// Whether the reader's own side wrote it.
  final bool mine;
  final String name;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: mine
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: mine ? c.plain.tint : c.surface,
                  borderRadius: BorderRadius.circular(R.md),
                ),
                child: CopyText(x.text, style: T.body.copyWith(color: c.ink)),
              ),
              gap(4),
              Text(
                '${x.byTeam ? 'Bridgr' : name}, ${When.ago(x.at, s.now)}',
                style: T.small.copyWith(color: c.faint),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _Side { reports, reviews, holds }

class SafetyPage extends StatefulWidget {
  const SafetyPage({super.key, this.reviews = false});
  final bool reviews;
  @override
  State<SafetyPage> createState() => _SafetyPageState();
}

class _SafetyPageState extends State<SafetyPage> {
  late _Side on = widget.reviews ? _Side.reviews : _Side.reports;
  bool low = false;
  int show = 30;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, mine = s.can(Area.safety);
    final open = s.reports
        .where((r) => r.area == Area.safety && r.open)
        .toList();
    final shut = s.reports
        .where((r) => r.area == Area.safety && !r.open)
        .toList();
    Item row(Report r) => Item(
      lead: Glyph(_icon(r), size: 44),
      title: r.why,
      sub: 'About ${r.aboutName}',
      note: 'From ${r.fromName}, ${When.ago(r.at, s.now)}',
      go: true,
      onTap: () => context.push('/o/report/${r.id}'),
    );
    final said = [
      for (final r in s.reviews)
        if (!low || r.stars < 4 || r.hidden) r,
    ];
    return Screen(
      back: false,
      width: deskWidth,
      tone: ToneName.plain,
      title: 'Safety',
      lead: 'What people reported, what they wrote, and who is on hold.',
      children: [
        PickRow([
          Pick(
            'Reports ${open.length}',
            on == _Side.reports,
            () => setState(() => on = _Side.reports),
          ),
          Pick(
            'Reviews ${s.reviews.length}',
            on == _Side.reviews,
            () => setState(() => on = _Side.reviews),
          ),
          Pick(
            'On hold ${s.stops.length}',
            on == _Side.holds,
            () => setState(() => on = _Side.holds),
          ),
        ]),
        gap(12),
        ...switch (on) {
          _Side.reports => [
            if (open.isEmpty)
              const Blank(
                'No open reports',
                'Anyone can report a person, a review or a listing.',
              )
            else
              Rows([for (final r in open) row(r)], indent: 74),
            if (shut.isNotEmpty)
              Section(
                'Closed',
                children: [
                  Rows([for (final r in shut.take(20)) row(r)], indent: 74),
                ],
              ),
          ],
          _Side.reviews => [
            Pad(
              bottom: 8,
              child: Text(
                'Hide a review only if it names a patient, abuses someone or is not about the visit. A low score is not a reason.',
                style: T.body.copyWith(color: c.soft),
              ),
            ),
            PickRow([
              Pick('Low or hidden only', low, () => setState(() => low = !low)),
            ]),
            gap(8),
            if (said.isEmpty)
              const Blank('No reviews', 'They appear after a completed visit.')
            else
              Rows([
                for (final r in said.take(show))
                  Opacity(
                    opacity: r.hidden ? .55 : 1,
                    child: ReviewRow(
                      r,
                      trail: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'About ${s.provider(r.providerId)?.name ?? ''}',
                              style: T.small.copyWith(color: c.faint),
                            ),
                          ),
                          if (mine)
                            Quiet(
                              r.hidden ? 'Show again' : 'Hide',
                              () => context.act.hideReview(r, !r.hidden),
                            ),
                        ],
                      ),
                    ),
                  ),
              ]),
            if (said.length > show)
              Pad(
                top: 12,
                child: Btn(
                  'Show more',
                  () => setState(() => show += 30),
                  second: true,
                ),
              ),
          ],
          _Side.holds => [
            if (s.stops.isEmpty)
              const Blank(
                'Nobody is on hold',
                'Open a family from a report to stop new bookings.',
              )
            else
              Rows([
                for (final x in s.stops)
                  Item(
                    lead: const Glyph(Ph.warning, size: 44),
                    title: s.familyName(x.id),
                    sub: x.why,
                    note: 'Since ${When.full(x.at)}',
                    go: true,
                    onTap: () => context.push('/o/family/${x.id}'),
                  ),
              ], indent: 74),
          ],
        },
      ],
    );
  }
}

IconData _icon(Report r) => switch (r.about.split(':').first) {
  'p' => Ph.stethoscope,
  'f' => Ph.usersThree,
  'v' => Ph.star,
  'x' => Ph.tag,
  _ => Ph.receipt,
};

/// A report, or a family asking for money back.
class ReportPage extends StatelessWidget {
  const ReportPage(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, r = s.report(id);
    if (r == null) return const Missing(home: '/o/overview');
    final refund = r.area == Area.money, mine = s.can(r.area);
    final kind = r.about.split(':').first;
    final b = kind == 'b' ? s.booking(r.ref) : null;
    final v = kind == 'v'
        ? s.reviews.where((x) => x.id == r.ref).firstOrNull
        : null;
    final x = kind == 'x' ? s.product(r.ref) : null;
    final from = r.from.substring(2);
    final home = refund ? '/o/money' : '/o/safety';
    void close(String t) {
      final k = context.act.report(id);
      if (k != null) context.act.closeReport(k, t);
      say(context, 'Closed. ${r.fromName} is told.');
    }

    return Screen(
      home: home,
      width: deskWidth,
      tone: ToneName.plain,
      title: r.why,
      lead: refund ? 'A refund was asked for' : 'About ${r.aboutName}',
      children: [
        Cols([
          if (r.text.isNotEmpty)
            Section(
              'What they wrote',
              top: 12,
              children: [
                Tile(
                  pad: 16,
                  child: CopyText(r.text, style: T.body.copyWith(color: c.ink)),
                ),
              ],
            ),
          Side(
            Section(
              'Who',
              top: twoCols(context) || r.text.isEmpty ? 12 : 18,
              children: [
                Rows([
                  Item(
                    lead: Glyph(
                      r.from.startsWith('p') ? Ph.stethoscope : Ph.usersThree,
                      size: 44,
                    ),
                    title: r.fromName,
                    sub: 'Wrote this ${When.ago(r.at, s.now)}',
                    go: true,
                    onTap: () => context.push(
                      r.from.startsWith('p')
                          ? '/o/provider/$from'
                          : '/o/family/$from',
                    ),
                  ),
                  if (kind == 'p' || kind == 'f')
                    Item(
                      lead: Glyph(_icon(r), size: 44),
                      title: r.aboutName,
                      sub: kind == 'p' ? 'Provider' : 'Family',
                      go: true,
                      onTap: () => context.push(
                        kind == 'p'
                            ? '/o/provider/${r.ref}'
                            : '/o/family/${r.ref}',
                      ),
                    ),
                  if (x != null)
                    Item(
                      lead: const Glyph(Ph.tag, size: 44),
                      title: x.name,
                      sub:
                          '${money(x.price)}, ${s.provider(x.sellerId)?.name ?? ''}',
                      go: true,
                      onTap: () => context.push('/o/provider/${x.sellerId}'),
                    ),
                ], indent: 74),
              ],
            ),
          ),
          if (b != null)
            Section(
              'The appointment',
              children: [
                Rows([DeskBookingRow(b)], indent: 84),
                if (refund && r.open && s.can(Area.money)) ...[
                  gap(12),
                  Pad(
                    child: s.canRefund(b)
                        ? Btn(
                            'Agree a refund',
                            () => refundSheet(
                              context,
                              b.id,
                              after: (n) =>
                                  close('${money(n)} goes back to you.'),
                            ),
                            icon: Ph.arrowUUpLeft,
                          )
                        : Text(
                            b.owed || b.refunded
                                ? 'A refund was already agreed for this visit.'
                                : 'The provider has not marked this visit as paid, so there is nothing to send back yet.',
                            style: T.body.copyWith(color: c.soft),
                          ),
                  ),
                ],
              ],
            ),
          if (v != null)
            Section(
              'The review',
              children: [
                ReviewRow(v),
                if (s.can(Area.safety))
                  Pad(
                    child: Btn(
                      v.hidden ? 'Show it again' : 'Hide this review',
                      () => context.act.hideReview(v, !v.hidden),
                      second: true,
                    ),
                  ),
              ],
            ),
          if (!r.open)
            Pad(
              top: 16,
              child: Text(
                'Closed. You answered: ${r.answer}',
                style: T.body.copyWith(color: c.soft),
              ),
            )
          else if (mine)
            Pad(
              top: 16,
              child: Btn(
                refund ? 'Say no to the refund' : 'Answer and close',
                () => writeSheet(
                  context,
                  title: refund ? 'Say no to the refund' : 'Answer and close',
                  label: 'Sent to ${r.fromName}',
                  yes: 'Send and close',
                  help: refund
                      ? 'Explain why, in plain words.'
                      : 'Say what you did, without naming the other person.',
                  ready: refund
                      ? const [
                          'The visit took place as booked, so there is no refund.',
                          'It was cancelled too late for a refund.',
                        ]
                      : const [
                          'Thank you. We have dealt with this.',
                          'Thank you. We looked and found nothing against our rules.',
                        ],
                  done: close,
                ),
                second: true,
              ),
            ),
          Side(
            CaseCard(
              r.area,
              r.id,
              title: '${refund ? 'Refund' : 'Report'}: ${r.aboutName}',
              route: '/o/report/${r.id}',
            ),
          ),
        ]),
      ],
    );
  }
}
