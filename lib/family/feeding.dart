import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/feeding.dart';
import '../domain/lessons.dart';
import '../domain/models.dart';
import '../domain/myths.dart';
import '../domain/photos.dart';
import '../domain/signs.dart';
import '../domain/store.dart';
import 'extras.dart';
import 'keeps.dart';
import 'learn.dart';
import 'paper.dart';
import 'shared.dart';

const _tone = ToneName.child;

/// What a family has chosen for one child. Kept on this phone only.
class FeedPlan {
  FeedPlan._(this.id, this.diet, this.swaps, this.ate);

  factory FeedPlan.of(Store s, String id) {
    final x = jsonDecode(s.picks['feed.$id'] ?? '{}') as Map;
    return FeedPlan._(
      id,
      (x['diet'] as int?) ?? 0,
      {...((x['swaps'] as Map?) ?? {}).cast<String, String>()},
      {...((x['ate'] as List?) ?? []).cast<String>()},
    );
  }
  final String id;
  int diet;

  /// Date and slot to dish.
  final Map<String, String> swaps;
  final Set<String> ate;

  static String key(DateTime d, int slot) =>
      '${d.toIso8601String().substring(0, 10)}/$slot';

  void save(Store s) {
    // Two weeks back is plenty.
    final old = key(addDays(s.now, -14), 0);
    bool keep(String k) => k.compareTo(old) >= 0;
    swaps.removeWhere((k, _) => !keep(k));
    ate.removeWhere((k) => !keep(k));
    s.pickFor(
      'feed.$id',
      jsonEncode({'diet': diet, 'swaps': swaps, 'ate': ate.toList()}),
    );
  }
}

/// Foods this child has reacted to.
Set<String> _bad(Store s, String id) => {
  for (final k in keepsOf(s, KeepKind.food, id))
    if (k.who == 'reaction') k.text,
};

List<Dish> _menu(Store s, FeedPlan p, FeedStage stage, DateTime d) {
  final out = menuFor(
    stage,
    d.weekday,
    diet: p.diet,
    avoid: _bad(s, p.id),
  ).toList();
  for (var i = 0; i < out.length; i++) {
    final x = dish(p.swaps[FeedPlan.key(d, i)] ?? '');
    if (x != null && suits(x, diet: p.diet, avoid: _bad(s, p.id))) out[i] = x;
  }
  return out;
}

int _months(Member m, DateTime now) {
  final b = m.dob;
  if (b == null) return 12;
  return (now.year - b.year) * 12 +
      now.month -
      b.month -
      (now.day < b.day ? 1 : 0);
}

/// On the Overview while a child is learning to eat.
/// The next meal or new food, or null outside the months of first foods.
Widget? mealsRow(BuildContext context, Member m) {
  final s = context.store, age = _months(m, s.now);
  if (!m.isChild || m.dob == null || age < 5 || age >= 24) {
    return null;
  }
  final p = FeedPlan.of(s, m.id), stage = feedStageAt(age);
  final tried = {for (final k in keepsOf(s, KeepKind.food, m.id)) k.text};
  final next = firstSteps
      .where((x) => dish(x.$2)!.diet <= p.diet && !tried.contains(x.$1))
      .firstOrNull;
  final (id, line) = age < 6
      ? ('rice', 'Food starts at 6 months. See what you will need')
      : stage.from == 6 && age < 8 && tried.length < 8 && next != null
      ? (next.$2, 'Next to try: ${next.$1.toLowerCase()}')
      : () {
          final menu = _menu(s, p, stage, day(s.now));
          return (menu.first.id, menu.map((d) => d.name).join(', '));
        }();
  return Item(
    lead: _Thumb(id, 52),
    title: age < 6 ? 'Meal planner' : 'Meals for ${m.name}',
    sub: line,
    go: true,
    onTap: () => context.push('/f/meals/${m.id}'),
  );
}

/// What to cook from 6 months to 2 years: how much, how thick, a week of
/// meals, and how to make each one.
class MealsPage extends StatefulWidget {
  const MealsPage(this.id, {super.key});
  final String id;
  @override
  State<MealsPage> createState() => _MealsPageState();
}

