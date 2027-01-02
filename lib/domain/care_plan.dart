import 'models.dart';
import 'pregnancy.dart';

/// The five spans in the Bridgr journey.
enum Stage { pregnancy, birth, newborn, childhood, development }

extension StageText on Stage {
  String get label => switch (this) {
    Stage.pregnancy => 'Pregnancy',
    Stage.birth => 'Birth & recovery',
    Stage.newborn => 'Newborn',
    Stage.childhood => 'Childhood',
    Stage.development => 'Growing up',
  };
  String get spanOf => switch (this) {
    Stage.pregnancy => 'Until the birth',
    Stage.birth => 'First 6 weeks for mother',
    Stage.newborn => 'First 28 days',
    Stage.childhood => '1 month to 5 years',
    Stage.development => '5 to 18 years',
  };
}

enum PlanKind { visit, scan, test, vaccine, check, prepare }

extension PlanKindText on PlanKind {
  String get label => switch (this) {
    PlanKind.visit => 'Visit',
    PlanKind.scan => 'Scan',
    PlanKind.test => 'Test',
    PlanKind.vaccine => 'Vaccine',
    PlanKind.check => 'Check',
    PlanKind.prepare => 'Get ready',
  };
}

enum PlanState { done, skipped, overdue, now, later }

class PlanItem {
  PlanItem({
    required this.id,
    required this.memberId,
    required this.title,
    required this.why,
    required this.kind,
    required this.from,
    required this.to,
    required this.stage,
    required this.source,
    this.need,
    this.doneOn,
    this.skippedOn,
  });
  final String id, memberId, title, why, source;
  final PlanKind kind;
  final DateTime from, to;
  final Stage stage;

  /// The kind of care to search for when booking this.
  final String? need;
  final DateTime? doneOn, skippedOn;

  /// Neither done nor skipped.
  bool get isOpen => doneOn == null && skippedOn == null;

  /// Printed on a vaccine card. Vitamin A is on it, but is not a vaccine.
  bool get onCard => kind == PlanKind.vaccine || id.startsWith('c.vita');

  PlanState stateAt(DateTime now) {
    if (doneOn != null) return PlanState.done;
    if (skippedOn != null) return PlanState.skipped;
    final t = day(now);
    if (t.isAfter(to)) return PlanState.overdue;
    if (!t.isBefore(from)) return PlanState.now;
    return PlanState.later;
  }
}

class _T {
  const _T(
    this.id,
    this.title,
    this.why,
    this.kind,
    this.from,
    this.to, [
    this.need,
    this.source = '',
  ]);
  const _T.v(this.id, this.title, this.why, this.from, this.to, this.source)
    : kind = PlanKind.vaccine,
      need = 'vaccine';
  final String id, title, why, source;
  final PlanKind kind;
  final num from, to;
  final String? need;
}

const _who = 'WHO antenatal care, 2016';
const _govt = 'MoHFW, Government of India';
const _iap = 'IAP immunisation schedule, 2025';
const _nis = 'National Immunisation Schedule';

