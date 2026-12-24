// Tries to break the access rules the way a dishonest user would: by talking
// to the server directly, without the app.
import 'package:bridgr/cloud/cloud.dart';
import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'people.dart';
import 'rest.dart';

final owner = Rest.owner();

Future<void> no(Person who, String what, List<Write> w) async {
  try {
    await who.net.commit(w);
  } on Trouble catch (e) {
    expect(e.denied, isTrue, reason: '$what: ${who.net.lastRefusal}');
    return;
  }
  fail('Was allowed: $what');
}

Future<void> yes(Person who, String what, List<Write> w) async {
  try {
    await who.net.commit(w);
  } on Trouble {
    fail('Was refused: $what. ${who.net.lastRefusal}');
  }
}

Future<void> blind(Person who, String what, Find q) async {
  try {
    final d = await who.net.find(q);
    fail('Could read $what: $d');
  } on Trouble catch (e) {
    expect(e.denied, isTrue, reason: '$what: ${who.net.lastRefusal}');
  }
}

Future<Json> doc(String path) async =>
    (await owner.find(Find.one(path))).values.single;

void main() {
  live('a stranger sees and changes nothing of a family', () async {
    final ops = await team(), asha = await provider('Asha');
    final fam = await family('Kavya'), x = await family('Stranger');
    await approve(ops, asha);
    final kid = fam.s.family.children.first.id, f = fam.s.familyId;
    final b = (await bookTomorrow(fam, asha, share: true))!;
    fam.s.send(f, asha.s.pid, 'Hello', fromFamily: true);
    await fam.fine();

    final out = Person(Rest(), x.s);
    for (final who in [x, out]) {
      for (final q in [
        Find.one('families/$f'),
        Find('families/$f/members'),
        Find.one('families/$f/members/$kid'),
        Find('families/$f/members/$kid/records'),
        Find('families/$f/care'),
        Find('families/$f/diary'),
        Find.one('visits/${b.id}'),
        Find.one('bookings/${b.id}'),
        Find('visits', {'f': f}),
        Find('bookings', {'f': f}),
        Find('messages', {'f': f}),
        Find('grants', {'f': f}),
        Find('alerts', {'to': 'f:$f'}),
        const Find('families'),
        const Find('visits'),
        const Find('invites'),
        const Find('users'),
      ]) {
        await blind(who, q.key, q);
      }
    }
    out.net.close();

    final me = x.s.uid;
    await no(x, 'point my account at their family', [
      Put('users/$me', {'family': f}),
    ]);
    await no(x, 'add myself to their family', [
      Patch('families/$f', {
        const ['uids']: Append(me),
      }),
    ]);
    await no(x, 'add myself with a made-up code', [
      Patch('families/$f', {
        const ['uids']: Append(me),
        ['names', me]: 'X',
        const ['code']: 'AAAABBBBCCCC',
      }),
    ]);
    await no(x, 'make a code for their family', [
      Put('invites/AAAABBBBCCCC', {
        'f': f,
        'ut': DateTime.now().add(const Duration(days: 1)),
      }),
    ]);
    await owner.commit([
      Put('invites/OLDOLDOLDOLD', {
        'f': f,
        'ut': DateTime.now().subtract(const Duration(hours: 1)),
      }),
    ]);
    await no(x, 'use a code that ran out', [
      Patch('families/$f', {
        const ['uids']: Append(me),
        ['names', me]: 'X',
        const ['code']: 'OLDOLDOLDOLD',
      }),
      const Drop('invites/OLDOLDOLDOLD'),
    ]);
    await no(x, 'cancel their visit', [
      Patch('bookings/${b.id}', {
        const ['status']: 'cancelled',
      }),
    ]);
    await no(x, 'delete their child', [Drop('families/$f/members/$kid')]);
    await no(x, 'write to their doctor as them', [
      Put('messages/z', {
        'f': f, 'p': asha.s.pid, 'ff': true, 't': 'Hi', 'at': '', 'r': false, //
      }),
    ]);
    await no(x, 'share their child with a doctor', [
      Put('grants/${f}_${kid}_${asha.s.pid}', {
        'f': f, 'm': kid, 'p': asha.s.pid, 'u': '2030-01-01', //
        'ut': DateTime.now().add(const Duration(days: 3)),
      }),
    ]);
  });

  live('a provider sees one person, only while it is shared', () async {
    final ops = await team();
    final asha = await provider('Asha'), other = await provider('Vivek');
    final fam = await family('Kavya');
    await approve(ops, asha);
    await approve(ops, other);
    final f = fam.s.familyId, p = asha.s.pid;
    final kid = fam.s.family.children.first.id;
    final mum = fam.s.family.mother!.id;
    final b = (await bookTomorrow(fam, asha, share: true))!;
    await fam.fine();
    final at = 'families/$f/members/$kid', g = 'grants/${f}_${kid}_$p';

    expect(await asha.net.find(Find.one(at)), hasLength(1));
    await blind(
      asha,
      'the mother, not shared',
      Find.one('families/$f/members/$mum'),
    );
    await blind(asha, 'the family page', Find.one('families/$f'));
    await blind(asha, 'mood and cart', Find('families/$f/care'));
    await blind(asha, 'the diary', Find('families/$f/diary'));
    await blind(other, 'someone else’s patient', Find.one(at));
    await blind(other, 'someone else’s visit', Find.one('visits/${b.id}'));

    // Moods and cycles may not sit where a shared record could show them.
    for (final k in ['mood', 'period', 'cycle']) {
      await no(fam, 'a $k among shared measures', [
        Put('families/$f/members/$mum/measures/x_$k', {
          'k': k, 'v': 1, 'at': DateTime.now(), //
        }),
      ]);
    }

    final later = DateTime.now().add(const Duration(days: 300));
    await no(asha, 'extend my own access', [
      Patch(g, {
        const ['ut']: later,
      }),
    ]);
    await no(asha, 'give myself the mother', [
      Put('grants/${f}_${mum}_$p', {
        'f': f, 'm': mum, 'p': p, 'u': '', 'ut': later, //
      }),
    ]);
    await no(asha, 'write a record with no finished visit', [
      Put('$at/records/r_${b.id}', {'m': kid, 'b': b.id, 'note': 'x'}),
    ]);
    await no(asha, 'tick the plan with no finished visit', [
      Patch(at, {
        const ['done', 'c.x']: '2026-01-01',
        const ['via']: b.id,
      }),
    ]);
    await no(asha, 'change a child’s allergies', [
      Patch(at, {
        const ['allergies']: 'None',
      }),
    ]);
    await no(asha, 'jump from requested to completed', [
      Patch('bookings/${b.id}', {
        const ['status']: 'completed',
        const ['paid']: true,
      }),
    ]);
    await no(asha, 'raise the price later', [
      Patch('bookings/${b.id}', {
        const ['lines']: [
          {'n': 'x', 'p': 9000, 'q': 1, 'r': ''},
        ],
      }),
    ]);
    // Access ends at the date, even if nobody deletes the permission.
    await owner.commit([
      Patch(g, {
        const ['ut']: DateTime.now().subtract(const Duration(minutes: 1)),
      }),
    ]);
    await blind(asha, 'after the date', Find.one(at));
    await blind(asha, 'records after the date', Find('$at/records'));

    await no(other, 'message a family that never wrote to me', [
      Put('messages/y', {
        'f': f, 'p': other.s.pid, 'ff': false, 't': 'Offer!', 'at': '', //
        'r': false,
      }),
    ]);
    await no(other, 'alert a family that never wrote to me', [
      Put('alerts/y', {
        'to': 'f:$f', 'f': f, 'p': other.s.pid, 't': 'Offer', 'b': '', //
        'r': '/f/today', 'at': '', 'read': false,
      }),
    ]);
    await no(other, 'make the link myself', [
      Put('links/${f}_${other.s.pid}', {
        'f': f, 'p': other.s.pid, 'fam': 'x', 'city': '', //
      }),
    ]);
  });

  live('nobody can approve themselves or join the team', () async {
    final ops = await team(), asha = await provider('Asha');
    final p = 'providers/${asha.s.pid}';
    await no(asha, 'go live', [
      Patch(p, {
        const ['status']: 'live',
      }),
    ]);
    await no(asha, 'mark as checked', [
      Patch(p, {
        const ['seen']: true,
      }),
    ]);
    await no(asha, 'join the team', [
      Put('admins/${asha.s.uid}', const {'name': 'me'}),
    ]);
    await no(asha, 'set the rates', [
      const Put('config/rates', {'visit': 0, 'home': 0, 'test': 0, 'shop': 0}),
    ]);
    await blind(asha, 'the team list', const Find('admins'));
    await approve(ops, asha);
    await no(asha, 'change registration and stay live', [
      Patch(p, {
        const ['registration']: 'KMC 999',
      }),
    ]);
    await yes(asha, 'change registration and be checked again', [
      Patch(p, {
        const ['registration']: 'KMC 999',
        const ['status']: 'submitted',
        const ['reviewNote']: '',
      }),
    ]);
    await no(asha, 'delete the listing', [Drop(p)]);
    await no(asha, 'edit another listing', [
      Patch('providers/p_someone', {
        const ['name']: 'x',
      }),
    ]);
    await no(ops, 'rewrite a listing', [
      Patch(p, {
        const ['name']: 'x',
      }),
    ]);
  });

  live('prices, payment and time cannot be faked in a booking', () async {
    final ops = await team();
    final asha = await provider('Asha'), fresh = await provider('Unchecked');
    final fam = await family('Kavya'), two = await family('Meera');
    await approve(ops, asha);
    final good = (await bookTomorrow(two, asha, nth: 6))!;
    await two.fine();
    final ref = await doc('bookings/${good.id}');
    final v = await doc('visits/${good.id}');
    final busy = await doc('busy/${asha.s.pid}');
    final f = fam.s.familyId, kid = fam.s.family.children.first.id;
    final String day = ref['day'];
    const cells = [120, 121, 122, 123];

    List<Write> make({
      Json change = const {},
      Json visit = const {},
      List<int>? hold,
      String? on,
      bool noBusy = false,
    }) {
      final p = on ?? asha.s.pid;
      return [
        Put('bookings/new', {
          ...ref, 'id': 'new', 'f': f, 'p': p, 'cells': cells, ...change, //
        }),
        Put('visits/new', {...v, 'f': f, 'p': p, 'm': kid, ...visit}),
        Put('links/${f}_$p', {'f': f, 'p': p, 'fam': 'K', 'city': ''}),
        if (!noBusy)
          p == asha.s.pid
              ? Patch('busy/$p', {
                  [day]: hold ?? [...busy[day], ...cells],
                  const ['last']: 'new',
                })
              : Put('busy/$p', {day: cells, 'last': 'new'}),
      ];
    }

    final line = Map<String, dynamic>.from((ref['lines'] as List).first);
    await no(
      fam,
      'a price of 1',
      make(
        change: {
          'lines': [
            {...line, 'p': 1},
          ],
        },
      ),
    );
    await no(
      fam,
      'a service that does not exist',
      make(
        change: {
          'lines': [
            {...line, 'r': 'nope'},
          ],
        },
      ),
    );
    await no(fam, 'no share for Bridgr', make(change: {'pct': 0}));
    await no(fam, 'already paid', make(change: {'paid': true}));
    await no(fam, 'paid online', make(change: {'pay': 'upi'}));
    await no(fam, 'already confirmed', make(change: {'status': 'confirmed'}));
    await no(fam, 'without holding the time', make(noBusy: true));
    await no(fam, 'throwing out another family’s time', make(hold: cells));
    await no(
      fam,
      'blocking the whole day',
      make(hold: [for (var i = 0; i < 288; i++) i]),
    );
    await no(
      fam,
      'time that is taken',
      make(change: {'cells': ref['cells']}, hold: [...busy[day]]),
    );
    await no(fam, 'an unchecked provider', make(on: fresh.s.pid));
    await no(
      fam,
      'for someone else’s child',
      make(visit: {'m': two.s.family.children.first.id}),
    );
    await no(fam, 'with notes already written', make(visit: {'note': 'Fit'}));
    await yes(fam, 'an honest booking', make());

    await no(fam, 'free the other family’s time', [
      Patch('busy/${asha.s.pid}', {
        [day]: cells,
        const ['last']: 'new',
      }),
    ]);
    await no(fam, 'complete my own visit', [
      const Patch('bookings/new', {
        ['status']: 'completed',
      }),
    ]);
    await no(fam, 'confirm my own booking', [
      const Patch('bookings/new', {
        ['status']: 'confirmed',
      }),
    ]);
    await no(fam, 'write the doctor’s notes', [
      const Patch('visits/new', {
        ['note']: 'Fit to travel',
      }),
    ]);
    await no(fam, 'review a visit that has not happened', [
      Put('reviews/v_new', {
        'id': 'v_new', 'b': 'new', 'p': asha.s.pid, 'stars': 1, 'text': '', //
        'author': 'K', 'hidden': false, 'reply': '', 'at': '',
      }),
    ]);
    await no(asha, 'review myself', [
      Put('reviews/v_new', {
        'id': 'v_new', 'b': 'new', 'p': asha.s.pid, 'stars': 5, 'text': '', //
        'author': 'K', 'hidden': false, 'reply': '', 'at': '',
      }),
    ]);
  });

  live('the shop: no formula, no false prices, no borrowed stock', () async {
    final ops = await team();
    final shop = await provider('Ilkal', kind: ProviderKind.shop);
    final rival = await provider('Rival', kind: ProviderKind.shop);
    await approve(ops, shop);
    final fam = await family('Kavya');
    Json item(String id, String name, {String about = ''}) => {
      ...Product(
        id: id,
        sellerId: shop.s.pid,
        name: name,
        about: about,
        price: 300,
        shelf: Shelf.newborn,
        stock: 5,
      ).toJson(),
      'by': '',
    };
    for (final (n, about) in [
      ('Infant formula 400 g', ''),
      ('Feeding bottle', ''),
      ('Starter kit', 'With two teats'),
      ('BABY FOOD ragi', ''),
      ('Tin', 'line one\nbaby cereal'),
    ]) {
      await no(shop, n, [Put('products/z', item('z', n, about: about))]);
    }
    await yes(shop, 'a swaddle', [Put('products/g', item('g', 'Swaddle'))]);
    await no(rival, 'edit a rival’s product', [
      const Patch('products/g', {
        ['price']: 9999,
      }),
    ]);

    final f = fam.s.familyId;
    List<Write> order({
      int p = 300,
      int q = 2,
      int off = -2,
      Json more = const {},
    }) => [
      Put('orders/o', {
        'id': 'o', 'f': f, 's': shop.s.pid, 'address': 'Mysuru', 'at': '', //
        'lines': [
          {'n': 'Swaddle', 'p': p, 'q': q, 'r': 'g'},
        ],
        'qty': {'g': q}, 'prices': {'g': p}, 'pct': 12, 'status': 'placed',
        'pay': 'atVisit', 'delivery': 0, ...more,
      }),
      Patch('products/g', {
        const ['stock']: Plus(off),
        const ['by']: 'o',
      }),
    ];
    await no(fam, 'pay 1', order(p: 1));
    await no(fam, 'more than there is', order(q: 9, off: -9));
    await no(fam, 'take one, order two', order(off: -1));
    await no(fam, 'without taking stock', [order().first]);
    await no(fam, 'no share for Bridgr', order(more: {'pct': 0}));
    await no(fam, 'paid online', order(more: {'pay': 'upi'}));
    await no(fam, 'delivered already', order(more: {'status': 'delivered'}));
    await yes(fam, 'an honest order', order());
    await no(fam, 'mark as delivered', [
      const Patch('orders/o', {
        ['status']: 'delivered',
      }),
    ]);
    await no(fam, 'empty the shelf', [
      const Patch('products/g', {
        ['stock']: Plus(-3),
        ['by']: 'o',
      }),
    ]);
    await no(rival, 'see a rival’s orders', [
      const Patch('orders/o', {
        ['status']: 'packed',
      }),
    ]);
    await blind(rival, 'a rival’s orders', Find('orders', {'s': shop.s.pid}));
  });

  live('the Bridgr team cannot open health data', () async {
    final ops = await team(), asha = await provider('Asha');
    final fam = await family('Kavya');
    await approve(ops, asha);
    final f = fam.s.familyId, kid = fam.s.family.children.first.id;
    final b = (await bookTomorrow(fam, asha, share: true))!;
    fam.s.send(f, asha.s.pid, 'Private', fromFamily: true);
    await fam.fine();
    for (final q in [
      Find.one('families/$f'),
      Find.one('families/$f/members/$kid'),
      Find('families/$f/members/$kid/records'),
      Find('families/$f/care'),
      Find.one('visits/${b.id}'),
      const Find('visits'),
      const Find('messages'),
      const Find('grants'),
      const Find('links'),
    ]) {
      await blind(ops, q.key, q);
    }
    await no(ops, 'change a booking', [
      Patch('bookings/${b.id}', {
        const ['status']: 'cancelled',
      }),
    ]);
    // What the team can see names no person.
    final d = await ops.net.find(Find.one('bookings/${b.id}'));
    expect('$d', isNot(contains('Aarav')));
    expect('$d', isNot(contains('Cough')));
    expect('$d', isNot(contains(kid)));
  });

  live('a partner cannot take over the family', () async {
    final mum = await family('Kavya'), dad = await Person.open('Rohan');
    final code = await mum.s.invite();
    expect(await dad.s.join(code!, 'Rohan'), isTrue);
    await dad.until(() => dad.s.role == Role.family, 'family');
    final f = 'families/${mum.s.familyId}';
    await no(dad, 'remove the first adult', [
      Patch(f, {
        const ['uids']: [dad.s.uid],
      }),
    ]);
    await no(dad, 'put myself first', [
      Patch(f, {
        const ['uids']: [dad.s.uid, mum.s.uid],
      }),
    ]);
    await no(dad, 'delete the family', [Drop(f)]);
    expect(await dad.s.removeAdult(dad.s.uid), isTrue);
    await blind(dad, 'the family after leaving', Find.one(f));
    await no(dad, 'come back without a code', [
      Put('users/${dad.s.uid}', {'family': mum.s.familyId}),
    ]);
  });

  live('junk from one person cannot stop another person’s app', () async {
    final ops = await team(), asha = await provider('Asha');
    final fam = await family('Kavya');
    await approve(ops, asha);
    await bookTomorrow(fam, asha);
    await fam.fine();
    final f = fam.s.familyId, p = asha.s.pid;
    await yes(fam, 'nonsense in the fields nobody checks', [
      Put('messages/junk', {
        'f': f, 'p': p, 'ff': true, 't': 'x', 'at': 7, 'r': false, //
      }),
      Put('alerts/junk', {
        'to': 'p:$p', 'f': f, 'p': p, 't': 'x', 'b': '', 'r': '', 'at': 'no', //
      }),
    ]);
    fam.s.send(f, p, 'Real message', fromFamily: true);
    await fam.fine();
    await asha.until(() => asha.s.messages.isNotEmpty, 'real message');
    expect(asha.s.messages.single.text, 'Real message');
    expect(asha.s.bookings, hasLength(1));
  });
}
