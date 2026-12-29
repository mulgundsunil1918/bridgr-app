// Writes web/review.html: every piece of medical wording in the app, for a
// clinician to tick or correct. Run it again after changing any content:
//   flutter test test/review_sheet.dart
import 'dart:convert';
import 'dart:io';

import 'package:bridgr/app/l10n.dart';
import 'package:bridgr/domain/care_plan.dart';
import 'package:bridgr/domain/content.dart';
import 'package:bridgr/domain/feeding.dart';
import 'package:bridgr/domain/lessons.dart';
import 'package:bridgr/domain/lessons_iap.dart';
import 'package:bridgr/domain/myths.dart';
import 'package:bridgr/domain/photos.dart';
import 'package:bridgr/domain/pregnancy.dart';
import 'package:bridgr/domain/vaccines.dart';
import 'package:flutter_test/flutter_test.dart';

/// Opened and read while the lessons were written. Everything else was only
/// seen as a search summary.
const read = {
  'icmrAnc',
  'iapSkin',
  'iapFeed',
  'whoPcos',
  'whoMeno',
  'whoBf',
  'whoAnaemia',
  'nhsFood',
  'nhsMove',
  'mhs',
  'uip',
  'nhmFever',
  'iapAcvip',
  'needles',
  'cdcSide',
  'cdcTyphoid',
  'cdcJe',
  'chop',
  'priceA',
  'priceB',
  'priceC',
  'priceD',
  'iapCf',
};

/// What the check against published guidelines changed, December 2026.
const checked = [
  (
    'Anti-D',
    'Added for mothers with a negative blood group: a blood test and injection at about 28 weeks, and within 3 days of the birth if the baby is positive. From FOGSI’s 2022 advice, read as a news summary because FOGSI’s site would not open.',
  ),
  (
    'Flu vaccine in pregnancy',
    'Now shown from 12 to 36 weeks, and says it is safe at any stage. FOGSI’s own papers differ: one says from 12 weeks, another says any time.',
  ),
  (
    'Early scan',
    'Was shown until the end of week 14. Corrected to end with week 13.',
  ),
  (
    'Fever in a young baby',
    'Was 38 °C. Now 37.5 °C or more under the arm, the limit in the Health Ministry’s guideline for babies under 2 months.',
  ),
  (
    'Snake bite and animal bites',
    'Were one line with no first aid. Snake bite now follows the Health Ministry’s guideline: keep the limb still, do not cut, tie, suck or wash. Animal bites now say wash with soap for 15 minutes.',
  ),
  (
    'Growth of babies born early',
    'Fenton 2025 is used from 22 to 50 weeks, then WHO by age from the due date until 2 years, and either can be chosen. The values were compared with the PediTools calculator. No Indian guideline for the switch was found; it follows the Royal College of Paediatrics in the UK.',
  ),
  (
    '91 new lessons and 55 new sayings',
    'Written from the Academy’s guidelines for parents where there is one, otherwise from WHO, RCOG or the NHS. First aid, medicines in pregnancy, bleeding, dengue and fits need your eye first: choking, fits, burns, poison, dog-bite.',
  ),
  (
    'When to see someone about not conceiving',
    'After 12 months, or sooner over 35 or with irregular periods. The WHO page used gives the 12 months only; the rest is common practice.',
  ),
  (
    'Iron and worm tablets for children',
    'Added to the child’s plan: iron syrup from 6 months, worm tablets from 1 year and then twice a year. From Anaemia Mukt Bharat.',
  ),
  (
    'Third polio injection at 9 months',
    'Listed for every baby on the government plan, as in the Health Ministry’s schedule slides. A central summary of March 2026 leaves it out.',
  ),
  (
    'Zinc',
    '14 days is right, as in the Health Ministry’s 2023 child care guide. No dose is given; it now says the health centre will tell you how much.',
  ),
  (
    'Emergency pill',
    'Now says up to 5 days at most, and that a copper-T within 5 days works better. From WHO.',
  ),
  (
    'Protection near menopause',
    'Said 12 months after the last period for everyone. Now 12 months over 50, and 2 years under 50. From UK guidance.',
  ),
  (
    'Low blood in women',
    'Said 1 in 3. India’s surveys say more than half: 57 in 100 in 2019–21, and 56 in 100 in 2023–25.',
  ),
  (
    'IAP vaccine timetable',
    'Compared line by line with the IAP’s 2025 paper. Doses are now numbered. Added: the yearly flu dose at age 1, and a second HPV dose for boys. The yearly flu doses now fall 12 months apart.',
  ),
  (
    'Government vaccine timetable',
    'Every line of the National Immunisation Schedule is now listed, with dose numbers. Added: vitamin A doses 3 to 9.',
  ),
  (
    'Vaccines only some children need',
    'Added for families to switch on when advised: Japanese encephalitis, meningococcal (MCV), flu after 5, PPSV23 and cholera. Rabies, yellow fever and the RSV antibody are explained without dates. Who needs each one was partly written from general knowledge and needs a careful look.',
  ),
  (
    'A page about each vaccine',
    'New. Side effects, fever figures, needles and prices are from the papers named. Three things were written from general knowledge and need a careful look: the sites and routes of vaccines outside the government list, who should wait, and what to expect after BCG, cholera and vitamin A.',
  ),
  (
    'Paracetamol for fever after a vaccine',
    'New, and the only dose in the app. 15 mg for each kg, rounded down, at most 500 mg, 4 to 6 hours apart, no more than 4 in 24 hours, only once fever comes. The Health Ministry says 10 to 15 mg for each kg. Under 6 weeks no dose is shown; under 3 months it says to call a doctor first.',
  ),
  (
    'Meal planner and recipes',
    'New. Ages, amounts, thickness and number of meals are from the Academy’s two feeding guides. The 33 recipes are ordinary home cooking written to fit them, and need your eye. Where the guides differ for 9 to 11 months, the planner says 3 or 4 meals with 1 or 2 snacks.',
  ),
  (
    'Sugar and jaggery before 2 years',
    'The Academy’s feeding guides allow a little sugar or jaggery for energy. WHO’s 2023 guideline advises none before 2 years. The app follows WHO: recipes use ghee, fruit and dates instead, and the lesson on rich food says that the two differ.',
  ),
  (
    '50 lessons from the Academy’s guidelines for parents',
    'New. Topics the app did not have, among them long illnesses, fits, cancer care, disability and child rights. Lessons on an illness a child already has are only in the list and in search, never suggested to a family. Give fits, low sugar, bleeding and fever during cancer treatment your eye first.',
  ),
  (
    'Work and the law',
    'The Academy’s chapter on child labour is looser than the law. The lesson follows the Act: no hiring under 14, and no dangerous work from 14 to 18.',
  ),
  (
    'Three small corrections from the same guidelines',
    'Expressed milk: within 24 hours in the fridge, 4 days at most if the power never goes. Small babies: wipe, do not bathe, until 2.5 kg. Milk after 1 year: not more than 500 mL a day.',
  ),
];

