import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../app/photo.dart';
import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import 'also.dart';
import '../domain/cycle.dart';
import 'paper.dart';
import 'shared.dart';

/// Small things a family keeps for itself. No provider and no one at Bridgr
/// ever sees them.

Iterable<Keep> keepsOf(Store s, KeepKind k, [String? memberId]) =>
    s.keeps.where(
      (x) =>
          x.familyId == s.familyId &&
          x.kind == k &&
          (memberId == null || x.memberId == memberId),
    );

Keep newKeep(Store s, KeepKind k, String text, {String? of, DateTime? at}) =>
    Keep(s.newId('k'), s.familyId, of ?? s.member.id, k, text, at ?? s.now);

void dropKeep(BuildContext context, Keep k, [String word = 'Removed']) {
  final s = context.act;
  s.change(() => s.keeps.remove(k));
  say(
    context,
    word,
    undo: 'Undo',
    onUndo: () => s.change(() => s.keeps.add(k)),
  );
}

/// Asks for one line of text.
void writeLine(
  BuildContext context, {
  required String title,
  required String hint,
  required void Function(String) onSave,
}) {
  final t = TextEditingController();
  String? err;
  sheet(
    context,
    title: title,
    body: (ctx, set) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Input(t, label: title, hint: hint, error: err, lines: 2),
        gap(16),
        Btn(tr('Save'), () {
          if (t.text.trim().isEmpty) {
            set(() => err = 'Write a few words first');
            return;
          }
          onSave(t.text.trim());
          Navigator.pop(ctx);
        }),
      ],
    ),
  );
}

/// A line to tick.
class TickRow extends StatelessWidget {
  const TickRow(
    this.text,
    this.on,
    this.onTap, {
    super.key,
    this.sub,
    this.trail,
  });
  final String text;
  final bool on;
  final VoidCallback onTap;
  final String? sub;
  final Widget? trail;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return MergeSemantics(
      child: Semantics(
        checked: on,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: on ? c.ink : c.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: on ? c.ink : c.faint, width: 2),
                  ),
                  child: on ? Icon(Ph.check, size: 17, color: c.surface) : null,
                ),
                gap(16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        text,
                        style: T.body.copyWith(
                          height: 1.3,
                          color: on ? c.faint : c.ink,
                        ),
                      ),
                      if (sub != null && sub!.isNotEmpty)
                        Text(sub!, style: T.small.copyWith(color: c.soft)),
                    ],
                  ),
                ),
                ?trail,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---- Questions for the doctor -----------------------------------------------

class AskPage extends StatelessWidget {
  const AskPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store, m = s.member, c = context.c;
    final list = keepsOf(s, KeepKind.ask, m.id).toList()
      ..sort((a, b) => a.at.compareTo(b.at));
    final open = list.where((x) => !x.done).toList();
    void add() => writeLine(
      context,
      title: 'Your question',
      hint: 'For example, is this rash normal?',
      onSave: (t) =>
          s.change(() => s.keeps.add(newKeep(s, KeepKind.ask, t, of: m.id))),
    );
    return Screen(
      home: '/f/tools',
      tone: ToneName.care,
      doodles: const [Dood.cloud],
      title: 'Questions for the doctor',
      lead: 'Write them as they come. They wait here for the visit.',
      top: const Align(alignment: Alignment.centerLeft, child: WhoRow()),
      bottom: Btn('Add a question', add, icon: Ph.plus),
      children: [
        gap(12),
        if (list.isEmpty)
          Blank(
            'Nothing to ask yet',
            'The best questions come at 2 in the morning. Keep them here for ${m.name}’s next visit.',
          )
        else ...[
          Rows([
            for (final x in [...open, ...list.where((x) => x.done)])
              TickRow(
                x.text,
                x.done,
                () => s.change(() => x.done = !x.done),
                trail: IconAct(Ph.trash, 'Remove', () => dropKeep(context, x)),
              ),
          ], indent: 58),
          if (open.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 0, 0),
                child: Quiet('Copy the list', () async {
                  await Clipboard.setData(
                    ClipboardData(
                      text: [
                        for (final (i, x) in open.indexed)
                          '${i + 1}. ${x.text}',
                      ].join('\n'),
                    ),
                  );
                  if (context.mounted) say(context, 'Copied');
                }),
              ),
            ),
          Pad(
            top: 8,
            child: Text(
              'Tick a question once it is answered. If something feels urgent, do not keep it for the visit.',
              style: T.small.copyWith(color: c.faint),
            ),
          ),
        ],
      ],
    );
  }
}

