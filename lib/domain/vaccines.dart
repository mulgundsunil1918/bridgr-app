import 'care_plan.dart';

/// How a vaccine goes in.
enum Way { mouth, muscle, skin, underSkin }

extension WayText on Way {
  String get label => switch (this) {
    Way.mouth => 'By mouth (oral)',
    Way.muscle => 'Into the muscle (IM)',
    Way.skin => 'Into the skin (ID)',
    Way.underSkin => 'Just under the skin (SC)',
  };
  String get needle => switch (this) {
    Way.mouth => 'No needle.',
    Way.skin => 'A very fine, short needle, 26 or 27 gauge and 12 mm long.',
    Way.underSkin => 'A short needle, 16 mm long, 22 to 25 gauge.',
    Way.muscle =>
      'Thin, 22 to 25 gauge. 16 mm long in the first month, 25 mm for babies, and 16 to 25 mm for older children.',
  };
}

/// One brand, what is different about it, and its printed price for one dose
/// in whole rupees. Two shops can show two prices, so there is a low and a high.
class Brand {
  const Brand(this.name, this.note, this.low, [int? high]) : high = high ?? low;
  final String name, note;
  final int low, high;
  String get price => rupees(low, high);
}

/// `about ₹2,190`, or `₹3,800 to ₹4,180`.
String rupees(int low, int high) => low == high
    ? 'about ₹${thousands(low)}'
    : '₹${thousands(low)} to ₹${thousands(high)}';

/// Commas the Indian way: 1,23,456.
String thousands(int n) {
  final d = '$n';
  if (d.length < 4) return d;
  final head = d.substring(0, d.length - 3);
  final b = StringBuffer();
  for (var i = 0; i < head.length; i++) {
    if (i > 0 && (head.length - i).isEven) b.write(',');
    b.write(head[i]);
  }
  return '$b,${d.substring(d.length - 3)}';
}

/// When the prices below were last read from the shops.
const pricesRead = 'December 2026';

/// Everything a parent asks about one vaccine.
class VaccineInfo {
  const VaccineInfo(
    this.id,
    this.name, {
    required this.why,
    required this.way,
    required this.where,
    required this.expect,
    required this.fever,
    required this.safe,
    required this.wait,
    this.brands = const [],
    this.cost = '',
    this.also = '',
    this.sources = const ['nhmFever', 'cdcSide', 'iapAcvip'],
  });
  final String id, name, why, where, expect, fever, safe, wait, cost, also;
  final Way way;
  final List<Brand> brands;
  final List<String> sources;
}

const _thighOrArm =
    'Outer thigh for babies and toddlers, upper arm for older children.';
const _allergy =
    'Tell the doctor about a severe allergic reaction to an earlier dose.';
const _live =
    'This is a live vaccine. It waits if your child has weak immunity, takes strong steroids or cancer medicine, or is pregnant. $_allergy';

