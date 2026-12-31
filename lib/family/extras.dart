import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/cycle.dart';
import '../domain/models.dart';
import '../domain/names.dart';
import '../domain/signs.dart';
import 'keeps.dart';
import 'learn.dart';
import 'also.dart';
import 'shared.dart';
import 'vaccine.dart' show PricesCard;

// ---- Names ------------------------------------------------------------------

class NamesPage extends StatefulWidget {
  const NamesPage({super.key});
  @override
  State<NamesPage> createState() => _NamesPageState();
}

class _NamesPageState extends State<NamesPage> {
  final find = TextEditingController();
  String use = '';
  int shown = 30;

  @override
  void dispose() {
    find.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final kept = keepsOf(s, KeepKind.name).toList()
      ..sort((a, b) => a.text.compareTo(b.text));
    final q = find.text.trim().toLowerCase();
    final list = [
      for (final n in babyNames)
        if ((use == '' || n.use == use || n.use == 'e') &&
            (q == '' ||
                // One letter means "starts with".
                (q.length == 1
                    ? n.name.toLowerCase().startsWith(q)
                    : '${n.name} ${n.means} ${n.from}'.toLowerCase().contains(
                        q,
                      ))))
          n,
    ];
    void heart(String name) {
      final had = kept.where((k) => k.text == name).firstOrNull;
      s.change(
        () => had != null
            ? s.keeps.remove(had)
            : s.keeps.add(newKeep(s, KeepKind.name, name)),
      );
    }

    return Screen(
      home: '/f/tools',
      width: deskWidth,
      tone: ToneName.mother,
      doodles: const [Dood.star],
      title: 'Baby names',
      lead:
          '${babyNames.length} names with their meaning. Heart the ones you like.',
      children: [
        Cols([
          if (kept.isNotEmpty || twoCols(context))
            Side(
              Section(
                'Your shortlist',
                top: 0,
                action: kept.isEmpty ? null : 'Copy',
                onAction: () {
                  Clipboard.setData(
                    ClipboardData(text: kept.map((k) => k.text).join(', ')),
                  );
                  say(context, 'Copied. Paste it to your family.');
                },
                children: [
                  if (kept.isEmpty)
                    Pad(
                      child: Text(
                        'The names you heart stay here.',
                        style: T.body.copyWith(color: c.soft),
                      ),
                    ),
                  Pad(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final k in kept)
                          Pick(
                            k.text,
                            true,
                            () => heart(k.text),
                            icon: PhFill.heart,
                          ),
                      ],
                    ),
                  ),
                  gap(16),
                ],
              ),
            ),
          Pad(
            child: Input(
              find,
              label: 'Find a name',
              hint: 'A letter, a name or a meaning',
              onChanged: (_) => setState(() => shown = 30),
            ),
          ),
          gap(12),
          PickRow([
            for (final (id, t) in const [
              ('', 'All'),
              ('g', 'For a girl'),
              ('b', 'For a boy'),
              ('e', 'For either'),
            ])
              Pick(
                t,
                use == id,
                () => setState(() {
                  use = id;
                  shown = 30;
                }),
              ),
          ]),
          gap(16),
          if (list.isEmpty)
            Blank(
              'Not in our list',
              'You can still keep it.',
              doodle: Dood.star,
              action: 'Keep “${find.text.trim()}”',
              onAction: () {
                final t = find.text.trim();
                if (!kept.any((k) => k.text == t)) heart(t);
                setState(find.clear);
              },
            )
          else
            Rows([
              for (final n in list.take(shown))
                Item(
                  title: n.name,
                  sub: '${n.means[0].toUpperCase()}${n.means.substring(1)}',
                  note: n.from,
                  trail: IconButton(
                    tooltip: kept.any((k) => k.text == n.name)
                        ? 'Take ${n.name} off the list'
                        : 'Keep ${n.name}',
                    onPressed: () => heart(n.name),
                    icon: Icon(
                      kept.any((k) => k.text == n.name)
                          ? PhFill.heart
                          : Ph.heart,
                      size: 22,
                      color: c.ink,
                    ),
                  ),
                ),
            ]),
          if (list.length > shown)
            Pad(
              top: 12,
              child: Btn(
                'Show more',
                () => setState(() => shown += 40),
                second: true,
              ),
            ),
          Side(
            Pad(
              top: twoCols(context) ? 0 : 16,
              child: Text(
                'Meanings differ between families and languages. Check with your elders before you decide.',
                style: T.small.copyWith(color: c.faint),
              ),
            ),
          ),
        ]),
      ],
    );
  }
}