// ---- Hospital bag -----------------------------------------------------------

const bagList = {
  'For you': [
    'Two or three loose nighties that open in front',
    'Maternity pads and dark underwear',
    'Feeding bras',
    'Slippers, shawl and socks',
    'Toothbrush, comb, hair tie, lip balm',
    'Water bottle and dry snacks',
    'Phone charger with a long wire',
  ],
  'For the baby': [
    'Soft cotton clothes, already washed',
    'Two caps and socks',
    'Cotton nappies or newborn diapers',
    'Two soft sheets to wrap in',
    'Cotton or soft cloths for cleaning',
  ],
  'Papers': [
    'Pregnancy file, scans and blood group report',
    'ID and insurance card',
    'Mother and child protection card',
    'Phone numbers written on paper',
  ],
  'For the person with you': [
    'A change of clothes and a light blanket',
    'Some cash and a card',
  ],
};

class BagPage extends StatelessWidget {
  const BagPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final mum = s.mother;
    if (mum == null) return const Missing(home: '/f/tools');
    final kept = {for (final x in keepsOf(s, KeepKind.bag)) x.text: x};
    final known = {for (final l in bagList.values) ...l};
    final own = kept.values.where((x) => !known.contains(x.text)).toList();
    final all = known.length + own.length;
    final done = kept.values.where((x) => x.done).length;
    void tick(String t) => s.change(() {
      final x = kept[t];
      if (x == null) {
        s.keeps.add(newKeep(s, KeepKind.bag, t, of: mum.id)..done = true);
      } else {
        x.done = !x.done;
      }
    });
    return Screen(
      home: '/f/tools',
      tone: ToneName.mother,
      width: deskWidth,
      doodles: const [Dood.balloon],
      title: 'Hospital bag',
      lead: done == all
          ? 'All packed. Put it by the door.'
          : '$done of $all packed. Aim to finish by 34 weeks.',
      bottom: Btn(
        'Add something else',
        () => writeLine(
          context,
          title: 'What else?',
          hint: 'For example, my own pillow',
          onSave: (t) => s.change(() {
            if (!kept.containsKey(t) && !known.contains(t)) {
              s.keeps.add(newKeep(s, KeepKind.bag, t, of: mum.id));
            }
          }),
        ),
        icon: Ph.plus,
      ),
      children: [
        Cols([
          for (final (i, e) in bagList.entries.indexed)
            _sideIf(
              i.isOdd,
              Section(
                e.key,
                top: 14,
                children: [
                  Rows([
                    for (final t in e.value)
                      TickRow(t, kept[t]?.done ?? false, () => tick(t)),
                  ], indent: 58),
                ],
              ),
            ),
          if (own.isNotEmpty)
            Section(
              'You added',
              top: 14,
              children: [
                Rows([
                  for (final x in own)
                    TickRow(
                      x.text,
                      x.done,
                      () => tick(x.text),
                      trail: IconAct(
                        Ph.trash,
                        'Remove',
                        () => dropKeep(context, x),
                      ),
                    ),
                ], indent: 58),
              ],
            ),
        ]),
      ],
    );
  }
}

Widget _sideIf(bool yes, Widget x) => yes ? Side(x) : x;

// ---- Birth wishes -----------------------------------------------------------