class _MealsPageState extends State<MealsPage> {
  FeedStage? chosen;
  late DateTime on = day(context.act.now);

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, m = s.family.member(widget.id);
    if (m == null) return const Missing(home: '/f/tools');
    final months = _months(m, s.now), today = day(s.now);
    final stage = chosen ?? feedStageAt(months);
    final p = FeedPlan.of(s, m.id);
    final tried = {
      for (final k in keepsOf(s, KeepKind.food, m.id)) k.text: k.who,
    };
    final monday = addDays(today, 1 - today.weekday);
    final week = [for (var i = 0; i < 7; i++) addDays(monday, i)];
    if (!week.contains(on)) on = today;
    final menu = _menu(s, p, stage, on);
    final got = groupsIn(menu);
    final steps = [
      for (final x in firstSteps)
        if (dish(x.$2)!.diet <= p.diet) x,
    ];
    final next = steps.where((x) => !tried.containsKey(x.$1)).firstOrNull;
    final early = months < 6;
    // One food at a time comes first. The full week waits until some are tried.
    final starting = stage.from == 6 && months < 8 && tried.length < 8;
    final start = m.dob == null
        ? null
        : DateTime(m.dob!.year, m.dob!.month + 6, m.dob!.day);
    final odd = myths.where((x) => x.lesson?.startsWith('feed-') ?? false);

