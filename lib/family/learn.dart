import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/content.dart';
import '../domain/cycle.dart';
import '../domain/find.dart';
import '../domain/lessons.dart';
import '../domain/models.dart';
import '../domain/myths.dart';
import '../domain/photos.dart';
import '../domain/pregnancy.dart';
import '../domain/store.dart';
import '../domain/vaccines.dart';
import 'booking.dart';
import 'shared.dart';
import 'vaccine.dart';

const topics = {
  'women': ('Women’s health', 'Periods, planning, health checks', Ph.drop),
  'fertility': (
    'Infertility',
    'Reasons, tests and treatment, for both of you',
    Ph.flower,
  ),
  'pregnancy': ('Pregnancy', 'Food, tests, sleep, getting ready', Ph.heart),
  'birth': ('Birth & recovery', 'Healing, feeding, how you feel', Ph.leaf),
  'newborn': ('Newborn', 'Feeding, nappies, sleep, drops', Ph.babyCarriage),
  'childhood': ('Childhood', 'Food, illness, talking, safety', Ph.puzzlePiece),
  'development': ('Growing up', 'Teenagers and first periods', Ph.star),
};

/// The myths that fit someone now, with the same rule as lessons.
List<Myth> mythsFor(Store s, Member m) {
  final near = {for (final l in lessonsFor(s, m)) l.id};
  final fit = myths.where((x) => near.contains(x.lesson)).toList();
  final days = m.isChild && m.dob != null ? daysBetween(m.dob!, s.now) : null;
  return days == null
      ? fit
      : fit
            .where((x) => x.from == null || (days >= x.from! && days <= x.to!))
            .toList();
}

// ---- Photographs ------------------------------------------------------------

class PhotoArt extends StatelessWidget {
  const PhotoArt(this.id, {super.key, this.height, this.width, this.stage});
  final String id;
  final double? height, width;
  final String? stage;
  @override
  Widget build(BuildContext context) {
    final p = photos[id], c = context.c;
    final empty = Container(
      height: height,
      width: width,
      color: c.tone(stageHue(stage ?? 'newborn')).tint,
      alignment: Alignment.center,
      child: Doodle(
        _scene(stage),
        size: (height ?? 90) * .5,
        tone: stageHue(stage ?? 'newborn'),
      ),
    );
    if (p == null) return empty;
    // A list needs only the small copy, a seventh of the size.
    final small = (width ?? height ?? 999) <= 120;
    return Image.asset(
      small ? 'assets/thumbs/$id.webp' : 'assets/photos/$id.jpg',
      height: height,
      width: width,
      fit: BoxFit.cover,
      semanticLabel: p.alt,
      errorBuilder: (_, _, _) => empty,
    );
  }

  static Dood _scene(String? s) => switch (s) {
    'women' || 'fertility' => Dood.flower,
    'pregnancy' => Dood.balloon,
    'birth' => Dood.leaf,
    'newborn' => Dood.feet,
    'development' => Dood.kite,
    _ => Dood.duck,
  };
}

/// Who took it and under which licence, as the licence asks.
class Credit extends StatelessWidget {
  const Credit(this.p, {super.key});
  final Photo p;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => openLink(context, p.page),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(gutter, 8, gutter, 8),
      child: Text(
        'Photo: ${p.by}, ${p.licence}, via Wikimedia Commons. Cropped.',
        style: T.small.copyWith(fontSize: T.least, color: context.c.faint),
      ),
    ),
  );
}

// ---- Pieces -----------------------------------------------------------------

/// What a search finds: lessons about it, then lessons that only mention it.
/// Those that fit [m] now come first in each.
(List<Lesson>, List<Lesson>) lessonHits(String t, Store s, Member m) {
  final near = lessonsFor(s, m), ids = {for (final l in near) l.id};
  final hits = found(
    t,
    [...near, ...lessons.where((l) => !ids.contains(l.id))],
    (l) => l.title,
    (l) => '${l.points} ${l.when}',
  );
  bool about(Lesson l) => fits(t, l.title) > 0;
  bool part(Lesson l) =>
      fits(t, l.title, l.points.map((p) => p.$1).join(' ')) > 0;
  final top = hits.where(about).toList();
  final rest = [
    ...hits.where((l) => !about(l) && part(l)),
    ...hits.where((l) => !about(l) && !part(l)),
  ];
  // With no lesson of that name, the closest ones are the answer.
  return top.isEmpty
      ? (rest.take(5).toList(), rest.skip(5).toList())
      : (top, rest);
}

