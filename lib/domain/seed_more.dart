import 'content.dart';
import 'models.dart';
import 'store.dart';

/// How many made-up entries every kind of service has in the sample city.
const samplesEach = 10;

const _city = 'Hubballi–Dharwad';
const _areas = [
  'Vidyanagar',
  'Keshwapur',
  'Gokul Road',
  'Unkal',
  'Navanagar',
  'Deshpande Nagar',
  'Saptapur',
  'Malmaddi',
  'Kalyan Nagar',
  'Hosur',
];

/// Invented people. Any likeness to someone real is chance, and every one is
/// marked as a sample on screen.
const _women = [
  'Sneha Kulkarni', 'Pooja Hegde', 'Roopa Angadi', 'Deepa Joshi', //
  'Savita Hiremath', 'Nazneen Shaikh', 'Vidya Patil', 'Jyoti Bellad',
  'Anita D’Souza', 'Kavitha Reddy', 'Megha Desai', 'Shruti Naik',
  'Ayesha Mulla', 'Bharati Kittur', 'Lata Pujar', 'Divya Shetti',
  'Renuka Gouda', 'Smita Kamat', 'Sunita Rathod', 'Priya Menon',
];
const _men = [
  'Anil Deshmukh', 'Suresh Pattar', 'Rohan Kamat', 'Irfan Bagwan', //
  'Mahesh Angadi', 'Naveen Hosmani', 'Joseph Pinto', 'Girish Kulkarni',
  'Santosh Bhandari', 'Vinay Shetti', 'Ashok Kittur', 'Praveen Rao',
  'Harish Pujar', 'Manjunath Gouda', 'Sameer Nadaf', 'Kiran Meti',
];

typedef _Sv = (String, int, int, Mode);

/// One kind of work: how it is described, and who does it.
class _Kind {
  const _Kind(
    this.spec,
    this.quals,
    this.abouts,
    this.services, {
    this.names,
    this.women = true,
    this.men = true,
    this.doctor = false,
    this.kind = ProviderKind.person,
  });
  final String spec;
  final List<String> quals, abouts;
  final List<_Sv> services;

  /// Names of places, for a centre rather than a person.
  final List<String>? names;
  final bool women, men, doctor;
  final ProviderKind kind;
}

const _c = Mode.clinic, _h = Mode.home, _v = Mode.video;

