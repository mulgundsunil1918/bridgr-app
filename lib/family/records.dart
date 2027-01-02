import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../app/photo.dart';
import '../app/portrait.dart';
import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/content.dart';
import '../domain/growth.dart';
import '../domain/models.dart';
import '../domain/nudge.dart';
import '../domain/pregnancy.dart';
import '../domain/store.dart';
import 'also.dart';
import 'care.dart' show shareSheet;
import 'keeps.dart';
import 'paper.dart';
import 'shared.dart';
import 'visits.dart';

/// Papers a doctor often asks for, that are not here yet.
List<(String, RecordType)> worthKeeping(Store s, Member m) {
  if (s.grieving(m) || s.picks[_hide(m)] != null) return const [];
  final mine = s.records.where((r) => r.memberId == m.id);
  bool has(RecordType t, String words) => mine.any(
    (r) =>
        r.type == t && t != RecordType.other ||
        words
            .split(' ')
            .any((w) => '${r.title} ${r.note}'.toLowerCase().contains(w)),
  );
  final birth = m.birthDate != null;
  return [
    for (final (title, type, words) in [
      if (m.isChild) ...[
        ('Vaccine card', RecordType.vaccine, 'card'),
        ('Discharge papers from birth', RecordType.other, 'discharge'),
        ('Birth certificate', RecordType.other, 'certificate'),
      ] else ...[
        if (m.isPregnant)
          ('Mother and child card (MCP)', RecordType.other, 'mcp card'),
        ('Blood test reports', RecordType.lab, 'blood'),
        ('Scan reports', RecordType.scan, 'scan'),
        if (birth && !m.isPregnant)
          ('Discharge papers from birth', RecordType.other, 'discharge'),
        ('Latest prescription', RecordType.prescription, 'prescription'),
      ],
    ])
      if (!has(type, words)) (title, type),
  ].take(3).toList();
}

String _hide(Member m) => 'papers.hide.${m.id}';

/// Records are looked through by hand until there are this many.
const manyRecords = 5;

class RecordsPage extends StatefulWidget {
  const RecordsPage({super.key});
  @override
  State<RecordsPage> createState() => _RecordsPageState();
}

class _RecordsPageState extends State<RecordsPage> {
  RecordType? type;
  final q = TextEditingController();
  String? who;

  @override
  void dispose() {
    q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, m = s.member;
    // Someone else’s records start from the top.
    if (who != m.id) {
      who = m.id;
      type = null;
      q.clear();
    }
    final all = s.records.where((r) => r.memberId == m.id).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final many = all.length >= manyRecords;
    final list = [
      for (final r in all)
        if (!many || ((type == null || r.type == type) && holds(r, q.text))) r,
    ];
    final years = {for (final r in list) r.date.year};
    final keep = worthKeeping(s, m);
    return Screen(
      back: false,
      tone: ToneName.plain,
      doodles: const [Dood.leaf, Dood.star, Dood.heart],
      title: tr('Records'),
      top: const Align(alignment: Alignment.centerLeft, child: WhoRow()),
      seam: OneCard([
        Choice(
          Ph.hospital,
          tr('Hospital visits'),
          () => context.push('/f/visits/${m.id}'),
          sub: _visits(s, m),
        ),
        Choice(
          Ph.identificationCard,
          tr('One-page summary'),
          () => context.push('/f/summary/${m.id}'),
          sub: 'Show it to any doctor',
        ),
        Choice(
          Ph.shareNetwork,
          tr('Who can see'),
          () => context.push('/f/sharing'),
          sub: _seen(s),
        ),
      ]),
      children: [
        gap(16),
        Cols([
          Side(
            Pad(
              bottom: 16,
              child: Btn(
                'Add a record',
                () => addRecord(context, m),
                icon: Ph.plus,
              ),
            ),
          ),
          if (many) ...[
            Pad(
              bottom: 8,
              child: Input(
                q,
                label: 'Search these records',
                hint: 'Search by name, doctor or clinic',
                onChanged: (_) => setState(() {}),
              ),
            ),
            PickRow([
              Pick('All', type == null, () => setState(() => type = null)),
              for (final t in RecordType.values)
                if (all.any((r) => r.type == t))
                  Pick(t.many, type == t, () => setState(() => type = t)),
            ]),
            gap(8),
          ],
          if (all.isEmpty)
            const Blank(
              'No records yet',
              'Keep reports, prescriptions and vaccine cards here. Notes from Bridgr visits appear by themselves.',
            )
          else if (list.isEmpty)
            Blank(
              'Nothing found',
              'Try one short word, or look at all the records.',
              action: 'Show all',
              onAction: () => setState(() {
                type = null;
                q.clear();
              }),
            )
          else
            for (final (i, y) in years.indexed) ...[
              if (years.length > 1)
                Pad(
                  top: i == 0 ? 0 : 16,
                  bottom: 8,
                  child: Semantics(
                    header: true,
                    child: Text(
                      '$y',
                      style: T.head.copyWith(color: context.c.ink),
                    ),
                  ),
                ),
              Rows([
                for (final r in list)
                  if (r.date.year == y) RecordRow(r),
              ], indent: 78),
            ],
          if (keep.isNotEmpty)
            Side(
              Section(
                'Worth keeping here',
                action: 'Hide',
                onAction: () {
                  s.change(() => s.picks[_hide(m)] = '1');
                  kept(context, s, () => s.picks.remove(_hide(m)), 'Hidden');
                },
                children: [
                  Rows([
                    for (final (title, type) in keep)
                      Item(
                        lead: Glyph(recordIcon(type)),
                        title: title,
                        trail: Icon(Ph.plus, size: 18, color: context.c.soft),
                        onTap: () =>
                            addRecord(context, m, title: title, type: type),
                      ),
                  ], indent: 78),
                ],
              ),
            ),
        ]),
      ],
    );
  }