/// Leads to the emergency page, above the results of a worrying search.
class HelpNow extends StatelessWidget {
  const HelpNow({super.key});
  @override
  Widget build(BuildContext context) => Tile(
    color: context.c.tone(ToneName.alert).bold,
    pad: 0,
    child: Item(
      lead: const Glyph(Ph.firstAid, tone: ToneName.alert, size: 42),
      title: tr('Get help now'),
      sub: 'Danger signs, and who to call',
      go: true,
      onTap: () => context.push('/f/help'),
    ),
  );
}

class LessonRow extends StatelessWidget {
  const LessonRow(this.l, {super.key});
  final Lesson l;
  @override
  Widget build(BuildContext context) => Item(
    lead: ClipRRect(
      borderRadius: BorderRadius.circular(R.md),
      child: ExcludeSemantics(
        child: PhotoArt(l.id, height: 58, width: 58, stage: l.stage),
      ),
    ),
    title: l.title,
    go: true,
    onTap: () => context.push('/f/learn/${l.id}'),
  );
}

/// Up to three lessons that belong with the page someone is on.
class LearnMore extends StatelessWidget {
  const LearnMore(this.ids, {super.key});
  final List<String> ids;
  @override
  Widget build(BuildContext context) {
    final list = ids.map(lesson).nonNulls.take(3).toList();
    if (list.isEmpty) return const SizedBox.shrink();
    return Section(
      'Good to know',
      top: 18,
      children: [
        Rows([for (final l in list) LessonRow(l)], indent: 92),
      ],
    );
  }
}

/// The lesson that explains one step of the plan.
String? lessonForPlan(PlanItem i) => switch (i.id) {
  'p.iron' => 'iron',
  'p.ogtt' => 'sugar',
  'p.nt' || 'p.anomaly' => 'scans',
  'p.td1' || 'p.td2' || 'p.tdap' || 'p.flu' => 'mother-vaccines',
  'p.class' || 'p.plan' => 'ready',
  'p.bloods' => 'low-blood',
  'm.feed' => 'breasts',
  'm.mood' => 'mood',
  'm.pelvic' || 'm.day3' || 'm.week2' => 'recovery',
  'm.week6' => 'after-protection',
  'n.vitd' => 'vitamin-d',
  'n.rop' => 'early-baby',
  'n.hearing' || 'n.screen' => 'first-tests',
  'n.day3' || 'n.day14' => 'jaundice',
  'c.6m' => 'feed-ready',
  'c.9m.food' => 'feed-own',
  'c.12m.food' => 'feed-groups',
  'c.12m' => 'teeth',
  'c.18m' || 'c.24m' => 'talking',
  'v.hpv' || 'v.10y' => 'hpv',
  final x when x.startsWith('p.visit') => 'visits',
  final x when x.startsWith('v.') => 'after-vaccine',
  _ => null,
};

/// One saying. She guesses first; the answer and its source open after.
class MythCard extends StatefulWidget {
  const MythCard(this.m, {super.key, this.margin, this.another});
  final Myth m;

  /// Shows the next saying, once this one is answered.
  final VoidCallback? another;
  final EdgeInsets? margin;
  @override
  State<MythCard> createState() => _MythCardState();
}