/// from / to are completed weeks of pregnancy.
const _pregnancy = <_T>[
  _T(
    'p.visit1',
    'First visit',
    'Confirms your dates, checks your health and sets the plan for the whole pregnancy.',
    PlanKind.visit,
    5,
    12,
    'obgyn',
    _who,
  ),
  _T(
    'p.bloods',
    'First blood and urine tests',
    'Blood group, haemoglobin, sugar, thyroid, and infections that can be treated before they reach the baby.',
    PlanKind.test,
    5,
    12,
    'lab',
    _govt,
  ),
  _T(
    'p.nt',
    'Early scan',
    'Confirms the due date and checks early development. It only works from week 11 to the end of week 13.',
    PlanKind.scan,
    11,
    13,
    'scan',
    'ISUOG',
  ),
  _T(
    'p.td1',
    'Td vaccine, first dose',
    'Protects you and your newborn from tetanus and diphtheria.',
    PlanKind.vaccine,
    6,
    16,
    'obgyn',
    _nis,
  ),
  _T(
    'p.iron',
    'Ask about iron, folic acid and calcium',
    'Low iron is common and treatable. Your doctor will tell you which tablets and how many.',
    PlanKind.check,
    13,
    16,
    'obgyn',
    _govt,
  ),
  _T(
    'p.td2',
    'Td vaccine, second dose',
    'Given four weeks after the first. One booster is enough if you had two doses in the last 3 years.',
    PlanKind.vaccine,
    16,
    24,
    'obgyn',
    _nis,
  ),
  _T(
    'p.anomaly',
    'Detailed scan of the baby',
    'Looks at the heart, brain, spine and other organs.',
    PlanKind.scan,
    18,
    20,
    'scan',
    'ISUOG; FOGSI',
  ),
  _T(
    'p.visit2',
    'Visit at 20 weeks',
    'Go through the scan together. Blood pressure, weight and urine are checked every time.',
    PlanKind.visit,
    19,
    21,
    'obgyn',
    _who,
  ),
  _T(
    'p.ogtt',
    'Sugar test',
    'Diabetes in pregnancy often has no symptoms. A glucose drink and one blood test finds it.',
    PlanKind.test,
    24,
    28,
    'lab',
    _govt,
  ),
  _T(
    'p.visit3',
    'Visit at 26 weeks',
    'Checks growth, blood pressure and haemoglobin.',
    PlanKind.visit,
    25,
    27,
    'obgyn',
    _who,
  ),
  _T(
    'p.flu',
    'Ask about the flu vaccine',
    'Flu is harder on a pregnant woman, and the vaccine also protects your baby in the first months. The injected one is safe at any stage. Many doctors give it from 12 weeks.',
    PlanKind.vaccine,
    12,
    36,
    'obgyn',
    'FOGSI; WHO',
  ),
  _T(
    'p.tdap',
    'Ask about the whooping cough vaccine (Tdap)',
    'Given between 27 and 36 weeks, it passes protection to your baby before their own vaccines start.',
    PlanKind.vaccine,
    27,
    36,
    'obgyn',
    'FOGSI; ACOG',
  ),
  _T(
    'p.visit4',
    'Visit at 30 weeks',
    'Growth, blood pressure and how you are feeling.',
    PlanKind.visit,
    29,
    31,
    'obgyn',
    _who,
  ),
  _T(
    'p.class',
    'Birth and breastfeeding class',
    'Knowing what happens in labour, and how feeding starts, makes the first days easier.',
    PlanKind.prepare,
    28,
    34,
    'lactation',
    _who,
  ),
  _T(
    'p.visit5',
    'Visit at 34 weeks',
    'Baby’s position is checked and the birth is planned.',
    PlanKind.visit,
    33,
    35,
    'obgyn',
    _who,
  ),
  _T(
    'p.plan',
    'Birth plan and hospital bag',
    'Decide where you will deliver, how you will get there, and who can donate blood if needed.',
    PlanKind.prepare,
    32,
    36,
    null,
    _govt,
  ),
  _T(
    'p.visit6',
    'Visit at 36 weeks',
    'Checks position, growth and readiness for birth.',
    PlanKind.visit,
    35,
    37,
    'obgyn',
    _who,
  ),
  _T(
    'p.visit7',
    'Visit at 38 weeks',
    'Signs of labour, and when to go in.',
    PlanKind.visit,
    37,
    39,
    'obgyn',
    _who,
  ),
  _T(
    'p.visit8',
    'Visit at 40 weeks',
    'If your baby has not arrived, you agree what happens next.',
    PlanKind.visit,
    39,
    41,
    'obgyn',
    _who,
  ),
];

/// Days after birth, for the mother.
const _recovery = <_T>[
  _T(
    'm.day3',
    'Check in the first 3 days',
    'Bleeding, blood pressure, stitches and how feeding is going.',
    PlanKind.visit,
    1,
    3,
    'obgyn',
    'WHO postnatal care, 2022',
  ),
  _T(
    'm.week2',
    'Check at 1 to 2 weeks',
    'Most problems after birth show up in these two weeks.',
    PlanKind.visit,
    7,
    14,
    'nurse',
    'WHO postnatal care, 2022',
  ),
  _T(
    'm.feed',
    'Feeding support, if you want it',
    'Pain or worry about milk is common, and usually fixable in one session.',
    PlanKind.check,
    2,
    21,
    'lactation',
    'WHO postnatal care, 2022',
  ),
  _T(
    'm.mood',
    'Check how you are feeling',
    'Low mood after birth is common and treatable. Two short questions.',
    PlanKind.check,
    10,
    42,
    null,
    'WHO postnatal care, 2022',
  ),
  _T(
    'm.week6',
    'Visit at 6 weeks',
    'Recovery, family planning, blood pressure and mood.',
    PlanKind.visit,
    35,
    49,
    'obgyn',
    'WHO postnatal care, 2022',
  ),
  _T(
    'm.pelvic',
    'Pelvic floor and back check',
    'A physiotherapist can help with leaking, back pain or a separated tummy.',
    PlanKind.check,
    42,
    90,
    'physio',
    'FOGSI',
  ),
];

