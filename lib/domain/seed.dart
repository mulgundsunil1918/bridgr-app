import 'dart:math';

import 'models.dart';
import 'places.dart';
import 'desk.dart';
import 'seed_more.dart';
import 'store.dart';
import 'team.dart';

/// Sample data. Every person, clinic and price here is invented, and no
/// registration numbers are made up: they read "Sample".
void seed(Store s) {
  final now = s.now, today = day(now);
  DateTime at(int d, int h, [int m = 0]) {
    final x = addDays(today, d);
    return DateTime(x.year, x.month, x.day, h, m);
  }

  const split = {
    1: [600, 780, 1020, 1200],
    2: [600, 780, 1020, 1200],
    3: [600, 780, 1020, 1200],
    4: [600, 780, 1020, 1200],
    5: [600, 780, 1020, 1200],
    6: [600, 840],
  };
  const morning = {
    1: [420, 720],
    2: [420, 720],
    3: [420, 720],
    4: [420, 720],
    5: [420, 720],
    6: [420, 720],
    7: [420, 660],
  };
  const allDay = {
    1: [540, 1080],
    2: [540, 1080],
    3: [540, 1080],
    4: [540, 1080],
    5: [540, 1080],
    6: [540, 1080],
  };

  var n = 0;
  Provider add(
    String id,
    String name,
    String spec,
    String city,
    String area,
    int years,
    String qual,
    String place,
    String about,
    List<(String, int, int, Mode)> sv, {
    Map<int, List<int>> hours = split,
    ProviderKind kind = ProviderKind.person,
    List<String> langs = const ['English', 'Kannada'],
    String? clinic,
    Verification status = Verification.live,
  }) {
    final p = Provider(
      id: id,
      name: name,
      kind: kind,
      specialty: spec,
      city: city,
      area: area,
      years: years,
      qualification: qual,
      registration: 'Sample',
      place: place,
      about: about,
      clinicId: clinic,
      status: status,
      sample: true,
      languages: [...langs],
      services: [
        for (final (name, price, min, mode) in sv)
          Service(
            id: 's${n++}',
            name: name,
            price: price,
            minutes: min,
            mode: mode,
          ),
      ],
      hours: {
        for (final e in hours.entries) e.key: [...e.value],
      },
    );
    s.providers.add(p);
    return p;
  }

  const c = Mode.clinic, h = Mode.home, v = Mode.video;
  const hub = 'Hubballi–Dharwad';

  add(
    'c1',
    'Tungabhadra Mother & Child Clinic',
    'clinic',
    hub,
    'Vidyanagar',
    11,
    'Clinic',
    'Vidyanagar',
    'An outpatient clinic with obstetric, paediatric and lactation care under one roof.',
    [],
    kind: ProviderKind.clinic,
  );
  add(
    'd1',
    'Dr. Ananya Kulkarni',
    'obgyn',
    hub,
    'Vidyanagar',
    14,
    'MBBS, MS (OBG)',
    'Tungabhadra Mother & Child Clinic',
    'Looks after pregnancies from the first visit to six weeks after birth. Prefers to explain first and prescribe second.',
    [
      ('Pregnancy visit', 600, 20, c),
      ('First visit', 800, 30, c),
      ('Video follow-up', 400, 15, v),
      ('Pregnancy scan', 1400, 30, c),
      ('Women’s health visit', 600, 20, c),
      ('Women’s health on video', 450, 20, v),
    ],
    clinic: 'c1',
    langs: ['English', 'Kannada', 'Hindi', 'Marathi'],
  );
  add(
    'd2',
    'Dr. Vivek Hiremath',
    'paediatrician',
    hub,
    'Vidyanagar',
    12,
    'MBBS, MD (Paediatrics)',
    'Tungabhadra Mother & Child Clinic',
    'General paediatrics and vaccination. Keeps the first hour each morning for newborns.',
    [
      ('Child visit', 500, 15, c),
      ('Vaccination visit', 300, 15, c),
      ('Video follow-up', 350, 15, v),
    ],
    clinic: 'c1',
    langs: ['English', 'Kannada', 'Hindi'],
  );
  add(
    'd3',
    'Farah Contractor',
    'lactation',
    hub,
    'Keshwapur',
    8,
    'IBCLC',
    'Tungabhadra Mother & Child Clinic',
    'Helps with latch, pain, low supply and going back to work.',
    [
      ('Feeding support at home', 1200, 60, h),
      ('Feeding support on video', 700, 40, v),
      ('Birth and feeding class', 500, 60, v),
    ],
    clinic: 'c1',
    hours: allDay,
    langs: ['English', 'Hindi', 'Urdu', 'Kannada'],
  );
  add(
    'd4',
    'Dr. Nandini Shetty',
    'obgyn',
    'Bengaluru',
    'Jayanagar',
    18,
    'MBBS, MD (OBG)',
    'Lalbagh Women’s Practice',
    'High-risk pregnancy, diabetes and blood pressure in pregnancy.',
    [
      ('Pregnancy visit', 900, 20, c),
      ('Women’s health visit', 900, 20, c),
      ('Video consultation', 700, 20, v),
    ],
    langs: ['English', 'Kannada', 'Tulu'],
  );
  add(
    'd5',
    'Dr. Imran Qureshi',
    'paediatrician',
    'Bengaluru',
    'Frazer Town',
    9,
    'MBBS, DNB (Paediatrics)',
    'Coles Park Children’s Clinic',
    'Everyday childhood illness, asthma and allergies.',
    [
      ('Child visit', 700, 15, c),
      ('Vaccination visit', 400, 15, c),
      ('Video consultation', 500, 15, v),
    ],
    langs: ['English', 'Urdu', 'Hindi', 'Kannada'],
  );
  add(
    'd6',
    'Dr. Shalini Rao',
    'neonatologist',
    'Bengaluru',
    'Malleshwaram',
    15,
    'MBBS, MD, DM (Neonatology)',
    'Sankey Newborn Follow-up',
    'Follow-up for babies born early or who needed intensive care.',
    [('Newborn follow-up', 1000, 30, c), ('Video follow-up', 700, 20, v)],
  );
  add(
    'd7',
    'Dr. Prakash Naik',
    'specialist',
    'Mangaluru',
    'Kadri',
    16,
    'MBBS, MD, DM (Paediatric Neurology)',
    'Kadri Children’s Neurology',
    'Fits, developmental delay and headaches in children.',
    [('Specialist visit', 1200, 30, c), ('Video consultation', 1000, 30, v)],
    langs: ['English', 'Konkani', 'Kannada', 'Tulu'],
  );
  add(
    'd8',
    'Dr. Lakshmi Gowda',
    'obgyn',
    'Mysuru',
    'Saraswathipuram',
    21,
    'MBBS, DGO',
    'Kukkarahalli Women’s Clinic',
    'Calm, unhurried pregnancy care in Kannada and English.',
    [('Pregnancy visit', 500, 20, c), ('Video follow-up', 350, 15, v)],
  );
  add(
    'd9',
    'Dr. Arvind Patil',
    'paediatrician',
    'Belagavi',
    'Tilakwadi',
    13,
    'MBBS, DCH',
    'Tilakwadi Child Care',
    'Vaccination, growth and nutrition.',
    [('Child visit', 400, 15, c), ('Vaccination visit', 250, 15, c)],
    langs: ['English', 'Marathi', 'Kannada', 'Hindi'],
  );
  add(
    'a1',
    'Meghana Iyer',
    'nutrition',
    'Bengaluru',
    'Indiranagar',
    7,
    'MSc (Clinical Nutrition), RD',
    'Online and Indiranagar',
    'Plans built around what your kitchen already cooks. Works with diabetes and anaemia in pregnancy.',
    [('Nutrition plan', 800, 45, v), ('Starting solids session', 600, 30, v)],
    hours: allDay,
    langs: ['English', 'Kannada', 'Tamil', 'Hindi'],
  );
  add(
    'a2',
    'Sushma Desai',
    'nurse',
    hub,
    'Gokul Road',
    12,
    'BSc (Nursing), registered midwife',
    'Home visits',
    'Newborn bathing, stitches, blood pressure and rest for you.',
    [
      ('Home visit after birth', 700, 60, h),
      ('Newborn care day', 1800, 480, h),
    ],
    hours: const {
      1: [480, 1080],
      2: [480, 1080],
      3: [480, 1080],
      4: [480, 1080],
      5: [480, 1080],
      6: [480, 1080],
      7: [480, 1080],
    },
    langs: ['Kannada', 'Hindi', 'English'],
  );
  add(
    'a3',
    'Rahul Nayak',
    'physio',
    hub,
    'Deshpande Nagar',
    9,
    'MPT (Women’s Health)',
    'Deshpande Nagar Physiotherapy',
    'Pelvic floor, back pain and recovery after a caesarean.',
    [('Physiotherapy session', 600, 40, c), ('Session at home', 900, 45, h)],
  );
  add(
    'a4',
    'Tanvi Joshi',
    'development',
    'Bengaluru',
    'HSR Layout',
    10,
    'MASLP',
    'Little Words Therapy',
    'Speech delay, stammering and feeding difficulties.',
    [
      ('Speech assessment', 1200, 45, c),
      ('Therapy session', 800, 40, c),
      ('Parent coaching', 700, 40, v),
    ],
    hours: allDay,
    langs: ['English', 'Hindi', 'Kannada', 'Marathi'],
  );
  add(
    'a5',
    'Dr. Reena Mathew',
    'counsellor',
    'Mangaluru',
    'Bejai',
    11,
    'PhD (Clinical Psychology), RCI',
    'Online and Bejai',
    'Mood after birth, anxiety, and parenting under pressure.',
    [('Counselling session', 900, 50, v), ('Session in person', 1000, 50, c)],
    hours: allDay,
    langs: ['English', 'Malayalam', 'Kannada'],
  );
  add(
    'l1',
    'Unkal Diagnostics',
    'lab',
    hub,
    'Unkal',
    15,
    'Diagnostic laboratory',
    'Home collection across Hubballi–Dharwad',
    'Trained collectors come to you. Reports arrive in your Bridgr records.',
    [
      ('First pregnancy panel', 1650, 15, h),
      ('Sugar test in pregnancy', 250, 15, h),
      ('Complete blood count', 300, 15, h),
      ('Thyroid (TSH)', 350, 15, h),
      ('Urine test', 150, 15, h),
      ('Newborn screening', 2200, 15, h),
    ],
    kind: ProviderKind.lab,
    hours: morning,
  );
  add(
    'l2',
    'Cauvery Path Labs',
    'lab',
    'Mysuru',
    'Kuvempunagar',
    9,
    'Diagnostic laboratory',
    'Home collection across Mysuru',
    'Morning collection seven days a week.',
    [
      ('First pregnancy panel', 1500, 15, h),
      ('Sugar test in pregnancy', 220, 15, h),
      ('Complete blood count', 280, 15, h),
    ],
    kind: ProviderKind.lab,
    hours: morning,
  );
  add(
    'l3',
    'Whitefield Diagnostics',
    'lab',
    'Bengaluru',
    'Whitefield',
    6,
    'Diagnostic laboratory',
    'Home collection across Bengaluru',
    'Morning collection. Reports the same evening for most tests.',
    [
      ('First pregnancy panel', 1900, 15, h),
      ('Sugar test in pregnancy', 300, 15, h),
      ('Complete blood count', 350, 15, h),
      ('Newborn screening', 2600, 15, h),
    ],
    kind: ProviderKind.lab,
    hours: morning,
  );
  add(
    'u1',
    'Navanagar Ultrasound Centre',
    'scan',
    hub,
    'Navanagar',
    10,
    'Ultrasound centre',
    'Navanagar',
    'Pregnancy scans by fetal medicine specialists. Finding out the sex of a baby before birth is illegal and is never done here.',
    [
      ('Early scan (11–14 weeks)', 1800, 30, c),
      ('Detailed scan (18–20 weeks)', 2600, 45, c),
      ('Growth scan', 1500, 30, c),
    ],
    hours: allDay,
  );
  add(
    'u2',
    'Richmond Fetal Scans',
    'scan',
    'Bengaluru',
    'Richmond Town',
    12,
    'Ultrasound centre',
    'Richmond Town',
    'Early, detailed and growth scans. Finding out the sex of a baby before birth is illegal and is never done here.',
    [
      ('Early scan (11–14 weeks)', 2400, 30, c),
      ('Detailed scan (18–20 weeks)', 3500, 45, c),
      ('Growth scan', 1900, 30, c),
    ],
    hours: allDay,
  );
  add(
    'h1',
    'Shanti Audiology',
    'hearing',
    hub,
    'Keshwapur',
    8,
    'BASLP',
    'Keshwapur',
    'Newborn hearing tests that take about ten minutes while your baby sleeps.',
    [
      ('Newborn hearing test', 600, 20, c),
      ('Hearing test for a child', 900, 30, c),
    ],
    hours: allDay,
  );
  add(
    'x1',
    'Ilkal Baby Co.',
    'shop',
    hub,
    'Hosur',
    4,
    'Seller',
    'Hubballi',
    'Cotton clothes, cloths and everyday care, much of it woven nearby.',
    [],
    kind: ProviderKind.shop,
  );
  add(
    'x2',
    'Mother’s Shelf',
    'shop',
    'Bengaluru',
    'Basavanagudi',
    6,
    'Seller',
    'Bengaluru',
    'Recovery and feeding comfort for mothers.',
    [],
    kind: ProviderKind.shop,
  );

  const long = {
    1: [480, 1200],
    2: [480, 1200],
    3: [480, 1200],
    4: [480, 1200],
    5: [480, 1200],
    6: [480, 1200],
  };
  add(
    'e1',
    'Shobha Naik',
    'nanny',
    hub,
    'Vidyanagar',
    9,
    'Newborn and childcare course, first aid',
    'Home visits',
    'Babies from 3 months. Naps, meals you have cooked, songs and outdoor play.',
    [
      ('Trial visit', 300, 120, h),
      ('Half day', 550, 240, h),
      ('Full day', 1000, 480, h),
    ],
    hours: long,
    langs: ['Kannada', 'Hindi', 'Marathi'],
  );
  add(
    'e2',
    'Prakash Jadhav',
    'manny',
    hub,
    'Keshwapur',
    6,
    'Childcare course, first aid, sports coach',
    'Home visits',
    'Children from 2 years. School pick-up, homework, cycling and cricket.',
    [
      ('Trial visit', 300, 120, h),
      ('After school', 450, 180, h),
      ('Full day', 1000, 480, h),
    ],
    hours: long,
    langs: ['Kannada', 'English', 'Hindi'],
  );
  add(
    'e3',
    'Mary Fernandes',
    'nanny',
    'Bengaluru',
    'Indiranagar',
    14,
    'Newborn and childcare course, first aid',
    'Home visits',
    'Newborns, twins and toddlers. Used to working beside grandparents.',
    [
      ('Trial visit', 500, 120, h),
      ('Half day', 900, 240, h),
      ('Full day', 1600, 480, h),
      ('Evening', 700, 180, h),
    ],
    hours: long,
    langs: ['English', 'Kannada', 'Konkani', 'Hindi'],
  );

  // Waiting for the Bridgr team
  add(
    'q1',
    'Dr. Kiran Bhat',
    'paediatrician',
    'Mangaluru',
    'Bejai',
    6,
    'MBBS, MD (Paediatrics)',
    'Bejai Child Clinic',
    'General paediatrics and newborn care.',
    [('Child visit', 500, 15, c)],
    status: Verification.submitted,
  ).submittedAt = at(
    -1,
    11,
  );
  add(
    'q2',
    'Asha Kamat',
    'lactation',
    'Belagavi',
    'Camp',
    5,
    'Certified lactation counsellor',
    'Home visits',
    'Feeding support at home, in Marathi and Kannada.',
    [('Feeding support at home', 800, 60, h)],
    status: Verification.submitted,
    hours: allDay,
  ).submittedAt = at(
    -2,
    16,
  );

  // Shop. No formula, bottles, teats or infant food: promoting them to the
  // public is an offence under India's IMS Act, 1992.
  void prod(
    String id,
    String seller,
    String name,
    int price,
    Shelf shelf,
    String icon,
    String about,
    List<String> stages, [
    List<String> inside = const [],
  ]) => s.products.add(
    Product(
      id: id,
      sellerId: seller,
      name: name,
      price: price,
      shelf: shelf,
      icon: icon,
      about: about,
      stages: stages,
      inside: inside,
    ),
  );
  prod(
    'g1',
    'x2',
    'Maternity support belt',
    890,
    Shelf.mother,
    'belt',
    'Takes weight off the lower back and pelvis when you stand or walk. Adjustable from about 20 weeks.',
    ['pregnancy'],
  );
  prod(
    'g2',
    'x2',
    'Side-sleep pillow',
    1490,
    Shelf.mother,
    'moon',
    'A long C-shaped pillow for hips, back and bump. The cotton cover comes off for washing.',
    ['pregnancy', 'birth'],
  );
  prod(
    'g3',
    'x2',
    'Cotton nursing nightdress',
    749,
    Shelf.mother,
    'dress',
    'Opens at both sides for feeding. Soft enough for the days after stitches.',
    ['pregnancy', 'birth'],
  );
  prod(
    'g4',
    'x2',
    'Maternity pads, pack of 20',
    320,
    Shelf.mother,
    'package',
    'Extra long and soft, for the first weeks after birth.',
    ['pregnancy', 'birth'],
  );
  prod(
    'g5',
    'x2',
    'Washable breast pads, 8',
    280,
    Shelf.mother,
    'drop',
    'Bamboo cotton. They stay dry, and they last.',
    ['birth', 'newborn'],
  );
  prod(
    'g6',
    'x1',
    'Muslin squares, set of 6',
    450,
    Shelf.newborn,
    'towel',
    'For burping, shading and everything else. Softer with every wash.',
    ['pregnancy', 'newborn', 'childhood'],
  );
  prod(
    'g7',
    'x1',
    'Tie-front jhablas, set of 5',
    575,
    Shelf.newborn,
    'onesie',
    'Handloom cotton. Nothing to pull over the head.',
    ['pregnancy', 'newborn'],
  );
  prod(
    'g8',
    'x1',
    'Digital thermometer',
    260,
    Shelf.newborn,
    'thermometer',
    'Reads in 20 seconds with a soft tip. One for every home with a baby.',
    ['pregnancy', 'newborn', 'childhood'],
  );
  prod(
    'g9',
    'x1',
    'Hooded bath towel',
    420,
    Shelf.newborn,
    'bath',
    'Double-layer cotton that keeps the head warm.',
    ['newborn', 'childhood'],
  );
  prod(
    'g10',
    'x1',
    'Cloth nappies, set of 6',
    1350,
    Shelf.child,
    'leaf',
    'One size from 5 to 15 kg, with two inserts each.',
    ['newborn', 'childhood'],
  );
  prod(
    'g11',
    'x1',
    'Steel bowl and spoon',
    340,
    Shelf.child,
    'bowl',
    'Small, light and nearly unbreakable. For family food from six months.',
    ['childhood'],
  );
  prod(
    'g12',
    'x1',
    'First toothbrush, pair',
    160,
    Shelf.child,
    'tooth',
    'Extra-soft bristles. Start with the first tooth.',
    ['childhood'],
  );
  prod(
    'g13',
    'x1',
    'Kannada picture book',
    220,
    Shelf.child,
    'book',
    'Thick pages with animals, food and family. Made for pointing and naming.',
    ['childhood', 'development'],
  );
  prod(
    'g14',
    'x1',
    'Wooden stacking rings',
    480,
    Shelf.child,
    'puzzle',
    'Channapatna lacquerware, coloured with vegetable dyes. From 12 months.',
    ['childhood'],
  );
  prod(
    'k1',
    'x2',
    'Hospital bag',
    2290,
    Shelf.bundle,
    'bag',
    'Everything for two nights in hospital, packed. Order by week 34.',
    ['pregnancy'],
    [
      '2 nursing nightdresses',
      '20 maternity pads',
      '3 jhablas and caps',
      '4 muslin squares',
      'Hooded towel',
      'Folder for reports',
    ],
  );
  prod(
    'k2',
    'x1',
    'First month kit',
    1890,
    Shelf.bundle,
    'gift',
    'The things new parents run out for at night.',
    ['pregnancy', 'newborn'],
    [
      '5 jhablas',
      '6 muslin squares',
      'Digital thermometer',
      'Hooded towel',
      'Nail file',
      '6 cloth nappies',
    ],
  );
  prod(
    'k3',
    'x2',
    'Recovery kit',
    1190,
    Shelf.bundle,
    'gift',
    'For the first six weeks after birth.',
    ['birth', 'newborn'],
    [
      '20 maternity pads',
      '8 breast pads',
      'Peri wash bottle',
      'High-waist cotton underwear, 3',
    ],
  );

  // Two families to look around with.
  final kavya =
      Member(
          id: 'm1',
          name: 'Kavya',
          role: MemberRole.mother,
          dob: DateTime(1996, 3, 12),
          edd: addDays(today, 280 - (25 * 7 + 2)),
          blood: 'B+',
          allergies: 'Penicillin',
        )
        ..done.addAll({
          for (final e in {
            'p.visit1': 9,
            'p.bloods': 9,
            'p.td1': 12,
            'p.nt': 12,
            'p.iron': 14,
            'p.td2': 17,
            'p.anomaly': 19,
            'p.visit2': 20,
          }.entries)
            e.key: addDays(today, -(25 * 7 + 2) + e.value * 7 + 2),
        });
  final aarav = Member(
    id: 'm2',
    name: 'Aarav',
    role: MemberRole.child,
    dob: DateTime(today.year - 2, today.month - 3, 6),
    sex: Sex.boy,
    blood: 'O+',
  );
  for (final i in s.planFor(
    aarav,
    Family(id: '', name: '', phone: '', city: ''),
  )) {
    if (i.to.isBefore(addDays(today, -40)))
      aarav.done[i.id] = addDays(i.from, 2);
  }
  final kavyaFamily = Family(
    id: 'f1',
    name: 'Kavya Bellad',
    phone: '98450 00001',
    city: hub,
    address: '14, 3rd Cross, Vidyanagar, Hubballi 580031',
    members: [kavya, aarav],
    caregivers: [
      Caregiver('Rohan', 'Partner', '98450 00002', true),
      Caregiver('Savitri', 'Grandmother', '98450 00003', false),
    ],
    saved: {'d1'},
  );

  final meera = Member(
    id: 'm3',
    name: 'Meera',
    role: MemberRole.mother,
    dob: DateTime(1999, 8, 2),
    birthDate: addDays(today, -9),
    blood: 'A+',
  )..done['m.day3'] = addDays(today, -7);
  final diya =
      Member(
          id: 'm4',
          name: 'Diya',
          role: MemberRole.child,
          dob: addDays(today, -9),
          sex: Sex.girl,
          blood: 'A+',
        )
        ..done.addAll({
          'v.birth': addDays(today, -9),
          'n.day3': addDays(today, -6),
          'n.screen': addDays(today, -6),
        });
  final meeraFamily = Family(
    id: 'f2',
    name: 'Meera Hegde',
    phone: '98450 00004',
    city: 'Bengaluru',
    address: '7, Temple Street, Malleshwaram, Bengaluru 560003',
    members: [diya, meera],
  );
  s.families.addAll([kavyaFamily, meeraFamily]);
  final nishaFamily = Family(
    id: 'f3',
    name: 'Nisha Kamath',
    phone: '98450 00005',
    city: 'Mangaluru',
    members: [
      Member(
        id: 'm5',
        name: 'Nisha',
        role: MemberRole.mother,
        dob: DateTime(1998, 5, 19),
      ),
    ],
  );
  // Seven periods, 27 to 30 days apart, the last one 12 days ago.
  var first = addDays(today, -12);
  for (final (gapDays, bleed) in [
    (28, 5), (29, 4), (27, 5), (30, 5), (28, 4), (29, 5), (0, 5), //
  ]) {
    s.measures.add(Measure('m5', 'period', first, bleed.toDouble()));
    first = addDays(first, -gapDays);
  }
  s.measures.add(Measure('m5', 'cycle', addDays(today, -40), 28, 1));

  const others = [
    'Pooja Angadi',
    'Zoya Khan',
    'Deepa Prabhu',
    'Sneha Pai',
    'Lata Doddamani',
    'Priya Menon',
    'Roopa Gowda',
    'Anita Dsouza',
    'Bhavya Jain',
    'Geeta Kamble',
  ];
  for (var i = 0; i < others.length; i++) {
    final kid = [
      'Ishaan',
      'Zara',
      'Advik',
      'Kiara',
      'Samarth',
      'Niya',
      'Vihaan',
      'Ethan',
      'Myra',
      'Tejas',
    ][i];
    s.families.add(
      Family(
        id: 'z$i',
        name: others[i],
        phone: 'Hidden in sample',
        city: [hub, 'Bengaluru', 'Mysuru', 'Mangaluru', 'Belagavi'][i % 5],
        members: [
          Member(
            id: 'z${i}a',
            name: others[i].split(' ').first,
            role: MemberRole.mother,
            edd: i.isEven ? addDays(today, 40 + i * 17) : null,
          ),
          Member(
            id: 'z${i}b',
            name: kid,
            role: MemberRole.child,
            dob: addDays(today, -(90 + i * 130)),
            sex: i.isEven ? Sex.boy : Sex.girl,
          ),
        ],
      ),
    );
  }

  s.families.add(nishaFamily);

  // Eight weeks of history, generated the same way every time.
  final r = Random(11);
  final bookable = s.providers
      .where((p) => p.isLive && p.services.isNotEmpty)
      .toList();
  const words = [
    'Explained everything twice without hurrying.',
    'On time, and gentle with my son.',
    'Wait was a bit long but worth it.',
    'Answered all my mother-in-law’s questions too.',
    'Clear plan and no unnecessary tests.',
    'Came home on time and was very patient.',
    'I finally understood my report.',
    'Kind to a very nervous first-time mother.',
    'Good advice. Parking is difficult.',
  ];
  for (var i = 0; i < 150; i++) {
    final p = i < 60
        ? s.provider(['d1', 'd2', 'd3', 'l1'][i % 4])!
        : bookable[r.nextInt(bookable.length)];
    final f = s.families[2 + r.nextInt(others.length)];
    final sv = p.services[r.nextInt(min(3, p.services.length))];
    final child = const {
      'paediatrician',
      'neonatologist',
      'specialist',
      'development',
      'hearing',
    }.contains(p.specialty);
    final d = -1 - r.nextInt(55);
    final roll = r.nextInt(20);
    final st = roll == 0
        ? BookingStatus.missed
        : (roll < 3 ? BookingStatus.cancelled : BookingStatus.completed);
    final start = at(d, 10 + r.nextInt(3), 20 * r.nextInt(3));
    final b = Booking(
      id: 'h$i',
      familyId: f.id,
      memberId: f.members[child ? 1 : 0].id,
      providerId: p.id,
      lines: [Line(sv.name, sv.price, ref: sv.id)],
      start: start,
      minutes: sv.minutes,
      mode: sv.mode,
      createdAt: addDays(start, -2),
      status: st,
      paid: st == BookingStatus.completed,
      commissionPct: s.rateFor(p, sv.mode),
    );
    s.bookings.add(b);
    if (st == BookingStatus.completed && r.nextInt(5) < 2) {
      s.reviews.add(
        Review(
          id: 'w$i',
          providerId: p.id,
          bookingId: b.id,
          author: f.name.split(' ').first,
          stars: [5, 5, 4, 5, 4, 3][r.nextInt(6)],
          text: words[r.nextInt(words.length)],
          at: addDays(start, 1),
        ),
      );
    }
  }
  s.reviews.sort((a, b) => b.at.compareTo(a.at));

  // Two were asked to come back, and have not booked yet.
  for (final (who, days) in [('z5a', -4), ('z1a', 6)]) {
    final mine =
        s.bookings
            .where(
              (b) =>
                  b.providerId == 'd1' &&
                  b.memberId == who &&
                  b.status == BookingStatus.completed,
            )
            .toList()
          ..sort((a, b) => a.start.compareTo(b.start));
    mine.lastOrNull?.followUp = addDays(today, days);
  }

  // Today's list for the clinic, plus requests waiting.
  void bk(
    String id,
    String f,
    String m,
    String p,
    int sv,
    DateTime start,
    BookingStatus st, {
    String reason = '',
    String? plan,
    PayWith pay = PayWith.upi,
    String note = '',
  }) {
    final pr = s.provider(p)!, x = pr.services[sv];
    s.bookings.add(
      Booking(
        id: id,
        familyId: f,
        memberId: m,
        providerId: p,
        lines: [Line(x.name, x.price, ref: x.id)],
        start: start,
        minutes: x.minutes,
        mode: x.mode,
        createdAt: addDays(now, -2),
        status: st,
        pay: pay,
        paid: st == BookingStatus.completed || pay != PayWith.atVisit,
        reason: reason,
        planItem: plan,
        commissionPct: s.rateFor(pr, x.mode),
        visitNote: note,
        address: x.mode == Mode.home ? s.familyBy(f)!.address : '',
      ),
    );
  }

  // This morning's visits are finished only once their time has passed.
  for (final (id, f, h, note) in [
    ('t1', 'z0', 10, 'All well.'),
    ('t2', 'z2', 11, 'Blood pressure normal. Keep taking iron.'),
  ]) {
    final over = now.isAfter(at(0, h, 20));
    bk(
      id,
      f,
      '${f}a',
      'd1',
      0,
      at(0, h),
      over ? BookingStatus.completed : BookingStatus.confirmed,
      note: over ? note : '',
    );
  }
  bk(
    't3',
    'z4',
    'z4a',
    'd1',
    2,
    at(0, 17, 20),
    BookingStatus.confirmed,
    reason: 'Swollen feet in the evening',
  );
  bk(
    't4',
    'z6',
    'z6a',
    'd1',
    0,
    at(0, 18),
    BookingStatus.confirmed,
    pay: PayWith.atVisit,
  );
  bk(
    't5',
    'z8',
    'z8a',
    'd1',
    1,
    at(1, 11),
    BookingStatus.requested,
    reason: 'First pregnancy, 8 weeks',
  );
  bk(
    't6',
    'z1',
    'z1b',
    'd2',
    0,
    at(0, 17),
    BookingStatus.confirmed,
    reason: 'Cough for four days',
  );
  bk('t7', 'z3', 'z3b', 'd2', 1, at(0, 17, 40), BookingStatus.confirmed);
  bk(
    't8',
    'z5',
    'z5b',
    'd2',
    0,
    at(1, 10),
    BookingStatus.requested,
    reason: 'Not gaining weight',
  );
  bk('t9', 'z7', 'z7a', 'l1', 1, at(1, 7, 30), BookingStatus.requested);
  bk('t10', 'z0', 'z0a', 'l1', 2, at(1, 8), BookingStatus.confirmed);
  // Move the family's next visit off Sunday, when the clinic is closed.
  var ahead = 3;
  while (addDays(today, ahead).weekday == 7) {
    ahead++;
  }
  bk(
    'k1',
    'f1',
    'm1',
    'd1',
    0,
    at(ahead, 11, 20),
    BookingStatus.confirmed,
    plan: 'p.visit3',
    reason: 'Backache at night',
  );
  bk(
    'k2',
    'f1',
    'm1',
    'u1',
    1,
    at(-(25 * 7 + 2) + 19 * 7 + 2, 11),
    BookingStatus.completed,
    plan: 'p.anomaly',
    note:
        'Growth matches dates. Placenta at the back, well clear of the cervix. All structures seen.',
  );
  bk(
    'k3',
    'f1',
    'm2',
    'd2',
    1,
    at(-60, 10, 30),
    BookingStatus.completed,
    note: 'Growing well. Next visit is the yearly flu vaccine.',
  );
  bk(
    'k4',
    'f2',
    'm4',
    'd6',
    0,
    at(-6, 11),
    BookingStatus.completed,
    plan: 'n.day3',
    note:
        'Mild jaundice of the face only. Feeding well. Weigh again at two weeks.',
  );

  s.records.addAll([
    HealthRecord(
      id: 'r1',
      memberId: 'm1',
      type: RecordType.scan,
      title: 'Detailed scan',
      date: s.booking('k2')!.start,
      note: s.booking('k2')!.visitNote,
      from: 'Navanagar Ultrasound Centre',
    ),
    HealthRecord(
      id: 'r2',
      memberId: 'm1',
      type: RecordType.lab,
      title: 'First pregnancy panel',
      date: addDays(today, -(25 * 7 + 2) + 65),
      note:
          'Haemoglobin 11.2 g/dL. Blood group B positive. Thyroid and sugar in range.',
      from: 'Unkal Diagnostics',
    ),
    HealthRecord(
      id: 'r3',
      memberId: 'm2',
      type: RecordType.visit,
      title: 'Vaccination visit',
      date: at(-60, 10, 30),
      note: s.booking('k3')!.visitNote,
      from: 'Dr. Vivek Hiremath',
    ),
    HealthRecord(
      id: 'r5',
      memberId: 'm2',
      type: RecordType.hospital,
      title: 'Fever and cough',
      date: at(-20, 18),
      note:
          'Chest clear, a cold virus. Fluids and rest. Come back if breathing is fast.',
      from: 'Navanagar Children’s Clinic',
      kind: 'Illness',
      doctor: 'Dr. S. Patil',
      again: addDays(today, 5),
    ),
    HealthRecord(
      id: 'r4',
      memberId: 'm4',
      type: RecordType.visit,
      title: 'Newborn follow-up',
      date: at(-6, 11),
      note: s.booking('k4')!.visitNote,
      from: 'Dr. Shalini Rao',
    ),
  ]);
  final ad = aarav.dob!;
  for (final (mo, w, l) in [
    (0, 3.1, 49.5),
    (2, 5.3, 58.0),
    (4, 6.8, 63.5),
    (6, 7.7, 67.2),
    (9, 8.8, 71.8),
    (12, 9.5, 75.4),
    (18, 10.8, 82.0),
    (24, 12.0, 87.4),
  ]) {
    final d = DateTime(ad.year, ad.month + mo, ad.day);
    s.measures.addAll([
      Measure('m2', 'weight', d, w),
      Measure('m2', 'length', d, l),
    ]);
  }
  s.measures.addAll([
    Measure('m4', 'weight', diya.dob!, 2.9),
    Measure('m4', 'weight', at(-6, 11), 2.74),
    Measure('m4', 'weight', at(-1, 10), 2.88),
    Measure('m4', 'length', diya.dob!, 48.6),
    Measure('m4', 'head', diya.dob!, 33.8), //
    Measure('m1', 'mumWeight', at(-70, 9), 58.2),
    Measure('m1', 'mumWeight', at(-35, 9), 60.1),
    Measure('m1', 'mumWeight', at(-7, 9), 61.8), //
    Measure('m1', 'bp', at(-35, 9), 112, 72),
    Measure('m1', 'bp', at(-7, 9), 116, 74), //
  ]);
  s.reached.addAll({
    for (final id in [
      '2a',
      '2b',
      '2c',
      '4a',
      '4b',
      '4c',
      '4d',
      '6a',
      '6b',
      '6c',
      '6d',
      '9a',
      '9b',
      '9c',
      '9d',
      '12a',
      '12b',
      '12c',
      '12d',
      '18a',
      '18b',
      '18c',
      '18d',
      '24a',
      '24b',
    ])
      'm2/$id',
  });
  DateTime ago(int m) => now.subtract(Duration(minutes: m));
  Keep keep(
    String id,
    String f,
    String m,
    KeepKind k,
    String text,
    int daysAgo, {
    bool done = false,
    String who = '',
  }) => Keep(
    id,
    f,
    m,
    k,
    text,
    addDays(day(now), -daysAgo),
    done: done,
    who: who,
  );
  s.keeps.addAll([
    keep(
      'k1',
      'f1',
      'm1',
      KeepKind.ask,
      'Is it fine to travel by train at 30 weeks?',
      3,
    ),
    keep(
      'k2',
      'f1',
      'm1',
      KeepKind.ask,
      'My feet swell in the evening. Is that normal?',
      1,
    ),
    keep(
      'k3',
      'f1',
      'm1',
      KeepKind.task,
      'Pick up iron tablets',
      1,
      who: 'Rohan',
    ),
    keep('k4', 'f1', 'm1', KeepKind.task, 'Take Aarav to the park', 0),
    for (final (i, x, ago) in const [
      ('k51', 'Second birthday at Ajji’s house', 89),
      ('k52', 'First day in the sea', 190),
      ('k53', 'First tooth', 610),
      ('k54', 'First smile', 770),
    ])
      keep(i, 'f1', 'm2', KeepKind.moment, x, ago),
    keep('k5', 'f1', 'm2', KeepKind.moment, 'First steps', 380),
    keep('k6', 'f1', 'm2', KeepKind.moment, 'First word: amma', 420),
    for (final (i, t) in const [
      ('B1', 560),
      ('B2', 555),
      ('A1', 500),
      ('A2', 492),
      ('A3', 430),
      ('A4', 421),
      ('B3', 400),
      ('B4', 395),
      ('A7', 330),
      ('B7', 320),
    ].indexed)
      keep('kt$i', 'f1', 'm2', KeepKind.tooth, t.$1, t.$2),
    keep('k9', 'f1', 'm1', KeepKind.name, 'Diya', 6),
    keep('k10', 'f1', 'm1', KeepKind.name, 'Kiran', 6),
    keep('k11', 'f1', 'm1', KeepKind.name, 'Vihaan', 2),
    keep(
      'k12',
      'f1',
      'm1',
      KeepKind.letter,
      'Today I felt you move. Like a small fish turning over.',
      38,
    ),
    keep(
      'k13',
      'f1',
      'm1',
      KeepKind.letter,
      'Aarav says he will share his blocks with you.',
      5,
    ),
    for (final (i, t) in const [
      'Rice',
      'Ragi',
      'Moong dal',
      'Banana',
      'Curd',
      'Egg, well cooked',
      'Carrot',
    ].indexed)
      keep('kf$i', 'f1', 'm2', KeepKind.food, t, 560 - i * 9, who: 'liked'),
    keep('k7', 'f2', 'm4', KeepKind.moment, 'Came home', 9),
    keep('k8', 'f2', 'm3', KeepKind.task, 'Cook dinner on Friday', 0),
  ]);
  s.diary.addAll([
    // A settled second week: ten feeds, eight wet nappies, plenty of sleep.
    for (var i = 0; i < 11; i++) ...[
      DiaryEntry(
        'e$i',
        'm4',
        DiaryKind.feed,
        ago(95 + i * 142),
        ago(72 + i * 142 + i % 3 * 4),
        i.isEven ? 'Left' : 'Right',
      ),
      DiaryEntry(
        'e${i}s',
        'm4',
        DiaryKind.sleep,
        ago(208 + i * 142),
        ago(106 + i * 142),
        '',
      ),
      if (i % 5 != 4)
        DiaryEntry(
          'e${i}n',
          'm4',
          DiaryKind.nappy,
          ago(66 + i * 142),
          null,
          i % 3 == 1 ? 'Both' : 'Wet',
        ),
    ],
  ]);
  s.reminders.addAll([
    Reminder('q1', 'f1', 'm1', 'Iron tablet, with lemon water', 21 * 60),
    Reminder(
      'q2',
      'f1',
      'm1',
      'Calcium, after breakfast',
      9 * 60,
      taken: {dayKey(today)},
    ),
    Reminder('q3', 'f2', 'm4', 'Vitamin D drops', 10 * 60),
  ]);
  s.messages.addAll([
    Message(
      'f1',
      'd1',
      true,
      'My back hurts at night. Is that normal at this stage?',
      at(-2, 20, 10),
      read: true,
    ),
    Message(
      'f1',
      'd1',
      false,
      'Very common. Try a pillow between your knees and we will check at your visit. Come in sooner if you have fever or tightening.',
      at(-2, 21, 5),
    ),
    Message(
      'z4',
      'd1',
      true,
      'Can I travel to Dharwad this weekend?',
      at(-1, 19),
      read: false,
    ),
  ]);
  s.grants.add(Grant('f1', 'm1', 'd1', addDays(today, 24)));
  s.referrals.add(
    Referral(
      'x1',
      'f1',
      'm1',
      'd1',
      'a3',
      'Backache at night. A few sessions should help.',
      at(-2, 21, 8),
    ),
  );
  s.alerts.addAll([
    Alert(
      'f:f1',
      'You have a referral',
      'Dr. Ananya Kulkarni suggests Rahul Nayak.',
      '/f/provider/a3',
      at(-2, 21, 8),
    ),
    Alert(
      'f:f1',
      'Booking confirmed',
      'Dr. Ananya Kulkarni will see Kavya.',
      '/f/booking/k1',
      at(-4, 17, 40),
      read: true,
    ),
    Alert(
      'f:f1',
      'Payment received',
      'Dr. Ananya Kulkarni has your payment for Pregnancy visit.',
      '/f/booking/k1',
      at(-4, 17, 42),
      read: true,
    ),
    Alert(
      'p:d1',
      'New request',
      'First visit for Bhavya',
      '/p/booking/t5',
      at(-1, 18),
    ),
    Alert(
      'p:d1',
      'New review',
      '5 out of 5',
      '/p/reviews',
      at(-3, 20, 15),
      read: true,
    ),
    Alert('ops', 'Ready to verify', 'Dr. Kiran Bhat', '/o/verify', at(-1, 11)),
  ]);

  for (final (i, seller, items, st) in [
    (0, 'x1', ['g6', 'g8'], OrderStatus.delivered),
    (1, 'x1', ['k2'], OrderStatus.delivered),
    (2, 'x2', ['k1'], OrderStatus.delivered),
    (3, 'x1', ['g10', 'g9'], OrderStatus.delivered),
    (4, 'x2', ['g2'], OrderStatus.shipped),
    (5, 'x1', ['g7', 'g6'], OrderStatus.placed),
    (6, 'x1', ['g13', 'g14'], OrderStatus.packed),
    (7, 'x2', ['k3'], OrderStatus.placed),
    (8, 'x1', ['g11', 'g12'], OrderStatus.delivered),
  ]) {
    final lines = [
      for (final g in items)
        Line(s.product(g)!.name, s.product(g)!.price, ref: g),
    ];
    final goods = lines.fold(0, (a, l) => a + l.total);
    s.orders.add(
      Order(
        id: 'y$i',
        familyId: i == 8 ? 'f1' : 'z$i',
        sellerId: seller,
        lines: lines,
        address: i == 8 ? kavyaFamily.address : 'Address hidden in sample',
        createdAt: at(st == OrderStatus.delivered ? -8 - i * 5 : -1, 15),
        commissionPct: s.rates['shop']!,
        status: st,
        delivery: goods >= Store.freeDeliveryFrom ? 0 : Store.deliveryFee,
      ),
    );
  }
  s.tickets.add(
    Ticket(
      'i1',
      'f:z3',
      'Sneha Pai',
      'The collector came an hour late. Can I choose a tighter time?',
      at(-1, 9),
    ),
  );
  _seedTeam(s);
}