// ---- First foods ------------------------------------------------------------

const _went = {
  'liked': 'Liked it',
  'unsure': 'Not sure yet',
  'reaction': 'Had a reaction',
};

/// Asks how a food went, and keeps the answer.
void askFood(BuildContext context, Member m, String food) {
  final s = context.act, id = m.id, also = <String>{};
  final had = {for (final k in keepsOf(s, KeepKind.food, id)) k.text: k};
  sheet(
    context,
    title: food,
    body: (ctx, set) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AlsoFor(s.bornWith(m), also, () => set(() {})),
        Text('How did it go?', style: T.body.copyWith(color: ctx.c.soft)),
        gap(12),
        for (final e in _went.entries) ...[
          Btn(e.value, () {
            s.change(() {
              for (final x in {id, ...also}) {
                s.keeps.removeWhere(
                  (k) =>
                      k.kind == KeepKind.food &&
                      k.memberId == x &&
                      k.text == food,
                );
                // One child’s reaction says nothing about the other.
                final went = e.key == 'reaction' && x != id ? 'unsure' : e.key;
                s.keeps.add(newKeep(s, KeepKind.food, food, of: x)..who = went);
              }
            });
            Navigator.pop(ctx);
            if (e.key == 'reaction') FoodsPage._reacted(context, food);
          }, second: had[food]?.who != e.key),
          gap(8),
        ],
        if (had[food] != null)
          Quiet('Remove', () {
            Navigator.pop(ctx);
            dropKeep(context, had[food]!);
          }, danger: true),
      ],
    ),
  );
}

class FoodsPage extends StatelessWidget {
  const FoodsPage(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, m = s.family.member(id);
    if (m == null) return const Missing(home: '/f/tools');
    final had = {for (final k in keepsOf(s, KeepKind.food, id)) k.text: k};
    final known = {for (final (_, l) in firstFoods) ...l};
    final own = had.keys.where((x) => !known.contains(x)).toList();
    final bad = had.values.where((k) => k.who == 'reaction').toList();
    final months = m.dob == null ? 12 : daysBetween(m.dob!, s.now) ~/ 30;

    void open(String food) => askFood(context, m, food);

    Widget chip(String food) {
      final k = had[food];
      return Pick(
        food,
        k != null,
        () => open(food),
        icon: switch (k?.who) {
          'reaction' => Ph.warning,
          'liked' => PhFill.heart,
          null => null,
          _ => Ph.check,
        },
      );
    }

    return Screen(
      home: '/f/tools',
      width: deskWidth,
      tone: ToneName.child,
      doodles: const [Dood.duck],
      title: 'First foods',
      lead: had.isEmpty
          ? 'Tap a food after ${m.name} tries it.'
          : '${m.name} has tried ${count(had.length, 'food')}.',
      children: [
        if (months < 6)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Note(
              'Until about 6 months, breast milk is all a baby needs. This list will wait.',
              tone: ToneName.child,
            ),
          ),
        if (bad.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Note(
              'Do not give again until you have asked your doctor: ${bad.map((k) => k.text.toLowerCase()).join(', ')}.',
              tone: ToneName.alert,
              icon: Ph.warning,
            ),
          ),
        Cols([
          for (final (i, (title, list)) in firstFoods.indexed)
            _foods(
              title == 'One at a time',
              Section(
                title,
                top: i == 0 || (title == 'One at a time' && twoCols(context))
                    ? 0
                    : 16,
                children: [
                  if (title == 'One at a time')
                    Pad(
                      bottom: 8,
                      child: Text(
                        'These cause most food allergies. From 6 months, try a little of one at a time, in the morning, and wait two or three days before the next.',
                        style: T.small.copyWith(color: c.soft),
                      ),
                    ),
                  Pad(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [for (final f in list) chip(f)],
                    ),
                  ),
                ],
              ),
            ),
          if (own.isNotEmpty)
            Section(
              'Added by you',
              top: 16,
              children: [
                Pad(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [for (final f in own) chip(f)],
                  ),
                ),
              ],
            ),
          gap(16),
          Pad(
            child: Btn(
              'Add another food',
              () => writeLine(
                context,
                title: 'Which food?',
                hint: 'For example, avocado',
                onSave: open,
              ),
              second: true,
              icon: Ph.plus,
            ),
          ),
          Side(gap(16)),
          Side(
            Rows([
              Item(
                lead: const Glyph(Ph.bowlFood, tone: ToneName.child),
                title: 'Meal planner',
                sub: 'What to cook, how much and how thick',
                go: true,
                onTap: () => context.push('/f/meals/${m.id}'),
              ),
            ]),
          ),
          const Side(LearnMore(['solids', 'how-much', 'fussy'])),
        ]),
      ],
    );
  }

  static Widget _foods(bool side, Widget x) => side ? Side(x) : x;

  static void _reacted(BuildContext context, String food) => sheet(
    context,
    title: 'A reaction to ${food.toLowerCase()}',
    body: (ctx, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Go to hospital now, or call 108, if there is trouble breathing, a swollen face or tongue, vomiting again and again, or your child goes pale and floppy.',
          style: T.strong.copyWith(color: ctx.c.danger),
        ),
        gap(12),
        Text(
          'For a rash or an upset stomach only: stop this food, take a photo of the rash, and ask your doctor before trying it again.',
          style: T.body.copyWith(color: ctx.c.ink),
        ),
        gap(16),
        Btn('Get help now', () {
          Navigator.pop(ctx);
          context.push('/f/help');
        }, danger: true),
        gap(8),
        Btn('Close', () => Navigator.pop(ctx), second: true),
      ],
    ),
  );
}

