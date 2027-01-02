import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:bridgr/domain/models.dart';
import 'package:bridgr/domain/store.dart';
import 'package:bridgr/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'help.dart';
import 'screens.dart';

/// Pictures of the main screens, for looking at a design change all at once:
/// OUT=/some/folder flutter test test/gallery.dart
/// Optional: SIZE=390x844, SCROLL=600, DUSK=1, SCALE=3, ONLY=today,care,
/// TAP='6-week vaccines|Rotavirus' to open what is behind a row
void main() {
  final env = Platform.environment, out = env['OUT'];
  if (out == null) return;
  final wh = (env['SIZE'] ?? '390x844').split('x').map(double.parse).toList();
  final scroll = double.parse(env['SCROLL'] ?? '0');
  final scale = double.parse(env['SCALE'] ?? '1.5');
  final only = env['ONLY']?.split(',');
  setUpAll(() async {
    await fonts();
    for (final f in ['Ph', 'PhFill']) {
      final x = File('assets/icons/$f.ttf').readAsBytes();
      await (FontLoader(f)..addFont(x.then(ByteData.sublistView))).load();
    }
    Directory(out).createSync(recursive: true);
  });
  void none(Store s) => s.leave();
  void kavya(Store s) => s.enterFamily('f1');
  void priced(Store s) {
    s.enterFamily('f1');
    s.family.governmentSchedule = true;
    s.brands.addAll({'flu': 'Fluarix', 'fee': '300'});
  }

  void kid(Store s) {
    s.enterFamily('f1');
    s.memberId = s.family.children.first.id;
  }

  void unpaid(Store s) {
    kavya(s);
    s.bookings.lastWhere((b) => b.memberId == 'm1' && b.providerId == 'd1')
      ..pay = PayWith.atVisit
      ..paid = false;
  }

  Booking visit(Store s) =>
      s.bookings.lastWhere((b) => b.memberId == 'm1' && b.providerId == 'd1');
  void waiting(Store s) {
    kavya(s);
    visit(s)
      ..status = BookingStatus.requested
      ..paid = false;
  }

  void finished(Store s) {
    kavya(s);
    visit(s)
      ..status = BookingStatus.completed
      ..followUp = addDays(s.now, 28)
      ..visitNote =
          'What I found:\nBaby is growing well.\n\nCome back sooner if:\nBleeding, or the belly gets hard often.';
  }

  void called(Store s) {
    kavya(s);
    visit(s).status = BookingStatus.cancelled;
  }

  void writing(Store s) {
    s.enterProvider('d1');
    visit(s).status = BookingStatus.started;
  }

  void ordered(Store s) {
    kavya(s);
    s.order('y8')!.status = OrderStatus.packed;
    s.cart['g1'] = 1;
  }

  void selling(Store s) {
    s.enterProvider('x1');
    s.order('y8')!.status = OrderStatus.placed;
  }

  /// Records of several years, some with a photo.
  void filled(Store s) {
    kavya(s);
    final photo = base64Encode(
      File('assets/photos/play-baby.jpg').readAsBytesSync(),
    );
    s.records.addAll([
      for (final (i, (title, type, ago)) in const [
        ('Sugar test', RecordType.lab, 10),
        ('Iron tablets', RecordType.prescription, 40),
        ('Thyroid test', RecordType.lab, 420),
        ('Blood group card', RecordType.other, 800),
      ].indexed)
        HealthRecord(
          id: 'x${i + 1}',
          memberId: 'm1',
          type: type,
          title: title,
          date: addDays(s.now, -ago),
          from: 'Unkal Diagnostics',
          image: i.isEven ? photo : null,
        ),
    ]);
  }

  /// An album with photos.
  void album(Store s) {
    kid(s);
    const files = ['family-complete', 'active-play', 'play-baby', 'bath'];
    final mine = s.keeps
        .where((k) => k.memberId == 'm2' && k.kind == KeepKind.moment)
        .toList();
    for (final (i, file) in files.indexed) {
      final x = mine[i];
      s.keeps.remove(x);
      s.keeps.add(
        Keep(
          x.id,
          x.familyId,
          x.memberId,
          x.kind,
          x.text,
          x.at,
          image: base64Encode(
            File('assets/photos/$file.jpg').readAsBytesSync(),
          ),
        ),
      );
    }
  }

  /// Six months old, about to begin.
  void six(Store s) {
    s.enterFamily('f1');
    s.family.members.add(
      Member(
        id: 'six',
        name: 'Tara',
        role: MemberRole.child,
        dob: addDays(s.now, -190),
      ),
    );
    s.memberId = 'six';
  }

  void nisha(Store s) => s.enterFamily('f3');
  void meera(Store s) {
    s.enterFamily('f2');
    s.memberId = 'm3';
  }

  /// Twins at home, triplets on the way.
  // A free photo of the app stands in for a family's own.
  void photo(Store s) {
    s.enterFamily('f1');
    s.memberId = s.family.children.first.id;
    s.family.children.first.photo = base64Encode(
      File('assets/photos/play-baby.jpg').readAsBytesSync(),
    );
  }

  void twins(Store s) {
    s.enterFamily('f2');
    final a = s.family.children.first..birthId = 'b1';
    s.family.members.add(
      Member(
        id: 'tw',
        name: 'Dev',
        role: MemberRole.child,
        dob: a.dob,
        sex: Sex.boy,
        birthId: 'b1',
        pretermWeeks: a.pretermWeeks,
      ),
    );
    s.memberId = 'tw';
  }

  /// Born at 30 weeks, ten weeks ago.
  void early(Store s) {
    kid(s);
    s.member
      ..dob = day(s.now).subtract(const Duration(days: 70))
      ..pretermWeeks = 30
      ..pretermDays = 3;
    s.measures.removeWhere((x) => x.memberId == s.memberId);
    for (final (i, kg) in [1.4, 1.35, 1.6, 1.85, 2.2, 2.6, 3.0].indexed) {
      s.measures.add(
        Measure(
          s.memberId,
          'weight',
          s.member.dob!.add(Duration(days: i * 11)),
          kg,
        ),
      );
    }
  }

  void trio(Store s) {
    s.enterFamily('f1');
    s.family.mother!.babies = 3;
  }

  void diya(Store s) => s.enterFamily('f2');
  void doc(Store s) => s.enterProvider('d1');
  void shop(Store s) => s.enterProvider('x1');

  /// One seen, one in the room, and a visit from last week left open.
  void midday(Store s) {
    doc(s);
    final all = s.bookings.where((b) => b.providerId == 'd1').toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    final today = all
        .where((b) => daysBetween(s.now, b.start) == 0)
        .where((b) => b.status == BookingStatus.confirmed)
        .toList();
    today[0].status = BookingStatus.completed;
    today[1].status = BookingStatus.started;
    all.firstWhere((b) => b.status == BookingStatus.completed).status =
        BookingStatus.confirmed;
  }

  /// The day is over with two visits never closed.
  void evening(Store s) {
    doc(s);
    final today = [
      for (final b in s.bookings)
        if (b.providerId == 'd1' &&
            daysBetween(s.now, b.start) == 0 &&
            b.status == BookingStatus.confirmed)
          b,
    ]..sort((a, b) => a.start.compareTo(b.start));
    for (final (i, b) in today.indexed) {
      b.start = day(s.now).add(Duration(hours: 5 + i));
      if (i < 2) b.status = BookingStatus.completed;
    }
  }

  /// Nobody at all today.
  void quiet(Store s) {
    doc(s);
    s.bookings.removeWhere(
      (b) => b.providerId == 'd1' && daysBetween(s.now, b.start) == 0,
    );
    for (final b in s.bookings) {
      if (b.status == BookingStatus.requested) {
        b.status = BookingStatus.confirmed;
      }
    }
  }

  /// Some times closed, and two days off this week.
  void shut(Store s) {
    doc(s);
    final d = day(s.now);
    s.me.blocked.addAll([
      for (final m in [630, 645]) slotKey(d.add(Duration(minutes: m))),
      dayKey(addDays(d, 2)),
    ]);
  }

  /// Today is off, though visits were already booked.
  void away(Store s) {
    quiet(s);
    s.me.blocked.add(dayKey(s.now));
  }

  void place(Store s, ProviderKind k) =>
      s.enterProvider(s.providers.firstWhere((p) => p.kind == k).id);
  void clinic(Store s) => place(s, ProviderKind.clinic);
  void lab(Store s) => place(s, ProviderKind.lab);
  void ops(Store s) => s.enterOps();
  final shots = <(String, String, void Function(Store))>[
    ('welcome', '/', none),
    ('startf', '/start/family', none),
    ('startp', '/start/provider', none),
    ('startchild', '/start/family?for=child', none),
    ('startwomen', '/start/family?for=women', none),
    ('today', '/f/today', kavya),
    ('photo', '/f/today', photo),
    ('photomember', '/f/member/{kid}', photo),
    ('photosettings', '/f/settings', photo),
    ('photofamily', '/f/family', photo),
    ('photoadd', '/f/add', kavya),
    ('todaykid', '/f/today', kid),
    ('todaynisha', '/f/today', nisha),
    ('todaymeera', '/f/today', meera),
    ('todaydiya', '/f/today', diya),
    ('todaytwins', '/f/today', twins),
    ('fenton', '/f/growth/{kid}', early),
    ('memberearly', '/f/member/{kid}', early),
    ('todayearly', '/f/today', early),
    ('todaytrio', '/f/today', trio),
    ('arrivedtrio', '/f/arrived', trio),
    ('weektrio', '/f/week/25', trio),
    ('familytwins', '/f/family', twins),
    ('familynisha', '/f/family', nisha),
    ('addtwins', '/f/add?who=twins', kavya),
    ('membertrio', '/f/member/m1', trio),
    ('tools', '/f/tools', kavya),
    ('toolsnisha', '/f/tools', nisha),
    ('period', '/f/period', nisha),
    for (final x in [
      'due',
      'vaccines',
      'growth',
      'fertile',
      'weight',
      'early',
      'height',
    ])
      ('calc$x', '/f/calc/$x', x == 'due' || x == 'fertile' ? nisha : kavya),
    ('prices', '/f/prices', kid),
    ('pricesbaby', '/f/prices', kavya),
    ('pricesgov', '/f/prices', priced),
    ('pricesnew', '/f/prices?m=m4', meera),
    ('nanny', '/f/find?need=childcare', kid),
    ('nannypage', '/f/provider/e1', kid),
    ('nannybook', '/f/book/e2', kid),
    ('journeykid', '/f/journey', kid),
    ('journeynisha', '/f/journey', nisha),
    ('findwomen', '/f/find?need=women', nisha),
    ('journey', '/f/journey', kavya),
    ('care', '/f/care', kavya),
    ('find', '/f/find?need=scan', kavya),
    ('provider', '/f/provider/d1', kavya),
    ('book', '/f/book/d1', kavya),
    ('shop', '/f/shop', kavya),
    ('product', '/f/product/g1', kavya),
    ('family', '/f/family', kavya),
    ('records', '/f/records', kavya),
    ('help', '/f/help', kavya),
    ('alerts', '/f/alerts', kavya),
    ('alertsnisha', '/f/alerts', nisha),
    ('alertsdoc', '/p/alerts', doc),
    ('alertsops', '/o/alerts', ops),
    ('messages', '/f/messages', kavya),
    ('messagesdoc', '/p/messages', doc),
    ('chatpro', '/p/chat/z4', doc),
    ('chatnew', '/f/chat/d2', kavya),
    ('bookings', '/f/bookings', kavya),
    ('settings', '/f/settings', kavya),
    ('setlook', '/f/settings/look', kavya),
    ('setalerts', '/f/settings/alerts', kavya),
    ('setprivacy', '/f/settings/privacy', kavya),
    ('setdoc', '/p/settings', doc),
    ('setops', '/o/me', ops),
    ('support', '/f/support', kavya),
    ('contact', '/f/contact', kavya),
    ('learn', '/f/learn', kavya),
    ('search', '/f/search', kid),
    ('ptoday', '/p/today', doc),
    ('pmidday', '/p/today', midday),
    ('pquiet', '/p/today', quiet),
    ('pevening', '/p/today', evening),
    ('pclinic', '/p/today', clinic),
    ('plab', '/p/today', lab),
    ('pcal', '/p/calendar', doc),
    ('pcalshut', '/p/calendar', shut),
    ('pcaloff', '/p/calendar', away),
    ('pcalclinic', '/p/calendar', clinic),
    ('ppat', '/p/patients', doc),
    ('ppatkid', '/p/patients', (s) => s.enterProvider('d2')),
    ('ppatclinic', '/p/patients', clinic),
    ('pearn', '/p/earnings', doc),
    ('pservices', '/p/services', doc),
    ('phours', '/p/hours', doc),
    ('pprofile', '/p/profile', doc),
    ('previews', '/p/reviews', doc),
    ('ppapers', '/p/papers', doc),
    ('pteam', '/p/team', clinic),
    ('ppracclinic', '/p/practice', clinic),
    ('ppracshop', '/p/practice', shop),
    ('pearnclinic', '/p/earnings', clinic),
    ('pearnshop', '/p/earnings', shop),
    ('pprac', '/p/practice', doc),
    ('sorders', '/p/today', shop),
    ('sprod', '/p/products', shop),
    ('owork', '/o/work', ops),
    ('oorders', '/o/orders', ops),
    ('ofam', '/o/families', ops),
    ('oask', '/o/support', ops),
    ('ocity', '/o/supply', ops),
    ('orate', '/o/rates', ops),
    ('onote', '/o/notices', ops),
    ('oapp', '/o/app', ops),
    ('olog', '/o/log', ops),
    ('omore', '/o/more', ops),
    ('obills', '/o/money?tab=bills', ops),
    ('oprov', '/o/provider/q1', ops),
    ('olead', '/o/lead/n1', ops),
    ('otask', '/o/task/task_1', ops),
    ('ofam1', '/o/family/z5', ops),
    ('otick', '/o/ticket/i1', ops),
    ('orep', '/o/report/g1', ops),
    ('ostaff', '/o/staff/s4', ops),
    ('osquad', '/o/squad/u1', ops),
    ('obooking', '/o/booking/k1', ops),
    ('oorder', '/o/order/y8', ops),
    ('obill', '/o/bill/d1_2026-10', ops),
    ('oover', '/o/overview', ops),
    ('oonb', '/o/onboard', ops),
    ('obook', '/o/bookings', ops),
    ('omoney', '/o/money', ops),
    ('oteam', '/o/team', ops),
    ('osafe', '/o/safety', ops),
    for (final x in ['vaccines', 'growth', 'milestones', 'diary', 'member'])
      (x, '/f/$x/{kid}', kid),
    ('health', '/f/health', kavya),
    ('mood', '/f/mood', kavya),
    ('timer', '/f/contractions', kavya),
    ('reminders', '/f/reminders', kavya),
    ('remindperson', '/f/reminders/m2', kavya),
    ('remindnisha', '/f/reminders/m5', nisha),
    ('week', '/f/week/25', kavya),
    ('booking', '/f/booking/{visit}', kavya),
    ('arrived', '/f/arrived', kavya),
    ('article', '/f/learn/normal-period', nisha),
    ('pvisit', '/p/booking/{visit}', doc),
    ('ppatient', '/p/patient/m1', doc),
    ('ppatback', '/p/patient/z5a', doc),
    ('summary', '/f/summary/m1', kavya),
    ('chat', '/f/chat/d1', kavya),
    ('add', '/f/add', kavya),
    ('trackkid', '/f/tools', kid),
    ('moodnisha', '/f/mood', nisha),
    ('breathenisha', '/f/breathe', nisha),
    ('remindersnisha', '/f/reminders', nisha),
    ('healthnisha', '/f/health', nisha),
    ('trackmeera', '/f/tools', meera),
    ('trackdiya', '/f/tools', diya),
    ('tracksix', '/f/tools', six),
    ('growthsix', '/f/growth/six', six),
    ('vaccinessix', '/f/vaccines/six', six),
    ('healthmeera', '/f/health', meera),
    ('carekid', '/f/care', kid),
    ('carenisha', '/f/care', nisha),
    ('caremeera', '/f/care', meera),
    ('carediya', '/f/care', diya),
    ('findall', '/f/find', kavya),
    ('findchild', '/f/find?need=paediatrician', kid),
    ('findobg', '/f/find?need=obgyn', kavya),
    ('findvaccine', '/f/find?need=vaccine', kid),
    ('findfert', '/f/find?need=fertility', nisha),
    ('booklab', '/f/book/l1', kavya),
    ('bookdoc', '/f/book/d1', kavya),
    ('bookkid', '/f/book/d2', kavya),
    (
      'cart',
      '/f/cart',
      (s) {
        kavya(s);
        s
          ..setQty('g1', 1)
          ..setQty('g6', 2);
      },
    ),
    ('order', '/f/order/y8', kavya),
    ('chatdoc', '/f/chat/d1', kavya),
    ('orders', '/f/orders', kavya),
    ('bookingsnisha', '/f/bookings', nisha),
    ('messagesnisha', '/f/messages', nisha),
    ('shopkid', '/f/shop', kid),
    ('shopnisha', '/f/shop', nisha),
    ('answers', '/f/answers', kavya),
    ('learnkid', '/f/learn', kid),
    ('learnq', '/f/learn', kid),
    (
      'learnkept',
      '/f/learn',
      (s) {
        kid(s);
        s.picks['keep.fever'] = '1';
      },
    ),
    ('learnnisha', '/f/learn', nisha),
    ('learnmeera', '/f/learn', meera),
    ('learndiya', '/f/learn', diya),
    ('learnsix', '/f/learn', six),
    ('mythskid', '/f/myths', kid),
    ('topic', '/f/topic/newborn', kavya),
    for (final x in ['women', 'pregnancy', 'birth', 'development'])
      ('topic$x', '/f/topic/$x', kavya),
    ('topicsix', '/f/topic/childhood', six),
    ('about', '/f/vaccine', kid),
    ('fever', '/f/learn/fever', kid),
    ('lesson', '/f/learn/nappies', kid),
    ('myths', '/f/myths', kavya),
    ('fertility', '/f/fertility', nisha),
    ('semen', '/f/semen', nisha),
    ('visits', '/f/visits/{kid}', kid),
    ('recordskid', '/f/records', kid),
    ('recordsmany', '/f/records', filled),
    ('recordphoto', '/f/record/x1', filled),
    (
      'ppatientphoto',
      '/p/patient/m1',
      (s) {
        filled(s);
        doc(s);
      },
    ),
    ('searchrec', '/f/search', filled),
    ('recordsnisha', '/f/records', nisha),
    ('recordsdiya', '/f/records', diya),
    ('lab', '/f/record/r2', kavya),
    ('sharing', '/f/sharing', kavya),
    ('sharingnisha', '/f/sharing', nisha),
    ('summarykid', '/f/summary/{kid}', kid),
    ('visit', '/f/record/r5', kid),
    ('roadkid', '/f/journey', kid),
    ('diarytwins', '/f/diary/tw', twins),
    ('credits', '/f/credits', kavya),
    ('ask', '/f/ask', kavya),
    ('bag', '/f/bag', kavya),
    ('wishes', '/f/wishes', kavya),
    ('helpers', '/f/helpers', kavya),
    ('memories', '/f/memories/{kid}', kid),
    ('album', '/f/memories/{kid}', album),
    ('bookfull', '/f/memorybook/{kid}', album),
    ('todayalbum', '/f/today', album),
    ('book', '/f/memorybook/{kid}', kid),
    ('names', '/f/names', kavya),
    ('letters', '/f/letters/m1', kavya),
    ('body', '/f/body', kavya),
    ('bodynisha', '/f/body', nisha),
    ('money', '/f/money', kavya),
    ('foods', '/f/foods/{kid}', kid),
    ('meals', '/f/meals/{kid}', kid),
    ('mealssix', '/f/meals/six', six),
    ('todaysix', '/f/today', six),
    ('recipes', '/f/recipes', kid),
    ('dish', '/f/dish/khichdi', kid),
    ('puree', '/f/learn/puree', kid),
    ('topicchild', '/f/topic/childhood', kid),
    ('medicines', '/f/medicines/{kid}', kid),
    ('diary', '/f/diary/m4', meera),
    ('teeth', '/f/teeth/{kid}', kid),
    ('breathe', '/f/breathe', kavya),
    ('pay', '/f/booking/{visit}', unpaid),
    ('waiting', '/f/booking/{visit}', waiting),
    ('ordernow', '/f/order/y8', ordered),
    ('ordersnow', '/f/orders', ordered),
    ('sorder', '/p/order/y8', selling),
    ('set', '/f/product/{set}', kavya),
    ('finished', '/f/booking/{visit}', finished),
    ('called', '/f/booking/{visit}', called),
    ('writing', '/p/booking/{visit}', writing),
  ];
  for (final (name, at, enter) in shots) {
    if (only != null && !only.contains(name)) continue;
    testWidgets(name, (t) async {
      t.view
        ..physicalSize = Size(wh[0], wh[1])
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final s = fresh();
      enter(s);
      s.shade = env['DUSK'] != null ? 'dark' : 'light';
      final key = GlobalKey();
      final to = at
          .replaceAll(
            '{kid}',
            at.contains('{kid}') ? s.family.children.first.id : '',
          )
          .replaceAll(
            '{set}',
            s.products.firstWhere((p) => p.inside.isNotEmpty).id,
          )
          .replaceAll(
            '{visit}',
            s.bookings
                .lastWhere((b) => b.memberId == 'm1' && b.providerId == 'd1')
                .id,
          );
      await t.pumpWidget(
        RepaintBoundary(
          key: key,
          child: BridgrApp(s, at: to),
        ),
      );
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(seconds: 2));
      if (name == 'learnq') {
        await t.enterText(find.byType(TextField).first, 'burn');
        await t.pump(const Duration(seconds: 1));
      }
      if (name == 'pay') {
        await t.tap(find.textContaining('by UPI').first);
        await t.pump(const Duration(seconds: 1));
      }
      for (final x in (env['TAP'] ?? '').split('|')) {
        if (x.isEmpty) continue;
        final f = find.text(x).last;
        await t.ensureVisible(f);
        await t.pump(const Duration(milliseconds: 400));
        await t.tap(f);
        for (var i = 0; i < 8; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
      }
      if (scroll > 0) {
        await t.drag(
          find.byType(Scrollable).last,
          Offset(0, -scroll),
          warnIfMissed: false,
        );
        await t.pump(const Duration(seconds: 1));
      }
      final box =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      // Photos are decoded outside the test clock.
      for (final e in find.byType(Image).evaluate().toList()) {
        await t.runAsync(() => precacheImage((e.widget as Image).image, e));
      }
      await t.pump(const Duration(milliseconds: 400));
      await t.runAsync(() async {
        final img = await box.toImage(pixelRatio: scale);
        final b = await img.toByteData(format: ui.ImageByteFormat.png);
        File('$out/$name.png').writeAsBytesSync(b!.buffer.asUint8List());
      });
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 6));
    });
  }
}
