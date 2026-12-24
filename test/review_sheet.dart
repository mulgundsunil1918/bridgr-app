// Writes web/review.html: every piece of medical wording in the app, for a
// clinician to tick or correct. Run it again after changing any content:
//   flutter test test/review_sheet.dart
import 'dart:convert';
import 'dart:io';

import 'package:bridgr/app/l10n.dart';
import 'package:bridgr/domain/care_plan.dart';
import 'package:bridgr/domain/content.dart';
import 'package:bridgr/domain/lessons.dart';
import 'package:bridgr/domain/myths.dart';
import 'package:bridgr/domain/photos.dart';
import 'package:bridgr/domain/pregnancy.dart';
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
    'The chart now places the dots by age from the due date until 2 years. No Indian guideline for this was found; it follows the Royal College of Paediatrics in the UK.',
  ),
  (
    'Iron and worm tablets for children',
    'Added to the child’s plan: iron syrup from 6 months, worm tablets from 1 year and then twice a year. From Anaemia Mukt Bharat.',
  ),
  (
    'Third polio injection at 9 months',
    'Added as “where your state gives it”. Maharashtra’s schedule lists it. The central summary of March 2026 does not.',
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
    'Compared line by line with the IAP’s 2025 paper. All ages match. The HPV line now says one dose for girls before 15.',
  ),
];

void main() {
  test('write the review sheet', () {
    String src(List<String> k) => k
        .map(
          (x) =>
              '${refs[x]!.line}${read.contains(x) ? '' : ' (not opened, check it)'}',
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
    for (final (set, title, why, s) in planWording) {
      add('Care plan: $set', 'p:$set:$title', title, [why], s);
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