// ---- Medicines given --------------------------------------------------------

class MedicinesPage extends StatelessWidget {
  const MedicinesPage(this.id, {super.key});
  final String id;

  static String since(Duration d) => d.inMinutes < 1
      ? 'just now'
      : d.inMinutes < 60
      ? '${d.inMinutes} min ago'
      : d.inHours < 24
      ? '${d.inHours} h ${d.inMinutes % 60} min ago'
      : '${count(d.inDays, 'day')} ago';

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, m = s.family.member(id);
    if (m == null) return const Missing(home: '/f/tools');
    final all = keepsOf(s, KeepKind.medicine, id).toList()
      ..sort((a, b) => b.at.compareTo(a.at));
    final latest = <String, Keep>{};
    for (final k in all) {
      latest.putIfAbsent(k.text, () => k);
    }
    void give(String what) {
      final given = [
        for (final x in [m, ...AlsoBar.of(s, m, 'medicine')])
          newKeep(s, KeepKind.medicine, what, of: x.id),
      ];
      s.change(() => s.keeps.addAll(given));
      say(
        context,
        '${When.time(s.now)}. Written down.',
        undo: 'Undo',
        onUndo: () => s.change(() => s.keeps.removeWhere(given.contains)),
      );
    }

    return Screen(
      home: '/f/tools',
      width: 640,
      tone: toneOf(m, s.now),
      doodles: const [Dood.drops],
      title: 'Medicines given',
      lead: 'So that nobody gives ${m.name} the same dose twice.',
      bottom: Btn(
        'Write down a medicine',
        () => writeLine(
          context,
          title: 'What was given?',
          hint: 'Name and amount, as your doctor wrote it',
          onSave: give,
        ),
        icon: Ph.plus,
      ),
      children: [
        AlsoBar(m, 'medicine'),
        if (AlsoBar.of(s, m, 'medicine').isNotEmpty)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Note(
              'Only if each child was given the same amount. Doses go by weight, so check each one.',
              tone: ToneName.child,
            ),
          ),
        if (all.isEmpty)
          const Blank(
            'Nothing written yet',
            'Write each dose down as you give it. Everyone in the family sees the time.',
            doodle: Dood.drops,
          ),
        for (final k in latest.values)
          Tile(
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(k.text, style: T.strong.copyWith(color: c.ink)),
                      Text(
                        'Last given ${since(s.now.difference(k.at))}',
                        style: T.small.copyWith(color: c.soft),
                      ),
                    ],
                  ),
                ),
                gap(8),
                Btn('Given now', () async {
                  final d = s.now.difference(k.at);
                  if (d.inHours < 4 &&
                      !await confirm(
                        context,
                        title: 'Given ${since(d)}',
                        text:
                            'Check the label or your doctor’s note before giving ${k.text} again.',
                        yes: 'It was given again',
                      )) {
                    return;
                  }
                  if (context.mounted) give(k.text);
                }, small: true),
              ],
            ),
          ),
        if (all.isNotEmpty)
          Section(
            'Every dose',
            children: [
              Rows([
                for (final k in all.take(30))
                  Item(
                    title: k.text,
                    sub: When.both(k.at, s.now),
                    trail: IconAct(
                      Ph.trash,
                      'Remove',
                      () => dropKeep(context, k),
                    ),
                  ),
              ]),
            ],
          ),
        const Padding(
          padding: EdgeInsets.only(top: 16),
          child: Note(
            'Follow the label or your doctor’s note. The only dose Bridgr works out is paracetamol for fever after a vaccine.',
          ),
        ),
      ],
    );
  }
}