    void print() => _print(context, m, stage, p, week);
    final meals = Tile(
      pad: 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: _Days(week, on, today, (d) => setState(() => on = d)),
          ),
          Pad(
            bottom: 12,
            child: Text(
              'Tap the circle once it is eaten, or the arrows for another dish.',
              style: T.small.copyWith(color: c.soft),
            ),
          ),
          for (final (i, d) in menu.indexed) ...[
            const Rule(),
            _Meal(
              stage.slots[i],
              d,
              p.ate.contains(FeedPlan.key(on, i)),
              fresh: [
                for (final f in d.foods)
                  if (!tried.containsKey(f)) f,
              ],
              onEat: on.isAfter(today)
                  ? null
                  : () => _eat(context, m, p, d, FeedPlan.key(on, i)),
              onSwap: () => _swap(context, p, stage, menu, i),
            ),
          ],
          const Rule(),
          _Groups(got),
        ],
      ),
    );

    return Screen(
      home: '/f/tools',
      tone: _tone,
      doodles: const [Dood.duck],
      width: deskWidth,
      title: 'Meal planner',
      lead: early
          ? 'Food for ${m.name} starts at 6 months. Have a look ahead.'
          : months >= 24
          ? '${m.name} can eat what the family eats now. These are ideas.'
          : 'What to cook for ${m.name}, how much, and how thick.',
      seam: OneCard([
        Choice(
          Ph.bowlFood,
          'Recipes',
          () => context.push('/f/recipes?m=${m.id}'),
          sub: '${dishes.length}, step by step',
          tone: _tone,
        ),
        Choice(
          Ph.listChecks,
          'Foods tried',
          () => context.push('/f/foods/${m.id}'),
          sub: tried.isEmpty ? 'And how it went' : '${tried.length} so far',
          tone: _tone,
        ),
        if (starting || early)
          Choice(
            Ph.carrot,
            'Make a purée',
            () => context.push('/f/learn/puree'),
            sub: 'In 5 steps',
            tone: _tone,
          )
        else
          Choice(
            Ph.filePdf,
            'Save the week',
            print,
            sub: 'With a shopping list',
            tone: _tone,
          ),
      ]),
      children: [
        Cols([
          if (early && start != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Tile(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Starts on ${When.full(start)}',
                      style: T.head.copyWith(color: c.ink),
                    ),
                    gap(4),
                    Text(
                      'Until then, breast milk is all ${m.name} needs. No water, no ghutti, no dal water.${m.pretermWeeks == null ? '' : ' Your baby came early, so ask your doctor when to begin.'}',
                      style: T.body.copyWith(color: c.soft),
                    ),
                  ],
                ),
              ),
            ),
          if (starting && next != null)
            Section(
              'One new food at a time',
              children: [
                Pad(
                  bottom: 8,
                  child: Text(
                    'Start with a few spoons of one food. When ${m.name} takes it well, add the next.',
                    style: T.body.copyWith(color: c.soft),
                  ),
                ),
                Rows([
                  for (final (i, (food, id)) in steps.indexed)
                    if (i < 3 || food == next.$1 || tried.containsKey(food))
                      _Step(
                        i + 1,
                        food,
                        dish(id)!,
                        tried[food],
                        now: food == next.$1,
                        onTick: () => askFood(context, m, food),
                      ),
                  if (steps.length > 3)
                    Item(
                      title: 'All the foods to try',
                      sub: '${tried.length} tried so far',
                      go: true,
                      onTap: () => context.push('/f/foods/${m.id}'),
                    ),
                ], indent: 78),
              ],
            ),
          if (starting) ...[
            gap(12),
            More(
              'A week of meals',
              'For when these foods are tried',
              icon: Ph.calendarBlank,
              tone: _tone,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  gap(12),
                  meals,
                  Pad(
                    top: 12,
                    bottom: 12,
                    child: Btn(
                      'Save the week',
                      print,
                      second: true,
                      icon: Ph.filePdf,
                    ),
                  ),
                ],
              ),
            ),
          ] else
            Section(
              on == today ? 'Today’s meals' : 'Meals on ${When.date(on)}',
              children: [meals],
            ),
          Side(
            Section(
              'Each meal',
              children: [
                Tile(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final x in feedStages)
                            Pick(
                              x.label,
                              x.from == stage.from,
                              () => setState(() => chosen = x),
                            ),
                        ],
                      ),
                      gap(16),
                      _EachMeal(stage),
                      gap(12),
                      const Rule(),
                      gap(12),
                      Text(
                        'What does your family eat?',
                        style: T.label.copyWith(color: c.ink),
                      ),
                      gap(8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final (i, x) in diets.indexed)
                            Pick(x, p.diet == i, () {
                              p.diet = i;
                              p.save(context.act);
                            }),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Side(
            Section(
              'Good to know',
              children: [
                Rows([
                  Item(
                    lead: const Glyph(Ph.warning, tone: _tone),
                    title: 'Choking: what to do',
                    sub: 'Read before you start',
                    go: true,
                    onTap: () => context.push('/f/learn/choking'),
                  ),
                  if (!starting && !early)
                    Item(
                      lead: const Glyph(Ph.carrot, tone: _tone),
                      title: 'Make a purée',
                      sub: 'In 5 steps',
                      go: true,
                      onTap: () => context.push('/f/learn/puree'),
                    ),
                ], indent: 78),
                gap(8),
                if (early || months < 7)
                  More(
                    'Is ${m.name} ready?',
                    'Signs to look for',
                    icon: Ph.baby,
                    tone: _tone,
                    roomy: early,
                    child: const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: _Lines(readySigns),
                    ),
                  ),
                More(
                  'What to leave out',
                  '${notYet.length} things, and why',
                  icon: Ph.x,
                  tone: _tone,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (a, b) in notYet) Item(title: a, sub: b),
                    ],
                  ),
                ),
                More(
                  'Shopping list',
                  'For this week’s meals',
                  icon: Ph.bag,
                  tone: _tone,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: _Shopping(_buy(s, p, stage, week)),
                  ),
                ),
                More(
                  'Short lessons',
                  '${feedingLessons.length} about eating',
                  icon: Ph.bookOpen,
                  tone: _tone,
                  child: Column(
                    children: [for (final l in feedingLessons) LessonRow(l)],
                  ),
                ),
                if (odd.isNotEmpty)
                  More(
                    'Myth or fact?',
                    '${odd.length} about food',
                    icon: Ph.question,
                    tone: _tone,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        children: [
                          for (final x in odd) MythCard(x, key: ValueKey(x.id)),
                        ],
                      ),
                    ),
                  ),
                More(
                  'Where this comes from',
                  'Indian Academy of Pediatrics',
                  icon: Ph.info,
                  tone: _tone,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final k in ['iapCf', 'iapFeed']) RefRow(refs[k]!),
                      Pad(
                        top: 4,
                        bottom: 12,
                        child: Text(
                          'Ages, amounts, thickness and foods follow these guides. The recipes are ordinary home cooking written to fit them, and are waiting for a doctor’s review.',
                          style: T.small.copyWith(color: c.soft),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ]),
      ],
    );
  }

  void _eat(BuildContext context, Member m, FeedPlan p, Dish d, String key) {
    final s = context.act, was = p.ate.contains(key);
    was ? p.ate.remove(key) : p.ate.add(key);
    p.save(s);
    if (was) return;
    final tried = {for (final k in keepsOf(s, KeepKind.food, m.id)) k.text};
    final fresh = d.foods.where((f) => !tried.contains(f)).firstOrNull;
    if (fresh == null) {
      say(
        context,
        '${d.name}: eaten',
        undo: 'Undo',
        onUndo: () {
          p.ate.remove(key);
          p.save(s);
        },
      );
    } else {
      say(
        context,
        '$fresh is new for ${m.name}',
        undo: 'How did it go?',
        onUndo: () {
          if (context.mounted) askFood(context, m, fresh);
        },
      );
    }
  }

  void _swap(
    BuildContext context,
    FeedPlan p,
    FeedStage stage,
    List<Dish> menu,
    int slot,
  ) {
    final s = context.act, key = FeedPlan.key(on, slot);
    final list = [
      for (final d in dishes)
        if (d.from < stage.from + 3 &&
            !menu.contains(d) &&
            suits(d, diet: p.diet, avoid: _bad(s, p.id)))
          d,
    ];
    sheet(
      context,
      title: 'Something else for ${stage.slots[slot].toLowerCase()}',
      body: (ctx, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final d in list)
            Item(
              lead: _Thumb(d.id, 48),
              title: d.name,
              sub: '${d.minutes} minutes',
              onTap: () {
                p.swaps[key] = d.id;
                p.save(s);
                Navigator.pop(ctx);
              },
            ),
        ],
      ),
    );
  }

  /// Everything the week needs, named once, by kind of food.
  static List<(String, String)> _buy(
    Store s,
    FeedPlan p,
    FeedStage stage,
    List<DateTime> week,
  ) {
    final all = <String>{
      for (final d in week)
        for (final x in _menu(s, p, stage, d)) ...x.foods,
    };
    return [
      for (final (kind, foods) in firstFoods)
        if (foods.any(all.contains))
          (kind, foods.where(all.contains).join(', ')),
      ('For cooking', 'Ghee or oil'),
    ];
  }

  static void _print(
    BuildContext context,
    Member m,
    FeedStage stage,
    FeedPlan p,
    List<DateTime> week,
  ) => savePages(
    context,
    '${m.name}, meals from ${When.full(week.first)}',
    mealPages(context.act, m, stage, p, week),
  );
}

