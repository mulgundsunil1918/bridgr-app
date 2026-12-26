import 'package:bridgr/domain/find.dart';
import 'package:bridgr/domain/lessons.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/myths.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';

List<String> _ids(String q) => [
  for (final l in found(
    q,
    lessons,
    (l) => l.title,
    (l) => [for (final (h, t) in l.points) '$h $t'].join(' '),
  ))
    l.id,
];

void main() {
  test('the words families type find the right lesson', () {
    const want = {
      'my baby has bukhar': 'fever',
      'snake': 'snake-bite',
      'cpr': 'not-breathing',
      'pmos': 'irregular',
      'maternity leave': 'work-leave',
      'pneumonia': 'count-breaths',
      'copper t': 'copper-t',
      'c-section': 'csection',
      'stammering': 'stammer',
      'peeliya': 'yellow-eyes',
      'ulti': 'vomiting',
      'thyroid': 'thyroid',
      'tb': 'tb-child',
      'violence': 'safe-home',
    };
    for (final e in want.entries) {
      expect(_ids(e.key).take(5), contains(e.value), reason: e.key);
    }
  });

  test('a short word is not found inside a longer one', () {
    expect(fits('fit', 'The benefit of walking'), 0);
    expect(fits('fit', 'A fit with fever'), greaterThan(0));
    expect(fits('', 'Anything'), 0);
  });

  test('danger words are noticed, ordinary ones are not', () {
    for (final q in ['baby not breathing', 'snake bite', 'heavy bleeding']) {
      expect(urgent(q), isTrue, reason: q);
    }
    for (final q in ['growth chart', 'milk', 'nanny', 'vaccine price']) {
      expect(urgent(q), isFalse, reason: q);
    }
  });

  test('lessons stay short enough to read on a phone', () {
    for (final l in lessons) {
      expect(l.points.length, lessThan(6), reason: l.id);
      for (final (h, t) in l.points) {
        expect(h.length, lessThan(56), reason: '${l.id}: $h');
        expect(t.length, lessThan(196), reason: '${l.id}: $h');
      }
    }
    expect(lessons.length, greaterThan(220));
    expect(myths.length, greaterThan(140));
  });

  test('a boy gets the lesson for boys, and a girl does not', () {
    final s = fresh()..enterFamily('f1');
    for (final (sex, has) in [(Sex.boy, true), (Sex.girl, false)]) {
      final m = Member(
        id: 'x',
        name: 'Tara',
        role: MemberRole.child,
        sex: sex,
        dob: addDays(s.now, -9),
      );
      expect(lessonsFor(s, m).any((l) => l.id == 'boys-care'), has);
    }
  });
}
