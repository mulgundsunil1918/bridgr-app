import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/photo.dart';
import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import 'also.dart';
import 'shared.dart';

const visitKinds = [
  'Check-up',
  'Illness',
  'Emergency',
  'Admitted',
  'Surgery',
  'Other',
];

/// A stay has a day of going home.
bool isStay(String kind) => kind == 'Admitted' || kind == 'Surgery';

List<HealthRecord> visitsOf(Store s, Member m) =>
    s.records
        .where((r) => r.memberId == m.id && r.type == RecordType.hospital)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

String stayText(HealthRecord r) => r.until == null
    ? When.full(r.date)
    : '${When.date(r.date)} to ${When.full(r.until!)}';

/// Every visit to a hospital or clinic, wherever it was.
class VisitsPage extends StatelessWidget {
  const VisitsPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final s = context.store, m = s.family.member(id);
    if (m == null) return const Missing(home: '/f/tools');
    final all = visitsOf(s, m);
    final today = day(s.now);
    final next = followUps(s, m)..sort((a, b) => a.again!.compareTo(b.again!));
    Widget row(HealthRecord r, {bool again = false}) => Item(
      lead: DateBlock(
        again ? r.again! : r.date,
        tone: again ? toneOf(m, s.now) : ToneName.plain,
      ),
      title: r.title,
      sub: again
          ? [
              r.again!.isBefore(today)
                  ? 'This day has passed'
                  : When.near(r.again!, s.now),
              if (r.from.isNotEmpty) r.from,
            ].join(', ')
          : [stayText(r), if (r.from.isNotEmpty) r.from].join(', '),
      note: again || r.note.isEmpty ? null : r.note,
      noteLines: 1,
      go: true,
      onTap: () => context.push('/f/record/${r.id}'),
    );
    return Screen(
      home: '/f/tools',
      width: deskWidth,
      tone: toneOf(m, s.now),
      doodles: const [Dood.plane],
      title: 'Hospital visits',
      lead: 'Any hospital or clinic ${m.name} went to',
      seam: OneCard([
        Choice(
          Ph.plus,
          'Add a visit',
          () => visitSheet(context, m),
          sub: 'Past or recent',
          tone: toneOf(m, s.now),
        ),
        Choice(Ph.path, 'Roadmap', () {
          s.change(() => s.memberId = m.id);
          context.push('/f/journey');
        }, sub: 'Each visit is on it'),
        Choice(Ph.folderOpen, tr('Records'), () {
          s.change(() => s.memberId = m.id);
          context.go('/f/records');
        }, sub: 'Notes and papers'),
      ]),
      children: [
        gap(4),
        if (all.isEmpty)
          Blank(
            'No visits yet',
            'Write down where you went, why, and what the doctor advised. Add a photo of the papers if you have them.',
            action: 'Add a hospital visit',
            onAction: () => visitSheet(context, m),
          )
        else
          Cols([
            if (next.isNotEmpty)
              Side(
                Section(
                  'Follow-ups',
                  children: [
                    Rows([
                      for (final r in next) row(r, again: true),
                    ], indent: 84),
                  ],
                ),
              ),
            Section(
              'All visits',
              children: [
                Rows([for (final r in all) row(r)], indent: 84),
              ],
            ),
          ]),
      ],
    );
  }
}

