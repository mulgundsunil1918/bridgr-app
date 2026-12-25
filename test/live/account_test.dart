// The account itself, and papers and photos close to the size limit.
import 'package:bridgr/app/photo.dart';
import 'package:bridgr/cloud/cloud.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/team.dart';
import 'package:flutter_test/flutter_test.dart';

import 'people.dart';
import 'rules_test.dart' show blind;

void main() {
  live('a password changes only with the old one', () async {
    final a = await family('Kavya');
    final mail = a.net.email!;
    await expectLater(
      a.net.changePassword('not the password', 'a new long one'),
      throwsA(isA<Trouble>()),
    );
    await a.net.changePassword('pass-Kavya-1', 'a new long one');
    await a.net.signIn(mail, 'a new long one');
    await expectLater(
      a.net.signIn(mail, 'pass-Kavya-1'),
      throwsA(isA<Trouble>()),
    );
    await a.net.signIn(mail, 'a new long one');
    await a.net.sendVerify();
    await a.net.refresh();
    expect(a.net.verified, isFalse);
  });

  live('large photos fit: certificates and a report', () async {
    final boss = await team(), asha = await provider('Asha');
    final fam = await family('Kavya');
    final big = 'A' * photoLimit;
    asha.s.change(
      () => asha.s.papers.add(
        Paper('w1', asha.s.pid, Paper.kinds.first, big, asha.s.now),
      ),
    );
    await asha.fine();
    await blind(fam, 'a certificate', Find('providers/${asha.s.pid}/papers'));
    await approve(boss, asha);
    final b = (await bookTomorrow(fam, asha))!;
    await asha.until(() => asha.s.bookings.isNotEmpty, 'request');
    asha.s.accept(asha.s.booking(b.id)!);
    await asha.fine();
    asha.s.begin(asha.s.booking(b.id)!);
    await asha.fine();
    asha.s.complete(asha.s.booking(b.id)!, note: 'All normal', image: big);
    await asha.fine();
    await fam.until(
      () => fam.s.records.any((r) => r.id == 'r_${b.id}' && r.image == big),
      'report with its photo',
    );
    // The booking comes on its own, before or after the report.
    await fam.until(
      () => fam.s.booking(b.id)?.status == BookingStatus.completed,
      'visit completed',
    );
  });
}