class _MythCardState extends State<MythCard> {
  bool? guess;
  @override
  Widget build(BuildContext context) {
    final m = widget.m, c = context.c;
    void say(bool x) => setState(() => guess = x);
    return Tile(
      margin: widget.margin ?? const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('“${m.said}”', style: T.head.copyWith(color: c.ink)),
          gap(12),
          if (guess == null)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Btn('Myth', () => say(false), small: true, second: true),
                Btn('Fact', () => say(true), small: true, second: true),
              ],
            )
          else ...[
            Semantics(
              liveRegion: true,
              child: Text(
                '${guess == m.fact ? 'Yes.' : 'Not quite.'} This is a ${m.fact ? 'fact' : 'myth'}.',
                style: T.strong.copyWith(color: c.ink),
              ),
            ),
            gap(4),
            Text(m.why, style: T.body.copyWith(color: c.soft)),
            gap(8),
            Text(
              m.sources.isEmpty
                  ? 'Basic science. No single guideline covers it.'
                  : 'Source: ${m.sources.map((k) => refs[k]!.body).toSet().join(', ')}',
              style: T.small.copyWith(color: c.faint),
            ),
            Wrap(
              spacing: 8,
              children: [
                if (m.lesson != null)
                  Quiet(
                    'Read more',
                    () => context.push('/f/learn/${m.lesson}'),
                  ),
                if (widget.another != null)
                  Quiet('Another one', widget.another),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ---- Pages ------------------------------------------------------------------

class LearnPage extends StatefulWidget {
  const LearnPage({super.key});
  @override
  State<LearnPage> createState() => _LearnPageState();
}

class _LearnPageState extends State<LearnPage> {
  final q = TextEditingController();
  bool all = false;
  int skip = 0;
  @override
  void dispose() {
    q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, m = s.member, c = context.c;
    final t = q.text.toLowerCase().trim();
    final (hit, also) = lessonHits(t, s, m);
    final said = found(t, myths, (x) => x.said, (x) => x.why);
    final shots = found(
      t,
      vaccineInfo,
      (v) => '${v.name} vaccine',
      (v) => v.brands.map((b) => b.name).join(' '),
    );
    final now = lessonsFor(s, m), odd = mythsFor(s, m);
    final kept = [
      for (final l in lessons)
        if (s.picks[_keep(l.id)] != null) l,
    ];
    final near = _near(s, m);
    final far = [
      for (final k in [...topics.keys, 'vaccine'])
        if (!near.contains(k)) k,
    ];
    return Screen(
      back: false,
      tone: ToneName.plain,
      doodles: const [Dood.sun],
      title: tr('Learn'),
      top: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Input(
              q,
              label: 'Search',
              hint: 'Search, for example ${_example(s, m)}',
              onChanged: (_) => setState(() {}),
            ),
          ),
          const Align(alignment: Alignment.centerLeft, child: WhoRow()),
        ],
      ),
      children: [
        if (t.isNotEmpty) ...[
          gap(16),
          if (urgent(t)) ...[const HelpNow(), gap(8)],
          if (shots.isNotEmpty) ...[
            Rows([for (final v in shots) VaccineRow(v)], indent: 78),
            gap(8),
          ],
          if (hit.isEmpty && shots.isEmpty && said.isEmpty)
            const Blank(
              'Nothing on that yet',
              'Your doctor or the 104 health helpline can answer it.',
            )
          else
            Rows([for (final l in hit) LessonRow(l)], indent: 92),
          if (also.isNotEmpty)
            Fold(
              'Also mentioned in',
              key: ValueKey('also $t'),
              count: also.length,
              child: Rows([for (final l in also) LessonRow(l)], indent: 92),
            ),
          if (said.isNotEmpty)
            Fold(
              'Myth or fact?',
              key: ValueKey('said $t'),
              count: said.length,
              child: Column(
                children: [
                  for (final x in said) MythCard(x, key: ValueKey(x.id)),
                ],
              ),
            ),
        ] else ...[
          Cols([
            if (now.isNotEmpty)
              Section(
                _forNow(s, m),
                action: now.length <= 3
                    ? null
                    : all
                    ? 'Show less'
                    : 'Show more',
                onAction: () => setState(() => all = !all),
                children: [
                  Rows([
                    for (final l in now.take(all ? 9 : 3)) LessonRow(l),
                  ], indent: 92),
                ],
              ),
            if (kept.isNotEmpty)
              Section(
                'Saved',
                children: [
                  Rows([for (final l in kept) LessonRow(l)], indent: 92),
                ],
              ),
            if (odd.isNotEmpty)
              Section(
                'Myth or fact?',
                action: 'All of them',
                onAction: () => context.push('/f/myths'),
                children: [
                  if (odd[(s.now.day + skip) % odd.length] case final x)
                    MythCard(
                      x,
                      key: ValueKey(x.id),
                      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                      another: odd.length < 2
                          ? null
                          : () => setState(() => skip++),
                    ),
                ],
              ),
            Side(
              Section(
                'All lessons',
                children: [
                  Rows([for (final k in near) _topic(context, k)], indent: 78),
                  gap(8),
                  More(
                    tr('More topics'),
                    [for (final k in far) _named(k)].join(', '),
                    icon: Ph.bookOpen,
                    roomy: true,
                    child: Column(
                      children: [for (final k in far) _topic(context, k)],
                    ),
                  ),
                ],
              ),
            ),
            Pad(
              top: 16,
              child: Text(
                'Every lesson names its sources: the Health Ministry, ICMR, the Indian Academy of Pediatrics and FOGSI first.',
                style: T.small.copyWith(color: c.faint),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Quiet(
                  'Sources and photo credits',
                  () => context.push('/f/credits'),
                ),
              ),
            ),
          ]),
        ],
      ],
    );
  }

  /// Says why these came up, in place of just “now”.
  static String _forNow(Store s, Member m) {
    if (m.isPregnant) {
      return 'For ${m.name}, at ${Pregnancy.weeksAt(m.edd!, s.now)} weeks';
    }
    if (m.isChild && m.dob != null) {
      return 'For ${m.name}, at ${ageInWords(m.dob!, s.now)}';
    }
    return 'For ${m.name}, now';
  }

  static String _example(Store s, Member m) => m.isPregnant
      ? 'back pain'
      : m.isChild
      ? 'fever'
      : cyclic(m, s.now)
      ? 'cramps'
      : 'stitches';

  /// The topics that fit this person come first. The others open below.
  static List<String> _near(Store s, Member m) {
    if (m.isPregnant) return ['pregnancy', 'birth', 'newborn'];
    if (!m.isChild) {
      return cyclic(m, s.now) ? ['women', 'fertility'] : ['birth', 'newborn'];
    }
    final days = m.dob == null ? 0 : daysBetween(m.dob!, s.now);
    return [
      if (days < 180) 'newborn',
      'childhood',
      'vaccine',
      if (days > 8 * 365) 'development',
    ];
  }

  static String _named(String k) =>
      k == 'vaccine' ? 'Vaccines' : tr(topics[k]!.$1);

  Widget _topic(BuildContext context, String k) {
    final t = topics[k];
    final n = t == null
        ? vaccineInfo.length
        : lessons.where((l) => l.stage == k).length;
    return Item(
      lead: Glyph(
        t?.$3 ?? Ph.syringe,
        tone: t == null ? ToneName.child : stageHue(k),
      ),
      title: t == null ? 'About each vaccine' : tr(t.$1),
      sub: t?.$2 ?? 'Why, side effects, how it is given, cost',
      trail: Text('$n', style: T.label.copyWith(color: context.c.faint)),
      go: true,
      onTap: () => context.push(switch (k) {
        'fertility' => '/f/fertility',
        _ => t == null ? '/f/vaccine' : '/f/topic/$k',
      }),
    );
  }
}

/// How the longer topics are sorted, so nobody faces one long list.
const groups = <String, List<(String, List<String>)>>{
  'women': [
    (
      'Periods',
      [
        'normal-period',
        'pads',
        'late-period',
        'irregular',
        'heavy',
        'spotting',
        'cramps',
        'pms',
      ],
    ),
    (
      'Itching, discharge, infections',
      ['discharge', 'thrush', 'fishy-smell', 'uti', 'sti', 'pelvic-infection'],
    ),
    (
      'Planning and protection',
      [
        'protection',
        'copper-t',
        'emergency-pill',
        'family-complete',
        'abortion',
        'planning',
        'thalassaemia',
        'after-loss',
      ],
    ),
    (
      'Womb, breasts and check-ups',
      [
        'checks',
        'breast-know',
        'cervix-test',
        'fibroids',
        'ovary-cyst',
        'endometriosis',
        'prolapse',
        'painful-sex',
      ],
    ),
    (
      'Your whole health',
      [
        'low-blood',
        'thyroid',
        'facial-hair',
        'bones',
        'menopause',
        'safe-home',
      ],
    ),
  ],
  'fertility': [
    (
      'Start here',
      [
        'infertility',
        'fert-her',
        'fert-him',
        'fert-change',
        'fert-first-visit',
        'fert-second',
      ],
    ),
    ('Tests', ['fert-semen', 'fert-tests-her', 'fert-tubes', 'fert-reserve']),
    (
      'Treatment, step by step',
      [
        'fert-tablets',
        'fert-iui',
        'fert-ivf',
        'fert-icsi',
        'fert-unexplained',
        'fert-warning',
      ],
    ),
    (
      'Your rights, the cost and the clinic',
      ['fert-law', 'fert-cost', 'fert-extras'],
    ),
    (
      'You, and other ways to a family',
      ['fert-feelings', 'fert-donor', 'fert-freeze', 'fert-adopt'],
    ),
  ],
  'pregnancy': [
    (
      'Visits, tests and help',
      [
        'just-found',
        'visits',
        'schemes',
        'work-leave',
        'scans',
        'mother-vaccines',
        'sugar',
        'pressure',
        'blood-group',
        'illness-before',
        'hepb-mother',
      ],
    ),
    (
      'Food and daily life',
      [
        'eating',
        'iron',
        'exercise',
        'sleep-side',
        'mood-preg',
        'travel-preg',
        'sex-preg',
        'medicines',
        'no-tobacco',
        'infections-preg',
      ],
    ),
    (
      'Aches and discomforts',
      [
        'nausea',
        'heartburn',
        'constipation-preg',
        'back-pain',
        'pelvic-pain',
        'leg-cramps',
        'swelling',
        'headache-preg',
        'gums',
        'itching-preg',
      ],
    ),
    (
      'The baby inside',
      [
        'movements',
        'early-bleeding',
        'small-baby',
        'twins-preg',
        'low-placenta',
        'breech',
      ],
    ),
    (
      'Getting ready',
      ['warning', 'ready', 'prepare-body', 'waters', 'early-labour', 'overdue'],
    ),
    (
      'Labour and birth',
      ['labour', 'birth-room', 'pain-relief', 'assisted', 'csection', 'vbac'],
    ),
  ],
  'birth': [
    (
      'Healing',
      [
        'recovery',
        'caesarean',
        'stitches',
        'bleeding-after',
        'pelvic-floor',
        'tummy-gap',
        'moving-again',
        'hair-fall',
        'six-weeks',
      ],
    ),
    (
      'Breasts and feeding',
      ['breasts', 'sore-nipples', 'mastitis', 'back-to-work', 'stopping-feeds'],
    ),
    (
      'Mood, sleep and closeness',
      ['mood', 'broken-nights', 'partner', 'sex-after', 'after-protection'],
    ),
  ],
  'newborn': [
    (
      'Feeding',
      [
        'first-feed',
        'latch',
        'enough-milk',
        'express',
        'vitamin-d',
        'spit-up',
        'tongue-tie',
        'mouth-thrush',
      ],
    ),
    (
      'Daily care',
      [
        'first-days-home',
        'nappies',
        'stool-colours',
        'bath',
        'cord',
        'warmth',
        'massage',
        'boys-care',
      ],
    ),
    (
      'Sleep and position',
      ['safe-sleep', 'night-day', 'tummy-time', 'flat-head', 'healthy-hips'],
    ),
    (
      'Crying, skin, nose and eyes',
      [
        'newborn-normal',
        'crying',
        'colic',
        'newborn-skin',
        'cradle-cap',
        'blocked-nose',
        'watery-eye',
        'navel-hernia',
      ],
    ),
    (
      'Tests and warning signs',
      [
        'sick-newborn',
        'first-tests',
        'hearing',
        'jaundice',
        'baby-heart',
        'early-baby',
      ],
    ),
  ],
  'childhood': [
    (
      'First aid',
      [
        'not-breathing',
        'choking',
        'fits',
        'allergy-food',
        'burns',
        'head-bump',
        'broken-bone',
        'cuts',
        'nosebleed',
        'poison',
        'snake-bite',
        'dog-bite',
      ],
    ),
    (
      'Fever, cough and breathing',
      [
        'fever',
        'cough',
        'count-breaths',
        'bronchiolitis',
        'croup',
        'asthma',
        'sore-throat',
        'ear-pain',
        'allergic-nose',
        'tb-child',
        'antibiotics',
      ],
    ),
    (
      'Tummy and urine',
      [
        'loose-stools',
        'vomiting',
        'tummy-ache',
        'constipation-child',
        'worms',
        'typhoid',
        'yellow-eyes',
        'urine-child',
      ],
    ),
    (
      'Rashes and other illness',
      [
        'fever-rash',
        'chickenpox',
        'hand-foot-mouth',
        'mosquito',
        'after-vaccine',
        'growing-pains',
      ],
    ),
    (
      'Skin and hair',
      ['eczema', 'prickly-heat', 'ringworm', 'crusty-sores', 'scabies', 'lice'],
    ),
    ('Teeth, eyes and ears', ['teeth', 'eyesight', 'red-eyes', 'glue-ear']),
    (
      'First meals, 6 months to 2 years',
      [
        'feed-ready',
        'solids',
        'how-much',
        'puree',
        'feed-thick',
        'feed-rich',
        'feed-malt',
        'feed-groups',
        'feed-own',
        'feed-clean',
        'feed-ill',
        'feed-bought',
        'after-first',
      ],
    ),
    (
      'Food and growing',
      [
        'iron-child',
        'fussy',
        'junk-food',
        'how-they-grow',
        'thin-child',
        'vitamins',
        'food-toddler',
        'food-preschool',
        'food-school',
        'short-child',
      ],
    ),
    (
      'Playing, talking, behaviour',
      [
        'play-baby',
        'active-play',
        'early-years',
        'milestones-worry',
        'school-start',
        'yoga',
        'talking',
        'stammer',
        'autism',
        'screens',
        'child-sleep',
        'tantrums',
        'potty',
        'bedwetting',
        'soiling',
        'pica',
        'restless',
        'learning-hard',
      ],
    ),
    (
      'When illness keeps coming back',
      [
        'serious-infection',
        'tummy-again',
        'cough-again',
        'weak-immunity',
        'covid-child',
      ],
    ),
    (
      'Staying safe',
      [
        'home-safe',
        'road-safe',
        'online-safe',
        'water-safety',
        'safe-touch',
        'heat-child',
        'pollution',
        'travel-child',
        'child-rights',
      ],
    ),
    (
      'Living with a long illness',
      [
        'long-illness',
        'diabetes-child',
        'thyroid-child',
        'coeliac',
        'thalassaemia-child',
        'haemophilia',
        'heart-born',
        'after-heart-op',
        'child-bp',
        'nephrotic',
        'kidney-born',
        'kidney-long',
        'liver-child',
        'joints',
        'hiv-child',
        'cystic-fibrosis',
        'home-oxygen',
      ],
    ),
    (
      'Fits, muscles and special needs',
      [
        'fit-now',
        'epilepsy',
        'cerebral-palsy',
        'weak-limbs',
        'duchenne',
        'down-syndrome',
        'slow-learner',
        'birth-differences',
        'gene-next',
      ],
    ),
    (
      'Cancer and very serious illness',
      ['leukaemia', 'cancer-care', 'marrow', 'after-cancer', 'comfort-care'],
    ),
  ],
  'development': [
    (
      'Body',
      [
        'puberty',
        'early-late-puberty',
        'first-period',
        'acne',
        'teen-vaccines',
        'hpv',
        'teen-food',
        'gym',
      ],
    ),
    (
      'Mind and school',
      ['teen', 'teen-mind', 'eating-disorder', 'exams', 'bullying', 'drugs'],
    ),
  ],
};

class TopicPage extends StatefulWidget {
  const TopicPage(this.id, {super.key});
  final String id;
  @override
  State<TopicPage> createState() => _TopicPageState();
}

class _TopicPageState extends State<TopicPage> {
  int? at;
  @override
  Widget build(BuildContext context) {
    final id = widget.id, t = topics[id];
    if (t == null) return const Missing(home: '/f/learn');
    final odd = myths.where((m) => m.stage == id).toList();
    final shelves = <(String, int, Widget)>[
      for (final (name, ids) in groups[id]!)
        (
          name,
          ids.length,
          Rows([for (final l in ids) LessonRow(lesson(l)!)], indent: 92),
        ),
      if (odd.isNotEmpty)
        (
          'Myth or fact?',
          odd.length,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final m in odd)
                MythCard(
                  m,
                  key: ValueKey(m.id),
                  margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                ),
            ],
          ),
        ),
    ];
    return Screen(
      home: '/f/learn',
      width: deskWidth,
      tone: stageHue(id),
      doodles: const [Dood.leaf],
      title: tr(t.$1),
      lead: t.$2,
      children: [
        gap(8),
        LayoutBuilder(
          builder: (context, box) => box.maxWidth < 860
              // Closed, so the whole shelf can be seen at once.
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (name, n, list) in shelves)
                      Fold(name, count: n, child: list),
                  ],
                )
              : _beside(context, shelves, at ?? _first(context)),
        ),
      ],
    );
  }

  /// The shelf with what this person needs soonest.
  int _first(BuildContext context) {
    final s = context.store;
    for (final l in lessonsFor(s, s.member).take(3)) {
      final i = groups[widget.id]!.indexWhere((g) => g.$2.contains(l.id));
      if (i >= 0) return i;
    }
    return 0;
  }

  Widget _beside(
    BuildContext context,
    List<(String, int, Widget)> shelves,
    int on,
  ) {
    final c = context.c;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: Section(
            'Pick a part',
            children: [
              Rows([
                for (final (i, (name, n, _)) in shelves.indexed)
                  Semantics(
                    selected: i == on,
                    child: Material(
                      color: i == on
                          ? c.tone(stageHue(widget.id)).tint
                          : c.surface,
                      child: Item(
                        title: name,
                        trail: Text(
                          '$n',
                          style: T.label.copyWith(color: c.faint),
                        ),
                        go: true,
                        onTap: () => setState(() => at = i),
                      ),
                    ),
                  ),
              ]),
            ],
          ),
        ),
        Expanded(
          flex: 5,
          child: Section(shelves[on].$1, children: [shelves[on].$3]),
        ),
      ],
    );
  }
}