const wishList = <(String, List<String>)>[
  (
    'Who stays with you in labour?',
    ['My partner', 'My mother', 'A sister or friend', 'No one, thank you'],
  ),
  (
    'Pain relief',
    [
      'Offer it to me early',
      'I will ask when I want it',
      'I hope to manage without',
    ],
  ),
  (
    'Moving about',
    ['I want to walk and change position', 'I am happy to stay in bed'],
  ),
  (
    'Explaining things',
    ['Tell me each step first', 'Tell my companion', 'Only what I must decide'],
  ),
  (
    'When the baby is born',
    ['On my chest straight away', 'Dried and wrapped first, then to me'],
  ),
  (
    'Cutting the cord',
    ['Please wait a minute or more', 'My companion would like to cut it'],
  ),
  (
    'If I need a caesarean',
    ['I want my companion with me', 'Skin to skin as soon as possible'],
  ),
  (
    'Feeding',
    ['Help me breastfeed in the first hour', 'Ask me before giving anything'],
  ),
];

class WishesPage extends StatelessWidget {
  const WishesPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final mum = s.mother;
    if (mum == null) return const Missing(home: '/f/tools');
    final kept = keepsOf(s, KeepKind.wish).toList();
    bool on(String q, String a) => kept.any((x) => x.text == '$q|$a');
    void tap(String q, String a) => s.change(() {
      final was = kept.where((x) => x.text == '$q|$a').firstOrNull;
      if (was != null) {
        s.keeps.remove(was);
      } else {
        s.keeps.add(newKeep(s, KeepKind.wish, '$q|$a', of: mum.id));
      }
    });
    final own = kept.where((x) => x.text.startsWith('own|')).toList();
    final lines = [
      for (final (q, list) in wishList)
        if (list.any((a) => on(q, a)))
          (q, list.where((a) => on(q, a)).join('. ')),
      for (final x in own) ('Also', x.text.substring(4)),
    ];
    return Screen(
      home: '/f/tools',
      tone: ToneName.mother,
      width: deskWidth,
      doodles: const [Dood.leaf],
      title: 'Birth wishes',
      lead: 'What matters to you, on one page for the labour room.',
      bottom: lines.isEmpty
          ? null
          : Btn(
              'Print or save as PDF',
              () => printPage(context, 'Birth wishes, ${mum.name}', [
                PaperHead(
                  'Birth wishes',
                  '${mum.name}${mum.edd == null ? '' : ', due ${When.full(mum.edd!)}'}${mum.blood.isEmpty ? '' : ', blood group ${mum.blood}'}',
                ),
                PaperPart('My wishes', lines),
                Padding(
                  padding: const EdgeInsets.only(top: 28),
                  child: Text(
                    'These are wishes, not orders. If my baby or I are at risk, please do what is safest and tell me why.',
                    style: T.body.copyWith(color: Palette.day.ink),
                  ),
                ),
              ]),
              icon: Ph.fileText,
            ),
      children: [
        gap(4),
        const Note(
          'These are wishes, not orders. Births change course, and the team will do what is safest. Talk it through with your doctor before 36 weeks.',
        ),
        Cols([
          for (final (i, (q, list)) in wishList.indexed)
            _sideIf(
              i >= wishList.length ~/ 2,
              Section(
                q,
                top: 18,
                children: [
                  Pad(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final a in list)
                          Pick(a, on(q, a), () => tap(q, a)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Section(
            'Anything else',
            top: 18,
            action: 'Add',
            onAction: () => writeLine(
              context,
              title: 'Your wish',
              hint: 'For example, please play my songs',
              onSave: (t) => s.change(
                () => s.keeps.add(
                  newKeep(s, KeepKind.wish, 'own|$t', of: mum.id),
                ),
              ),
            ),
            children: [
              if (own.isEmpty)
                Pad(
                  child: Text(
                    'Prayers, music, food, language, someone to call first.',
                    style: T.body.copyWith(color: c.soft),
                  ),
                )
              else
                Rows([
                  for (final x in own)
                    Item(
                      title: x.text.substring(4),
                      trail: IconAct(
                        Ph.trash,
                        'Remove',
                        () => dropKeep(context, x),
                      ),
                    ),
                ]),
            ],
          ),
        ]),
      ],
    );
  }
}

// ---- Helping hands ----------------------------------------------------------

const _jobs = [
  'Cook one meal',
  'Hold the baby while I sleep',
  'Go to the medical shop',
  'Do one load of washing',
  'Come along to the doctor',
  'Play with the older child',
  'Do the night burping',
  'Skin to skin for an hour',
];

class HelpersPage extends StatelessWidget {
  const HelpersPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final list = keepsOf(s, KeepKind.task).toList()
      ..sort((a, b) => a.at.compareTo(b.at));
    final open = list.where((x) => !x.done).toList();
    final people = s.family.caregivers.map((g) => g.name).toList();
    void add(String t) =>
        s.change(() => s.keeps.add(newKeep(s, KeepKind.task, t)));
    final ideas = _jobs.where((j) => !open.any((x) => x.text == j)).toList();
    final ask = Btn(
      'Ask for help with something',
      () => writeLine(
        context,
        title: 'What would help?',
        hint: 'For example, pick up the scan report',
        onSave: add,
      ),
      icon: Ph.plus,
    );
    return Screen(
      home: '/f/family',
      width: deskWidth,
      tone: ToneName.plain,
      doodles: const [Dood.heart],
      title: 'Helping hands',
      lead: 'For fathers, grandparents and friends who ask what they can do.',
      bottom: context.isWide ? null : ask,
      children: [
        gap(8),
        Cols([
          if (list.isEmpty)
            const Blank(
              'Nothing on the list',
              'People want to help but do not know how. One small, clear job is easiest to say yes to.',
            )
          else
            Rows([
              for (final x in [...open, ...list.where((x) => x.done)])
                TickRow(
                  x.text,
                  x.done,
                  () => s.change(() => x.done = !x.done),
                  sub: x.who.isEmpty ? 'No one yet' : x.who,
                  trail: IconAct(
                    Ph.user,
                    'Who will do ${x.text}?',
                    () => _who(context, x, people),
                  ),
                ),
            ], indent: 58),
          if (open.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 0, 0),
                child: Quiet('Copy the list to send', () async {
                  await Clipboard.setData(
                    ClipboardData(
                      text:
                          'You asked how to help. Any one of these would mean a lot:\n${open.map((x) => '- ${x.text}${x.who.isEmpty ? '' : ' (${x.who})'}').join('\n')}',
                    ),
                  );
                  if (context.mounted)
                    say(context, 'Copied. Paste it in a chat');
                }),
              ),
            ),
          Side(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (context.isWide) Pad(child: ask),
                if (ideas.isNotEmpty)
                  Section(
                    'Ideas',
                    top: 16,
                    children: [
                      Pad(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final j in ideas)
                              Pick(j, false, () => add(j), icon: Ph.plus),
                          ],
                        ),
                      ),
                    ],
                  ),
                Section(
                  'Good to know',
                  top: 20,
                  children: [
                    Pad(
                      child: Text(
                        'Bring food, not advice. Hold the baby so the mother can sleep. Wash your hands first, and stay away if you have a cough or fever.',
                        style: T.body.copyWith(color: c.soft),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ]),
      ],
    );
  }

  void _who(BuildContext context, Keep x, List<String> people) {
    final s = context.act, t = TextEditingController(text: x.who);
    sheet(
      context,
      title: x.text,
      body: (ctx, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Labelled(
            'Who will do it?',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in people)
                  Pick(p, t.text == p, () => set(() => t.text = p)),
                SizedBox(
                  width: double.infinity,
                  child: Input(t, label: 'Name', hint: 'Or type a name'),
                ),
              ],
            ),
          ),
          Btn(tr('Save'), () {
            s.change(() => x.who = t.text.trim());
            Navigator.pop(ctx);
          }),
          gap(8),
          Btn(
            'Remove from the list',
            () {
              Navigator.pop(ctx);
              dropKeep(context, x);
            },
            second: true,
            danger: true,
          ),
        ],
      ),
    );
  }
}

