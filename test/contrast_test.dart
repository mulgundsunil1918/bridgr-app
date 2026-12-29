import 'dart:math' as math;

import 'package:bridgr/design/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double _ratio(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + .05) / (math.min(x, y) + .05);
}

/// WCAG 2.2 AA: 4.5 to 1 for words, 3 to 1 for shapes that carry meaning.
void main() {
  for (final (name, p) in [('day', Palette.day), ('night', Palette.dusk)]) {
    test('words can be read by $name', () {
      final low = <String>[];
      void words(String what, Color on, Color under, [double need = 4.5]) {
        final r = _ratio(on, under);
        if (r < need) low.add('$what ${r.toStringAsFixed(2)}');
      }

      for (final (n, g) in [('ground', p.ground), ('surface', p.surface)]) {
        words('ink on $n', p.ink, g);
        words('soft on $n', p.soft, g);
        words('faint on $n', p.faint, g);
        words('danger on $n', p.danger, g);
        words('action on $n', p.action, g, 3);
      }
      words('button', p.onAction, p.action);
      words('ink on danger', p.ink, p.dangerTint);
      words('danger on its tint', p.danger, p.dangerTint);
      words('overdue on its tint', p.late, p.lateTint);
      words('danger on band', p.danger, p.surface);
      words('soft on band', p.soft, p.band);
      for (final x in ToneName.values) {
        final t = p.tone(x);
        words('${x.name} deep on surface', t.deep, p.surface);
        words('${x.name} deep on tint', t.deep, t.tint);
        words('${x.name} deep on bold', t.deep, t.bold);
        words('${x.name} ink on tint', p.ink, t.tint);
        words('${x.name} ink on bold', p.ink, t.bold);
        words('${x.name} soft on tint', p.soft, t.tint);
        words('${x.name} mark on surface', t.mark, p.surface, 3);
        words('white on ${x.name}', Colors.white, t.solid);
      }
      expect(low, isEmpty);
    });
  }
}