void main() {
  test('write the review sheet', () {
    String src(List<String> k) => k
        .map(
          (x) =>
              '${refs[x]!.line}${read.contains(x) || iapRefs.containsKey(x) && x != 'childAct' ? '' : ' (not opened, check it)'}',
        )
        .join('; ');
    final unknown = read.where((k) => !refs.containsKey(k)).toList();
    expect(unknown, isEmpty);

    // Section, then [key, heading, lines, source].
    final all = <String, List<List<Object>>>{};
    void add(
      String to,
      String key,
      String head,
      List<String> l, [
      String s = '',
    ]) => (all[to] ??= []).add([key, head, l, s]);

    for (final (i, d) in checked.indexed) {
      add('Checked and corrected, December 2026', 'q$i', d.$1, [d.$2]);
    }
    for (final e in dangerSigns.entries) {
      for (final d in e.value) {
        add('Danger signs', 'd:${d.sign}', d.sign, [
          e.key,
          if (d.more != '') d.more,
        ]);
      }
    }
    const names = {
      'women': 'Lessons: periods and women’s health',
      'fertility': 'Lessons: when a baby is taking time',
      'pregnancy': 'Lessons: pregnancy',
      'birth': 'Lessons: birth and recovery',
      'newborn': 'Lessons: newborn',
      'childhood': 'Lessons: small children',
      'development': 'Lessons: growing up',
    };
    for (final l in lessons) {
      add(names[l.stage]!, 'l:${l.id}', l.title, [
        for (final p in l.points) '${p.$1}. ${p.$2}',
        'Get help: ${l.when}',
        if (photos[l.id] case final p?) 'Photo: ${p.alt}',
      ], src(l.sources));
    }
    for (final m in myths) {
      add('Myth or fact', 'm:${m.id}', m.said, [
        '${m.fact ? 'Fact' : 'Myth'}. ${m.why}',
      ], src(m.sources));
    }
    for (final d in dishes) {
      add('Recipes, 6 months to 2 years', 'r:${d.id}', d.name, [
        'From ${d.from} months. Makes ${d.makes}, ${d.minutes} minutes.',
        'Needs: ${[for (final (a, b) in d.needs) '$a, $b'].join('; ')}',
        for (final (i, x) in d.steps.indexed) '${i + 1}. $x',
        'Ready when: ${d.right}',
        if (d.later != '') 'Older: ${d.later}',
        if (d.care != '') 'Take care: ${d.care}',
      ], src(['iapCf']));
    }
    for (final (what, why) in notYet) {
      add('Foods to leave out', 'n:$what', what, [why], src(['iapCf']));
    }
    for (final (set, title, why, s) in planWording) {
      add('Care plan: $set', 'p:$set:$title', title, [why], s);
    }
    for (final v in vaccineInfo) {
      add('About each vaccine', 'x:${v.id}', v.name, [
        'Why: ${v.why}',
        'Safe? ${v.safe}',
        'How: ${v.way.label}. ${v.where} ${v.way.needle}',
        'After: ${v.expect}',
        'Fever: ${v.fever}',
        'Tell the doctor first: ${v.wait}',
        for (final b in v.brands)
          [b.name, b.note, b.price].where((a) => a != '').join(', '),
        if (v.cost != '') v.cost,
        if (v.also != '') v.also,
      ], src(v.sources));
    }
    for (final w in weekNotes) {
      add('Pregnancy week by week', 'w:${w.from}', 'From week ${w.from}', [
        'Baby is like ${w.like}. ${w.baby}',
        w.you,
      ]);
    }
    for (final m in milestones) {
      add('Milestones', 's:${m.id}', m.text, ['${m.month} months, ${m.area}']);
    }
    for (final e in translated.entries) {
      add('Kannada and Hindi menu words', 't:${e.key}', e.key, [
        e.value.$1,
        e.value.$2,
      ]);
    }

    final n = all.values.fold(0, (a, b) => a + b.length);
    expect(n, greaterThan(200));
    final page = File('test/review/page.html').readAsStringSync();
    expect(page.contains('/*DATA*/'), isTrue);
    File('web/review.html').writeAsStringSync(
      page.replaceFirst('/*DATA*/', jsonEncode(all).replaceAll('<', r'\u003c')),
    );
    // ignore: avoid_print
    print('$n items in ${all.length} parts');
  });
}