/// The week on paper, for the kitchen wall.
List<List<Widget>> mealPages(
  Store s,
  Member m,
  FeedStage stage,
  FeedPlan p,
  List<DateTime> week,
) => [
  [
    PaperHead(
      '${m.name}’s meals',
      '${When.full(week.first)} to ${When.full(week.last)}. For ${stage.label}.',
    ),
    PaperPart('Each meal', [
      ('How much', stage.amount),
      ('How thick', stage.texture),
      ('How often', '${stage.meals}. ${stage.snacks}.'),
    ]),
    gap(8),
    _WeekTable(stage, [for (final d in week) (d, _menu(s, p, stage, d))]),
  ],
  [
    PaperHead('Shopping and rules', 'For the week above'),
    PaperPart('To buy', _MealsPageState._buy(s, p, stage, week)),
    PaperPart('Leave out', [for (final x in notYet) x]),
    PaperPart('Every meal', const [
      ('Wash', 'Hands with soap, before cooking and before feeding.'),
      ('Cook', 'Fresh. Without a fridge, use it within 2 hours.'),
      ('Sit', 'Upright, with someone watching. No screens and no forcing.'),
    ]),
    gap(16),
    Text(
      [
        for (final k in ['iapCf', 'iapFeed']) refs[k]!.line,
      ].join('. '),
      style: T.small.copyWith(fontSize: T.least, color: Palette.day.faint),
    ),
  ],
];