/// Days after birth, for the baby.
const _newborn = <_T>[
  _T(
    'n.vitd',
    'Start vitamin D drops',
    'Breast milk has very little vitamin D, so babies need drops every day in the first year. Ask which drops, and how much, at the first check.',
    PlanKind.check,
    1,
    14,
    'paediatrician',
    'IAP vitamin D guideline, 2022',
  ),
  _T(
    'n.day3',
    'First check after going home',
    'Weight, feeding and jaundice. Jaundice usually peaks between days 3 and 5.',
    PlanKind.visit,
    2,
    5,
    'paediatrician',
    'IAP; NNF',
  ),
  _T(
    'n.screen',
    'Newborn blood screening',
    'A heel-prick test for conditions that are treatable when found early.',
    PlanKind.test,
    2,
    7,
    'lab',
    'IAP; NNF',
  ),
  _T(
    'n.hearing',
    'Hearing test',
    'Quick and painless. Finding hearing loss early protects speech.',
    PlanKind.check,
    1,
    30,
    'hearing',
    'IAP; NNF',
  ),
  _T(
    'n.day14',
    'Weight check at 2 weeks',
    'Most babies are back to their birth weight by now.',
    PlanKind.visit,
    10,
    16,
    'paediatrician',
    'IAP; NNF',
  ),
];

/// Only for a mother whose blood group is a negative one.
const _rhPregnant = _T(
  'p.antid',
  'Ask about the anti-D injection',
  'Your blood group is a negative one. A blood test, then an injection at about 28 weeks, protects this baby and the next. You also need it after any bleeding.',
  PlanKind.check,
  26,
  29,
  'obgyn',
  'FOGSI, 2022',
);
const _rhBirth = _T(
  'm.antid',
  'Ask about anti-D before you go home',
  'Your blood group is a negative one. If your baby’s is positive, you need an injection within 3 days of the birth.',
  PlanKind.check,
  0,
  3,
  'obgyn',
  'FOGSI, 2022',
);

/// Only for a baby born before 34 weeks. Days after birth.
const _early = _T(
  'n.rop',
  'Eye check for babies born early',
  'Blood vessels at the back of the eye can grow the wrong way after an early birth. Treated in time, sight is saved. It cannot wait.',
  PlanKind.check,
  21,
  30,
  'paediatrician',
  'MoHFW and RBSK retinopathy guideline; NNF',
);

