import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/content.dart';
import '../domain/growth.dart';
import '../domain/models.dart';
import '../domain/pregnancy.dart';
import '../domain/store.dart';
import 'keeps.dart';
import 'paper.dart';
import 'shared.dart';

class RecordsPage extends StatefulWidget {
  const RecordsPage({super.key});
  @override
  State<RecordsPage> createState() => _RecordsPageState();
}

class _RecordsPageState extends State<RecordsPage> {
  RecordType? type;

  @override
  Widget build(BuildContext context) {
    final s = context.store, m = s.member;
    final all = s.records.where((r) => r.memberId == m.id).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final list = all.where((r) => type == null || r.type == type).toList();
    return Screen(
      back: false,
      tone: ToneName.plain,
      doodles: const [Dood.leaf, Dood.star, Dood.heart],
      title: tr('Records'),
      top: const Align(alignment: Alignment.centerLeft, child: WhoRow()),
      children: [
        gap(14),
        Pad(child: Btn('Add a record', () => _add(context, m), icon: Ph.plus)),
        gap(12),
        Rows([
          Item(
            lead: const Glyph(Ph.identificationCard),
            title: 'One-page summary',
            sub: 'Show, print or copy it for any doctor',
            go: true,
            onTap: () => context.push('/f/summary/${m.id}'),
          ),
          Item(
            lead: const Glyph(Ph.question),
            title: 'Questions for the doctor',
            sub: 'Write them as they come',
            go: true,
            onTap: () => context.push('/f/ask'),
          ),
          Item(
            lead: const Glyph(Ph.shareNetwork, tone: ToneName.plain),
            title: 'Who can see records',
            sub: _seen(s),
            go: true,
            onTap: () => context.push('/f/sharing'),
          ),
        ], indent: 78),
        gap(18),
        if (all.isNotEmpty)
          PickRow([
            Pick('All', type == null, () => setState(() => type = null)),
            for (final t in RecordType.values)
              if (all.any((r) => r.type == t))
                Pick(t.label, type == t, () => setState(() => type = t)),
          ]),
        gap(6),
        if (list.isEmpty)
          const Blank(
            'No records yet',
            'Take a photo of a report or prescription. Notes from Bridgr visits appear here by themselves.',
          )
        else
          Rows([
            for (final r in list)
              Item(
                lead: Glyph(recordIcon(r.type), tone: ToneName.plain),
                title: r.title,
                sub:
                    '${When.full(r.date)}${r.from.isEmpty ? '' : ', ${r.from}'}',
                note: r.note.length > 80
                    ? '${r.note.substring(0, 78)}…'
                    : r.note,
                go: true,
                onTap: () => context.push('/f/record/${r.id}'),
              ),
          ], indent: 78),
      ],
    );
  }

  static String _seen(Store s) {
    final n = s.grants
        .where((g) => g.familyId == s.familyId && !g.until.isBefore(day(s.now)))
        .length;
    return n == 0 ? 'Only you' : 'You and ${count(n, 'provider')}';
  }