/// Days down, meals across.
class _WeekTable extends StatelessWidget {
  const _WeekTable(this.stage, this.week);
  final FeedStage stage;
  final List<(DateTime, List<Dish>)> week;
  @override
  Widget build(BuildContext context) {
    const c = Palette.day;
    Widget cell(String x, {bool head = false}) => Padding(
      padding: const EdgeInsets.all(8),
      child: Text(x, style: (head ? T.label : T.small).copyWith(color: c.ink)),
    );
    return Table(
      border: TableBorder.all(color: c.line),
      columnWidths: const {0: FixedColumnWidth(76)},
      children: [
        TableRow(
          decoration: BoxDecoration(color: c.child.tint),
          children: [
            cell('Day', head: true),
            for (final x in stage.slots) cell(x, head: true),
          ],
        ),
        for (final (d, menu) in week)
          TableRow(
            children: [
              cell('${When.weekday(d)}\n${When.date(d)}', head: true),
              for (final x in menu) cell(x.name),
            ],
          ),
      ],
    );
  }
}

// ---- Pieces -----------------------------------------------------------------

class _Thumb extends StatelessWidget {
  const _Thumb(this.id, this.size);
  final String id;
  final double size;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(R.md),
    child: ExcludeSemantics(
      child: PhotoArt(
        'dish-$id',
        height: size,
        width: size,
        stage: 'childhood',
      ),
    ),
  );
}