  static String _visits(Store s, Member m) {
    final n = visitsOf(s, m).length;
    return n == 0 ? 'Add the first one' : '$n written down';
  }

  static String _seen(Store s) {
    final n = s.grants
        .where((g) => g.familyId == s.familyId && !g.until.isBefore(day(s.now)))
        .map((g) => g.providerId)
        .toSet()
        .length;
    return n == 0 ? 'Only you' : 'You and ${count(n, 'provider')}';
  }
}

/// Every word that was typed is somewhere in the record.
bool holds(HealthRecord r, String q) {
  final all =
      '${r.title} ${r.from} ${r.doctor} ${r.note} ${r.kind} ${r.type.label}'
          .toLowerCase();
  return q.toLowerCase().split(' ').every(all.contains);
}

/// One record in a list, with its own photo when it has one.
class RecordRow extends StatelessWidget {
  const RecordRow(this.r, {super.key, this.onTap});
  final HealthRecord r;

  /// Opens the record when nothing else is given.
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Item(
    lead: r.image == null
        ? Glyph(recordIcon(r.type), tone: ToneName.plain)
        : ClipRRect(
            borderRadius: BorderRadius.circular(R.sm),
            child: Image.memory(
              photoBytes(r.image!),
              width: 36,
              height: 48,
              cacheWidth: 144,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              gaplessPlayback: true,
              excludeFromSemantics: true,
            ),
          ),
    title: r.title,
    sub: [When.full(r.date), if (r.from.isNotEmpty) r.from].join(', '),
    note: r.note,
    noteLines: 2,
    go: true,
    onTap: onTap ?? () => context.push('/f/record/${r.id}'),
  );
}