const vaccineInfo = <VaccineInfo>[
  VaccineInfo(
    'bcg',
    'BCG',
    why:
        'Protects babies from the most dangerous forms of tuberculosis (TB), in the brain and through the body.',
    way: Way.skin,
    where: 'Left upper arm.',
    expect:
        'A small bump after 2 to 6 weeks. It may become a sore, ooze a little, then heal into a small scar. This is the vaccine working. Do not squeeze it or put anything on it.',
    fever: 'Not expected.',
    safe: 'Yes. Given to nearly every baby in India for decades.',
    wait:
        'Not for a baby with weak immunity. Show the doctor a lump in the armpit, or a sore that has not healed by 3 months.',
    brands: [Brand('BCG', 'Government supply, and some hospitals', 60)],
    sources: ['uip', 'iapAcvip', 'priceB'],
  ),
  VaccineInfo(
    'opv',
    'Oral polio (OPV)',
    why:
        'Polio can paralyse a child for life. The drops protect the gut, where the virus grows.',
    way: Way.mouth,
    where: 'Two drops on the tongue.',
    expect: 'Usually nothing at all.',
    fever: 'Not expected.',
    safe:
        'Yes. Very rarely, about once in a few million doses, the vaccine virus itself causes weakness. The injection is given too, for this reason.',
    wait: _live,
    cost: 'Given at government centres and on Pulse Polio days.',
    sources: ['uip', 'iapAcvip'],
  ),
  VaccineInfo(
    'hepb',
    'Hepatitis B',
    why:
        'Hepatitis B can pass from mother to baby at birth and damage the liver for life. The first dose works best within 24 hours.',
    way: Way.muscle,
    where: 'Outer thigh.',
    expect: 'A sore spot for a day or two.',
    fever: 'Uncommon. 1 to 6 in 100 children, within a day.',
    safe: 'Yes. It cannot cause hepatitis.',
    wait: _allergy,
    brands: [
      Brand('Revac-B Plus, child', '', 40),
      Brand('GeneVac-B, child', '', 70),
    ],
    also: 'Later doses are usually inside the 5-in-1 or 6-in-1 injection.',
    sources: ['nhmFever', 'cdcSide', 'iapAcvip', 'priceA', 'priceB'],
  ),
  VaccineInfo(
    'dtp',
    'Diphtheria, tetanus, whooping cough (DTP)',
    why:
        'Diphtheria can block the throat, tetanus locks the muscles, and whooping cough can stop a small baby breathing.',
    way: Way.muscle,
    where: _thighOrArm,
    expect:
        'A sore, red or swollen leg, crying, sleepiness and less feeding for 1 to 2 days. A small firm lump can last a few weeks.',
    fever:
        'Expect it with the whole-cell kind (DTwP), which is in the government 5-in-1: 40 to 75 in 100 children, within a day. Less often with the “painless” kind (DTaP): about 8 to 20 in 100.',
    safe:
        'Yes, both kinds. Protection from the whole-cell kind may last longer. The painless kind causes less fever and soreness, and costs more.',
    wait:
        'Tell the doctor first if an earlier dose was followed by a fit, crying for more than 3 hours, limpness or a severe allergy.',
    brands: [
      Brand('Easyfive-TT', '5-in-1, whole-cell', 460),
      Brand('Pentavac', '5-in-1, whole-cell', 470),
      Brand('Easy Six', '6-in-1, whole-cell', 3000),
      Brand('Infanrix Hexa', '6-in-1, painless', 3200, 3740),
      Brand('Hexaxim', '6-in-1, painless', 4190, 4330),
      Brand('Pentaxim', '5-in-1, painless, with polio', 3350),
      Brand('Tetraxim', '4-in-1 booster, painless', 2640),
    ],
    also:
        '5-in-1 adds Hib and hepatitis B. 6-in-1 adds the polio injection as well.',
    sources: ['nhmFever', 'cdcSide', 'chop', 'iapAcvip', 'priceA', 'priceC'],
  ),
  VaccineInfo(
    'ipv',
    'Polio injection (IPV)',
    why: 'Protects the nerves from polio. It works together with the drops.',
    way: Way.muscle,
    where:
        'Private: outer thigh, usually inside a 6-in-1. Government centres give a tiny dose (fIPV) into the skin of the upper arm.',
    expect: 'A sore or red spot.',
    fever:
        'Common when given with other vaccines: about 38 in 100, within a day.',
    safe: 'Yes. It has no live virus and cannot cause polio.',
    wait: _allergy,
    brands: [Brand('Poliovac', 'Polio only', 490)],
    sources: ['nhmFever', 'cdcSide', 'uip', 'iapAcvip', 'priceA'],
  ),
  VaccineInfo(
    'hib',
    'Hib',
    why:
        'Hib is a germ that causes meningitis and pneumonia, mostly before age 5. It is not the flu.',
    way: Way.muscle,
    where: 'Outer thigh.',
    expect: 'A warm, red or swollen spot.',
    fever: 'Sometimes. About 14 to 19 in 100, within 4 days.',
    safe: 'Yes.',
    wait: _allergy,
    cost: 'Inside the 5-in-1 and 6-in-1 injections, so there is no extra cost.',
    sources: ['cdcSide', 'chop', 'iapAcvip'],
  ),
  VaccineInfo(
    'rota',
    'Rotavirus',
    why:
        'Rotavirus causes severe watery diarrhoea, which can dry a baby out quickly.',
    way: Way.mouth,
    where: 'Drops or liquid in the mouth.',
    expect: 'A cranky day, or mild loose stools or vomiting that soon passes.',
    fever: 'Sometimes, and mild.',
    safe:
        'Yes. Very rarely the bowel folds into itself in the following week. Go to hospital at once for bouts of hard crying with legs pulled up, repeated vomiting, or blood in the stool.',
    wait:
        'Not for a baby who has had a folded bowel (intussusception) or has severe weak immunity.',
    brands: [
      Brand('Rotavac 5D', '3 doses', 900),
      Brand('RotaTeq', '3 doses', 900, 950),
      Brand('Rotarix', 'Only 2 doses', 1770),
    ],
    sources: ['cdcSide', 'iapAcvip', 'priceA', 'priceB', 'priceD'],
  ),
  VaccineInfo(
    'pcv',
    'Pneumococcal (PCV)',
    why:
        'Protects from a germ that causes pneumonia, meningitis and ear infections.',
    way: Way.muscle,
    where: 'Outer thigh.',
    expect: 'A sore leg, less feeding, sleepiness or crying for a day or two.',
    fever: 'Sometimes. About 20 in 100, within a day.',
    safe:
        'Yes. Given on the same day as the flu vaccine, a fit from fever is slightly more likely. Ask about it if your child has had one.',
    wait: _allergy,
    brands: [
      Brand('Pneumosil', 'Covers 10 types', 2280, 2500),
      Brand('Synflorix', 'Covers 10 types', 2860),
      Brand(
        'PneumoShield 14',
        'Covers 14 types. The IAP does not advise it for the booster yet',
        3800,
        4180,
      ),
      Brand('Prevenar 13', 'Covers 13 types', 3990),
      Brand('Prevenar 20', 'Covers 20 types', 5560),
    ],
    sources: ['nhmFever', 'cdcSide', 'iapAcvip', 'priceA', 'priceB'],
  ),
  VaccineInfo(
    'flu',
    'Flu (influenza)',
    why:
        'Flu can turn into pneumonia in small children. The virus changes, so the vaccine is new every year.',
    way: Way.muscle,
    where: _thighOrArm,
    expect: 'A sore spot, tiredness or body ache for a day or two.',
    fever: 'Sometimes. About 12 in 100, within a day.',
    safe:
        'Yes. The injection has no live virus and cannot give your child flu.',
    wait: 'From 6 months of age. $_allergy',
    brands: [
      Brand('Vaxiflu', '', 2190),
      Brand('Fluarix', '', 2500),
      Brand('Influvac Tetra', '', 2950),
    ],
    also:
        'Best taken just before the rains. Ask for this year’s vaccine. The three-strain kind is now enough.',
    sources: ['nhmFever', 'cdcSide', 'iapAcvip', 'priceB'],
  ),
  VaccineInfo(
    'tcv',
    'Typhoid (TCV)',
    why:
        'Typhoid spreads through food and water. It brings weeks of fever and can harm the gut.',
    way: Way.muscle,
    where: _thighOrArm,
    expect: 'A sore spot, and sometimes a cranky day.',
    fever: 'Sometimes, and mild.',
    safe: 'Yes.',
    wait: 'From 6 months of age. $_allergy',
    brands: [
      Brand('Typbar-TCV', '', 2350),
      Brand('Typhibev', '', 2370, 2600),
      Brand('Zyvac TCV', '', 2880),
    ],
    sources: ['cdcTyphoid', 'iapAcvip', 'priceA', 'priceB'],
  ),
  VaccineInfo(
    'mmr',
    'Measles, mumps, rubella (MMR or MR)',
    why:
        'Measles can cause pneumonia, blindness and brain damage. Mumps can affect hearing. Rubella harms unborn babies.',
    way: Way.underSkin,
    where: 'Upper arm.',
    expect:
        'A sore arm. About a week later, a mild rash or swollen glands can appear and pass by themselves.',
    fever: 'Can come late: 5 to 15 in 100, on days 6 to 12.',
    safe:
        'Yes. It does not cause autism. Large studies have checked this many times.',
    wait: _live,
    brands: [Brand('Tresivac', 'MMR', 730), Brand('Priorix', 'MMR', 940)],
    also:
        'Government centres give MR, which leaves out mumps. Some cards call it MCV or MRCV, for “measles-containing vaccine”.',
    sources: ['nhmFever', 'cdcSide', 'iapAcvip', 'priceB'],
  ),
  VaccineInfo(
    'hepa',
    'Hepatitis A',
    why:
        'Hepatitis A spreads through food and water and causes jaundice. It is worse in older children and adults.',
    way: Way.muscle,
    where:
        'Upper arm or outer thigh. The live kind goes just under the skin instead.',
    expect: 'A sore spot, tiredness or less appetite.',
    fever: 'Sometimes, and mild.',
    safe: 'Yes.',
    wait: '$_allergy The live kind waits if your child has weak immunity.',
    brands: [
      Brand('Biovac-A', 'Live, one dose', 2320, 2550),
      Brand('Avaxim 80U', 'Two doses', 1990),
      Brand('Havrix 720 Junior', 'Two doses', 2530),
    ],
    sources: ['cdcSide', 'iapAcvip', 'priceA', 'priceB'],
  ),
  VaccineInfo(
    'var',
    'Chickenpox (varicella)',
    why:
        'Chickenpox is usually mild, but can cause skin infection, pneumonia or brain swelling. It is worse in teenagers and adults.',
    way: Way.underSkin,
    where: 'Upper arm.',
    expect: 'A sore arm. A few spots can appear in the next month.',
    fever: 'Can come late: about 10 in 100, most often in weeks 3 and 4.',
    safe:
        'Yes. If spots appear, keep your child away from newborns, pregnant women and anyone with weak immunity until they dry.',
    wait: _live,
    brands: [
      Brand('Varilrix', '', 2030),
      Brand('Nexipox', '', 2340, 2780),
      Brand('Variped', '', 2500),
    ],
    sources: ['cdcSide', 'chop', 'iapAcvip', 'priceB', 'priceE'],
  ),
  VaccineInfo(
    'tdap',
    'Teen booster (Tdap or Td)',
    why:
        'Protection from tetanus, diphtheria and whooping cough fades. This tops it up.',
    way: Way.muscle,
    where: 'Upper arm.',
    expect: 'A sore arm, headache or tiredness.',
    fever: 'Uncommon. Fewer than 5 in 100.',
    safe: 'Yes.',
    wait: _allergy,
    brands: [
      Brand('Adacel', 'Tdap', 1320, 1400),
      Brand('Boostrix', 'Tdap', 1540, 1690),
      Brand(
        'Td-Vac',
        'Td, no whooping cough part. The price is for a pack',
        210,
      ),
    ],
    sources: ['nhmFever', 'cdcSide', 'chop', 'iapAcvip', 'priceB', 'priceF'],
  ),
  VaccineInfo(
    'hpv',
    'HPV',
    why:
        'HPV is a common virus that causes cervical cancer and some others. The vaccine works best years before any contact.',
    way: Way.muscle,
    where: 'Upper arm.',
    expect:
        'A sore arm or headache. Some teenagers faint after any injection, so sit for 15 minutes.',
    fever: 'Uncommon, and mild.',
    safe: 'Yes. It does not affect periods or having children later.',
    wait: 'Not during pregnancy. $_allergy',
    brands: [
      Brand('Cervavac', 'Girls and boys, 4 types', 2000),
      Brand('Gardasil', '4 types', 3930),
      Brand('Gardasil 9', 'Girls and boys, 9 types', 10850),
    ],
    sources: ['hpv', 'cdcSide', 'iapAcvip', 'priceB'],
  ),
  VaccineInfo(
    'vita',
    'Vitamin A drops',
    why:
        'Protects eyesight and helps a child fight measles and diarrhoea. It is on the government card, though it is not a vaccine.',
    way: Way.mouth,
    where: 'Given by spoon at the health centre.',
    expect: 'Rarely, vomiting or a headache for a day.',
    fever: 'Not expected.',
    safe:
        'Yes, every 6 months. Too much is harmful, so tell the health worker if your child had a dose recently.',
    wait: 'Not within 6 months of the last dose.',
    cost: 'Given at government centres and Anganwadis.',
    sources: ['uip'],
  ),
  VaccineInfo(
    'je',
    'Japanese encephalitis (JE)',
    why:
        'Mosquitoes spread this virus. It inflames the brain and can kill or disable. It is found in some districts only.',
    way: Way.muscle,
    where: 'Outer thigh.',
    expect: 'A sore, red or swollen spot.',
    fever: 'Uncommon. About 5 in 100, in the first week.',
    safe: 'Yes. The kinds now used in India have no live virus.',
    wait: _allergy,
    brands: [Brand('Jeev', '', 540, 710), Brand('Jenvac', '', 710)],
    sources: ['nhmFever', 'cdcJe', 'uip', 'iapAcvip', 'priceB'],
  ),
  VaccineInfo(
    'mcv',
    'Meningococcal (MCV)',
    why:
        'This germ infects the brain lining and blood, and can kill within a day. It is uncommon in India, so only children at risk need the vaccine.',
    way: Way.muscle,
    where: _thighOrArm,
    expect: 'A sore spot, tiredness or headache.',
    fever: 'Sometimes. About 3 to 12 in 100, within a week.',
    safe: 'Yes.',
    wait: _allergy,
    brands: [Brand('Menveo', '', 4430, 4730), Brand('Menactra', '', 5950)],
    also:
        'On some government cards, MCV means the measles vaccine. That is a different one.',
    sources: ['cdcSide', 'chop', 'iapAcvip', 'priceB'],
  ),
  VaccineInfo(
    'ppsv',
    'Second pneumococcal kind (PPSV23)',
    why:
        'Covers 23 types of the pneumonia germ, for children over 2 with a long-term illness.',
    way: Way.muscle,
    where: 'Upper arm or outer thigh.',
    expect: 'A sore or red spot, tiredness or body ache.',
    fever: 'Uncommon. 1 to 2 in 100.',
    safe: 'Yes.',
    wait: 'Not before 2 years of age. $_allergy',
    brands: [Brand('Pneumovax 23', '', 2530), Brand('Nukovax 23', '', 2590)],
    sources: ['cdcSide', 'chop', 'iapAcvip', 'priceB'],
  ),
  VaccineInfo(
    'cholera',
    'Cholera',
    why: 'Cholera causes such heavy diarrhoea that it can kill within hours.',
    way: Way.mouth,
    where: 'A small drink.',
    expect: 'Sometimes tummy pain, nausea or loose stools.',
    fever: 'Uncommon, and mild.',
    safe: 'Yes. The kind made in India has no live germ.',
    wait: 'From 1 year of age. $_allergy',
    brands: [Brand('Hillchol', '2 doses', 800)],
    sources: ['iapAcvip', 'priceB'],
  ),
  VaccineInfo(
    'rabies',
    'Rabies',
    why:
        'Rabies always kills once it starts. The vaccine, started the same day, stops it. Wash the bite with soap and running water for 15 minutes first.',
    way: Way.muscle,
    where: 'Upper arm, or outer thigh in small children. Never the buttock.',
    expect: 'A sore spot, headache, nausea or body ache.',
    fever: 'Sometimes, more with later doses.',
    safe: 'Yes, at any age and in pregnancy.',
    wait:
        'Nobody should wait. Do not skip a dose, even if the bite has healed.',
    brands: [
      Brand('Abhayrab', 'Vaccine', 410),
      Brand('Rabishield', 'The second medicine for deep bites', 2170),
    ],
    also: 'Government hospitals give it too.',
    sources: ['cdcSide', 'iapAcvip', 'priceB'],
  ),
  VaccineInfo(
    'yellow',
    'Yellow fever',
    why:
        'Mosquitoes spread it in parts of Africa and South America. Some countries ask for the certificate.',
    way: Way.underSkin,
    where: 'Upper arm.',
    expect: 'A sore spot, headache or body ache.',
    fever: 'Sometimes.',
    safe:
        'Yes for most people. Very rarely it affects the brain or other organs.',
    wait: 'Not before 9 months, or with a severe egg allergy. $_live',
    cost: 'Only at approved yellow fever centres. Ask them for the price.',
    sources: ['cdcSide', 'iapAcvip'],
  ),
  VaccineInfo(
    'rsv',
    'RSV antibody (nirsevimab)',
    why:
        'RSV causes severe chest infection in small babies. This is a ready-made antibody, so it protects at once.',
    way: Way.muscle,
    where: 'Outer thigh.',
    expect: 'Rarely, a rash or a sore spot.',
    fever: 'Uncommon.',
    safe: 'It is new in India. The IAP advises it for high-risk babies only.',
    wait: 'Decide with your baby doctor.',
    cost:
        'No printed price could be confirmed. It costs far more than the others, so ask first.',
    sources: ['iapAcvip'],
  ),
];

