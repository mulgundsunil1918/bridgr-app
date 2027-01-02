// Paying a provider directly.
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';

void main() {
  group('paying a provider directly', () {
    late Clock clock;
    late Store s;
    late Booking b;
    setUp(() async {
      clock = Clock();
      s = Store(clock: clock.call)..start();
      s.enterFamily('f1');
      b = await bookFirst(s, 'd1', pay: PayWith.atVisit, from: 2);
    });

    test('opens only after the provider says yes', () {
      expect(s.canPay(b), isFalse);
      s.sayPaid(b);
      expect(b.told, isFalse);
      s.accept(b);
      expect(s.canPay(b), isTrue);
    });

    test('is not paid until the provider has seen the money', () {
      s
        ..accept(b)
        ..sayPaid(b);
      expect([b.told, b.paid], [true, false]);
      expect(s.canPay(b), isFalse, reason: 'must not invite paying twice');
      s.noMoney(b);
      expect(s.canPay(b), isTrue);
      s
        ..sayPaid(b)
        ..gotMoney(b);
      expect(b.paid, isTrue);
      s.noMoney(b);
      expect(b.paid, isTrue, reason: 'cannot be taken back');
    });

    test('cancelled in time, the provider owes it back', () {
      s
        ..accept(b)
        ..sayPaid(b)
        ..cancel(b, byFamily: true);
      expect([b.owed, b.refunded], [true, false]);
      s.sentBack(b);
      expect([b.owed, b.refunded], [false, true]);
    });

    test('cancelled late by the family, nothing is owed', () {
      s
        ..accept(b)
        ..sayPaid(b)
        ..gotMoney(b);
      clock.t = b.start.subtract(const Duration(hours: 1));
      s.cancel(b, byFamily: true);
      expect(b.owed, isFalse);
    });

    test('cancelled late by the provider, it is still owed', () {
      s
        ..accept(b)
        ..sayPaid(b)
        ..gotMoney(b);
      clock.t = b.start.subtract(const Duration(hours: 1));
      s.cancel(b, byFamily: false);
      expect(b.owed, isTrue);
    });

    test('a visit nobody paid for owes nothing', () {
      s
        ..accept(b)
        ..cancel(b, byFamily: false);
      expect([b.owed, b.refunded], [false, false]);
    });
  });
}