class _Lines extends StatelessWidget {
  const _Lines(this.lines);
  final List<String> lines;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final x in lines)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Ph.check, size: 20, color: context.c.soft),
                gap(8),
                Expanded(
                  child: Text(x, style: T.body.copyWith(color: context.c.ink)),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class _EachMeal extends StatelessWidget {
  const _EachMeal(this.x);
  final FeedStage x;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    Widget line(String a, String b) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(a, style: T.strong.copyWith(color: c.ink)),
          Text(b, style: T.small.copyWith(color: c.soft)),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Semantics(
              label: 'A bowl filled to the right level',
              child: CustomPaint(
                size: const Size(104, 88),
                painter: BowlPainter(
                  x.level,
                  c.child.mark,
                  const Color(0xFFF2C66B),
                ),
              ),
            ),
            gap(16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  line(x.amount, 'each meal'),
                  line('${x.meals} a day', x.snacks),
                  line(x.texture, x.look),
                ],
              ),
            ),
          ],
        ),
        gap(12),
        Row(
          children: [
            for (final thick in [true, false])
              Expanded(
                child: Column(
                  children: [
                    ExcludeSemantics(
                      child: CustomPaint(
                        size: const Size(112, 72),
                        painter: SpoonPainter(
                          thick,
                          c.plain.mark,
                          const Color(0xFFF2C66B),
                        ),
                      ),
                    ),
                    gap(4),
                    Text(
                      thick ? 'Just right: it stays' : 'Too thin: it runs',
                      textAlign: TextAlign.center,
                      style: T.small.copyWith(color: c.ink),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step(
    this.n,
    this.food,
    this.d,
    this.went, {
    required this.now,
    required this.onTick,
  });
  final int n;
  final String food;
  final Dish d;
  final String? went;
  final bool now;
  final VoidCallback onTick;
  @override
  Widget build(BuildContext context) => Item(
    lead: _Thumb(d.id, 48),
    title: '$n. $food',
    sub: switch (went) {
      'liked' => 'Liked it',
      'reaction' => 'Had a reaction. Ask your doctor first',
      null => now ? 'Next. See how to make it' : d.name,
      _ => 'Tried. Offer it again',
    },
    trail: went != null
        ? Icon(
            went == 'reaction' ? Ph.warning : Ph.check,
            color: went == 'reaction' ? context.c.danger : context.c.ink,
          )
        : now
        ? Btn('Tried it', onTick, small: true, wide: false)
        : null,
    onTap: () => context.push('/f/dish/${d.id}'),
  );
}

/// The week side by side. On a small phone, or with large letters, it scrolls.
class _Days extends StatelessWidget {
  const _Days(this.week, this.on, this.today, this.onPick);
  final List<DateTime> week;
  final DateTime on, today;
  final ValueChanged<DateTime> onPick;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final k = MediaQuery.textScalerOf(context).scale(16) / 16;
      final least = 48.0 * (k < 1 ? 1 : k);
      final fits = box.maxWidth >= least * 7;
      final days = [
        for (final d in week)
          fits
              ? Expanded(child: _day(context, d))
              : SizedBox(width: least + 8, child: _day(context, d)),
      ];
      return fits
          ? Row(children: days)
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: days),
            );
    },
  );

  Widget _day(BuildContext context, DateTime d) {
    final c = context.c, own = d == on;
    final ink = own ? c.onAction : c.ink;
    return Semantics(
      button: true,
      selected: own,
      child: Material(
        color: own ? c.action : c.surface,
        borderRadius: BorderRadius.circular(R.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onPick(d),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  d == today ? 'Today' : When.weekday(d).substring(0, 3),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.visible,
                  style: T.small.copyWith(color: own ? c.onAction : c.soft),
                ),
                Text('${d.day}', style: T.strong.copyWith(color: ink)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One meal on one line: the dish opens its recipe, the arrows change it and
/// the circle says it was eaten.
class _Meal extends StatelessWidget {
  const _Meal(
    this.slot,
    this.d,
    this.ate, {
    required this.fresh,
    required this.onEat,
    required this.onSwap,
  });
  final String slot;
  final Dish d;
  final bool ate;
  final List<String> fresh;
  final VoidCallback? onEat;
  final VoidCallback onSwap;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Item(
          lead: _Thumb(d.id, 52),
          title: d.name,
          sub: ate ? '$slot, eaten' : slot,
          note: ate || fresh.isEmpty
              ? null
              : 'New: ${fresh.take(2).join(', ').toLowerCase()}',
          onTap: () => context.push('/f/dish/${d.id}'),
        ),
      ),
      if (!ate) IconAct(Ph.arrowsClockwise, 'Swap', onSwap),
      if (onEat != null)
        IconAct(
          ate ? PhFill.checkCircle : Ph.circle,
          ate ? 'Not eaten' : 'Eaten',
          onEat,
        ),
      gap(8),
    ],
  );
}

class _Groups extends StatelessWidget {
  const _Groups(this.got);
  final Set<FoodGroup> got;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.all(gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${got.length} of 7 food groups in this day',
            style: T.strong.copyWith(color: c.ink),
          ),
          Text(
            'Four or more is the aim. It can take a few weeks to get there.',
            style: T.small.copyWith(color: c.soft),
          ),
          gap(8),
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              for (final g in FoodGroup.values)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      got.contains(g) ? Ph.check : Ph.minus,
                      size: 16,
                      color: got.contains(g) ? c.ink : c.faint,
                    ),
                    gap(4),
                    Flexible(
                      child: Text(
                        g.label,
                        style: T.small.copyWith(
                          color: got.contains(g) ? c.ink : c.faint,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Shopping extends StatelessWidget {
  const _Shopping(this.list);
  final List<(String, String)> list;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (kind, foods) in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(kind, style: T.small.copyWith(color: context.c.soft)),
                Text(foods, style: T.body.copyWith(color: context.c.ink)),
              ],
            ),
          ),
        gap(8),
        Btn(
          'Copy the list',
          () async {
            await Clipboard.setData(
              ClipboardData(
                text: [for (final (a, b) in list) '$a: $b'].join('\n'),
              ),
            );
            if (context.mounted) say(context, 'Copied');
          },
          second: true,
          small: true,
          wide: false,
          icon: Ph.copy,
        ),
      ],
    ),
  );
}

/// A bowl drawn in one line, filled to [level].
class BowlPainter extends CustomPainter {
  BowlPainter(this.level, this.ink, this.fill);
  final double level;