const _kinds = <_Kind>[
  _Kind(
    'obgyn',
    ['MBBS, MS (Obstetrics & Gynaecology)', 'MBBS, DGO', 'MBBS, DNB (OBG)'],
    [
      'Pregnancy care, from the first visit to the check after birth.',
      'Periods, PCOS and planning a baby.',
      'High blood pressure and diabetes in pregnancy.',
      'Women’s health at every age, with time for questions.',
    ],
    [
      ('Pregnancy visit', 600, 20, _c),
      ('Women’s health visit', 600, 20, _c),
      ('Video follow-up', 400, 15, _v),
    ],
    doctor: true,
  ),
  _Kind(
    'fertility',
    [
      'MBBS, MS (OBG), Fellowship in Reproductive Medicine',
      'MBBS, MD (OBG), DM (Reproductive Medicine)',
      'MBBS, MS (Urology), Fellowship in Andrology',
    ],
    [
      'Sees both partners together. Tests first, and only those you need.',
      'PCOS, tablets, IUI and IVF, with prices told at the start.',
      'Low sperm counts, and care for men.',
    ],
    [
      ('First visit for a couple', 1000, 40, _c),
      ('Fertility follow-up', 700, 20, _c),
      ('Video consultation', 600, 20, _v),
    ],
    doctor: true,
  ),
  _Kind(
    'paediatrician',
    ['MBBS, MD (Paediatrics)', 'MBBS, DCH', 'MBBS, DNB (Paediatrics)'],
    [
      'Everyday illness, growth and vaccines.',
      'Newborn checks, feeding and vaccines.',
      'Asthma, allergies and coughs that come back.',
      'Growth, food and school-age health.',
    ],
    [
      ('Child visit', 500, 15, _c),
      ('Vaccination visit', 300, 15, _c),
      ('Video consultation', 400, 15, _v),
    ],
    doctor: true,
  ),
  _Kind(
    'neonatologist',
    ['MBBS, MD, DM (Neonatology)', 'MBBS, MD, Fellowship in Neonatology'],
    [
      'Follow-up for babies who were born early.',
      'Weight gain, breathing and feeding after intensive care.',
    ],
    [('Newborn follow-up', 900, 30, _c), ('Video follow-up', 600, 20, _v)],
    doctor: true,
  ),
  _Kind(
    'specialist',
    [
      'MBBS, MD, DM (Paediatric Cardiology)',
      'MBBS, MD, DM (Paediatric Neurology)',
      'MBBS, MD, Fellowship in Paediatric Nephrology',
      'MBBS, MS, MCh (Paediatric Surgery)',
      'MBBS, MD, Fellowship in Paediatric Endocrinology',
    ],
    [
      'Heart murmurs, and heart conditions present from birth.',
      'Fits, headaches and delayed milestones.',
      'Kidney trouble and urine infections that come back.',
      'Hernias and other operations in children.',
      'Diabetes, thyroid and growth.',
    ],
    [('Specialist visit', 1000, 30, _c), ('Video consultation', 800, 20, _v)],
    doctor: true,
  ),
  _Kind(
    'lactation',
    ['Certified lactation counsellor', 'BSc (Nursing), lactation counsellor'],
    [
      'Latching, sore nipples and low milk worries.',
      'Feeding twins, and babies born early.',
      'Going back to work and still breastfeeding.',
    ],
    [('Feeding support at home', 800, 60, _h), ('Video session', 500, 30, _v)],
    men: false,
  ),
  _Kind(
    'nutrition',
    ['MSc (Food & Nutrition), RD', 'MSc (Clinical Nutrition)'],
    [
      'Pregnancy meals with low iron or high sugar.',
      'Starting solids with food cooked at home.',
      'Weight, PCOS and eating well on a budget.',
    ],
    [('Diet plan', 600, 40, _c), ('Video session', 450, 30, _v)],
  ),
  _Kind(
    'physio',
    ['MPT (Women’s Health)', 'BPT', 'MPT (Paediatrics)'],
    [
      'Back and pelvic pain in pregnancy and after.',
      'Pelvic floor exercises after birth.',
      'Children with weak or stiff muscles.',
    ],
    [('Physiotherapy session', 500, 40, _c), ('Session at home', 800, 45, _h)],
  ),
  _Kind(
    'nurse',
    ['BSc (Nursing)', 'GNM, registered midwife', 'ANM, registered midwife'],
    [
      'Mother and baby checks in the first six weeks.',
      'Bathing, cord care and settling a newborn.',
      'Stitches, dressings and blood pressure at home.',
    ],
    [
      ('Home visit after birth', 600, 60, _h),
      ('Newborn care day', 1600, 480, _h),
    ],
    men: false,
  ),
  _Kind(
    'development',
    ['MASLP', 'BOT', 'MOT (Paediatrics)', 'BASLP'],
    [
      'Late talking and unclear speech.',
      'Play, handwriting and sitting still in class.',
      'Autism support, with parents in the room.',
    ],
    [
      ('First assessment', 900, 45, _c),
      ('Therapy session', 600, 40, _c),
      ('Parent coaching', 500, 30, _v),
    ],
  ),
  _Kind(
    'counsellor',
    ['MPhil (Clinical Psychology)', 'MSc (Psychology), counsellor'],
    [
      'Low mood and worry in pregnancy and after birth.',
      'Couples, families and life with a new baby.',
      'Children and teenagers: worry, school and sleep.',
    ],
    [('First conversation', 900, 50, _v), ('Session in person', 900, 50, _c)],
  ),
  _Kind(
    'nanny',
    ['Childcare course, first aid', 'Newborn care course, first aid'],
    [
      'Newborns and toddlers. Bathing, meals and naps.',
      'After-school care, homework and play.',
      'Twins, and babies under one.',
    ],
    [
      ('Trial visit', 300, 120, _h),
      ('Half day', 550, 240, _h),
      ('Full day', 950, 480, _h),
    ],
    men: false,
  ),
  _Kind(
    'manny',
    ['Childcare course, first aid', 'Teacher training, first aid'],
    [
      'School pick-up, homework and outdoor play.',
      'Boys and girls from 3 years. Cricket, drawing and stories.',
      'Evening care, dinner and bedtime.',
    ],
    [
      ('Trial visit', 300, 120, _h),
      ('After school', 450, 180, _h),
      ('Full day', 950, 480, _h),
    ],
    women: false,
  ),
  _Kind(
    'lab',
    ['Diagnostic laboratory'],
    [
      'Blood and urine tests, collected at home from 7 am.',
      'Pregnancy, thyroid and sugar tests. Reports on your phone.',
    ],
    [
      ('Pregnancy blood tests', 1200, 15, _h),
      ('Thyroid test (TSH)', 280, 10, _h),
      ('Blood count (CBC)', 260, 10, _h),
      ('Urine test', 150, 10, _h),
      ('Semen test', 500, 20, _c),
      ('Ovulation blood test (progesterone)', 450, 10, _h),
      ('Egg count test (AMH)', 1500, 10, _h),
    ],
    names: [
      'Sunrise Path Lab',
      'Nrupatunga Diagnostics',
      'Lotus Labs',
      'Chalukya Diagnostics',
      'Neem Tree Labs',
      'City Care Path Lab',
      'Malaprabha Diagnostics',
      'Blue Drop Labs',
      'Vaidya Diagnostics',
    ],
    kind: ProviderKind.lab,
  ),
  _Kind(
    'scan',
    ['Registered ultrasound centre'],
    [
      'Dating, NT, anomaly and growth scans.',
      'Pregnancy and pelvic scans, with a woman doctor.',
    ],
    [
      ('Dating scan', 900, 20, _c),
      ('Anomaly scan', 2200, 40, _c),
      ('Growth scan', 1200, 20, _c),
      ('Womb and ovary scan', 900, 20, _c),
      ('Tube test (HSG)', 2800, 40, _c),
    ],
    names: [
      'Nandini Ultrasound Centre',
      'Clear View Scans',
      'Saptapur Imaging',
      'Mother’s Window Scans',
      'Kalyan Ultrasound',
      'Lakeside Imaging',
      'Aarambha Scan Centre',
      'Gokul Fetal Scans',
      'Hosur Ultrasound Centre',
    ],
  ),
  _Kind(
    'hearing',
    ['BASLP', 'MSc (Audiology)'],
    [
      'Newborn hearing screening, and checks for school children.',
      'Hearing tests, hearing aids and follow-up.',
    ],
    [
      ('Newborn hearing test', 500, 20, _c),
      ('Child hearing test', 700, 30, _c),
    ],
  ),
  _Kind(
    'clinic',
    ['Clinic'],
    [
      'Doctors for women and children under one roof.',
      'Pregnancy care, child care and vaccines.',
    ],
    [],
    names: [
      'Little Banyan Clinic',
      'Two Hearts Mother & Child Clinic',
      'Marigold Family Clinic',
      'Jasmine Women’s Clinic',
      'Sparrow Children’s Clinic',
      'Unkal Lake Clinic',
      'Peepal Tree Clinic',
      'First Steps Clinic',
      'Sampige Mother & Child Clinic',
    ],
    kind: ProviderKind.clinic,
  ),
  _Kind(
    'shop',
    ['Mother and baby shop'],
    [
      'Cotton clothes and everyday needs, delivered in the city.',
      'Small things for the first year, checked before they leave the shop.',
    ],
    [],
    names: [
      'Tiny Mango Store',
      'Cotton Cradle',
      'Amma & Me',
      'Little Lantern',
      'Bubble & Bean',
      'Malli Mother Care',
      'Paper Boat Baby Shop',
      'Soft Steps',
      'Nest & Nap',
    ],
    kind: ProviderKind.shop,
  ),
];