// ---- Photo diary ------------------------------------------------------------

const firstsList = [
  'First smile',
  'Naming day',
  'First laugh',
  'Rolled over',
  'First rice',
  'Sat alone',
  'First tooth',
  'Crawled',
  'First word',
  'First steps',
  'First birthday',
  'First haircut',
  'First day at school',
];

const letterIdeas = [
  'My bump this week',
  'Your first scan picture',
  'Today I felt you move',
  'What I wish for you',
  'Who is waiting for you',
];

/// Opens the sheet that keeps a moment, already filled in if a milestone was
/// just ticked.
void addMoment(
  BuildContext context,
  Member m, {
  String text = '',
  KeepKind kind = KeepKind.moment,
  Keep? was,
}) {
  final letter = kind == KeepKind.letter;
  final s = context.act;
  final t = TextEditingController(text: was?.text ?? text);
  final had = {for (final x in keepsOf(s, kind, m.id)) x.text};
  var at = was?.at ?? day(s.now);
  String? img = was?.image, err;
  final also = <String>{};
  sheet(
    context,
    title: was != null
        ? 'Change this memory'
        : (letter ? 'Dear baby' : 'Add a memory'),
    body: (ctx, set) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Labelled(
          letter ? 'What would you like to say?' : 'What happened?',
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Input(
                t,
                label: 'What happened?',
                hint: 'In your own words',
                error: err,
                lines: letter ? 3 : 1,
                onChanged: (_) => set(() {}),
              ),
              gap(8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final f
                      in (letter ? letterIdeas : firstsList)
                          .where((f) => !had.contains(f))
                          .take(6))
                    Pick(f, t.text == f, () => set(() => t.text = f)),
                ],
              ),
            ],
          ),
        ),
        Labelled(
          'When',
          DateField(
            at,
            (d) => set(() => at = d),
            // A letter in a child's book was written before the birth.
            first:
                letter || m.dob == null || (was?.at.isBefore(m.dob!) ?? false)
                ? DateTime(2000)
                : m.dob!,
            last: day(s.now),
            show: When.full,
          ),
        ),
        if (img != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(R.md),
              child: Image.memory(
                base64Decode(img!),
                height: 170,
                fit: BoxFit.cover,
                semanticLabel: 'Photo to keep',
              ),
            ),
          ),
        Btn(
          img == null ? 'Add a photo' : 'Change the photo',
          () async {
            final x = await pickPhoto(ctx, side: 1000);
            if (x != null && ctx.mounted) set(() => img = x);
          },
          second: true,
          icon: Ph.camera,
        ),
        gap(8),
        if (was == null && !letter)
          AlsoFor(s.bornWith(m), also, () => set(() {}), top: 4),
        Btn(tr('Save'), () async {
          if (t.text.trim().isEmpty) {
            set(() => err = 'Write a few words first');
            return;
          }
          final fresh = [
            for (final x in [was?.memberId ?? m.id, ...also])
              Keep(
                was?.id ?? s.newId('k'),
                s.familyId,
                x,
                kind,
                t.text.trim(),
                at,
                image: img,
              ),
          ];
          s.change(() {
            s.keeps
              ..removeWhere((x) => x.id == was?.id)
              ..addAll(fresh);
          });
          await s.save();
          if (!ctx.mounted) return;
          Navigator.pop(ctx);
          if (s.lastSaveFailed) {
            s.change(() {
              s.keeps.removeWhere(fresh.contains);
              if (was != null) s.keeps.add(was);
            });
            if (context.mounted) {
              say(
                context,
                'There is no room left on this device for more photos. This one was not saved.',
              );
            }
          } else if (context.mounted) {
            kept(context, s, () {
              s.keeps.removeWhere(fresh.contains);
              if (was != null) s.keeps.add(was);
            }, 'Saved in the memory book');
          }
        }),
        if (was != null) ...[
          gap(8),
          Btn(
            'Remove from the book',
            () {
              Navigator.pop(ctx);
              dropKeep(context, was);
            },
            second: true,
            danger: true,
          ),
        ],
      ],
    ),
  );
}

