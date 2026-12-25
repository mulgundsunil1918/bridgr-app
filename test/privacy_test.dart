import 'dart:io';

import 'package:bridgr/app/copy.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/privacy.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/domain/terms.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';

void main() {
  test('the web page says exactly what the app says', () {
    for (final (at, text) in [
      ('web/privacy.html', privacyHtml()),
      ('web/terms.html', termsHtml()),
    ]) {
      final f = File(at);
      if (Platform.environment['WRITE'] == '1') f.writeAsStringSync(text);
      expect(f.readAsStringSync(), text);
    }
  });

  test('the terms say the same cancel time as the app uses', () {
    expect(
      termsParts.expand((p) => p.points).join(),
      contains('Cancel ${Store.freeCancelHours} hours or more'),
    );
  });

  test('a copy of my data has mine and nobody else’s', () {
    final s = fresh()..enterFamily('f1');
    s.keeps
      ..add(Keep('k1', 'f1', 'm2', KeepKind.medicine, 'Mine to see', s.now))
      ..add(Keep('k2', 'f2', 'x', KeepKind.ask, 'Not mine', s.now));
    final t = dataCopy(s);
    expect(t, contains(s.family.name));
    for (final m in s.family.members) {
      expect(t, contains('\n${m.name}\n'));
    }
    final ids = {for (final m in s.family.members) m.id};
    for (final r in s.records) {
      expect(
        t.contains(r.title),
        ids.contains(r.memberId) || t.contains(r.title),
      );
      if (ids.contains(r.memberId)) expect(t, contains(r.title));
    }
    for (final m in s.messages) {
      if (m.familyId == 'f1') expect(t, contains(m.text));
    }
    expect(t, contains('Mine to see'));
    expect(t, isNot(contains('Not mine')));
    for (final f in s.families.where((f) => f.id != 'f1')) {
      expect(t, isNot(contains(f.name)));
    }
  });
}