/// What to read after [id]: the next ones on the same shelf. Lessons about a
/// loss or an ending are never put in front of someone who did not ask.
List<Lesson> readNext(String id) {
  const quiet = {'after-loss', 'abortion', 'family-complete', 'comfort-care'};
  if (quiet.contains(id)) return const [];
  for (final shelves in groups.values) {
    for (final (_, ids) in shelves) {
      final at = ids.indexOf(id);
      if (at < 0) continue;
      return [...ids.skip(at + 1), ...ids.take(at)]
          .where((x) => !quiet.contains(x))
          .take(3)
          .map((x) => lesson(x)!)
          .toList();
    }
  }
  return const [];
}

/// Keeps a temperature on one line.
String _whole(String t) => t.replaceAll(' °', '\u00a0°');

/// Lessons kept to read again, on this device only.
String _keep(String id) => 'keep.$id';

class LessonPage extends StatelessWidget {
  const LessonPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final a = lesson(id), c = context.c;
    if (a == null) return const Missing(home: '/f/learn');
    final photo = photos[id];
    final odd = myths.where((m) => m.lesson == id).toList();
    final kept = context.store.picks[_keep(id)] != null, next = readNext(id);
    return Screen(
      home: '/f/learn',
      width: 640,
      tone: stageHue(a.stage),
      doodles: const [Dood.leaf],
      title: a.title,
      actions: [
        IconAct(
          kept ? PhFill.heart : Ph.heart,
          kept ? 'Remove from saved' : 'Save',
          () {
            context.act.pickFor(_keep(id), kept ? null : '1');
            say(
              context,
              kept ? 'Removed from saved' : 'Saved. You will find it in Learn.',
            );
          },
          round: true,
        ),
      ],
      children: [
        if (photo != null) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(R.md),
              child: PhotoArt(
                id,
                height: context.isWide ? 320 : 236,
                width: double.infinity,
                stage: a.stage,
              ),
            ),
          ),
          Credit(photo),
        ],
        Tile(
          pad: 8,
          child: Column(
            children: [
              for (final (i, (h, t)) in a.points.indexed) ...[
                if (i > 0) const Rule(indent: 62),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 16, 16, 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: c.tone(stageHue(a.stage)).bold,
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(h, style: T.strong.copyWith(color: c.ink)),
                            gap(4),
                            Text(
                              _whole(t),
                              style: T.body.copyWith(color: c.soft),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        gap(12),
        if (id == 'after-vaccine') ...[const FeverCard(), gap(12)],
        Panel(
          tone: ToneName.alert,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('When to get help', style: T.head.copyWith(color: c.danger)),
              gap(4),
              Text(_whole(a.when), style: T.body.copyWith(color: c.ink)),
            ],
          ),
        ),
        if (id.contains('vaccine')) ...[gap(12), const PricesCard()],
        gap(16),
        Pad(
          child: Btn(
            'Talk to someone: ${needOf(a.need).say.toLowerCase()}',
            () => context.push('/f/find?need=${a.need}'),
            second: true,
          ),
        ),
        if (odd.isNotEmpty)
          Section(
            'Myth or fact?',
            children: [for (final m in odd) MythCard(m, key: ValueKey(m.id))],
          ),
        if (next.isNotEmpty)
          Section(
            'Read next',
            children: [
              Rows([for (final l in next) LessonRow(l)], indent: 92),
            ],
          ),
        Section(
          'Where this comes from',
          top: 18,
          children: [
            Rows([for (final k in a.sources) RefRow(refs[k]!)]),
            Pad(
              top: 12,
              child: Text(
                'General information, not advice for your case. Written from these sources and waiting for a doctor’s review.',
                style: T.small.copyWith(color: c.faint),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class RefRow extends StatelessWidget {
  const RefRow(this.r, {super.key});
  final Ref r;
  @override
  Widget build(BuildContext context) => Item(
    title: r.body,
    sub: '${r.title}${r.year.isEmpty ? '' : ', ${r.year}'}',
    go: r.url.isNotEmpty,
    onTap: r.url.isEmpty ? null : () => openLink(context, r.url),
  );
}

class MythsPage extends StatelessWidget {
  const MythsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store, m = s.member;
    final mine = mythsFor(s, m).take(8).toList(),
        ids = {for (final x in mine) x.id};
    return Screen(
      home: '/f/learn',
      width: 760,
      tone: ToneName.plain,
      doodles: const [Dood.cloud],
      title: 'Myth or fact?',
      lead: 'Guess first. The answer comes with its source.',
      top: const Align(alignment: Alignment.centerLeft, child: WhoRow()),
      children: [
        gap(12),
        if (mine.isNotEmpty)
          Section(
            'For ${m.name}, now',
            top: 0,
            children: [for (final x in mine) MythCard(x, key: ValueKey(x.id))],
          ),
        gap(8),
        for (final e in topics.entries)
          if (myths
                  .where((x) => x.stage == e.key && !ids.contains(x.id))
                  .toList()
              case final rest when rest.isNotEmpty)
            Fold(
              tr(e.value.$1),
              count: rest.length,
              child: Column(
                children: [
                  for (final x in rest) MythCard(x, key: ValueKey(x.id)),
                ],
              ),
            ),
      ],
    );
  }
}

class CreditsPage extends StatelessWidget {
  const CreditsPage({super.key});
  @override
  Widget build(BuildContext context) => Screen(
    home: '/f/learn',
    width: 760,
    tone: ToneName.plain,
    title: 'Sources and photo credits',
    children: [
      gap(8),
      Fold(
        'Guidelines used',
        count: refs.length,
        child: Rows([for (final r in refs.values) RefRow(r)]),
      ),
      if (photos.isNotEmpty)
        Fold(
          'Photographs',
          count: photos.length,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Pad(
                child: Text(
                  'From Wikimedia Commons, cropped to fit. Each keeps its own licence. The people in them do not endorse Bridgr.',
                  style: T.small.copyWith(color: context.c.soft),
                ),
              ),
              gap(8),
              Rows([
                for (final e in photos.entries)
                  Item(
                    lead: ClipRRect(
                      borderRadius: BorderRadius.circular(R.md),
                      child: ExcludeSemantics(
                        child: PhotoArt(e.key, height: 58, width: 58),
                      ),
                    ),
                    title: e.value.title,
                    sub: '${e.value.by}. ${e.value.licence}',
                    go: true,
                    onTap: () => openLink(context, e.value.page),
                  ),
              ], indent: 92),
            ],
          ),
        ),
    ],
  );
}