/// Opens a kept memory to read, change or remove.
void editMemory(BuildContext context, Member m, Keep x) =>
    addMoment(context, m, kind: x.kind, was: x);

// ---- Milk teeth -------------------------------------------------------------

/// Numbered in pairs from the middle: odd on the child's right.
const _teeth = [
  ('front tooth', (8, 12), (6, 10)),
  ('side front tooth', (9, 13), (10, 16)),
  ('pointed tooth', (16, 22), (17, 23)),
  ('first back tooth', (13, 19), (14, 18)),
  ('second back tooth', (25, 33), (23, 31)),
];

(String, (int, int)) toothFacts(String code) {
  final up = code[0] == 'A', n = int.parse(code.substring(1));
  final t = _teeth[(n - 1) ~/ 2];
  return (
    '${up ? 'Upper' : 'Lower'} ${n.isOdd ? 'right' : 'left'} ${t.$1}',
    up ? t.$2 : t.$3,
  );
}

class TeethPage extends StatelessWidget {
  const TeethPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, m = s.family.member(id);
    if (m == null) return const Missing(home: '/f/tools');
    final out = {for (final x in keepsOf(s, KeepKind.tooth, id)) x.text: x};
    final age = m.dob == null ? 0 : daysBetween(m.dob!, s.now) ~/ 30.44;
    final list = out.values.toList()..sort((a, b) => b.at.compareTo(a.at));
    return Screen(
      home: '/f/tools',
      tone: ToneName.child,
      width: deskWidth,
      doodles: const [Dood.star],
      title: '${m.name}’s teeth',
      lead: '${count(out.length, 'milk tooth', 'milk teeth')} so far, of 20.',
      children: [
        gap(4),
        Cols([
          Tile(
            child: Center(
              heightFactor: 1,
              child: Column(
                children: [
                  LayoutBuilder(
                    builder: (_, box) => _Mouth(
                      math.min(box.maxWidth, 360),
                      out,
                      (code) => _tap(context, m, code, out[code]),
                    ),
                  ),
                  gap(8),
                  Text(
                    'Tap a tooth when you first see it.',
                    style: T.small.copyWith(color: c.soft),
                  ),
                ],
              ),
            ),
          ),
          if (out.isEmpty && age >= 18)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Note(
                'No tooth by 18 months? It is often just late, but let a dentist or paediatrician have a look.',
                tone: ToneName.alert,
                icon: Ph.warning,
              ),
            ),
          if (list.isNotEmpty)
            Side(
              Section(
                'Newest first',
                top: twoCols(context) ? 0 : 18,
                children: [
                  Rows([
                    for (final x in list)
                      Item(
                        title: toothFacts(x.text).$1,
                        sub:
                            '${When.full(x.at)}${m.dob == null || daysBetween(m.dob!, x.at) == 0 ? '' : ', at ${ageInWords(m.dob!, x.at)}'}',
                        onTap: () => _tap(context, m, x.text, x),
                      ),
                  ]),
                ],
              ),
            ),
          gap(16),
          Rows([
            Item(
              lead: const Glyph(Ph.bookOpen, tone: ToneName.child),
              title: 'Looking after milk teeth',
              sub: 'Brushing, toothpaste and the first dentist visit',
              go: true,
              onTap: () => context.push('/f/learn/teeth'),
            ),
          ], indent: 78),
        ]),
      ],
    );
  }

  void _tap(BuildContext context, Member m, String code, Keep? had) {
    final s = context.act, f = toothFacts(code);
    var at = had?.at ?? day(s.now);
    sheet(
      context,
      title: f.$1,
      body: (ctx, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Usually comes between ${f.$2.$1} and ${f.$2.$2} months. A few months either way is common.',
            style: T.body.copyWith(color: ctx.c.soft),
          ),
          gap(16),
          Labelled(
            'First seen on',
            DateField(
              at,
              (d) => set(() => at = d),
              first: m.dob ?? DateTime(2000),
              last: day(s.now),
              show: When.full,
            ),
          ),
          Btn(had == null ? 'It is here' : tr('Save'), () {
            s.change(() {
              s.keeps.removeWhere(
                (x) =>
                    x.kind == KeepKind.tooth &&
                    x.memberId == m.id &&
                    x.text == code,
              );
              s.keeps.add(newKeep(s, KeepKind.tooth, code, of: m.id, at: at));
            });
            Navigator.pop(ctx);
          }),
          if (had != null) ...[
            gap(8),
            Btn('Remove', () {
              Navigator.pop(ctx);
              dropKeep(context, had);
            }, second: true),
          ],
        ],
      ),
    );
  }
}

