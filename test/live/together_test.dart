// Several people, each on their own device, sharing one server.
import 'package:bridgr/cloud/cloud.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'people.dart';
import 'rest.dart';

void main() {
  live('a visit, from request to record, across three devices', () async {
    final ops = await team();
    final doc = await provider('Asha');
    final fam = await family('Kavya');
    expect(fam.s.search(), isEmpty, reason: 'not approved yet');
    await approve(ops, doc);

    final kid = fam.s.family.children.first;
    final plan = fam.s.planFor(kid).first.id;
    final b = await bookTomorrow(fam, doc, share: true, plan: plan);
    await fam.fine();
    expect(b, isNotNull);

    await doc.until(() => doc.s.booking(b!.id) != null, 'request');
    await doc.until(
      () => doc.s.familyBy(b!.familyId)?.member(kid.id)?.allergies == 'Peanut',
      'shared details',
    );
    await doc.until(
      () => doc.s.booking(b!.id)?.reason == 'Cough for three days',
      'reason',
    );
    expect(doc.s.familyBy(b!.familyId)!.phone, '9000000000');
    expect(doc.s.canSee(doc.s.pid, kid.id), isTrue);
    await doc.until(
      () => doc.s.myAlerts.firstOrNull?.title == 'New request',
      'alert',
    );

    doc.s.accept(doc.s.booking(b.id)!);
    await doc.fine();
    await fam.until(
      () => fam.s.booking(b.id)!.status == BookingStatus.confirmed,
      'confirmation',
    );
    doc.s.begin(doc.s.booking(b.id)!);
    await doc.fine();
    doc.s.complete(doc.s.booking(b.id)!, note: 'Chest is clear.');
    await doc.fine();

    await fam.until(() => fam.s.records.isNotEmpty, 'record');
    expect(fam.s.records.single.note, 'Chest is clear.');
    await fam.until(
      () => fam.s.family.member(kid.id)!.done.containsKey(plan),
      'care plan ticked',
    );
    await fam.until(() => fam.s.booking(b.id)!.paid, 'paid');

    fam.s.review(fam.s.booking(b.id)!, 5, 'Kind and clear');
    await fam.fine();
    await doc.until(() => doc.s.rating(doc.s.pid) == 5, 'review');

    // The team sees the money, not the person.
    await ops.until(
      () => ops.s.booking(b.id)?.status == BookingStatus.completed,
      'activity',
    );
    final seen = ops.s.booking(b.id)!;
    expect(seen.commission, 50);
    expect([seen.memberId, seen.reason, seen.visitNote], ['', '', '']);
    expect(ops.s.families, isEmpty);
    expect(
      '${await ops.net.find(const Find('bookings'))}',
      isNot(contains('9000000000')),
    );
    expect(ops.s.records, isEmpty);
  });

  live('paying the doctor directly, and getting it back', () async {
    final ops = await team(), doc = await provider('Asha');
    final fam = await family('Kavya');
    await approve(ops, doc);
    doc.s.change(() => doc.s.me.upi = 'asha.clinic@okbank');
    await doc.fine();
    final id = (await bookTomorrow(fam, doc))!.id;
    await fam.until(
      () => fam.s.provider(doc.s.pid)?.upi == 'asha.clinic@okbank',
      'payment address',
    );
    expect(fam.s.canPay(fam.s.booking(id)!), isFalse);
    await doc.until(() => doc.s.booking(id) != null, 'request');
    doc.s.accept(doc.s.booking(id)!);
    await doc.fine();
    await fam.until(() => fam.s.canPay(fam.s.booking(id)!), 'can pay');
    fam.s.sayPaid(fam.s.booking(id)!);
    await fam.fine();
    await doc.until(() => doc.s.booking(id)!.told, 'word of payment');
    doc.s.gotMoney(doc.s.booking(id)!);
    await doc.fine();
    await fam.until(() => fam.s.booking(id)!.paid, 'received');
    fam.s.cancel(fam.s.booking(id)!, byFamily: true);
    await fam.fine();
    await doc.until(() => doc.s.booking(id)!.owed, 'debt');
    doc.s.sentBack(doc.s.booking(id)!);
    await doc.fine();
    await fam.until(() => fam.s.booking(id)!.refunded, 'money back');
    expect(fam.s.booking(id)!.owed, isFalse);
  });

  live('booking works before the team has saved any rates', () async {
    await Rest.owner().commit([const Drop('config/rates')]);
    final ops = await team(), doc = await provider('Asha');
    final fam = await family('Kavya');
    await approve(ops, doc);
    expect(await bookTomorrow(fam, doc), isNotNull);
    await fam.fine();
    ops.s.change(() => ops.s.rates['visit'] = 11);
    await ops.fine();
    await fam.until(() => fam.s.rates['visit'] == 11, 'new rate');
  });

  live('twins born early reach the family’s other phone', () async {
    final a = await family('Kavya');
    final b = await Person.open('Kavya', isNew: false);
    b.s.enterFamily(b.s.ownFamily!);
    await b.until(() => b.s.role == Role.family, 'same family');
    final mum = a.s.family.members.first;
    a.s.startPregnancy(mum, addDays(a.s.now, 45), 2);
    await a.fine();
    await b.until(
      () => b.s.family.member(mum.id)?.babies == 2,
      'expecting two',
    );
    a.s.recordBirths(
      mum,
      on: a.s.now,
      babies: [
        Newborn(name: 'Tara', sex: Sex.girl, kg: 2.1),
        Newborn(name: 'Veer', sex: Sex.boy, kg: 2.3),
      ],
    );
    await a.fine();
    await b.until(() => b.s.family.children.length == 3, 'both babies');
    final tara = b.s.family.children.firstWhere((m) => m.name == 'Tara');
    expect((tara.pretermWeeks, tara.pretermDays), (33, 4));
    expect(b.s.bornWith(tara).map((m) => m.name), ['Veer']);
    await b.until(
      () => b.s.measures.where((x) => x.memberId == tara.id).isNotEmpty,
      'birth weight',
    );
  });

  live('two families cannot take the same time', () async {
    final ops = await team(), doc = await provider('Asha');
    final a = await family('Kavya'), b = await family('Meera');
    await approve(ops, doc);
    await a.until(() => a.s.provider(doc.s.pid) != null, 'listing');
    await b.until(() => b.s.provider(doc.s.pid) != null, 'listing');
    final at = a.s
        .slots(a.s.provider(doc.s.pid)!, addDays(a.s.now, 1), 20)
        .first;
    final both = await Future.wait([
      bookTomorrow(a, doc, at: at),
      bookTomorrow(b, doc, at: at),
    ]);
    expect(both.where((x) => x != null).length, 1);
    final won = both[0] != null ? a : b, lost = both[0] != null ? b : a;
    expect(lost.s.problem, contains('took that time'));
    expect(lost.s.bookings, isEmpty);
    await lost.until(
      () => !lost.s
          .slots(lost.s.provider(doc.s.pid)!, addDays(a.s.now, 1), 20)
          .contains(at),
      'time shown as taken',
    );

    // Cancelling frees it again.
    won.s.cancel(won.s.bookings.single, byFamily: true);
    await won.fine();
    await lost.until(
      () => lost.s
          .slots(lost.s.provider(doc.s.pid)!, addDays(a.s.now, 1), 20)
          .contains(at),
      'time free again',
    );
    lost.s.problem = '';
    expect(await bookTomorrow(lost, doc, at: at), isNotNull);
    await lost.fine();
  });

  live(
    'several families booking different times at once all succeed',
    () async {
      final ops = await team(), doc = await provider('Asha');
      await approve(ops, doc);
      final all = [
        for (final n in ['Kavya', 'Meera', 'Divya']) await family(n),
      ];
      for (final p in all) {
        await p.until(() => p.s.provider(doc.s.pid) != null, 'listing');
      }
      final made = await Future.wait([
        for (final (i, p) in all.indexed) bookTomorrow(p, doc, nth: i),
      ]);
      for (final p in all) {
        await p.fine();
      }
      expect(made, everyElement(isNotNull));
      await doc.until(() => doc.s.bookings.length == 3, 'three requests');
    },
  );

  live('moving a visit frees the old time and holds the new one', () async {
    final ops = await team(), doc = await provider('Asha');
    final fam = await family('Kavya');
    await approve(ops, doc);
    final b = (await bookTomorrow(fam, doc))!;
    final was = b.start;
    await doc.until(() => doc.s.booking(b.id) != null, 'request');
    doc.s.accept(doc.s.booking(b.id)!);
    await doc.fine();
    await fam.until(
      () => fam.s.booking(b.id)!.status == BookingStatus.confirmed,
      'confirmed',
    );
    List<DateTime> free([int d = 1]) =>
        fam.s.slots(fam.s.provider(doc.s.pid)!, addDays(fam.s.now, d), 20);
    final to = free(2)[3];
    expect(await fam.s.move(b, to, byFamily: true), isTrue);
    await fam.fine();
    await fam.until(
      () => free().contains(was) && !free(2).contains(to),
      'swap',
    );
    await doc.until(() => doc.s.booking(b.id)!.start == to, 'new time');
    // And the doctor can offer another.
    final other = free(2)[5];
    expect(
      await doc.s.move(doc.s.booking(b.id)!, other, byFamily: false),
      isTrue,
    );
    await doc.fine();
    await fam.until(() => fam.s.booking(b.id)!.start == other, 'moved');
  });

  live('sharing can be stopped, and messages go both ways', () async {
    final ops = await team(), doc = await provider('Asha');
    final fam = await family('Kavya');
    await approve(ops, doc);
    final kid = fam.s.family.children.first;
    await bookTomorrow(fam, doc);
    await doc.until(
      () => doc.s.families.firstOrNull?.member(kid.id) != null,
      'family',
    );
    expect(doc.s.families.first.member(kid.id)!.allergies, '');

    fam.s.measures.add(Measure(kid.id, 'weight', fam.s.now, 9.4));
    fam.s.measures.add(Measure(fam.s.family.mother!.id, 'mood', fam.s.now, 14));
    fam.s.logPeriod(fam.s.family.mother!, addDays(day(fam.s.now), -20), 5);
    fam.s.setCycle(fam.s.family.mother!, usual: 30);
    fam.s.share(kid.id, doc.s.pid, 30);
    fam.s.share(fam.s.family.mother!.id, doc.s.pid, 30);
    await fam.fine();
    await doc.until(() => doc.s.measures.isNotEmpty, 'weight');
    expect(
      doc.s.measures.single.value,
      9.4,
      reason: 'mood and periods stay private',
    );

    for (final g in [...fam.s.grants]) {
      fam.s.unshare(g);
    }
    await fam.fine();
    await doc.until(
      () =>
          doc.s.measures.isEmpty &&
          doc.s.families.first.member(kid.id)!.allergies == '',
      'access gone',
    );

    final f = fam.s.familyId, p = doc.s.pid;
    fam.s.send(f, p, 'Can we come early?', fromFamily: true);
    await fam.fine();
    await doc.until(() => doc.s.unread == 1, 'message');
    doc.s.readThread(f, p, asFamily: false);
    doc.s.send(f, p, 'Yes, 10 minutes.', fromFamily: false);
    await doc.fine();
    await fam.until(() => fam.s.unread == 1, 'answer');
    expect(fam.s.thread(f, p).map((m) => m.read), [true, false]);
  });

  live('a partner joins with a code and can be removed', () async {
    final mum = await family('Kavya');
    final code = await mum.s.invite();
    await mum.fine();
    final dad = await Person.open('Rohan');
    expect(await dad.s.join('AAAA-BBBB-CCCC', 'Rohan'), isFalse);
    dad.s.problem = '';
    expect(await dad.s.join(code!.toLowerCase(), 'Rohan'), isTrue);
    await dad.until(() => dad.s.role == Role.family, 'family opens');
    expect(dad.s.family.name, 'Kavya Rao');

    final kid = dad.s.family.children.first;
    dad.s.diary.add(
      DiaryEntry(
        dad.s.newId('e'),
        kid.id,
        DiaryKind.nappy,
        dad.s.now,
        null,
        'Wet', //
      ),
    );
    dad.s.change();
    await dad.fine();
    await mum.until(() => mum.s.diary.length == 1, 'shared diary');

    // A code works once.
    final other = await Person.open('Stranger');
    expect(await other.s.join(code, 'Stranger'), isFalse);

    expect(mum.s.isFirstAdult, isTrue);
    expect(await mum.s.removeAdult(dad.s.uid), isTrue);
    await dad.until(() => dad.s.role == Role.none, 'access ends');
    expect(dad.s.families, isEmpty);
    expect(dad.s.diary, isEmpty);
  });

  live('an order moves stock and money, and can be cancelled', () async {
    final ops = await team();
    final shop = await provider(
      'Ilkal',
      kind: ProviderKind.shop,
      specialty: 'shop',
    );
    await approve(ops, shop);
    shop.s.products.add(
      Product(
        id: shop.s.newId('g'),
        sellerId: shop.s.pid,
        name: 'Cotton swaddle',
        price: 299,
        shelf: Shelf.newborn,
        stock: 3,
      ),
    );
    shop.s.change();
    await shop.fine();
    final fam = await family('Kavya');
    await fam.until(() => fam.s.products.isNotEmpty, 'shop');
    final p = fam.s.products.single;
    fam.s.setQty(p.id, 2);
    await fam.fine();
    final made = await fam.s.checkout('12, Third Main, Mysuru', PayWith.upi);
    await fam.fine();
    expect(made.single.pay, PayWith.atVisit, reason: 'no payment company yet');
    expect(fam.s.cartCount, 0);
    await shop.until(
      () => shop.s.orders.length == 1 && shop.s.products.single.stock == 1,
      'order',
    );
    shop.s.advance(shop.s.orders.single);
    await shop.fine();
    await fam.until(
      () => fam.s.orders.single.status == OrderStatus.packed,
      'packed',
    );
    fam.s.cancelOrder(fam.s.orders.single);
    await fam.fine();
    await shop.until(() => shop.s.products.single.stock == 3, 'stock back');
  });

  live('a clinic sees its team, and a referral reaches the family', () async {
    final ops = await team();
    final clinic = await provider(
      'Clinic',
      kind: ProviderKind.clinic,
      specialty: 'clinic',
    );
    final doc = await provider('Asha'), other = await provider('Vivek');
    for (final p in [clinic, doc, other]) {
      await approve(ops, p);
    }
    doc.s.change(() => doc.s.me.clinicId = clinic.s.pid);
    await doc.fine();
    final fam = await family('Kavya');
    await fam.until(
      () => fam.s.provider(doc.s.pid)?.clinicId == clinic.s.pid,
      'team',
    );
    final b = (await bookTomorrow(fam, doc))!;
    await fam.fine();
    await clinic.until(() => clinic.s.booking(b.id) != null, 'clinic day list');
    clinic.s.accept(clinic.s.booking(b.id)!);
    await clinic.fine();
    await doc.until(
      () => doc.s.booking(b.id)?.status == BookingStatus.confirmed,
      'accepted for the doctor',
    );
    clinic.s.cancel(clinic.s.booking(b.id)!, byFamily: false);
    await clinic.fine();

    final again = (await bookTomorrow(fam, doc))!;
    await doc.until(() => doc.s.booking(again.id) != null, 'second request');
    doc.s.refer(doc.s.booking(again.id)!, other.s.pid, 'Needs a heart check');
    await doc.fine();
    await fam.until(() => fam.s.referrals.isNotEmpty, 'referral');
    await bookTomorrow(fam, other, nth: 4);
    await fam.fine();
    await fam.until(() => fam.s.referrals.single.closed, 'referral used');

    // The clinic can let someone go, and stops seeing new visits.
    final d = clinic.s.provider(doc.s.pid)!;
    clinic.s.change(() => d.clinicId = null);
    await clinic.fine();
    await doc.until(() => doc.s.me.clinicId == null, 'released');
  });

  live('questions, rates and hidden reviews', () async {
    final ops = await team(), fam = await family('Kavya');
    fam.s.ask('Where is my order?');
    await fam.fine();
    await ops.until(() => ops.s.tickets.isNotEmpty, 'question');
    ops.s.answer(ops.s.tickets.single, 'On its way.');
    await ops.fine();
    await fam.until(
      () => fam.s.tickets.single.reply == 'On its way.',
      'answer',
    );
    ops.s.change(() => ops.s.rates['visit'] = 8);
    await ops.fine();
    await fam.until(() => fam.s.rates['visit'] == 8, 'new rate');
  });

  live('signing in again brings everything back; erasing removes it', () async {
    final ops = await team(), doc = await provider('Asha');
    final fam = await family('Kavya');
    await approve(ops, doc);
    final b = (await bookTomorrow(fam, doc, share: true))!;
    fam.s.records.add(
      HealthRecord(
        id: fam.s.newId('r'),
        memberId: fam.s.family.children.first.id,
        type: RecordType.lab,
        title: 'Blood count',
        date: fam.s.now,
      ),
    );
    fam.s.change();
    await fam.fine();
    expect(await fam.s.signOut(), isTrue);
    expect([
      fam.s.families,
      fam.s.records,
      fam.s.bookings,
    ], everyElement(isEmpty));

    final again = await Person.open('Kavya', isNew: false);
    expect(again.s.ownFamily, isNotNull);
    again.s.enterFamily(again.s.ownFamily!);
    await again.until(
      () => again.s.role == Role.family && again.s.records.length == 1,
      'everything back',
    );
    expect(await again.s.eraseAccount('wrong-password'), isFalse);
    expect(again.s.records, isNotEmpty);
    again.s.problem = '';
    expect(
      await again.s.eraseAccount('pass-Kavya-1'),
      isTrue,
      reason: '${again.s.problem} ${again.net.lastRefusal}',
    );
    await doc.until(
      () => doc.s.booking(b.id)!.status == BookingStatus.cancelled,
      'visit cancelled',
    );
    await doc.until(() => doc.s.grants.isEmpty, 'sharing ended');
  });

  live('cleared alerts stay away, and undo brings them back', () async {
    final ops = await team(), doc = await provider('Asha');
    final fam = await family('Kavya');
    await approve(ops, doc);
    await bookTomorrow(fam, doc);
    await fam.fine();
    await doc.until(
      () => doc.s.myAlerts.any((a) => a.title == 'New request'),
      'alert',
    );
    doc.s.clearAlerts(doc.s.myAlerts.toList());
    expect(doc.s.myAlerts, isEmpty);
    await doc.fine();
    final again = await Person.open('Asha', isNew: false);
    again.s.enterProvider(doc.s.pid);
    await again.until(() => again.s.bookings.isNotEmpty, 'the visit');
    expect(again.s.myAlerts, isEmpty, reason: 'gone from the server too');

    doc.s.bringBack([
      Alert('p:${doc.s.pid}', 'New request', 'x', '/p/today', doc.s.now),
    ]);
    await doc.fine();
    await again.until(() => again.s.myAlerts.length == 1, 'back again');
  });
}