/// Months after birth.
const _childChecks = <_T>[
  _T(
    'c.6w',
    'Check at 6 weeks',
    'Growth, eyes, hips, heart and the first smile.',
    PlanKind.visit,
    1.25,
    2,
    'paediatrician',
    'IAP',
  ),
  _T(
    'c.6m',
    'Start first meals',
    'After 6 full months, breast milk alone is not enough. Begin with 2 or 3 spoons of thick, mashed food, 2 or 3 times a day, and go on breastfeeding.',
    PlanKind.prepare,
    6,
    6.5,
    'nutrition',
    'IAP, 2016 and 2021',
  ),
  _T(
    'c.iron',
    'Ask about iron syrup',
    'From 6 months, milk alone does not give enough iron. The government gives the syrup free. Ask how much.',
    PlanKind.check,
    6,
    8,
    'paediatrician',
    'Anaemia Mukt Bharat, MoHFW',
  ),
  _T(
    'c.9m',
    'Development check at 9 months',
    'Sitting, babbling, reaching and playing.',
    PlanKind.check,
    8.5,
    10.5,
    'paediatrician',
    'IAP',
  ),
  _T(
    'c.9m.food',
    'Lumps, and food to hold',
    'Half a bowl, 3 or 4 times a day, with a snack or two. Move from smooth food to soft lumps and pieces a small hand can pick up.',
    PlanKind.prepare,
    9,
    10,
    'nutrition',
    'IAP, 2016 and 2021',
  ),
  _T(
    'c.12m.food',
    'Family food, cut small',
    'From the first birthday your child can eat what the family eats, mashed or chopped. Breast milk goes on to 2 years and beyond.',
    PlanKind.prepare,
    12,
    13,
    'nutrition',
    'IAP, 2016 and 2021',
  ),
  _T(
    'c.12m',
    'First dental and eye check',
    'By the first birthday, before problems start.',
    PlanKind.check,
    11,
    14,
    'paediatrician',
    'IAP',
  ),
  _T(
    'c.worm',
    'First worm tablet',
    'From 1 year, then twice a year on National Deworming Day in February and August. Free at your Anganwadi.',
    PlanKind.check,
    12,
    18,
    'paediatrician',
    'National Deworming Day, MoHFW',
  ),
  _T(
    'c.18m',
    'Development check at 18 months',
    'Walking, first words, pointing. Includes a screen for autism.',
    PlanKind.check,
    17,
    20,
    'development',
    'IAP',
  ),
  _T(
    'c.24m',
    'Development check at 2 years',
    'Two-word phrases, running and pretend play.',
    PlanKind.check,
    23,
    27,
    'development',
    'IAP',
  ),
  _T(
    'c.36m',
    'Yearly check at 3',
    'Growth, speech, teeth and eyesight. Worm tablets twice a year.',
    PlanKind.visit,
    35,
    39,
    'paediatrician',
    'IAP',
  ),
  _T(
    'c.48m',
    'Yearly check at 4',
    'Growth, vision, hearing and getting ready for school. Worm tablets twice a year.',
    PlanKind.visit,
    47,
    51,
    'paediatrician',
    'IAP',
  ),
  _T(
    'c.60m',
    'Yearly check at 5',
    'Growth, vision and school readiness. Worm tablets twice a year.',
    PlanKind.visit,
    59,
    63,
    'paediatrician',
    'IAP',
  ),
  _T(
    'c.10y',
    'Check at 10 years',
    'Growth, puberty, sleep, screens and mood.',
    PlanKind.visit,
    119,
    126,
    'paediatrician',
    'IAP',
  ),
  _T(
    'c.15y',
    'Teen check at 15',
    'Growth, mental health and time alone with the doctor.',
    PlanKind.visit,
    179,
    192,
    'paediatrician',
    'IAP',
  ),
];

/// Weeks for the first three, months after that. Doses are never shown.
const _wk = 7 / 30.4375;
const _yearly =
    'One dose every year until 5. The flu virus changes each year, so last year’s dose is not enough.';
const _iapVaccines = <_T>[
  _T.v(
    'v.birth',
    'Birth vaccines',
    'BCG. Oral polio (OPV). Hepatitis B, birth dose, within 24 hours.',
    0,
    .1,
    _iap,
  ),
  _T.v(
    'v.6w',
    '6-week vaccines',
    'Diphtheria, tetanus and whooping cough (DTP) 1. Polio injection (IPV) 1. Hib 1. Hepatitis B 2. Rotavirus 1. Pneumococcal (PCV) 1.',
    6 * _wk,
    8 * _wk,
    _iap,
  ),
  _T.v(
    'v.10w',
    '10-week vaccines',
    'DTP 2. Polio injection (IPV) 2. Hib 2. Hepatitis B 3. Rotavirus 2. Pneumococcal (PCV) 2.',
    10 * _wk,
    12 * _wk,
    _iap,
  ),
  _T.v(
    'v.14w',
    '14-week vaccines',
    'DTP 3. Polio injection (IPV) 3. Hib 3. Hepatitis B 4, if in the same injection. Rotavirus 3, which one brand does not need. Pneumococcal (PCV) 3.',
    14 * _wk,
    16 * _wk,
    _iap,
  ),
  _T.v('v.6m', 'Flu vaccine, first dose', 'Influenza 1.', 6, 6.9, _iap),
  _T.v(
    'v.7m',
    'Flu vaccine, second dose',
    'Influenza 2, four weeks after the first. After this, one dose every year until 5.',
    7,
    8,
    _iap,
  ),
  _T.v(
    'v.typhoid',
    'Typhoid vaccine',
    'Typhoid conjugate vaccine (TCV). One dose, between 6 and 9 months. No booster.',
    6,
    9,
    _iap,
  ),
  _T.v(
    'v.9m',
    '9-month vaccine',
    'Measles, mumps and rubella (MMR) 1.',
    9,
    10,
    _iap,
  ),
  _T.v('v.12m', '12-month vaccine', 'Hepatitis A 1.', 12, 13, _iap),
  _T.v(
    'v.15m',
    '15-month vaccines',
    'Measles, mumps and rubella (MMR) 2. Chickenpox 1. Pneumococcal (PCV) booster.',
    15,
    16,
    _iap,
  ),
  _T.v(
    'v.16m',
    '16 to 18-month boosters',
    'DTP booster 1. Hib booster. Polio injection (IPV) booster 1.',
    16,
    18,
    _iap,
  ),
  _T.v(
    'v.18m',
    '18 to 19-month vaccines',
    'Chickenpox 2. Hepatitis A 2, only if the first was the inactivated kind.',
    18,
    19.9,
    _iap,
  ),
  _T.v('v.flu1', 'Yearly flu vaccine, age 1', _yearly, 18, 21, _iap),
  _T.v('v.flu2', 'Yearly flu vaccine, age 2', _yearly, 30, 33, _iap),
  _T.v('v.flu3', 'Yearly flu vaccine, age 3', _yearly, 42, 45, _iap),
  _T.v('v.flu4', 'Yearly flu vaccine, age 4', _yearly, 54, 57, _iap),
  _T.v(
    'v.4y',
    '4 to 6-year boosters',
    'DTP booster 2. Polio injection (IPV) booster 2. Measles, mumps and rubella (MMR) 3.',
    48,
    72,
    _iap,
  ),
  _T.v(
    'v.hpv',
    'HPV vaccine',
    'Prevents cervical and other cancers. Girls need one dose before 15. Boys need two, six months apart. From 15, everyone needs three.',
    108,
    180,
    _iap,
  ),
  _T.v(
    'v.10y',
    '10-year booster',
    'Tetanus, diphtheria and whooping cough (Tdap). Needed even if one was given earlier.',
    120,
    132,
    _iap,
  ),
  _T.v(
    'v.16y',
    '16 to 18-year booster',
    'Tetanus and diphtheria (Td or Tdap).',
    192,
    216,
    _iap,
  ),
];
const _hpvBoys = _T.v(
  'v.hpv2',
  'HPV vaccine, second dose',
  'For boys, six months after the first dose.',
  114,
  186,
  _iap,
);