  /// The bowl, and the food in it.
  final Color ink, fill;

  @override
  void paint(Canvas canvas, Size z) {
    final w = z.width - 8, top = z.height * .16, deep = z.height * .72;
    final bowl = Path()
      ..moveTo(4, top)
      ..cubicTo(4, top + deep, w * .3, top + deep, z.width / 2, top + deep)
      ..cubicTo(w * .76, top + deep, w + 4, top + deep, w + 4, top)
      ..close();
    final y = top + deep * (1 - level);
    canvas
      ..drawRRect(
        RRect.fromLTRBR(
          z.width * .34,
          top + deep - 3,
          z.width * .66,
          top + deep + 6,
          const Radius.circular(3),
        ),
        Paint()..color = ink,
      )
      ..drawPath(bowl, Paint()..color = ink.withValues(alpha: .3))
      ..save()
      ..clipPath(bowl)
      ..drawRect(Rect.fromLTRB(0, y, z.width, z.height), Paint()..color = fill)
      ..restore();
  }

  @override
  bool shouldRepaint(BowlPainter o) =>
      o.level != level || o.ink != ink || o.fill != fill;
}

/// A tilted spoon: food that stays on it, or food that runs off.
class SpoonPainter extends CustomPainter {
  SpoonPainter(this.thick, this.ink, this.fill);
  final bool thick;

  /// The spoon, and the food on it.
  final Color ink, fill;

  @override
  void paint(Canvas canvas, Size z) {
    final steel = Paint()..color = ink, food = Paint()..color = fill;
    if (!thick) {
      // Runs off the low side.
      final x = z.width * .36 - 19, y = z.height * .46 + 6;
      canvas.drawPath(
        Path()
          ..moveTo(x - 2, y)
          ..quadraticBezierTo(x - 5, y + 8, x - 3, z.height - 4)
          ..quadraticBezierTo(x, z.height, x + 3, z.height - 4)
          ..quadraticBezierTo(x + 3, y + 10, x + 8, y + 2)
          ..close(),
        food,
      );
    }
    canvas
      ..save()
      ..translate(z.width * .36, z.height * .46)
      ..rotate(-math.pi / 9);
    final head = Rect.fromCenter(center: Offset.zero, width: 46, height: 24);
    if (thick) canvas.drawOval(const Rect.fromLTWH(-18, -13, 36, 26), food);
    canvas
      ..drawLine(
        const Offset(20, 1),
        const Offset(68, -4),
        Paint()
          ..color = ink
          ..strokeWidth = 4.5
          ..strokeCap = StrokeCap.round,
      )
      ..drawPath(
        Path()
          ..addArc(head, 0, math.pi)
          ..close(),
        steel,
      );
    if (!thick) canvas.drawRect(const Rect.fromLTWH(-20, -2.4, 40, 2.8), food);
    canvas.restore();
  }

  @override
  bool shouldRepaint(SpoonPainter o) =>
      o.thick != thick || o.ink != ink || o.fill != fill;
}

// ---- Recipes ----------------------------------------------------------------

class RecipesPage extends StatefulWidget {
  const RecipesPage({super.key, this.who});
  final String? who;
  @override
  State<RecipesPage> createState() => _RecipesPageState();
}

