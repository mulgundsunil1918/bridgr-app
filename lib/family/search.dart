import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/content.dart';
import '../domain/find.dart';
import '../domain/models.dart';
import '../domain/pregnancy.dart';
import '../domain/store.dart';
import '../domain/vaccines.dart';
import 'learn.dart';
import 'records.dart';
import 'vaccine.dart';

/// Every page of the family side, by the words someone might use for it.
/// `{kid}` and `{mum}` become the person it is about.
const appPages = <(IconData, String, String, String)>[
  (
    Ph.chartLineUp,
    'Growth chart',
    'weight height head size growing',
    '/f/growth/{kid}',
  ),
  (
    Ph.syringe,
    'Vaccines for my child',
    'schedule due next dose given',
    '/f/vaccines/{kid}',
  ),
  (Ph.wallet, 'Vaccine prices', 'cost brand money', '/f/prices'),
  (Ph.pill, 'Fever after a vaccine', 'paracetamol dose', '/f/calc/fever'),
  (
    Ph.puzzlePiece,
    'Milestones',
    'sitting walking talking smile development',
    '/f/milestones/{kid}',
  ),
  (
    Ph.notebook,
    'Baby diary',
    'feeds sleep nappies log breastfeeding',
    '/f/diary/{kid}',
  ),
  (
    Ph.carrot,
    'Meal planner',
    'baby food menu solids weaning complementary feeding khichdi what to cook',
    '/f/meals/{kid}',
  ),
  (
    Ph.bowlFood,
    'Baby food recipes',
    'puree porridge ragi khichdi mash cook annaprashan',
    '/f/recipes',
  ),
  (
    Ph.bowlFood,
    'First foods',
    'solids weaning allergy eating',
    '/f/foods/{kid}',
  ),
  (Ph.pill, 'Medicines given', 'dose tablet syrup', '/f/medicines/{kid}'),
  (
    Ph.hospital,
    'Hospital visits',
    'admitted admission emergency surgery discharge clinic follow-up',
    '/f/visits/{kid}',
  ),
  (Ph.tooth, 'Milk teeth', 'tooth teething', '/f/teeth/{kid}'),
  (
    Ph.star,
    'Memory book',
    'photo first word first step letter',
    '/f/memories/{any}',
  ),
  (
    Ph.flower,
    'Infertility',
    'trying for a baby conceive ivf iui semen sperm test clinic',
    '/f/fertility',
  ),
  (
    Ph.testTube,
    'Read a semen report',
    'sperm count motility infertility male',
    '/f/semen',
  ),
  (Ph.path, 'Roadmap', 'plan steps visits next due', '/f/journey'),
  (
    Ph.babyCarriage,
    'My baby this week',
    'week by week pregnancy size',
    '/f/week/{week}',
  ),
  (Ph.heartbeat, 'Blood pressure and weight', 'bp kg health', '/f/health'),
  (
    Ph.calendarBlank,
    'Period tracker',
    'cycle fertile ovulation safe days',
    '/f/period',
  ),
  (
    Ph.personArmsSpread,
    'My body today',
    'cramps symptoms water discharge',
    '/f/body',
  ),
  (Ph.smiley, 'How I feel', 'mood low sad anxious stress', '/f/mood'),
  (Ph.timer, 'Time my pains', 'contractions labour', '/f/contractions'),
  (Ph.leaf, 'Breathing and pelvic floor', 'relax exercise kegel', '/f/breathe'),
  (Ph.suitcaseSimple, 'Hospital bag', 'pack list', '/f/bag'),
  (Ph.note, 'Birth wishes', 'birth plan', '/f/wishes'),
  (Ph.wallet, 'Money for the birth', 'cost scheme government help', '/f/money'),
  (Ph.star, 'Baby names', 'name meaning', '/f/names'),
  (
    Ph.compassTool,
    'When is my baby due?',
    'due date calculator edd weeks',
    '/f/calc/due',
  ),
  (
    Ph.compassTool,
    'When can I get pregnant?',
    'fertile days ovulation safe',
    '/f/calc/fertile',
  ),
  (
    Ph.compassTool,
    'How much weight should I gain?',
    'pregnancy bmi',
    '/f/calc/weight',
  ),
  (
    Ph.compassTool,
    'How tall will my child be?',
    'height calculator',
    '/f/calc/height',
  ),
  (
    Ph.compassTool,
    'My baby came early',
    'premature preterm corrected age',
    '/f/calc/early',
  ),
  (
    Ph.calendarCheck,
    'My bookings',
    'appointment visit cancel change time',
    '/f/bookings',
  ),
  (Ph.chatCircle, 'Messages', 'chat talk to doctor', '/f/messages'),
  (Ph.bag, 'Shop', 'buy order', '/f/shop'),
  (Ph.package, 'My orders', 'delivery return', '/f/orders'),
  (Ph.folderOpen, 'Records', 'report prescription scan photo', '/f/records'),
  (
    Ph.identificationCard,
    'One-page summary',
    'print show doctor',
    '/f/summary/{any}',
  ),
  (
    Ph.shareNetwork,
    'Who can see my records',
    'share privacy stop',
    '/f/sharing',
  ),
  (Ph.question, 'Questions for the doctor', 'ask write', '/f/ask'),
  (Ph.bellRinging, 'Reminders', 'tablet alarm drops', '/f/reminders'),
  (
    Ph.gear,
    'Choose your reminders',
    'notification notifications alert ring vaccine visit memory settings',
    '/f/settings/alerts',
  ),
  (Ph.usersThree, 'Helping hands', 'father grandparent jobs', '/f/helpers'),
  (
    Ph.usersThree,
    'Add someone to my family',
    'child baby twins profile',
    '/f/add',
  ),
  (Ph.gear, 'Settings', 'password account phone address', '/f/settings'),
  (
    Ph.translate,
    'Text size, dark mode and language',
    'bigger letters night kannada hindi colours',
    '/f/settings/look',
  ),
  (
    Ph.lock,
    'PIN lock and privacy',
    'block data copy fingerprint hide',
    '/f/settings/privacy',
  ),
];