VaccineInfo? vaccineOf(String id) {
  for (final x in vaccineInfo) {
    if (x.id == id) return x;
  }
  return null;
}

/// What is given at one step of the plan.
List<VaccineInfo> vaccinesIn(PlanItem i, {required bool government}) => [
  for (final id in switch (i.id) {
    'v.birth' => ['bcg', 'opv', 'hepb'],
    'v.6w' || 'v.14w' =>
      government
          ? ['opv', 'dtp', 'hib', 'hepb', 'ipv', 'rota', 'pcv']
          : ['dtp', 'ipv', 'hib', 'hepb', 'rota', 'pcv'],
    'v.10w' =>
      government
          ? ['opv', 'dtp', 'hib', 'hepb', 'rota']
          : ['dtp', 'ipv', 'hib', 'hepb', 'rota', 'pcv'],
    'v.typhoid' => ['tcv'],
    'v.9m' => government ? ['mmr', 'ipv', 'pcv', 'vita', 'je'] : ['mmr'],
    'v.12m' => ['hepa'],
    'v.15m' => ['mmr', 'var', 'pcv'],
    'v.16m' =>
      government ? ['mmr', 'dtp', 'opv', 'vita', 'je'] : ['dtp', 'hib', 'ipv'],
    'v.18m' => ['var', 'hepa'],
    'v.4y' => ['dtp', 'ipv', 'mmr'],
    'v.5y' => ['dtp'],
    'v.10y' || 'v.16y' => ['tdap'],
    'v.hpv' || 'v.hpv2' => ['hpv'],
    'v.6m' || 'v.7m' => ['flu'],
    'v.je1' || 'v.je2' => ['je'],
    'v.mcv1' || 'v.mcv2' => ['mcv'],
    'v.chol1' || 'v.chol2' => ['cholera'],
    'v.ppsv' => ['ppsv'],
    final x when x.startsWith('v.flu') => ['flu'],
    final x when x.startsWith('c.vita') => ['vita'],
    _ => const <String>[],
  })
    vaccineOf(id)!,
];