class _RecipesPageState extends State<RecipesPage> {
  DishKind? kind;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final m = s.family.member(widget.who ?? '');
    final diet = m == null ? 2 : FeedPlan.of(s, m.id).diet;
    final list = [
      for (final d in dishes)
        if ((kind == null || d.kind == kind) && d.diet <= diet) d,
    ];
    return Screen(
      home: m == null ? '/f/learn' : '/f/meals/${m.id}',
      tone: _tone,
      doodles: const [Dood.leaf],
      width: deskWidth,
      title: 'Recipes',
      lead: 'From 6 months to 2 years. No salt, sugar or honey in any of them.',
      children: [
        PickRow([
          Pick('All', kind == null, () => setState(() => kind = null)),
          for (final k in DishKind.values)
            Pick(k.label, kind == k, () => setState(() => kind = k)),
        ]),
        for (final k in DishKind.values)
          if (list.any((d) => d.kind == k))
            Section(
              k.label,
              children: [
                Pad(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final many = (box.maxWidth / 190).floor().clamp(2, 4);
                      final wide = (box.maxWidth - 12 * (many - 1)) / many;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (final d in list.where((d) => d.kind == k))
                            SizedBox(width: wide, child: _DishCard(d)),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
        if (diet < 2)
          Pad(
            top: 16,
            child: Text(
              'Showing: ${diets[diet].toLowerCase()}. Change this in the meal planner.',
              style: T.small.copyWith(color: c.soft),
            ),
          ),
      ],
    );
  }
}

class _DishCard extends StatelessWidget {
  const _DishCard(this.d);
  final Dish d;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Tile(
      margin: EdgeInsets.zero,
      pad: 0,
      onTap: () => context.push('/f/dish/${d.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: PhotoArt('dish-${d.id}', height: 112, stage: 'childhood'),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(d.name, style: T.strong.copyWith(color: c.ink)),
                Text(
                  'From ${d.from} months, ${d.minutes} min',
                  style: T.small.copyWith(color: c.soft),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DishPage extends StatelessWidget {
  const DishPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final d = dish(id), c = context.c;
    if (d == null) return const Missing(home: '/f/recipes');
    final photo = photos['dish-$id'];
    return Screen(
      home: '/f/recipes',
      width: 640,
      tone: _tone,
      doodles: const [Dood.leaf],
      title: d.name,
      lead: 'From ${d.from} months. ${d.minutes} minutes. Makes ${d.makes}.',
      children: [
        if (photo != null) ...[
          Pad(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(R.md),
              child: PhotoArt(
                'dish-$id',
                height: 236,
                width: double.infinity,
                stage: 'childhood',
              ),
            ),
          ),
          Credit(photo),
        ],
        Section(
          'You need',
          top: photo == null ? 0 : 8,
          children: [
            Rows([
              for (final (a, b) in d.needs)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(a, style: T.body.copyWith(color: c.ink)),
                      ),
                      gap(12),
                      Expanded(
                        flex: 2,
                        child: Text(
                          b,
                          textAlign: TextAlign.end,
                          style: T.body.copyWith(color: c.soft),
                        ),
                      ),
                    ],
                  ),
                ),
            ]),
          ],
        ),
        Section(
          'How to make it',
          children: [
            Rows([
              for (final (i, x) in d.steps.indexed)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: c.child.bold,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${i + 1}',
                          textScaler: TextScaler.noScaling,
                          style: T.strong.copyWith(color: c.ink),
                        ),
                      ),
                      gap(16),
                      Expanded(
                        child: Text(x, style: T.body.copyWith(color: c.ink)),
                      ),
                    ],
                  ),
                ),
            ], indent: 62),
          ],
        ),
        gap(12),
        Pad(child: Note('How it should be: ${d.right}', icon: Ph.bowlFood)),
        if (d.care.isNotEmpty) ...[
          gap(8),
          Pad(child: Note(d.care, icon: Ph.warning)),
        ],
        if (d.later.isNotEmpty)
          Section(
            'As your child grows',
            children: [
              Pad(
                child: Text(d.later, style: T.body.copyWith(color: c.ink)),
              ),
            ],
          ),
        Section(
          'Food groups in it',
          children: [
            Pad(
              child: Text(
                d.groups.map((g) => g.label).join(', '),
                style: T.body.copyWith(color: c.ink),
              ),
            ),
          ],
        ),
        LearnMore([
          if (d.kind == DishKind.puree) 'puree',
          if (d.kind == DishKind.finger) 'feed-own',
          'feed-thick',
          'feed-clean',
          'choking',
        ]),
        Section(
          'Where this comes from',
          children: [
            Rows([
              for (final k in ['iapCf', 'iapFeed']) RefRow(refs[k]!),
            ]),
            Pad(
              top: 8,
              child: Text(
                'The foods, ages and thickness follow these guides. The recipe is ordinary home cooking, waiting for a doctor’s review.',
                style: T.small.copyWith(color: c.faint),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