// ---- How she feels ----------------------------------------------------------

class BodyPage extends StatefulWidget {
  const BodyPage({super.key});
  @override
  State<BodyPage> createState() => _BodyPageState();
}

class _BodyPageState extends State<BodyPage> {
  DateTime? picked;

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final m = s.member.isChild ? s.family.mother : s.member;
    if (m == null) return const Missing(home: '/f/tools');
    final today = day(s.now), on = picked ?? today;
    final mine = s.measures.where((x) => x.memberId == m.id);
    Iterable<Measure> at(DateTime d, String kind) =>
        mine.where((x) => x.kind == kind && daysBetween(x.at, d) == 0);
    final now = {for (final x in at(on, 'sign')) x.value.round()};
    final water = at(on, 'water').firstOrNull?.value.round() ?? 0;
    final strip = at(on, 'strip').firstOrNull?.value;
    final cycle = cyclic(m, s.now);
    final trying =
        cycle && Cycle.of(s.measures, m, s.now).goal == CycleGoal.baby;
    final set = m.isPregnant
        ? pregnancySigns
        : cycle
        ? cycleSigns
        : birthSigns;

    void put(String kind, double? v, {bool Function(Measure)? where}) =>
        s.change(() {
          s.measures.removeWhere(
            (x) =>
                x.memberId == m.id &&
                x.kind == kind &&
                daysBetween(x.at, on) == 0 &&
                (where == null || where(x)),
          );
          if (v != null) s.measures.add(Measure(m.id, kind, on, v));
        });

    final month = <int, Set<int>>{};
    for (final x in mine.where(
      (x) => x.kind == 'sign' && daysBetween(x.at, today) < 30,
    )) {
      (month[x.value.round()] ??= {}).add(daysBetween(x.at, today));
    }
    final often = month.entries.toList()
      ..sort((a, b) => b.value.length.compareTo(a.value.length));