const _nisVaccines = <_T>[
  _T.v(
    'v.birth',
    'Birth vaccines',
    'BCG. Oral polio (bOPV), birth dose. Hepatitis B, birth dose, within 24 hours.',
    0,
    .1,
    _nis,
  ),
  _T.v(
    'v.6w',
    '6-week vaccines',
    'Oral polio (bOPV) 1. Pentavalent 1. Polio injection (fIPV) 1. Rotavirus 1. Pneumococcal (PCV) 1.',
    6 * _wk,
    8 * _wk,
    _nis,
  ),
  _T.v(
    'v.10w',
    '10-week vaccines',
    'Oral polio (bOPV) 2. Pentavalent 2. Rotavirus 2.',
    10 * _wk,
    12 * _wk,
    _nis,
  ),
  _T.v(
    'v.14w',
    '14-week vaccines',
    'Oral polio (bOPV) 3. Pentavalent 3. Polio injection (fIPV) 2. Rotavirus 3. Pneumococcal (PCV) 2.',
    14 * _wk,
    16 * _wk,
    _nis,
  ),
  _T.v(
    'v.9m',
    '9 to 12-month vaccines',
    'Measles and rubella (MR) 1, which some cards call MCV or MRCV. Polio injection (fIPV) 3. Pneumococcal (PCV) booster. Vitamin A 1. In affected districts, also Japanese encephalitis (JE) 1.',
    9,
    12,
    _nis,
  ),
  _T.v(
    'v.16m',
    '16 to 24-month vaccines',
    'Measles and rubella (MR) 2, which some cards call MCV or MRCV. DPT booster 1. Oral polio (bOPV) booster. Vitamin A 2. In affected districts, also Japanese encephalitis (JE) 2.',
    16,
    24,
    _nis,
  ),
  _T(
    'c.vita3',
    'Vitamin A, dose 3',
    'Drops every 6 months until 5 years, at government centres.',
    PlanKind.check,
    22,
    25,
    'vaccine',
    _nis,
  ),
  _T(
    'c.vita4',
    'Vitamin A, dose 4',
    'Drops every 6 months until 5 years, at government centres.',
    PlanKind.check,
    28,
    31,
    'vaccine',
    _nis,
  ),
  _T(
    'c.vita5',
    'Vitamin A, dose 5',
    'Drops every 6 months until 5 years, at government centres.',
    PlanKind.check,
    34,
    37,
    'vaccine',
    _nis,
  ),
  _T(
    'c.vita6',
    'Vitamin A, dose 6',
    'Drops every 6 months until 5 years, at government centres.',
    PlanKind.check,
    40,
    43,
    'vaccine',
    _nis,
  ),
  _T(
    'c.vita7',
    'Vitamin A, dose 7',
    'Drops every 6 months until 5 years, at government centres.',
    PlanKind.check,
    46,
    49,
    'vaccine',
    _nis,
  ),
  _T(
    'c.vita8',
    'Vitamin A, dose 8',
    'Drops every 6 months until 5 years, at government centres.',
    PlanKind.check,
    52,
    55,
    'vaccine',
    _nis,
  ),
  _T(
    'c.vita9',
    'Vitamin A, dose 9',
    'Drops every 6 months until 5 years, at government centres.',
    PlanKind.check,
    57,
    60,
    'vaccine',
    _nis,
  ),
  _T.v('v.5y', '5 to 6-year booster', 'DPT booster 2.', 60, 72, _nis),
  _T.v(
    'v.10y',
    '10-year booster',
    'Tetanus and diphtheria (Td).',
    120,
    132,
    _nis,
  ),
  _T.v(
    'v.hpv',
    'HPV vaccine for girls',
    'Prevents cervical cancer. One dose at government centres for girls who are 14.',
    168,
    180,
    'MoHFW, 2026',
  ),
  _T.v(
    'v.16y',
    '16-year booster',
    'Tetanus and diphtheria (Td).',
    192,
    204,
    _nis,
  ),
];

