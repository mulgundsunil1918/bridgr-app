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
};

const doubts = [
  (
    'Anti-D',
    'There is no step for a mother with a negative blood group, though the app stores the group. Should the plan add "Ask about the anti-D injection" at 28 weeks and after birth?',
  ),
  (
    'Flu vaccine in pregnancy',
    'Shown from 14 to 34 weeks. FOGSI’s 2026 file could not be opened. Is any week right, or from the second trimester?',
  ),
  (
    'Iron and worm tablets for children',
    'The lesson says iron from 6 months and worm tablets twice a year. The care plan has no step for either. Should it?',
  ),
  (
    'Growth of early babies',
    'The app judges smiling and sitting by corrected age until 2 years. Growth charts use the real age, with a line telling parents to ask. Should the chart use corrected age?',
  ),
  (
    'Polio dose at 9 months',
    'The government schedule now lists a third injected polio dose at 9 months. Check the 9-month step below says so in the way your state gives it.',
  ),
  (
    'Zinc',
    'The lesson says zinc for 14 days with no dose. Is that right for a parent to read, or should it only say "ask for zinc"?',
  ),
  (
    'Emergency pill',
    'The wording is "See a doctor or chemist today. An emergency pill works best straight away, and gets weaker each day." No brand, dose or hour limit is given. Is that enough?',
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

    for (final (i, d) in doubts.indexed) {
      add('Please decide these first', 'q$i', d.$1, [d.$2]);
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