/// No formula, bottles, teats, dummies or infant food, as in the main shop.
const _goods = <(String, int, Shelf, String, String, List<String>)>[
  (
    'Cotton vests, set of 6',
    480,
    Shelf.newborn,
    'onesie',
    'Soft and sleeveless, for hot days and under winter clothes.',
    ['pregnancy', 'newborn'],
  ),
  (
    'Mosquito net for a cot',
    390,
    Shelf.newborn,
    'moon',
    'Fine mesh that folds flat. Tuck it in tightly on every side.',
    ['newborn', 'childhood'],
  ),
  (
    'Caps, mittens and socks',
    260,
    Shelf.newborn,
    'gift',
    'Three of each, in plain cotton.',
    ['pregnancy', 'newborn'],
  ),
  (
    'Baby bath tub',
    690,
    Shelf.newborn,
    'bath',
    'A sloping back and a plug at the bottom. Stay beside your baby all the time.',
    ['newborn'],
  ),
  (
    'Fitted cot sheets, 2',
    520,
    Shelf.newborn,
    'towel',
    'Tight at the corners, so nothing comes loose.',
    ['pregnancy', 'newborn'],
  ),
  (
    'Nursing bra, set of 2',
    760,
    Shelf.mother,
    'dress',
    'Opens with one hand. No wires.',
    ['pregnancy', 'birth', 'newborn'],
  ),
  (
    'Cotton maternity kurta',
    890,
    Shelf.mother,
    'dress',
    'Grows with the bump, and opens for feeding later.',
    ['pregnancy', 'birth'],
  ),
  (
    'Warm water bag',
    340,
    Shelf.mother,
    'drop',
    'For cramps and a sore back. Always wrap it in its cloth cover.',
    ['women', 'pregnancy', 'birth'],
  ),
  (
    'Cloth period pads, 5',
    450,
    Shelf.mother,
    'package',
    'Washable for years. Dry them in full sun.',
    ['women'],
  ),
  (
    'Potty seat',
    420,
    Shelf.child,
    'puzzle',
    'Low and steady, with a bowl that lifts out.',
    ['childhood'],
  ),
  (
    'Steel water tumbler, small',
    190,
    Shelf.child,
    'bowl',
    'An open cup sized for small hands.',
    ['childhood'],
  ),
  (
    'Wooden blocks, 30',
    640,
    Shelf.child,
    'puzzle',
    'Smooth edges and plant colours. For building, sorting and counting.',
    ['childhood', 'development'],
  ),
  (
    'Hindi picture book',
    180,
    Shelf.child,
    'book',
    'Thick pages with everyday things to point at.',
    ['childhood', 'development'],
  ),
  (
    'Sun hat',
    230,
    Shelf.child,
    'leaf',
    'A wide brim and a soft strap.',
    ['childhood'],
  ),
  (
    'Growth wall chart',
    250,
    Shelf.child,
    'book',
    'Mark the height twice a year. A little tape measure is inside.',
    ['childhood', 'development'],
  ),
  (
    'Soft toothbrushes, 4',
    240,
    Shelf.child,
    'tooth',
    'Small heads for small mouths.',
    ['childhood'],
  ),
  (
    'Play mat, washable',
    1150,
    Shelf.child,
    'puzzle',
    'Firm and flat, for tummy time and crawling.',
    ['newborn', 'childhood'],
  ),
  (
    'Cord-care cotton cloths, 12',
    170,
    Shelf.newborn,
    'towel',
    'Plain soft cloths to keep the cord clean and dry.',
    ['newborn'],
  ),
];