/// The paper itself, as large as the screen. Pinch or scroll to read it.
Future<void> showPaper(BuildContext context, HealthRecord r) => showDialog(
  context: context,
  builder: (ctx) => Dialog.fullscreen(
    backgroundColor: ctx.c.ground,
    child: SafeArea(
      child: Column(
        children: [
          Pad(
            top: 8,
            bottom: 8,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    r.title,
                    style: T.head.copyWith(color: ctx.c.ink),
                  ),
                ),
                IconAct(Ph.x, 'Close', () => Navigator.pop(ctx)),
              ],
            ),
          ),
          Expanded(
            child: InteractiveViewer(
              maxScale: 6,
              child: Center(
                child: Image.memory(
                  photoBytes(r.image!),
                  semanticLabel: 'Photo of ${r.title}',
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  ),
);

/// Adds a paper to someone’s records, or changes one. From a visit, it already
/// knows the day and the place.
void addRecord(
  BuildContext context,
  Member m, {
  HealthRecord? visit,
  HealthRecord? was,
  String title = '',
  RecordType? type,
}) {
  final name = TextEditingController(text: was?.title ?? title),
      note = TextEditingController(text: was?.note),
      from = TextEditingController(text: was?.from ?? visit?.from);
  var t = was?.type ?? type ?? RecordType.lab;
  final s = context.act;
  var at = was?.date ?? visit?.date ?? day(s.now);
  var img = was?.image;
  final also = <String>{};
  sheet(
    context,
    title: was == null ? 'Add a record for ${m.name}' : 'Change this record',
    body: (ctx, set) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (img != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(R.md),
            child: Image.memory(
              photoBytes(img!),
              height: 160,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              semanticLabel: 'The photo of this record',
            ),
          ),
          gap(8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Pick('Add another page', false, () async {
                final x = await pickPhoto(ctx, paper: true);
                if (x == null) return;
                final both = await compute(joinPages, [
                  photoBytes(img!),
                  photoBytes(x),
                ]);
                if (!ctx.mounted) return;
                both == null
                    ? say(ctx, 'That is too many pages for one record.')
                    : set(() => img = both);
              }, icon: Ph.plus),
              Pick('Remove the photo', false, () => set(() => img = null)),
            ],
          ),
        ] else
          Btn(
            canScan ? 'Scan or add a photo' : 'Add a photo',
            () async {
              final x = await pickPhoto(ctx, paper: true);
              if (x != null && ctx.mounted) set(() => img = x);
            },
            second: true,
            icon: Ph.camera,
          ),
        gap(16),
        Labelled(
          'Type',
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final x in RecordType.values)
                if (x != RecordType.hospital)
                  Pick(x.label, t == x, () => set(() => t = x))
                // A visit has questions of its own.
                else if (was == null && visit == null)
                  Pick(x.label, false, () {
                    Navigator.pop(ctx);
                    visitSheet(context, m);
                  }),
            ],
          ),
        ),
        Labelled(
          'Title',
          Input(name, label: 'Title', hint: 'For example, thyroid test'),
        ),
        Labelled(
          'Date',
          DateField(
            at,
            (d) => set(() => at = d),
            first: DateTime(1990),
            last: day(s.now),
            show: When.full,
          ),
        ),
        Labelled(
          'From',
          Input(from, label: 'From', hint: 'Clinic, lab or doctor'),
        ),
        Labelled('Notes', Input(note, label: 'Notes', lines: 2)),
        if (was == null) AlsoFor(s.bornWith(m), also, () => set(() {}), top: 4),
        Btn(tr('Save'), () async {
          final fresh = [
            for (final x in [m.id, ...also])
              HealthRecord(
                id: s.newId('r'),
                memberId: x,
                type: t,
                // Without a title it is found by what it is.
                title: name.text.trim().isEmpty
                    ? (t == RecordType.other ? 'Record' : t.label)
                    : name.text.trim(),
                date: at,
                note: note.text.trim(),
                from: from.text.trim(),
                image: img,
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
                'There is no room left on this device for more photos. The record was not saved.',
              );
            }
          } else if (context.mounted) {
            if (was != null) {
              context.replace('/f/record/${fresh.first.id}');
              say(context, 'Saved');
            } else {
              kept(context, s, () => s.records.removeWhere(fresh.contains));
            }
          }
        }),
      ],
    ),
  );
}