/// A vaccine only some children need. A family adds it when a doctor or
/// health worker advises it, and only then does it join the plan.
class ExtraVaccine {
  const ExtraVaccine._(
    this.id,
    this.name,
    this.why,
    this.who,
    this.when, [
    this._iapDoses = const [],
    this._nisDoses,
  ]);
  final String id, name, why, who, when;
  final List<_T> _iapDoses;
  final List<_T>? _nisDoses;

  /// Rabies and yellow fever have no fixed age, so nothing can be planned.
  bool get hasDates => _iapDoses.isNotEmpty;
  List<_T> _doses(bool government) =>
      government ? _nisDoses ?? _iapDoses : _iapDoses;
}

final extraVaccines = <ExtraVaccine>[
  const ExtraVaccine._(
    'je',
    'Japanese encephalitis (JE)',
    'A brain infection spread by mosquitoes.',
    'For children who live in affected districts. Your ASHA worker or doctor knows if yours is one.',
    'Two doses. Government centres: 9 to 12 months, then 16 to 24 months. Private: 12 and 13 months.',
    [
      _T.v(
        'v.je1',
        'JE vaccine, first dose',
        'Japanese encephalitis (JE) 1. Only in affected districts.',
        12,
        13,
        _iap,
      ),
      _T.v(
        'v.je2',
        'JE vaccine, second dose',
        'Japanese encephalitis (JE) 2. Only in affected districts.',
        13,
        15,
        _iap,
      ),
    ],
    [
      _T.v(
        'v.je1',
        'JE vaccine, first dose',
        'Japanese encephalitis (JE) 1. Only in affected districts.',
        9,
        12,
        _nis,
      ),
      _T.v(
        'v.je2',
        'JE vaccine, second dose',
        'Japanese encephalitis (JE) 2. Only in affected districts.',
        16,
        24,
        _nis,
      ),
    ],
  ),
  const ExtraVaccine._(
    'mcv',
    'Meningococcal (MCV)',
    'A fast and dangerous infection of the brain lining and blood.',
    'For children with no working spleen or weak immunity, in an outbreak, or before travel such as Hajj.',
    'Two doses, at 9 and 12 months. After 2 years, one dose.',
    [
      _T.v(
        'v.mcv1',
        'MCV, first dose',
        'Meningococcal conjugate vaccine (MCV) 1. Only when a doctor advises it. After 2 years, one dose is enough.',
        9,
        12,
        _iap,
      ),
      _T.v(
        'v.mcv2',
        'MCV, second dose',
        'Meningococcal conjugate vaccine (MCV) 2. Only when a doctor advises it.',
        12,
        15,
        _iap,
      ),
    ],
  ),
  ExtraVaccine._(
    'flu',
    'Yearly flu vaccine after 5',
    'Flu can be severe in a child with a long-term illness.',
    'For children with asthma, or heart, lung, kidney or blood disease, diabetes or weak immunity.',
    'One dose every year until 18.',
    [
      for (var y = 5; y < 18; y++)
        _T.v(
          'v.flu$y',
          'Yearly flu vaccine, age $y',
          'One dose every year, for children at higher risk from flu.',
          y * 12 + 6,
          y * 12 + 9,
          _iap,
        ),
    ],
  ),
  const ExtraVaccine._(
    'ppsv',
    'Second pneumococcal kind (PPSV23)',
    'Covers more types of the germ that causes pneumonia.',
    'For children over 2 with a long-term illness, no working spleen or weak immunity.',
    'From 2 years, after the usual pneumococcal doses.',
    [
      _T.v(
        'v.ppsv',
        'PPSV23 vaccine',
        'Pneumococcal polysaccharide vaccine. Only when a doctor advises it.',
        24,
        30,
        _iap,
      ),
    ],
  ),
  const ExtraVaccine._(
    'cholera',
    'Cholera',
    'Severe watery diarrhoea.',
    'For children living in, or travelling to, a place with cholera.',
    'Two doses, at 12 and 13 months.',
    [
      _T.v(
        'v.chol1',
        'Cholera vaccine, first dose',
        'Only when a doctor or health worker advises it.',
        12,
        13,
        _iap,
      ),
      _T.v(
        'v.chol2',
        'Cholera vaccine, second dose',
        'Only when a doctor or health worker advises it.',
        13,
        15,
        _iap,
      ),
    ],
  ),
  const ExtraVaccine._(
    'rabies',
    'Rabies',
    'Rabies kills, and the vaccine after a bite prevents it.',
    'For any child bitten, scratched or licked on broken skin by a dog, cat, monkey or wild animal. Go the same day.',
    'Five doses: the day of the bite, then days 3, 7, 14 and 28. Some bites also need a second medicine.',
  ),
  const ExtraVaccine._(
    'yellow',
    'Yellow fever',
    'Asked for at the border by some countries.',
    'Only for travel to parts of Africa and South America.',
    'Ask an approved yellow fever centre at least 10 days before travel.',
  ),
  const ExtraVaccine._(
    'rsv',
    'RSV antibody (nirsevimab)',
    'An injection that protects small babies from a severe chest infection.',
    'For high-risk babies, such as those born very early. The IAP does not advise it for every baby.',
    'Talk to your baby doctor before the first winter or monsoon.',
  ),
];