// ── Fever after a vaccine ────────────────────────────────────────────────────

/// Paracetamol as sold in India: milligrams in a number of millilitres.
enum Strength {
  drops('Drops, 100 mg in 1 ml', 100, 1),
  syrup120('Syrup, 120 mg in 5 ml', 120, 5),
  syrup125('Syrup, 125 mg in 5 ml', 125, 5),
  syrup250('Syrup, 250 mg in 5 ml', 250, 5);

  const Strength(this.label, this.mg, this.ml);
  final String label;
  final int mg, ml;
}

/// One dose at 15 mg for each kg, never over 500 mg, rounded down to a mark
/// that can be measured. The Health Ministry allows 10 to 15 mg for each kg.
abstract final class Paracetamol {
  static const perKg = 15, most = 500, gapHours = 4, perDay = 4;

  /// The ministry’s guideline starts at 6 weeks, and never under 2 kg.
  static const fromDays = 42, lightest = 2.0, heaviest = 60.0;

  static ({int mg, double ml})? dose(double kg, Strength s) {
    // Written this way round so that “not a number” is refused too.
    if (!(kg >= lightest && kg <= heaviest)) return null;
    final want = (kg * perKg).clamp(0, most);
    final raw = want * s.ml / s.mg;
    // A syringe reads tenths; a cup reads halves.
    final step = s == Strength.drops || raw < 3 ? 10 : 2;
    final ml = (raw * step + 1e-9).floor() / step;
    return (mg: (ml * s.mg / s.ml).round(), ml: ml);
  }

  static final _names = RegExp(
    r'paracetamol|acetaminophen|calpol|crocin|dolo\b|febrex|pacimol|fepanil|p-?\s?(125|250|500)\b',
    caseSensitive: false,
  );
  static bool isIn(String medicine) => _names.hasMatch(medicine);

  /// Why the next dose must wait, or null when it may be given.
  static String? hold(Iterable<DateTime> given, DateTime now) {
    final day =
        given
            .where((t) => now.difference(t).inHours < 24 && !t.isAfter(now))
            .toList()
          ..sort();
    if (day.isEmpty) return null;
    if (day.length >= perDay) {
      return 'Four doses were given in the last 24 hours. Do not give more. Call your doctor.';
    }
    final wait = const Duration(hours: gapHours) - now.difference(day.last);
    return wait > Duration.zero
        ? 'The last dose was less than 4 hours ago. Wait before giving another.'
        : null;
  }
}