    return Screen(
      home: '/f/tools',
      width: deskWidth,
      tone: toneOf(m, s.now),
      doodles: const [Dood.flower],
      title: 'How is your body today?',
      lead:
          'Doctors here never see this. You can tell yours what happened, and when.',
      children: [
        PickRow([
          for (var i = 0; i < 7; i++)
            Pick(
              i == 0
                  ? 'Today'
                  : i == 1
                  ? 'Yesterday'
                  : When.date(addDays(today, -i)),
              daysBetween(on, today) == i,
              () => setState(() => picked = addDays(today, -i)),
            ),
        ]),
        gap(16),
        Cols([
          Tile(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'What did you notice?',
                  style: T.strong.copyWith(color: c.ink),
                ),
                gap(8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final i in set)
                      Pick(
                        signName(i),
                        now.contains(i),
                        () => put(
                          'sign',
                          now.contains(i) ? null : i.toDouble(),
                          where: (x) => x.value.round() == i,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          gap(8),
          if (trying) ...[
            Tile(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Ovulation test',
                    style: T.strong.copyWith(color: c.ink),
                  ),
                  Text(
                    'If you used a strip. Positive means an egg may be released in the next day or two.',
                    style: T.small.copyWith(color: c.soft),
                  ),
                  gap(8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final (v, t) in const [
                        (1.0, 'Positive'),
                        (0.0, 'Negative'),
                      ])
                        Pick(
                          t,
                          strip == v,
                          () => put('strip', strip == v ? null : v),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            gap(8),
          ],
          Tile(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Water', style: T.strong.copyWith(color: c.ink)),
                      Text(
                        water == 0
                            ? 'About 8 glasses a day'
                            : '$water of about 8 glasses',
                        style: T.small.copyWith(color: c.soft),
                      ),
                      gap(8),
                      ExcludeSemantics(
                        child: Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: [
                            for (var i = 0; i < 8; i++)
                              Icon(
                                Ph.drop,
                                size: 20,
                                color: i < water ? c.ink : c.line,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                IconAct(
                  Ph.minus,
                  'One glass less',
                  water == 0
                      ? null
                      : () => put('water', water == 1 ? null : water - 1.0),
                ),
                IconAct(
                  Ph.plus,
                  'One glass more',
                  water >= 20 ? null : () => put('water', water + 1.0),
                ),
              ],
            ),
          ),
          if (!twoCols(context)) gap(12),
          Side(
            Note(
              m.isPregnant
                  ? 'Bleeding, a bad headache, blurred sight, a swollen face, or your baby moving less? Do not wait and note it. Get help now.'
                  : cycle
                  ? 'Soaking a pad every hour, fainting, or sudden strong pain? Get help now.'
                  : 'Heavy bleeding, fever, one painful swollen leg, or thoughts of harming yourself? Get help now.',
              tone: ToneName.alert,
              icon: Ph.warning,
            ),
          ),
          Side(
            Pad(
              top: 8,
              child: Btn(
                'Get help now',
                () => context.push('/f/help'),
                second: true,
              ),
            ),
          ),
          if (often.isNotEmpty)
            Side(
              Section(
                'In the last 30 days',
                children: [
                  Rows([
                    for (final e in often.take(6))
                      Item(
                        title: signName(e.key),
                        trail: Text(
                          count(e.value.length, 'day'),
                          style: T.small.copyWith(color: c.soft),
                        ),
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

// ---- Money for the birth ----------------------------------------------------

class MoneyPage extends StatelessWidget {
  const MoneyPage({super.key});

  static const _usual = [
    'Hospital and delivery',
    'Tests and scans',
    'Medicines',
    'Travel to hospital',
    'Things for the baby',
    'Help at home',
    'Kept aside for an emergency',
  ];

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final had = {for (final k in keepsOf(s, KeepKind.cost)) k.text: k};
    final total = had.values.fold(0, (a, k) => a + (int.tryParse(k.who) ?? 0));

    void ask(String what) {
      final t = TextEditingController(text: had[what]?.who ?? '');
      sheet(
        context,
        title: what,
        body: (ctx, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Input(
              t,
              label: 'About how much?',
              hint: 'About how much?',
              prefix: '₹ ',
              type: TextInputType.number,
              max: 8,
            ),
            gap(16),
            Btn(tr('Save'), () {
              final n = int.tryParse(t.text.replaceAll(RegExp('[^0-9]'), ''));
              s.change(() {
                s.keeps.removeWhere(
                  (k) =>
                      k.familyId == s.familyId &&
                      k.kind == KeepKind.cost &&
                      k.text == what,
                );
                if (n != null && n > 0) {
                  s.keeps.add(newKeep(s, KeepKind.cost, what)..who = '$n');
                }
              });
              Navigator.pop(ctx);
            }),
          ],
        ),
      );
    }

    return Screen(
      home: '/f/tools',
      width: deskWidth,
      tone: ToneName.mother,
      doodles: const [Dood.leaf],
      title: 'Money for the birth',
      lead:
          'Ask your hospital for its prices, for a normal birth and for a caesarean.',
      children: [
        Cols([
          Side(
            Tile(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Keep ready, about',
                    style: T.small.copyWith(color: c.soft),
                  ),
                  Text(money(total), style: T.display.copyWith(color: c.ink)),
                ],
              ),
            ),
          ),
          Side(gap(8)),
          Rows([
            for (final u in [
              ..._usual,
              ...had.keys.where((k) => !_usual.contains(k)),
            ])
              Item(
                title: u,
                trail: Text(
                  had[u] == null
                      ? 'Add'
                      : money(int.tryParse(had[u]!.who) ?? 0),
                  style: T.strong.copyWith(
                    color: had[u] == null ? c.faint : c.ink,
                  ),
                ),
                go: true,
                onTap: () => ask(u),
              ),
          ]),
          if (!twoCols(context)) gap(8),
          const Side(PricesCard()),
          Pad(
            top: 8,
            child: Btn(
              'Add something else',
              () => writeLine(
                context,
                title: 'What for?',
                hint: 'For example, naming ceremony',
                onSave: ask,
              ),
              second: true,
              icon: Ph.plus,
            ),
          ),
          const Side(LearnMore(['schemes'])),
        ]),
      ],
    );
  }
}