class _Mouth extends StatelessWidget {
  _Mouth(this.w, this.out, this.onTap);

  /// Every tooth is as wide as a thumb needs, and none lies on the next, so
  /// the jaws are drawn as long as that takes.
  static const _hit = 48.0;
  final double w;
  late final double _rx = w / 2 - _hit / 2;
  late final (double ry, List<double> turns) _arch = () {
    for (var ry = _rx * .8; ; ry += 2) {
      final turns = <double>[];
      var far = 0.0, was = Offset(0, -ry);
      for (var i = 1; i <= 900 && turns.length < 5; i++) {
        final a = i / 900 * math.pi / 2;
        final p = Offset(_rx * math.sin(a), -ry * math.cos(a));
        far += (p - was).distance;
        was = p;
        if (far >= (_hit + 2) * (turns.length + .5)) turns.add(a);
      }
      if (turns.length == 5) return (ry, turns);
    }
  }();
  final Map<String, Keep> out;
  final void Function(String) onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.c, h = (_arch.$1 + _hit / 2 + 24) * 2;
    return SizedBox(
      width: w,
      height: h,
      child: Stack(
        children: [
          for (final jaw in ['A', 'B'])
            for (var n = 1; n <= 10; n++) _tooth(c, jaw, n, h),
          for (final (t, y) in [('Upper', .36), ('Lower', .6)])
            Positioned(
              left: 0,
              right: 0,
              top: h * y,
              child: Center(
                child: Text(t, style: T.small.copyWith(color: c.faint)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _tooth(Palette c, String jaw, int n, double h) {
    final code = '$jaw$n', on = out.containsKey(code);
    final step = (n - 1) ~/ 2;
    // The child's right is on the left of the picture.
    final side = n.isOdd ? -1.0 : 1.0;
    final (ry, turns) = _arch;
    final turn = turns[step];
    final x = w / 2 + side * _rx * math.sin(turn);
    final y = jaw == 'A'
        ? h / 2 - 24 - ry * math.cos(turn)
        : h / 2 + 24 + ry * math.cos(turn);
    final size = w * const [.118, .112, .118, .138, .146][step];
    const hit = _hit;
    return Positioned(
      left: x - hit / 2,
      top: y - hit / 2,
      width: hit,
      height: hit,
      child: Semantics(
        button: true,
        checked: on,
        label: toothFacts(code).$1,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onTap(code),
          child: Center(
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: on ? c.child.bold : c.surface,
                borderRadius: BorderRadius.circular(size * .42),
                border: Border.all(
                  color: on ? c.ink : c.faint,
                  width: on ? 2.2 : 1.4,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---- Breathing and pelvic floor ---------------------------------------------

class BreathePage extends StatefulWidget {
  const BreathePage({super.key});
  @override
  State<BreathePage> createState() => _BreathePageState();
}

class _BreathePageState extends State<BreathePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController run = AnimationController(vsync: this)
    ..addStatusListener((x) {
      if (x == AnimationStatus.completed) setState(() => over = true);
    });
  bool floor = false, over = false;

  /// (in, out, rounds): ten-second breaths, or five on and five off.
  (int, int, int) get beat => floor ? (5, 5, 10) : (4, 6, 12);

  @override
  void dispose() {
    run.dispose();
    super.dispose();
  }

  void _go() {
    final (a, b, n) = beat;
    setState(() => over = false);
    run
      ..duration = Duration(seconds: (a + b) * n)
      ..forward(from: 0);
  }

  void _pick(bool x) {
    run
      ..stop()
      ..value = 0;
    setState(() => (floor = x, over = false));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c, still = MediaQuery.disableAnimationsOf(context);
    final act = context.act, me = act.family.mother;
    final cycle = me != null && cyclic(me, act.now);
    final tone = me == null ? ToneName.mother : toneOf(me, act.now);
    final (a, b, n) = beat;
    return Screen(
      home: '/f/tools',
      tone: tone,
      doodles: const [Dood.cloud],
      title: floor ? 'Pelvic floor' : 'Breathe slowly',
      children: [
        PickRow([
          Pick('Breathe slowly', !floor, () => _pick(false)),
          Pick('Pelvic floor', floor, () => _pick(true)),
        ]),
        gap(16),
        Tile(
          child: AnimatedBuilder(
            animation: run,
            builder: (_, _) {
              final sec = run.value * (a + b) * n;
              final at = sec % (a + b), on = run.isAnimating;
              final first = at < a;
              final k = !on
                  ? 0.0
                  : (first ? at / a : 1 - (at - a) / b).clamp(0.0, 1.0);
              final round = math.min(n, sec ~/ (a + b) + 1);
              return Column(
                children: [
                  SizedBox(
                    height: 260,
                    child: Center(
                      child: Container(
                        width: still ? 200 : 130 + 110 * k,
                        height: still ? 200 : 130 + 110 * k,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: c.tone(tone).bold,
                          shape: BoxShape.circle,
                        ),
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            over
                                ? 'Well done'
                                : (!on
                                      ? 'Ready'
                                      : (first
                                            ? (floor ? 'Squeeze' : 'In')
                                            : (floor ? 'Let go' : 'Out'))),
                            textScaler: TextScaler.noScaling,
                            style: T.head.copyWith(color: c.ink),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Text(
                    on
                        ? 'Round $round of $n'
                        : (floor
                              ? '10 squeezes, less than 2 minutes'
                              : '2 minutes'),
                    style: T.small.copyWith(color: c.soft),
                  ),
                ],
              );
            },
          ),
        ),
        gap(16),
        Pad(
          child: AnimatedBuilder(
            animation: run,
            builder: (_, _) => run.isAnimating
                ? Btn('Stop', () => _pick(floor), second: true)
                : Btn(over ? 'Once more' : 'Start', _go),
          ),
        ),
        gap(16),
        Pad(
          child: Text(
            floor
                ? 'Squeeze as if you are holding in wind and stopping urine, then let go fully. Keep breathing, belly soft. Three times a day helps ${cycle ? 'stop' : 'prevent'} leaks${cycle ? '' : ' in pregnancy and after birth'}. Do not practise while passing urine.'
                : 'In through the nose, out slowly as if cooling hot tea. It eases worry${cycle ? ' and helps you sleep' : ', helps you sleep, and is worth knowing before labour'}. If you feel dizzy, breathe normally.',
            style: T.body.copyWith(color: c.soft),
          ),
        ),
      ],
    );
  }
}