/// The day a child turns [m] months. The last of the month when it is shorter.
DateTime monthsAfter(DateTime dob, num m) {
  if (m == m.roundToDouble()) {
    final y = dob.year + (dob.month - 1 + m.toInt()) ~/ 12;
    final mo = (dob.month - 1 + m.toInt()) % 12 + 1;
    final last = DateTime(y, mo + 1, 0).day;
    return DateTime(y, mo, dob.day > last ? last : dob.day);
  }
  return addDays(dob, (m * 30.4375).round());
}

abstract final class CarePlan {
  static List<PlanItem> forMember(Member m, {required bool government}) {
    final out = <PlanItem>[];
    PlanItem make(_T t, DateTime a, DateTime b, Stage s) => PlanItem(
      id: t.id,
      memberId: m.id,
      title: t.title,
      why: t.why,
      kind: t.kind,
      from: a,
      to: b,
      stage: s,
      need: t.need,
      source: t.source,
      doneOn: m.done[t.id],
      skippedOn: m.skipped[t.id],
    );
    if (m.isPregnant) {
      final e = m.edd!;
      for (final t in [..._pregnancy, if (m.rhNegative) _rhPregnant]) {
        out.add(
          make(
            t,
            Pregnancy.dateOf(e, t.from.toInt()),
            Pregnancy.dateOf(e, t.to.toInt(), 6),
            Stage.pregnancy,
          ),
        );
      }
    }
    if (!m.isChild && m.birthDate != null && !m.isPregnant) {
      for (final t in [..._recovery, if (m.rhNegative) _rhBirth]) {
        out.add(
          make(
            t,
            addDays(m.birthDate!, t.from.toInt()),
            addDays(m.birthDate!, t.to.toInt()),
            Stage.birth,
          ),
        );
      }
    }
    if (m.isChild && m.dob != null) {
      final b = m.dob!;
      final early = m.pretermWeeks;
      if (early != null && early < 34) {
        final soon = early < 28 ? 7 : 0;
        out.add(
          make(
            _early,
            addDays(b, _early.from.toInt() - soon),
            addDays(b, _early.to.toInt() - soon),
            Stage.newborn,
          ),
        );
      }
      for (final t in _newborn) {
        out.add(
          make(
            t,
            addDays(b, t.from.toInt()),
            addDays(b, t.to.toInt()),
            Stage.newborn,
          ),
        );
      }
      for (final t in [
        ...(government ? _nisVaccines : _iapVaccines),
        if (!government && m.sex == Sex.boy) _hpvBoys,
        for (final x in extraVaccines)
          if (m.extras.contains(x.id)) ...x._doses(government),
        ..._childChecks,
      ]) {
        if (government && t.id == 'v.hpv' && m.sex == Sex.boy) continue;
        out.add(
          make(
            t,
            monthsAfter(b, t.from),
            monthsAfter(b, t.to),
            t.from < .9
                ? Stage.newborn
                : (t.from < 60 ? Stage.childhood : Stage.development),
          ),
        );
      }
    }
    out.sort((a, b) {
      final c = a.from.compareTo(b.from);
      return c != 0 ? c : a.to.compareTo(b.to);
    });
    return out;
  }