/// Writes a visit down, or changes one. [again] fills it in from an earlier
/// visit whose follow-up has come.
void visitSheet(
  BuildContext context,
  Member m, {
  HealthRecord? was,
  HealthRecord? again,
}) {
  final s = context.act, today = day(s.now);
  final from = was ?? again;
  final why = TextEditingController(
        text: again != null ? 'Follow-up: ${again.title}' : was?.title,
      ),
      where = TextEditingController(text: from?.from),
      doctor = TextEditingController(text: from?.doctor),
      note = TextEditingController(text: was?.note);
  var kind = was?.kind ?? 'Check-up';
  var at = was?.date ?? today;
  DateTime? until = was?.until, next = was?.again;
  String? img = was?.image;
  final also = <String>{};
  final first = m.dob ?? DateTime(2000);
  sheet(
    context,
    title: was == null ? 'A hospital visit for ${m.name}' : 'Change this visit',
    body: (ctx, set) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Labelled(
          'What kind?',
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final k in visitKinds)
                Pick(k, kind == k, () => set(() => kind = k)),
            ],
          ),
        ),
        Labelled(
          isStay(kind) ? 'Went in on' : 'Date',
          DateField(
            at,
            (d) => set(() {
              at = d;
              if (until != null && until!.isBefore(d)) until = null;
              if (next != null && !next!.isAfter(d)) next = null;
            }),
            key: const ValueKey('visit.at'),
            first: first,
            last: today,
            show: When.full,
          ),
        ),
        if (isStay(kind))
          Labelled(
            'Went home on',
            DateField(
              until,
              (d) => set(() => until = d),
              key: const ValueKey('visit.until'),
              first: at,
              last: today,
              hint: 'Leave empty if still there',
              show: When.full,
            ),
          ),
        Labelled(
          'Why?',
          Input(why, label: 'Why?', hint: 'For example, fever and cough'),
        ),
        Labelled(
          'Hospital or clinic',
          Input(where, label: 'Hospital or clinic', hint: 'Its name'),
        ),
        Labelled(
          'Doctor',
          Input(doctor, label: 'Doctor', hint: 'If you remember'),
        ),
        Labelled(
          'What did they find and advise?',
          Input(
            note,
            label: 'What did they find and advise?',
            hint: 'Tests, medicines, what to watch for',
            lines: 3,
          ),
        ),
        Labelled(
          'Come back on',
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DateField(
                next,
                (d) => set(() => next = d),
                key: const ValueKey('visit.next'),
                first: addDays(at, 1),
                last: addDays(today, 730),
                hint: 'If a follow-up was given',
                show: When.full,
              ),
              if (next != null)
                Quiet('No follow-up', () => set(() => next = null)),
            ],
          ),
          help: 'It will show on the roadmap.',
        ),
        if (img != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(R.md),
              child: Image.memory(
                base64Decode(img!),
                height: 150,
                fit: BoxFit.cover,
                semanticLabel: 'The papers from this visit',
              ),
            ),
          ),
        Btn(
          img == null
              ? (canScan
                    ? 'Scan or add the papers'
                    : 'Add a photo of the papers')
              : 'Change the picture',
          () async {
            final x = await pickPhoto(ctx, paper: true);
            if (x != null && ctx.mounted) set(() => img = x);
          },
          second: true,
          icon: Ph.camera,
        ),
        gap(8),
        if (was == null) AlsoFor(s.bornWith(m), also, () => set(() {}), top: 4),
        Btn(tr('Save'), () async {
          final all = [m, ...s.bornWith(m).where((x) => also.contains(x.id))];
          final fresh = [
            for (final x in all)
              HealthRecord(
                id: s.newId('r'),
                memberId: x.id,
                type: RecordType.hospital,
                title: why.text.trim().isEmpty ? kind : why.text.trim(),
                date: x.dob != null && at.isBefore(x.dob!) ? x.dob! : at,
                note: note.text.trim(),
                from: where.text.trim(),
                image: img,
                kind: kind,
                doctor: doctor.text.trim(),
                until: isStay(kind) ? until : null,
                again: next,
              ),
          ];
          s.change(() {
            // A saved record is never written over, only replaced.
            if (was != null) s.records.removeWhere((r) => r.id == was.id);
            s.records.addAll(fresh);
          });
          await s.save();
          if (!ctx.mounted) return;
          Navigator.pop(ctx);
          if (s.lastSaveFailed) {
            s.change(() {
              s.records.removeWhere(fresh.contains);
              if (was != null) s.records.add(was);
            });
            if (context.mounted) {
              say(
                context,
                'There is no room left on this device for more photos. The visit was not saved.',
              );
            }
          } else if (context.mounted) {
            if (was != null) {
              context.replace('/f/record/${fresh.first.id}');
            }
            const text = 'Saved in the records and on the roadmap';
            was != null
                ? say(context, text)
                : kept(
                    context,
                    s,
                    () => s.records.removeWhere(fresh.contains),
                    text,
                  );
          }
        }),
      ],
    ),
  );
}

/// What one record looks like on the road. Papers from the same day and the
/// same place share a stop with the visit they came from.
class RoadVisit {
  const RoadVisit(this.main, this.papers);
  final HealthRecord main;
  final int papers;
}

List<RoadVisit> roadVisits(Store s, Member m) {
  int rank(HealthRecord r) => switch (r.type) {
    RecordType.hospital => 0,
    RecordType.visit => 1,
    _ => 2,
  };
  // Vaccines already stand on the road as steps of the plan.
  final all =
      s.records
          .where((r) => r.memberId == m.id && r.type != RecordType.vaccine)
          .toList()
        ..sort((a, b) {
          final d = day(a.date).compareTo(day(b.date));
          return d != 0 ? d : rank(a).compareTo(rank(b));
        });
  final out = <RoadVisit>[];
  for (final r in all) {
    final last = out.lastOrNull;
    if (last != null &&
        rank(r) == 2 &&
        daysBetween(last.main.date, r.date) == 0) {
      out.last = RoadVisit(last.main, last.papers + 1);
    } else {
      out.add(RoadVisit(r, 0));
    }
  }
  return out;
}

/// A follow-up that nobody has gone to yet. After a month it is let go.
List<HealthRecord> followUps(Store s, Member m) => [
  for (final r in visitsOf(s, m))
    if (r.again case final d?)
      if (daysBetween(d, s.now) <= 30 &&
          !visitsOf(
            s,
            m,
          ).any((x) => x.id != r.id && !x.date.isBefore(addDays(d, -7))))
        r,
];

Stage stageOn(Member m, DateTime d) => CarePlan.stageOf(m, d);