const _words = [
  'Listened first, and explained in simple words.',
  'We did not wait long, and nobody rushed us.',
  'Kind to my mother-in-law’s many questions.',
  'Clear about the price before we came.',
  'Gentle with a crying baby. We will go back.',
  'Good, though the street is hard to find.',
];

/// Fills the sample city, so every search has something to choose from.
void seedMore(Store s) {
  var women = 0, men = 0, words = 0, goods = 0;
  for (final (k, x) in _kinds.indexed) {
    final had = s.providers
        .where((p) => p.isLive && p.specialty == x.spec && p.city == _city)
        .length;
    for (var i = 0; i < samplesEach - had; i++) {
      final woman = x.women && (!x.men || i.isEven);
      final person = woman
          ? _women[women++ % _women.length]
          : _men[men++ % _men.length];
      if (x.names != null) woman ? women-- : men--;
      final name = x.names?[i] ?? '${x.doctor ? 'Dr. ' : ''}$person';
      final area = _areas[(i + k) % _areas.length];
      final open = x.kind == ProviderKind.lab
          ? const [450, 720]
          : x.names == null &&
                const {'nurse', 'nanny', 'manny'}.contains(x.spec)
          ? const [510, 1200]
          : const [630, 810, 1050, 1200];
      final id = 'z${woman ? 'w' : 'm'}${x.spec}$i';
      // A little dearer or cheaper, in tens.
      int price(int p) =>
          ((p * (90 + (i * 7 + k * 3) % 30)) / 1000).round() * 10;
      s.providers.add(
        Provider(
          id: id,
          name: name,
          kind: x.kind,
          specialty: x.spec,
          city: _city,
          area: area,
          years: 3 + (i * 5 + k * 2) % 22,
          qualification: x.quals[i % x.quals.length],
          registration: 'Sample',
          place: x.names != null
              ? area
              : x.services.every((v) => v.$4 == _h)
              ? 'Home visits'
              : '$area ${needOf(x.spec).group == 'Doctors' ? 'clinic' : 'centre'}',
          about: x.abouts[i % x.abouts.length],
          status: Verification.live,
          sample: true,
          languages: [
            'Kannada',
            i.isEven ? 'English' : 'Hindi',
            if (i % 3 == 0) 'Marathi',
          ],
          services: [
            for (final (n, v) in x.services.indexed)
              Service(
                id: '${id}s$n',
                name: v.$1,
                price: price(v.$2),
                minutes: v.$3,
                mode: v.$4,
              ),
          ],
          hours: {
            for (var d = 1; d <= 6; d++)
              if (d != 1 + (i + k) % 6) d: [...open],
          },
        ),
      );
      for (var r = 0; r < 1 + i % 3; r++) {
        s.reviews.add(
          Review(
            id: '${id}r$r',
            providerId: id,
            bookingId: '',
            author: _women[(i * 3 + r + k) % _women.length].split(' ').first,
            stars: [5, 4, 5, 5, 4][(i + r + k) % 5],
            text: _words[words++ % _words.length],
            at: s.now.subtract(Duration(days: 9 + i * 5 + r * 11)),
          ),
        );
      }
      if (x.kind == ProviderKind.shop) {
        for (var g = 0; g < 2; g++) {
          final (name, cost, shelf, icon, about, stages) =
              _goods[goods++ % _goods.length];
          s.products.add(
            Product(
              id: '${id}g$g',
              sellerId: id,
              name: name,
              price: cost,
              shelf: shelf,
              icon: icon,
              about: about,
              stages: stages,
            ),
          );
        }
      }
    }
  }
}