/// Made-up colleagues and their work, so the whole team side can be tried.
void _seedTeam(Store s) {
  DateTime at(int d, [int h = 10]) {
    final x = addDays(day(s.now), d);
    return DateTime(x.year, x.month, x.day, h);
  }

  Staff person(
    String id,
    String name,
    TeamRole role,
    Set<String> squads, [
    int since = -200,
  ]) => Staff(
    id: id,
    name: name,
    email: '${name.split(' ').first.toLowerCase()}@bridgr.example',
    role: role,
    squads: squads,
    since: at(since),
  );
  s.staff.addAll([
    person('s1', 'Meghana Joshi', TeamRole.owner, {}, -300),
    person('s2', 'Imran Sheikh', TeamRole.onboarding, {'u1'}),
    person('s3', 'Divya Nair', TeamRole.desk, {'u2'}),
    person('s4', 'Rakesh Gowda', TeamRole.payments, {'u3'}, -150),
    person('s5', 'Fathima Banu', TeamRole.support, {'u4'}, -120),
    person('s6', 'Tenzin Dolma', TeamRole.safety, {'u5'}, -90),
    person('s7', 'Arjun Menon', TeamRole.viewer, {}, -30),
  ]);
  s.staffId = 's1';
  s.squads.addAll([
    Squad(
      'u1',
      'Onboarding, Karnataka',
      about: 'Finds, invites and checks doctors, labs and sellers.',
      lead: 's2',
      area: Area.onboard,
    ),
    Squad(
      'u2',
      'Appointments desk',
      about: 'Steps in when a request waits or a visit has to move.',
      lead: 's3',
      area: Area.bookings,
    ),
    Squad(
      'u3',
      'Payments',
      about: 'Refunds and monthly bills.',
      lead: 's4',
      area: Area.money,
    ),
    Squad(
      'u4',
      'Family support',
      about: 'Answers within one working day.',
      lead: 's5',
      area: Area.support,
    ),
    Squad(
      'u5',
      'Trust and safety',
      about: 'Reports, reviews and accounts on hold.',
      lead: 's6',
      area: Area.safety,
    ),
  ]);
  for (final (i, name, spec, city, stage, from, next) in [
    (
      1,
      'Dr. Leela Hegde',
      'obgyn',
      'Udupi',
      LeadStage.talking,
      'Met at a KSOGA meeting',
      1,
    ),
    (
      2,
      'Sunrise Diagnostics',
      'lab',
      'Mysuru',
      LeadStage.invited,
      'Families asked for it',
      3,
    ),
    (
      3,
      'Joel D’Souza',
      'physio',
      'Mangaluru',
      LeadStage.found,
      'Suggested by Rahul Nayak',
      0,
    ),
    (
      4,
      'Little Steps Clinic',
      'clinic',
      'Belagavi',
      LeadStage.found,
      'Search',
      4,
    ),
    (
      5,
      'Dr. Nikhil Shetty',
      'paediatrician',
      'Mysuru',
      LeadStage.no,
      'Phone call',
      60,
    ),
  ]) {
    s.leads.add(
      Lead(
        id: 'n$i',
        name: name,
        specialty: spec,
        city: city,
        state: stateOf(city),
        at: at(-4 - i, 11),
        from: from,
        stage: stage,
        next: at(next),
      ),
    );
  }

  // One refund on its way, and one a family has asked for.
  final gone = s.bookings
      .where((b) => b.status == BookingStatus.cancelled && b.providerId == 'd2')
      .firstOrNull;
  if (gone != null) {
    gone
      ..pay = PayWith.atVisit
      ..paid = true
      ..owed = true;
  }
  final asked = s.bookings
      .where((b) => b.status == BookingStatus.completed && b.id.startsWith('h'))
      .reduce((a, b) => a.start.isAfter(b.start) ? a : b);
  s.reports.addAll([
    Report(
      id: 'g1',
      area: Area.money,
      from: 'f:${asked.familyId}',
      fromName: s.familyBy(asked.familyId)?.name ?? 'A family',
      about: 'b:${asked.id}',
      aboutName: asked.what,
      why: 'The visit was much shorter than booked',
      text: 'We were seen for five minutes. I would like part of it back.',
      at: at(-1, 17),
    ),
    Report(
      id: 'g2',
      area: Area.safety,
      from: 'f:z5',
      fromName: s.familyBy('z5')?.name ?? 'A family',
      about: 'p:x2',
      aboutName: 'Mother’s Shelf',
      why: 'The listing says something untrue',
      text: 'It promises to cure back pain.',
      at: at(-2, 10),
    ),
  ]);

  final now = s.now, last = DateTime(now.year, now.month - 1);
  for (final (i, b) in s.billsToMake(last).indexed) {
    s.bills.add(
      b
        ..state = const [
          BillState.paid,
          BillState.due,
          BillState.said,
          BillState.paid,
        ][b.owes < 0 && i % 4 == 2 ? 1 : i % 4]
        ..ref = i % 4 == 1 || (b.owes < 0 && i % 4 == 2)
            ? ''
            : 'UPI 50${731 + i * 17}'
        ..paidOn = i % 4 == 0 || i % 4 == 3 ? at(-2) : null,
    );
  }

  Case piece(
    Area a,
    String ref,
    String title,
    String route,
    String who,
    int due,
  ) => Case(
    id: Desk.caseId(a, ref),
    area: a,
    title: title,
    route: route,
    at: at(-2, 10),
    who: who,
    squad: s.squads.firstWhere((x) => x.area == a).id,
    due: at(due),
  );
  s.cases.addAll([
    piece(Area.onboard, 'q1', 'Check Dr. Kiran Bhat', '/o/provider/q1', 's2', 1)
      ..notes = [
        CaseNote(
          'Imran Sheikh',
          'Called the clinic. They will send a clearer photo of the certificate.',
          at(-1, 15),
        ),
      ],
    piece(Area.money, 'g1', 'Refund: ${asked.what}', '/o/report/g1', 's4', 0)
      ..urgent = true,
    piece(Area.safety, 'g2', 'Report: Mother’s Shelf', '/o/report/g2', 's6', 2),
    piece(
      Area.support,
      'i1',
      'Sneha Pai: collection time',
      '/o/ticket/i1',
      's5',
      0,
    ),
    Case(
      id: 'task_1',
      area: Area.onboard,
      title: 'Find a scan centre in Belagavi',
      route: '/o/task/task_1',
      at: at(-5, 10),
      who: 's1',
      squad: 'u1',
      due: at(3),
    ),
    Case(
      id: 'task_2',
      area: Area.notices,
      title: 'Write a notice about the holiday hours',
      route: '/o/task/task_2',
      at: at(-1, 10),
      who: 's1',
      due: at(-1),
    ),
  ]);
  for (final (i, by, a, what, route, d, h) in [
    (
      1,
      's2',
      Area.onboard,
      'Asked Asha Kamat for changes',
      '/o/provider/q2',
      -4,
      12,
    ),
    (2, 's4', Area.money, 'Made ${s.bills.length} bills', '/o/money', -3, 10),
    (3, 's3', Area.bookings, 'Moved Child visit', '/o/bookings', -1, 9),
    (4, 's6', Area.safety, 'Hid a review', '/o/safety', -1, 14),
    (5, 's2', Area.onboard, 'Dr. Leela Hegde: Talking', '/o/lead/n1', -1, 16),
  ]) {
    s.log.insert(
      0,
      LogLine(
        'l$i',
        by,
        s.staff.firstWhere((x) => x.id == by).name,
        a,
        what,
        at(d, h),
        route,
      ),
    );
  }

  seedMore(s);
}