  void _add(BuildContext context, Member m) {
    final title = TextEditingController(),
        note = TextEditingController(),
        from = TextEditingController();
    var t = RecordType.lab;
    final s = context.act;
    var at = day(s.now);
    String? img, err;
    sheet(
      context,
      title: 'Add a record for ${m.name}',
      body: (ctx, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Labelled(
            'Type',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final x in RecordType.values)
                  Pick(x.label, t == x, () => set(() => t = x)),
              ],
            ),
          ),
          Labelled(
            'Title',
            Input(
              title,
              label: 'Title',
              hint: 'For example Thyroid test',
              error: err,
            ),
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
          if (img != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  base64Decode(img!),
                  height: 150,
                  fit: BoxFit.cover,
                  semanticLabel: 'Photo to attach',
                ),
              ),
            ),
          Btn(
            img == null ? 'Add a photo' : 'Change the photo',
            () async {
              try {
                final f = await ImagePicker().pickImage(
                  source: ImageSource.gallery,
                  maxWidth: 1100,
                  maxHeight: 1500,
                  imageQuality: 60,
                );
                if (f == null) return;
                final b = await f.readAsBytes();
                if (!ctx.mounted) return;
                if (b.length > 900 * 1024) {
                  say(context, 'That photo is too large. Try a closer crop.');
                  return;
                }
                set(() => img = base64Encode(b));
              } catch (_) {
                if (ctx.mounted)
                  say(
                    context,
                    'The photo could not be opened. Try another one.',
                  );
              }
            },
            second: true,
            icon: Ph.camera,
          ),
          gap(10),
          Btn(tr('Save'), () async {
            if (title.text.trim().isEmpty) {
              set(() => err = 'Give it a short title so you can find it later');
              return;
            }
            final r = HealthRecord(
              id: s.newId('r'),
              memberId: m.id,
              type: t,
              title: title.text.trim(),
              date: at,
              note: note.text.trim(),
              from: from.text.trim(),
              image: img,
            );
            s.change(() => s.records.add(r));
            await s.save();
            if (!ctx.mounted) return;
            Navigator.pop(ctx);
            if (s.lastSaveFailed) {
              s.change(() => s.records.remove(r));
              if (context.mounted)
                say(
                  context,
                  'There is no room left on this device for more photos. The record was not saved.',
                );
            }
          }),
        ],
      ),
    );
  }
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
    return Screen(
      home: '/f/records',
      tone: ToneName.plain,
      doodles: const [Dood.leaf, Dood.star, Dood.heart],
      title: r.title,
      lead:
          '${r.type.label} for ${s.family.member(r.memberId)!.name}, ${When.full(r.date)}',
      actions: [
        IconAct(Ph.trash, 'Delete this record', () async {
          if (await confirm(
                context,
                title: 'Delete this record?',
                text:
                    'It will be removed from ${s.family.member(r.memberId)!.name}’s records.',
                yes: 'Delete',
                danger: true,
              ) &&
              context.mounted) {
            context.canPop() ? context.pop() : context.go('/f/records');
            s.change(() => s.records.remove(r));
          }
        }),
      ],
      children: [
        if (r.from.isNotEmpty) Pad(bottom: 14, child: FactRow(Ph.user, r.from)),
        if (r.note.isNotEmpty)
          Pad(
            bottom: 20,
            child: SelectableText(r.note, style: T.body.copyWith(color: c.ink)),
          ),
        if (r.image != null)
          Pad(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: InteractiveViewer(
                child: Image.memory(
                  base64Decode(r.image!),
                  semanticLabel: 'Photo of ${r.title}',
                ),
              ),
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
          m.isChild ? 'Age' : 'Age',
          '${ageInWords(m.dob!, s.now)}, born ${When.full(m.dob!)}',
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
    final z = m.dob == null
        ? null
        : Growth.z(k, m.sex, Growth.ageOf(m, x.at), x.value);
    if (z == null) return '';
    final p = Growth.percentile(z);
    return p < 1
        ? ' (below 1st centile)'
        : (p > 99 ? ' (above 99th centile)' : ' (centile ${p.round()})');
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, m = s.family.member(id);
    if (m == null) return const Missing(home: '/f/records');
    final f = facts(s, m);
    final asks = keepsOf(s, KeepKind.ask, m.id).where((x) => !x.done).toList();
    final recent =
        (s.records.where((r) => r.memberId == m.id).toList()
              ..sort((a, b) => b.date.compareTo(a.date)))
            .take(4);
    return Screen(
      home: '/f/records',
      tone: toneOf(m, s.now),
      art: Person(lookOf(m, s.now), width: 104),
      title: m.name,
      lead: 'Hold this up for any doctor, print it, or send it.',
      bottom: Btn(
        'Print or save as PDF',
        () => printPage(context, '${m.name}, health summary', [
          PaperHead(
            m.name,
            'Health summary, made on ${When.full(s.now)} by the family',
          ),
          PaperPart('Key details', [
            ...f,
            if (s.family.phone.isNotEmpty)
              ('Emergency contact', '${s.family.name}, ${s.family.phone}'),
          ]),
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
        FactTable(f),
        if (s.family.phone.isNotEmpty)
          FactTable([
            ('Emergency contact', '${s.family.name}, ${s.family.phone}'),
          ]),
        if (recent.isNotEmpty)
          Section(
            'Recent records',
            children: [
              Rows([
                for (final r in recent)
                  Item(
                    title: r.title,
                    sub: '${When.full(r.date)}, ${r.from}',
                    note: r.note,
                  ),
              ]),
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
                      '${m.name}\n${f.map((e) => '${e.$1}: ${e.$2}').join('\n')}\nEmergency contact: ${s.family.name} ${s.family.phone}',
                ),
              );
              if (context.mounted) say(context, 'Copied');
            },
            second: true,
            icon: Ph.copy,
          ),
        ),
        gap(8),
        Pad(
          child: Quiet(
            'Edit these details',
            () => context.push('/f/member/${m.id}'),
          ),
        ),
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
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      pad: 8,
      child: Column(
        children: [
          for (final (i, (k, v)) in rows.indexed)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 10),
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
    final s = context.store, c = context.c;
    final list = s.grants
        .where((g) => g.familyId == s.familyId && !g.until.isBefore(day(s.now)))
        .toList();
    return Screen(
      home: '/f/records',
      title: 'Who can see records',
      lead:
          'A provider sees one person’s records, only after you share them, and only until the date below.',
      children: [
        if (list.isEmpty)
          const Blank(
            'Nobody but you',
            'You can share when you book a visit, or from a provider’s page.',
          )
        else
          Rows([
            for (final g in list)
              Item(
                lead: ArchPortrait(
                  name: s.provider(g.providerId)!.name,
                  tone: c.tone(
                    needOf(s.provider(g.providerId)!.specialty).tone,
                  ),
                ),
                title: s.provider(g.providerId)!.name,
                sub:
                    '${s.family.member(g.memberId)?.name}’s records, until ${When.full(g.until)}',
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
          ], indent: 80),
      ],
    );
  }
}