class RecordPage extends StatelessWidget {
  const RecordPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final r = s.records
        .where((r) => r.id == id && s.family.member(r.memberId) != null)
        .firstOrNull;
    if (r == null) return const Missing(home: '/f/records');
    final m = s.family.member(r.memberId)!;
    final visit = r.type == RecordType.hospital;
    // What a doctor wrote on Bridgr stays in their words.
    final theirs = s.bookings.any((b) => 'r_${b.id}' == r.id);
    final same = [
      if (visit)
        for (final x in s.records)
          if (x.id != r.id &&
              x.memberId == r.memberId &&
              x.type != RecordType.hospital &&
              daysBetween(x.date, r.date) == 0)
            x,
    ];
    final facts = [
      if (visit) ...[
        ('Kind', r.kind),
        if (r.until != null) ('Stay', stayText(r)),
        if (r.from.isNotEmpty) ('Hospital', r.from),
        if (r.doctor.isNotEmpty) ('Doctor', r.doctor),
        if (r.again != null) ('Come back on', When.full(r.again!)),
      ] else ...[
        ('Type', r.type.label),
        ('Date', When.full(r.date)),
        if (r.from.isNotEmpty) ('From', r.from),
      ],
      if (r.note.isNotEmpty) (visit ? 'Advice' : 'Notes', r.note),
    ];
    return Screen(
      home: '/f/records',
      tone: toneOf(m, s.now),
      doodles: const [Dood.leaf, Dood.star, Dood.heart],
      title: r.title,
      lead: '${r.type.label} for ${m.name}, ${When.full(r.date)}',
      actions: [
        if (!theirs)
          IconAct(
            Ph.note,
            visit ? 'Change this visit' : 'Change this record',
            () => visit
                ? visitSheet(context, m, was: r)
                : addRecord(context, m, was: r),
          ),
        IconAct(Ph.trash, 'Delete this record', () async {
          if (await confirm(
                context,
                title: 'Delete this record?',
                text: 'It will be removed from ${m.name}’s records.',
                yes: 'Delete',
                danger: true,
              ) &&
              context.mounted) {
            // The message outlives this page.
            final app = Navigator.of(context, rootNavigator: true).context;
            context.canPop() ? context.pop() : context.go('/f/records');
            s.change(() => s.records.remove(r));
            kept(app, s, () => s.records.add(r), 'Deleted');
          }
        }),
      ],
      children: [
        FactTable(facts),
        if (r.image != null) ...[
          Pad(
            top: 8,
            child: Semantics(
              button: true,
              label: 'Open the photo of ${r.title}',
              child: Material(
                color: c.surface,
                borderRadius: BorderRadius.circular(R.md),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => showPaper(context, r),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 420),
                    child: Image.memory(
                      photoBytes(r.image!),
                      width: double.infinity,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Center(child: Quiet('Open full size', () => showPaper(context, r))),
        ],
        if (same.isNotEmpty)
          Section(
            'Papers from that day',
            children: [
              Rows([for (final x in same) RecordRow(x)], indent: 78),
            ],
          ),
        gap(16),
        if (visit) ...[
          Pad(
            bottom: 8,
            child: Btn(
              'Add a report or prescription',
              () => addRecord(context, m, visit: r),
              icon: Ph.plus,
            ),
          ),
          Pad(
            bottom: 8,
            child: Btn(
              'See it on the roadmap',
              () {
                s.change(() => s.memberId = m.id);
                context.push('/f/journey');
              },
              second: true,
              icon: Ph.path,
            ),
          ),
        ],
        Pad(
          child: Btn(
            'Send or save as PDF',
            () => saveSheets(context, '${m.name}, ${r.title}', [
              SheetOfPaper([
                PaperHead(r.title, '${m.name}, ${When.full(r.date)}'),
                PaperPart('Details', facts),
              ]),
            ], photo: r.image),
            second: true,
            icon: Ph.filePdf,
          ),
        ),
      ],
    );
  }
}

class SummaryPage extends StatelessWidget {
  const SummaryPage(this.id, {super.key});
  final String id;

  static List<(String, String)> facts(Store s, Member m, [Family? family]) {
    final f = family ?? s.family;
    final plan = s.planFor(m, f);
    Measure? last(String k) =>
        (s.measures.where((x) => x.memberId == m.id && x.kind == k).toList()
              ..sort((a, b) => a.at.compareTo(b.at)))
            .lastOrNull;
    final w = last(m.isChild ? 'weight' : 'mumWeight'),
        h = last('length'),
        bp = last('bp');
    final vax = plan.where((i) => i.kind == PlanKind.vaccine);
    final stays = visitsOf(s, m).where((r) => isStay(r.kind)).take(5);
    final due = vax
        .where(
          (i) =>
              i.stateAt(s.now) == PlanState.overdue ||
              i.stateAt(s.now) == PlanState.now,
        )
        .map((i) => i.title);
    return [
      if (m.dob != null)
        (
          'Age',
          '${ageInWords(m.dob!, s.now)}, born ${When.full(m.dob!)}${m.bornAt == null ? '' : ' at ${When.minutes(m.bornAt!)}'}',
        ),
      if (m.isPregnant)
        (
          'Pregnancy',
          '${Pregnancy.weeksAt(m.edd!, s.now)} weeks, due ${When.full(m.edd!)}',
        ),
      if (m.birthDate != null && !m.isPregnant && !m.isChild)
        ('Last birth', When.full(m.birthDate!)),
      if (m.pretermWeeks != null) ('Born early', 'At ${m.pretermWeeks} weeks'),
      ('Blood group', m.blood.isEmpty ? 'Not added' : m.blood),
      ('Allergies', m.allergies.isEmpty ? 'None added' : m.allergies),
      ('Conditions', m.conditions.isEmpty ? 'None added' : m.conditions),
      if (w != null)
        (
          'Weight',
          '${w.value} kg on ${When.full(w.at)}${m.isChild && m.dob != null ? _pct('weight', m, w) : ''}',
        ),
      if (h != null)
        (
          'Height',
          '${h.value} cm on ${When.full(h.at)}${_pct('length', m, h)}',
        ),
      if (bp != null)
        (
          'Blood pressure',
          '${bp.value.round()}/${bp.value2!.round()} on ${When.full(bp.at)}',
        ),
      if (stays.isNotEmpty)
        (
          'Hospital stays',
          stays.map((r) => '${r.title}, ${When.full(r.date)}').join('; '),
        ),
      if (vax.isNotEmpty)
        ('Vaccines due', due.isEmpty ? 'None now' : due.join(', ')),
      if (vax.any((i) => i.stateAt(s.now) == PlanState.skipped))
        (
          'Vaccines skipped',
          vax
              .where((i) => i.stateAt(s.now) == PlanState.skipped)
              .map((i) => i.title)
              .join(', '),
        ),
    ];
  }

  static String _pct(String k, Member m, Measure x) {
    if (m.dob == null) return '';
    final at = Growth.rank(k, m, x.at, x.value);
    if (at.isEmpty) return '';
    return ' ($at centile, ${Growth.onFenton(m, x.at) ? 'Fenton' : 'WHO'})';
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, m = s.family.member(id);
    if (m == null) return const Missing(home: '/f/records');
    // Only on what the family hands over itself. A doctor who is given the
    // records on Bridgr does not see reminders.
    final daily = [
      for (final r in s.reminders)
        if (r.memberId == m.id && r.on) r.title,
    ];
    final f = [
      ...facts(s, m),
      if (daily.isNotEmpty) ('Daily reminders', daily.join('; ')),
      if (s.family.phone.isNotEmpty)
        ('Emergency contact', '${s.family.name}, ${s.family.phone}'),
    ];
    final asks = keepsOf(s, KeepKind.ask, m.id).where((x) => !x.done).toList();
    final recent =
        (s.records.where((r) => r.memberId == m.id).toList()
              ..sort((a, b) => b.date.compareTo(a.date)))
            .take(4);
    return Screen(
      home: '/f/records',
      tone: toneOf(m, s.now),
      art: MemberArt(m, s.now, width: 104),
      title: m.name,
      lead: 'Hold this up for any doctor, print it, or send it.',
      bottom: Btn(
        'Print or save as PDF',
        () => printPage(context, '${m.name}, health summary', [
          PaperHead(
            m.name,
            'Health summary, made on ${When.full(s.now)} by the family',
          ),
          PaperPart('Key details', f),
          if (recent.isNotEmpty)
            PaperPart('Recent records', [
              for (final r in recent)
                (
                  When.full(r.date),
                  '${r.title}${r.from.isEmpty ? '' : ', ${r.from}'}${r.note.isEmpty ? '' : '\n${r.note}'}',
                ),
            ]),
          if (asks.isNotEmpty)
            PaperPart('Questions to ask', [
              for (final (i, x) in asks.indexed) ('${i + 1}', x.text),
            ]),
        ]),
        icon: Ph.fileText,
      ),
      children: [
        Section(
          'Key details',
          top: 4,
          action: 'Edit',
          onAction: () => context.push('/f/member/${m.id}'),
          children: [FactTable(f)],
        ),
        if (recent.isNotEmpty)
          Section(
            'Recent records',
            children: [
              Rows([for (final r in recent) RecordRow(r)], indent: 78),
            ],
          ),
        gap(16),
        Pad(
          child: Btn(
            'Copy as text',
            () async {
              await Clipboard.setData(
                ClipboardData(
                  text:
                      '${m.name}\n${f.map((e) => '${e.$1}: ${e.$2}').join('\n')}',
                ),
              );
              if (context.mounted) say(context, 'Copied');
            },
            second: true,
            icon: Ph.copy,
          ),
        ),
        gap(16),
        Pad(
          child: Text(
            'Made on ${When.full(s.now)}',
            style: T.small.copyWith(color: c.faint),
          ),
        ),
      ],
    );
  }
}

class FactTable extends StatelessWidget {
  const FactTable(this.rows, {super.key});
  final List<(String, String)> rows;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Tile(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      pad: 8,
      child: Column(
        children: [
          for (final (i, (k, v)) in rows.indexed)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              decoration: BoxDecoration(
                border: i == 0 ? null : Border(top: BorderSide(color: c.line)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(k, style: T.small.copyWith(color: c.soft)),
                  ),
                  gap(12),
                  Expanded(
                    flex: 3,
                    child: Text(
                      v,
                      style: T.small.copyWith(
                        fontWeight: FontWeight.w600,
                        color: c.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class SharingPage extends StatelessWidget {
  const SharingPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, today = day(s.now);
    final list = s.grants
        .where((g) => g.familyId == s.familyId && !g.until.isBefore(today))
        .toList();
    final on = {for (final g in list) g.providerId};
    // Doctors this family already knows. A shop or a nanny needs no records.
    final known = {
      for (final b in s.bookings)
        if (b.familyId == s.familyId &&
            b.status != BookingStatus.cancelled &&
            !on.contains(b.providerId))
          b.providerId,
    }.map(s.provider).nonNulls.where((p) => !minds(p)).take(4);
    return Screen(
      home: '/f/records',
      title: 'Who can see records',
      lead: 'Only you, and the providers you choose, until the date shown.',
      children: [
        if (list.isEmpty)
          const Blank(
            'Nobody but you',
            'You can share when you book a visit, or from a provider’s page.',
            doodle: Dood.heart,
          )
        else
          Rows([
            for (final g in list)
              Item(
                lead: ProviderFace(s.provider(g.providerId)!, size: 52),
                title: s.provider(g.providerId)!.name,
                sub: '${s.family.member(g.memberId)?.name}’s records',
                note:
                    'Until ${When.full(g.until)}, ${g.until.isAfter(today) ? count(daysBetween(today, g.until), 'more day') : 'the last day'}',
                onTap: () => shareSheet(context, s.provider(g.providerId)!),
                trail: Btn(
                  'Stop',
                  () {
                    s.unshare(g);
                    say(
                      context,
                      'Stopped sharing',
                      undo: 'Undo',
                      onUndo: () => s.change(() => s.grants.add(g)),
                    );
                  },
                  small: true,
                  second: true,
                ),
              ),
          ], indent: 94),
        if (known.isNotEmpty)
          Section(
            'Share with someone you have booked',
            children: [
              Rows([
                for (final p in known)
                  Item(
                    lead: ProviderFace(p, size: 52),
                    title: p.name,
                    sub: roleOf(p),
                    go: true,
                    onTap: () => shareSheet(context, p),
                  ),
              ], indent: 94),
            ],
          ),
        Section(
          'What they see',
          children: [
            Rows([
              Item(
                lead: Icon(Ph.check, color: c.soft),
                title: 'They can see',
                sub:
                    'The summary, records and their photos, growth and vaccines of the person you share.',
              ),
              Item(
                lead: Icon(Ph.lock, color: c.soft),
                title: 'They never see',
                sub:
                    'Your periods, how you feel, the memory book, or anyone you did not share.',
              ),
            ], indent: 64),
          ],
        ),
      ],
    );
  }
}