  /// Items passed long before the family joined are history, not failures.
  /// Pregnancy items stop nagging three weeks after their window closes;
  /// vaccines never do, because catching up always helps.
  static List<PlanItem> due(List<PlanItem> all, DateTime now) {
    final t = day(now);
    final list = all.where((i) {
      final s = i.stateAt(t);
      if (s == PlanState.now) return true;
      if (s != PlanState.overdue) return false;
      return i.kind == PlanKind.vaccine || daysBetween(i.to, t) <= 21;
    }).toList();
    list.sort((a, b) => a.to.compareTo(b.to));
    return list;
  }

  static PlanItem? next(List<PlanItem> all, DateTime now) {
    final d = due(all, now);
    if (d.isNotEmpty) return d.first;
    for (final i in all) {
      if (i.stateAt(now) == PlanState.later) return i;
    }
    return null;
  }

  /// What a family should know before leaving a step out.
  static String risk(PlanItem i) => switch (i.id) {
    'p.antid' || 'm.antid' =>
      'Without this injection, a baby in a later pregnancy could become very ill.',
    _ => switch (i.kind) {
      PlanKind.vaccine =>
        'Without this vaccine your child can still catch the illness it prevents. Some of these illnesses cause lasting harm or death.',
      PlanKind.prepare =>
        'This helps things go safely when you have little time to think.',
      _ =>
        'This looks for problems that often have no signs at first. Skipping it can mean finding one late, when it is harder to treat.',
    },
  };

  static Stage stageOf(Member m, DateTime now) {
    if (m.isPregnant) return Stage.pregnancy;
    if (!m.isChild) return Stage.birth;
    final d = m.dob == null ? 0 : daysBetween(m.dob!, now);
    if (d <= 28) return Stage.newborn;
    return d < 5 * 365.25 ? Stage.childhood : Stage.development;
  }
}

String ageInWords(DateTime dob, DateTime now) {
  final d = daysBetween(dob, now);
  if (d < 0) return 'Not born yet';
  if (d == 0) return 'Born today';
  if (d < 14) return d == 1 ? '1 day' : '$d days';
  if (d < 92) return '${d ~/ 7} weeks';
  var m = (now.year - dob.year) * 12 + now.month - dob.month;
  if (now.day < dob.day) m--;
  if (m < 24) return '$m months';
  final y = m ~/ 12, r = m % 12;
  return r == 0 ? '$y years' : '$y years $r months';
}

/// Every step of every plan as written, for the medical review sheet.
Iterable<(String, String, String, String)> get planWording sync* {
  String n(num x) =>
      x == x.roundToDouble() ? '${x.round()}' : x.toStringAsFixed(1);
  for (final (name, unit, list) in [
    ('Pregnancy plan', 'weeks', [..._pregnancy, _rhPregnant]),
    ('After birth, mother', 'days', [..._recovery, _rhBirth]),
    ('Newborn', 'days', [..._newborn, _early]),
    ('Child checks', 'months', _childChecks),
    ('Vaccines, IAP', 'months', [..._iapVaccines, _hpvBoys]),
    ('Vaccines, government', 'months', _nisVaccines),
    (
      'Vaccines for some children',
      'months',
      [
        for (final x in extraVaccines) ...{...x._iapDoses, ...?x._nisDoses},
      ],
    ),
  ]) {
    for (final t in list) {
      yield (
        name,
        '${t.title} (${n(t.from)} to ${n(t.to)} $unit)',
        t.why,
        t.source,
      );
    }
  }
  for (final x in extraVaccines) {
    yield (
      'Vaccines for some children',
      x.name,
      '${x.why} ${x.who} ${x.when}',
      _iap,
    );
  }
}