/// The address with real people in it, or null when nobody fits.
String? pathFor(String path, Store s) {
  final m = s.member;
  final kid = m.isChild ? m : s.family.children.firstOrNull;
  if (path.contains('{kid}')) {
    return kid == null ? null : path.replaceAll('{kid}', kid.id);
  }
  if (path.contains('{week}')) {
    final mum = m.isPregnant
        ? m
        : s.family.members.where((x) => x.isPregnant).firstOrNull;
    return mum == null
        ? null
        : path.replaceAll(
            '{week}',
            '${Pregnancy.weeksAt(mum.edd!, s.now).clamp(4, 42)}',
          );
  }
  return path.replaceAll('{any}', m.id);
}

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final q = TextEditingController();
  @override
  void dispose() {
    q.dispose();
    super.dispose();
  }

  /// What people ask for most, for whoever is on screen.
  List<String> _often(Store s, Member m) => m.isPregnant
      ? [
          'Due date',
          'Scan',
          'What to eat',
          'Back pain',
          'Hospital bag',
          'Vaccines',
        ]
      : m.isChild
      ? [
          'Fever',
          'Vaccines',
          'Growth',
          'Cough',
          'Loose motion',
          'Food',
          'Nanny',
        ]
      : ['Periods', 'Fertile days', 'Cramps', 'Low iron', 'Women’s doctor'];

  @override
  Widget build(BuildContext context) {
    final s = context.store, t = q.text.trim();
    final pages = [
      for (final p in found(t, appPages, (p) => p.$2, (p) => p.$3))
        if (pathFor(p.$4, s) case final to?) (p, to),
    ].take(4).toList();
    final care = found(
      t,
      [...needs, womenNeed],
      (n) => '${n.say} ${n.label}',
      (n) => n.plain,
    ).take(3).toList();
    final shots = found(
      t,
      vaccineInfo,
      (v) => '${v.name} vaccine',
      (v) => v.brands.map((b) => b.name).join(' '),
    ).take(3).toList();
    final (top, rest) = lessonHits(t, s, s.member);
    final read = [...top, ...rest].take(8).toList();
    final papers = [
      if (t.length > 1)
        for (final r in s.records)
          if (s.family.member(r.memberId) != null && holds(r, t)) r,
    ]..sort((a, b) => b.date.compareTo(a.date));
    final none =
        papers.isEmpty &&
        pages.isEmpty &&
        care.isEmpty &&
        shots.isEmpty &&
        read.isEmpty;
    return Screen(
      home: '/f/today',
      width: 640,
      tone: ToneName.plain,
      title: tr('What do you need?'),
      top: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Input(
          q,
          label: 'Search',
          hint: 'A word, like fever or scan',
          focus: true,
          onChanged: (_) => setState(() {}),
        ),
      ),
      children: [
        if (t.isEmpty)
          Pad(
            top: 16,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final x in _often(s, s.member))
                  Pick(x, false, () => setState(() => q.text = x)),
              ],
            ),
          )
        else ...[
          gap(16),
          if (urgent(t)) ...[const HelpNow(), gap(8)],
          if (none)
            const Blank(
              'Nothing found',
              'Try one short word. For a health question you can also call 104.',
            ),
          if (pages.isNotEmpty)
            Section(
              'In the app',
              top: 6,
              children: [
                Rows([
                  for (final ((icon, title, _, _), to) in pages)
                    Item(
                      lead: Glyph(icon),
                      title: title,
                      go: true,
                      onTap: () => context.push(to),
                    ),
                ], indent: 78),
              ],
            ),
          if (papers.isNotEmpty)
            Section(
              tr('Records'),
              top: 14,
              children: [
                Rows([
                  for (final r in papers.take(3)) RecordRow(r),
                ], indent: 78),
              ],
            ),
          if (care.isNotEmpty)
            Section(
              tr('Book'),
              top: 14,
              children: [
                Rows([
                  for (final n in care)
                    Item(
                      lead: Glyph(n.icon, tone: n.tone),
                      title: n.say,
                      sub: n.plain,
                      go: true,
                      onTap: () => context.push(
                        n.id == 'shop' ? '/f/shop' : '/f/find?need=${n.id}',
                      ),
                    ),
                ], indent: 78),
              ],
            ),
          if (read.isNotEmpty || shots.isNotEmpty)
            Section(
              tr('Learn'),
              top: 14,
              children: [
                Rows([
                  for (final v in shots) VaccineRow(v),
                  for (final l in read) LessonRow(l),
                ], indent: 92),
              ],
            ),
        ],
      ],
    );
  }
}
