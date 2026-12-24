import 'dart:convert';

import 'package:bridgr/domain/care_plan.dart';
import 'package:bridgr/domain/content.dart';
import 'package:bridgr/domain/growth.dart';
import 'package:bridgr/domain/cycle.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/pregnancy.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/family/tracking.dart';
import 'package:bridgr/practice/sales.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'help.dart';

void main() {
  test('a fall in weight is never called growing well', () {
    final born = DateTime(2026, 12, 22);
    ({String short, String long, bool alert})? f(List<(int, double)> v) =>
        Growth.fall(born, [
          for (final (d, kg) in v)
            Measure('x', 'weight', DateTime(2026, 12, 22 + d), kg),
        ]);
    expect(f([(0, 3), (2, 2.6)])!.short, contains('today'));
    expect(f([(0, 3), (2, 2.7)])!.short, contains('today'));
    expect(f([(0, 3), (1, 2.85), (3, 2.76)])!.alert, isTrue);
    expect(f([(0, 3), (2, 2.9)])!.alert, isFalse);
    expect(f([(0, 3), (3, 2.8), (6, 2.9)])!.alert, isFalse);
    expect(f([(0, 3), (20, 2.95)])!.short, contains('birth weight'));
    expect(f([(0, 3), (90, 6), (120, 5.8)])!.alert, isTrue);
    expect(f([(400, 10), (430, 9.8)])!.alert, isFalse);
    expect(f([(0, 3), (30, 4)]), isNull);
    expect(f([(0, 3)]), isNull);
  });

  group('Pregnancy dates', () {
    test('due date is 280 days after the last period', () async {
      expect(Pregnancy.eddFromLmp(DateTime(2026, 1, 1)), DateTime(2026, 10, 8));
      expect(Pregnancy.weeksAt(DateTime(2026, 10, 8), DateTime(2026, 1, 1)), 0);
      expect(
        Pregnancy.weeksAt(DateTime(2026, 10, 8), DateTime(2026, 10, 8)),
        40,
      );
      expect(
        Pregnancy.weeksAt(DateTime(2026, 10, 8), DateTime(2026, 5, 20)),
        19,
      );
      expect(
        Pregnancy.weeksAt(DateTime(2026, 10, 8), DateTime(2026, 5, 21)),
        20,
      );
    });
    test(
      'trimesters change at 14 and 28 weeks',
      () => expect([13, 14, 27, 28].map(Pregnancy.trimester), [1, 2, 2, 3]),
    );
    test('every week has a note', () async {
      for (var w = 1; w <= 42; w++) {
        expect(noteFor(w), isNotNull);
      }
    });
  });

  group('WHO growth', () {
    // Published WHO medians and -2/+2 SD (Child Growth Standards, 2006).
    test('medians', () async {
      expect(Growth.valueAt('weight', Sex.boy, 0, 0), closeTo(3.3, .06));
      expect(Growth.valueAt('weight', Sex.girl, 0, 0), closeTo(3.2, .06));
      expect(Growth.valueAt('weight', Sex.boy, 12, 0), closeTo(9.6, .06));
      expect(Growth.valueAt('weight', Sex.girl, 60, 0), closeTo(18.2, .06));
      expect(Growth.valueAt('length', Sex.boy, 6, 0), closeTo(67.6, .06));
      expect(Growth.valueAt('head', Sex.girl, 12, 0), closeTo(44.9, .06));
    });
    test('two standard deviations', () async {
      expect(Growth.valueAt('weight', Sex.boy, 12, -2), closeTo(7.7, .06));
      expect(Growth.valueAt('weight', Sex.boy, 12, 2), closeTo(12.0, .06));
      expect(Growth.valueAt('length', Sex.girl, 24, -2), closeTo(80.0, .8));
    });
    test('z and value are inverse', () async {
      for (final z in [-2.5, -1.0, 0.0, 1.88]) {
        expect(
          Growth.z(
            'weight',
            Sex.girl,
            7.4,
            Growth.valueAt('weight', Sex.girl, 7.4, z)!,
          ),
          closeTo(z, .001),
        );
      }
      expect(Growth.percentile(0), closeTo(50, .01));
      expect(Growth.percentile(-1.88079), closeTo(3, .05));
    });
    test(
      'no line without a sex',
      () => expect(Growth.valueAt('weight', Sex.unset, 3, 0), isNull),
    );
  });

  group('Care plan', () {
    Member kid(DateTime dob) => Member(
      id: 'k',
      name: 'K',
      role: MemberRole.child,
      dob: dob,
      sex: Sex.girl,
    );
    test('vaccines fall on the right dates', () async {
      final p = CarePlan.forMember(
        kid(DateTime(2026, 11, 3)),
        government: false,
      );
      PlanItem i(String id) => p.firstWhere((x) => x.id == id);
      expect(i('v.birth').from, DateTime(2026, 11, 3));
      expect(i('v.6w').from, DateTime(2026, 12, 15));
      expect(i('v.10w').from, DateTime(2027, 1, 12));
      expect(i('v.14w').from, DateTime(2027, 2, 9));
      expect(i('v.9m').from, DateTime(2027, 8, 3));
    });
    test('schedules differ but keep what is already given', () async {
      final m = kid(DateTime(2026, 1, 1))..done['v.6w'] = DateTime(2026, 2, 14);
      final a = CarePlan.forMember(m, government: false),
          b = CarePlan.forMember(m, government: true);
      expect(a.length, isNot(b.length));
      for (final l in [a, b]) {
        expect(
          l.firstWhere((x) => x.id == 'v.6w').doneOn,
          DateTime(2026, 2, 14),
        );
      }
    });
    test('pregnancy items are in window', () async {
      final m = Member(
        id: 'x',
        name: 'X',
        role: MemberRole.mother,
        edd: addDays(noon, 280 - 20 * 7),
      );
      final p = CarePlan.forMember(m, government: false);
      expect(
        p.firstWhere((i) => i.id == 'p.anomaly').stateAt(noon),
        PlanState.now,
      );
      expect(
        p.firstWhere((i) => i.id == 'p.nt').stateAt(noon),
        PlanState.overdue,
      );
      expect(CarePlan.stageOf(m, noon), Stage.pregnancy);
    });
    test('ids are unique', () async {
      for (final g in [true, false]) {
        final ids = CarePlan.forMember(
          kid(DateTime(2026)),
          government: g,
        ).map((x) => x.id).toList();
        expect(ids.toSet().length, ids.length);
      }
    });
    test('birth moves mother to recovery and opens a baby page', () async {
      final s = fresh()..enterFamily('f1');
      final mum = s.family.mother!;
      mum.done['m.mood'] = DateTime(2023);
      final b = s.recordBirth(
        mum,
        on: s.now,
        name: 'Tara',
        sex: Sex.girl,
        weightKg: 2.1,
      );
      expect(mum.isPregnant, isFalse);
      expect(mum.done.containsKey('m.mood'), isFalse);
      expect(b.pretermWeeks, 25);
      expect(s.memberId, b.id);
      expect(CarePlan.stageOf(mum, s.now), Stage.birth);
      expect(
        s.planFor(b).where((i) => i.id == 'v.birth').single.stateAt(s.now),
        PlanState.now,
      );
    });
  });

  group('Booking', () {
    test('a taken time cannot be booked twice', () async {
      final s = fresh()..enterFamily('f1');
      final b = await bookFirst(s, 'd1');
      s.enterFamily('f2');
      final p = s.provider('d1')!;
      expect(s.slots(p, b.start, b.minutes), isNot(contains(b.start)));
      expect(
        await s.book(
          p: p,
          services: [p.services.first],
          start: b.start,
          forMember: s.memberId,
          pay: PayWith.upi,
        ),
        isNull,
      );
    });
    test('longer visits cannot overlap a booked one', () async {
      final s = fresh()..enterFamily('f1');
      final b = await bookFirst(s, 'd1'), p = s.provider('d1')!;
      for (final x in s.slots(p, b.start, 45)) {
        expect(
          x.isBefore(b.end) &&
              x.add(const Duration(minutes: 45)).isAfter(b.start),
          isFalse,
        );
      }
    });
    test('closed days and times are not offered', () async {
      final s = fresh()..enterFamily('f1');
      final p = s.provider('d1')!, d = addDays(day(s.now), 1);
      final x = s.slots(p, d, 20)[2];
      p.blocked.add(slotKey(x));
      expect(s.slots(p, d, 20), isNot(contains(x)));
      for (final y in s.slots(p, d, 60)) {
        expect(
          !x.isBefore(y) && x.isBefore(y.add(const Duration(minutes: 60))),
          isFalse,
        );
      }
      p.blocked.add(dayKey(d));
      expect(s.slots(p, d, 20), isEmpty);
    });
    test('refund depends on who cancels and when', () async {
      final c = Clock();
      final s = Store(clock: c.call)
        ..start()
        ..enterFamily('f1');
      final a = await bookFirst(s, 'd1');
      s.cancel(a, byFamily: true);
      expect((a.status, a.refunded), (BookingStatus.cancelled, true));
      final b = await bookFirst(s, 'd1');
      c.t = b.start.subtract(const Duration(hours: 3, minutes: 59));
      s.cancel(b, byFamily: true);
      expect(b.refunded, isFalse);
      c.t = noon;
      final d = await bookFirst(s, 'd1');
      c.t = d.start.subtract(const Duration(hours: 1));
      s.cancel(d, byFamily: false);
      expect(d.refunded, isTrue);
      c.t = noon;
      final e = await bookFirst(s, 'd1', pay: PayWith.atVisit);
      s.cancel(e, byFamily: true);
      expect(e.refunded, isFalse);
    });
    test(
      'finishing a visit writes a record, ticks the plan and pays the provider',
      () async {
        final s = fresh()..enterFamily('f1');
        final b = await bookFirst(s, 'd1', plan: 'p.visit3');
        final n = s.records.length, was = s.earned('d1').length;
        s
          ..accept(b)
          ..begin(b)
          ..complete(b, note: 'All well', followUp: addDays(s.now, 28));
        expect(b.status, BookingStatus.completed);
        expect(s.records.length, n + 1);
        expect(s.family.mother!.done.containsKey('p.visit3'), isTrue);
        expect(s.earned('d1').length, was + 1);
        expect(b.commission, (b.total * b.commissionPct / 100).round());
        expect(b.net + b.commission, b.total);
        s.complete(b, note: 'again');
        expect(s.records.length, n + 1);
      },
    );
    test('a rate change leaves old bookings alone', () async {
      final s = fresh()..enterFamily('f1');
      final a = await bookFirst(s, 'd1');
      final was = a.commissionPct;
      s.change(() => s.rates['visit'] = was + 5);
      expect(a.commissionPct, was);
      expect((await bookFirst(s, 'd1')).commissionPct, was + 5);
    });
    test('moving keeps one booking and frees the old time', () async {
      final s = fresh()..enterFamily('f1');
      final b = await bookFirst(s, 'd1'), p = s.provider('d1')!, old = b.start;
      final to = s
          .slots(p, b.start, b.minutes, moving: b.id)
          .firstWhere((x) => x != old);
      expect(await s.move(b, to, byFamily: true), isTrue);
      expect(b.start, to);
      expect(s.slots(p, old, b.minutes), contains(old));
    });
    test('one review for each completed visit, from the family only', () async {
      final s = fresh()..enterFamily('f1');
      final b = await bookFirst(s, 'd1');
      s.review(b, 5, 'early');
      expect(s.reviewFor(b.id), isNull);
      s
        ..accept(b)
        ..begin(b)
        ..complete(b, note: 'x')
        ..review(b, 4, 'Good')
        ..review(b, 1, 'Twice');
      expect(s.reviews.where((r) => r.bookingId == b.id).single.stars, 4);
    });
    test('providers under review are hidden and cannot be booked', () async {
      final s = fresh()..enterFamily('f1');
      expect(s.search(need: null).any((p) => p.id == 'q1'), isFalse);
      s.verify(s.provider('q1')!, Verification.live);
      expect(s.search(need: null).any((p) => p.id == 'q1'), isTrue);
      s.verify(s.provider('d1')!, Verification.paused, 'x');
      expect(
        await s.book(
          p: s.provider('d1')!,
          services: [s.provider('d1')!.services.first],
          start: s.now,
          forMember: s.memberId,
          pay: PayWith.upi,
        ),
        isNull,
      );
    });
    test('every kind of need has someone to book', () async {
      final s = fresh()..enterFamily('f1');
      for (final n in needs.where(
        (n) => n.group != 'Shop' && n.group != 'Clinics',
      )) {
        expect(s.search(need: n.id), isNotEmpty, reason: n.id);
      }
    });
  });

  test(
    'records are closed until shared, per person, and close again on time',
    () async {
      final c = Clock();
      final s = Store(clock: c.call)
        ..start()
        ..enterFamily('f1');
      final kid = s.family.children.first;
      s.grants.clear();
      expect(s.canSee('d1', s.memberId), isFalse);
      await bookFirst(s, 'd1', share: true);
      expect(s.canSee('d1', s.memberId), isTrue);
      expect(s.canSee('d1', kid.id), isFalse);
      expect(s.canSee('d2', s.memberId), isFalse);
      c.t = addDays(noon, 31);
      expect(s.canSee('d1', s.memberId), isFalse);
    },
  );

  group('Shop', () {
    test(
      'checkout splits by seller, takes stock and returns it on cancel',
      () async {
        final s = fresh()..enterFamily('f1');
        s.cart.clear();
        final a = s.products.firstWhere(
              (p) => p.sellerId == 'x1' && p.stock > 2,
            ),
            b = s.products.firstWhere((p) => p.sellerId == 'x2' && p.stock > 0);
        final sa = a.stock;
        s
          ..setQty(a.id, 2)
          ..setQty(b.id, 1);
        final shown = s.cartGoods + s.cartDelivery;
        final made = await s.checkout('12, Some street, Mysuru', PayWith.upi);
        expect(made.length, 2);
        expect(made.fold(0, (x, o) => x + o.total), shown);
        expect(a.stock, sa - 2);
        expect(s.cartCount, 0);
        final o = made.firstWhere((o) => o.sellerId == 'x1');
        s.cancelOrder(o);
        expect(a.stock, sa);
        s.cancelOrder(o);
        expect(a.stock, sa);
      },
    );
    test('cannot add more than there is', () async {
      final s = fresh()..enterFamily('f1');
      final p = s.products.first..stock = 3;
      s.setQty(p.id, 99);
      expect(s.cart[p.id], 3);
    });
    test('sent orders cannot be cancelled', () async {
      final s = fresh()..enterFamily('f1');
      s.setQty(s.products.firstWhere((p) => p.stock > 0).id, 1);
      final o = (await s.checkout(
        '12, Some street, Mysuru',
        PayWith.upi,
      )).first;
      s
        ..advance(o)
        ..advance(o);
      expect(o.status, OrderStatus.shipped);
      s.cancelOrder(o);
      expect(o.status, OrderStatus.shipped);
    });
    test('formula, bottles and baby food are refused', () async {
      for (final x in [
        'Infant formula 400 g',
        'Feeding bottle',
        'Silicone teats',
        'Baby food, rice',
      ]) {
        expect(ProductsPage.blocked(x), isTrue, reason: x);
      }
      for (final p in fresh().products) {
        expect(
          ProductsPage.blocked('${p.name} ${p.about}'),
          isFalse,
          reason: p.name,
        );
      }
    });
  });

  test('everything survives closing the app', () async {
    final s = fresh()..enterFamily('f1');
    await bookFirst(s, 'd1');
    final j = jsonEncode(s.toJson());
    final t = Store(clock: () => noon)
      ..fromJson(Map<String, dynamic>.from(jsonDecode(j)));
    expect(jsonEncode(t.toJson()), j);
  });

  test('a preview saved by the first version gains what is new', () async {
    final s = fresh()..enterFamily('f1');
    s.families.removeWhere((f) => f.id == 'f3');
    s.measures.removeWhere((x) => x.memberId == 'm5');
    s.provider('d1')!.services.removeWhere((x) => x.name.startsWith('Women’s'));
    s.family.name = 'Changed by me';
    final old = s.toJson()..remove('world');
    SharedPreferences.setMockInitialValues({'bridgr.v1': jsonEncode(old)});
    final prefs = await SharedPreferences.getInstance();
    final t = Store(prefs: prefs, clock: () => noon)..start();
    expect(t.familyBy('f3')!.name, 'Nisha Kamath');
    expect(
      Cycle.of(t.measures, t.familyBy('f3')!.members.first, noon).known,
      isTrue,
    );
    expect(t.offers(t.provider('d1')!, 'women'), isTrue);
    expect(t.family.name, 'Changed by me');

    // Once caught up, a family that was erased stays erased.
    t.eraseFamily('f3');
    await t.save();
    final again = Store(prefs: prefs, clock: () => noon)..start();
    expect(again.familyBy('f3'), isNull);
  });

  test('erasing a family leaves nothing of theirs', () async {
    final s = fresh()..enterFamily('f1');
    final ids = s.family.members.map((m) => m.id).toSet();
    s.eraseFamily('f1');
    final j = jsonEncode(s.toJson());
    for (final id in {...ids, 'f1'}) {
      expect(j.contains('"$id"'), isFalse, reason: id);
    }
  });

  test('contractions: four starts five minutes apart mean go in', () async {
    List<DiaryEntry> every(int min, int n) => [
      for (var i = 0; i < n; i++)
        DiaryEntry(
          '$i',
          'm',
          DiaryKind.contraction,
          noon.subtract(Duration(minutes: min * i)),
          noon.subtract(Duration(minutes: min * i - 1)),
          '',
        ),
    ];
    expect(contractionsClose(every(5, 4), noon), isTrue);
    expect(contractionsClose(every(5, 3), noon), isFalse);
    expect(contractionsClose(every(9, 6), noon), isFalse);
  });

  test('a negative blood group brings anti-D, and nobody else sees it', () {
    final now = DateTime(2026, 12, 24);
    Member mum(String blood, {bool born = false}) => Member(
      id: 'x',
      name: 'A',
      role: MemberRole.mother,
      edd: born ? null : addDays(now, 90),
      birthDate: born ? now : null,
      blood: blood,
    );
    Set<String> ids(Member m) => {
      for (final i in CarePlan.forMember(m, government: false)) i.id,
    };
    expect(ids(mum('O-')), contains('p.antid'));
    expect(ids(mum('O-', born: true)), contains('m.antid'));
    for (final b in ['', 'O+', 'AB+']) {
      expect(ids(mum(b)), isNot(contains('p.antid')));
      expect(ids(mum(b, born: true)), isNot(contains('m.antid')));
    }
  });

  test('the early scan closes at 13 weeks and 6 days', () {
    final edd = DateTime(2027, 6, 1);
    final m = Member(id: 'x', name: 'A', role: MemberRole.mother, edd: edd);
    final i = CarePlan.forMember(
      m,
      government: false,
    ).firstWhere((i) => i.id == 'p.nt');
    expect(i.to, addDays(edd, 13 * 7 + 6 - 280));
  });

  test('babies born early are charted from the due date until 2 years', () {
    final dob = DateTime(2026, 1, 1);
    final m = Member(
      id: 'x',
      name: 'A',
      role: MemberRole.child,
      dob: dob,
      sex: Sex.boy,
      pretermWeeks: 32,
    );
    expect(Growth.ageOf(m, addDays(dob, 56)), closeTo(0, .001));
    expect(Growth.ageOf(m, dob), lessThan(0));
    expect(Growth.z('weight', m.sex, Growth.ageOf(m, dob), 1.8), isNull);
    final old = addDays(dob, 800);
    expect(Growth.ageOf(m, old), Growth.months(dob, old));
    m.pretermWeeks = null;
    expect(Growth.ageOf(m, addDays(dob, 56)), closeTo(56 / 30.4375, .001));
  });
}
