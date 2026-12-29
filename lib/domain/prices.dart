import 'care_plan.dart';
import 'models.dart';
import 'vaccines.dart';

/// One way to buy a vaccine: a brand, or two that are given together.
class Choice {
  Choice(this.brands, [String? note])
    : note = note ?? brands.map((b) => b.note).join(', ');
  final List<Brand> brands;
  final String note;
  String get name => brands.map((b) => b.name).join(' + ');
  int get low => brands.fold(0, (a, b) => a + b.low);
  int get high => brands.fold(0, (a, b) => a + b.high);
  String get price => rupees(low, high);
}

/// Something bought at a visit, with the brands to choose from.
class Shot {
  const Shot(this.id, this.name, this.names, {this.about});
  final String id, name;

  /// Brand names as they stand in [vaccineInfo]; `+` joins two.
  final List<String> names;

  /// The page that explains it.
  final String? about;

  List<Choice> optionsFor(Sex sex) => [
    for (final n in names)
      // The licence of this one in India is for girls and women.
      if (!(n == 'Gardasil' && sex == Sex.boy))
        Choice([for (final x in n.split('+')) _brand(x)]),
  ];
}

Brand _brand(String name) => vaccineInfo
    .expand((v) => v.brands)
    .firstWhere((b) => b.name == name || b.name.startsWith('$name,'));

const shots = <Shot>[
  Shot('bcg', 'BCG', ['BCG'], about: 'bcg'),
  Shot('hepb', 'Hepatitis B, birth dose', [
    'Revac-B Plus',
    'GeneVac-B',
  ], about: 'hepb'),
  Shot('six', '6-in-1, or 5-in-1 with polio', [
    'Easyfive-TT+Poliovac',
    'Pentavac+Poliovac',
    'Easy Six',
    'Infanrix Hexa',
    'Hexaxim',
  ], about: 'dtp'),
  Shot('rota', 'Rotavirus', [
    'Rotavac 5D',
    'RotaTeq',
    'Rotarix',
  ], about: 'rota'),
  Shot('pcv', 'Pneumococcal (PCV)', [
    'Pneumosil',
    'Synflorix',
    'PneumoShield 14',
    'Prevenar 13',
    'Prevenar 20',
  ], about: 'pcv'),
  Shot('flu', 'Flu', ['Vaxiflu', 'Fluarix', 'Influvac Tetra'], about: 'flu'),
  Shot('tcv', 'Typhoid (TCV)', [
    'Typbar-TCV',
    'Typhibev',
    'Zyvac TCV',
  ], about: 'tcv'),
  Shot('mmr', 'Measles, mumps, rubella (MMR)', [
    'Tresivac',
    'Priorix',
  ], about: 'mmr'),
  Shot('hepa', 'Hepatitis A', [
    'Biovac-A',
    'Avaxim 80U',
    'Havrix 720 Junior',
  ], about: 'hepa'),
  Shot('var', 'Chickenpox', ['Varilrix', 'Nexipox', 'Variped'], about: 'var'),
  Shot('boost', 'Booster at 16 to 18 months', [
    'Easyfive-TT+Poliovac',
    'Pentavac+Poliovac',
    'Pentaxim',
    'Infanrix Hexa',
    'Hexaxim',
  ], about: 'dtp'),
  Shot('boost2', 'Booster at 4 to 6 years', ['Tetraxim'], about: 'dtp'),
  Shot('hpv', 'HPV', ['Cervavac', 'Gardasil', 'Gardasil 9'], about: 'hpv'),
  Shot('tdap', 'Tdap at 10 years', ['Adacel', 'Boostrix'], about: 'tdap'),
  Shot('td', 'Td or Tdap at 16 years', [
    'Td-Vac',
    'Adacel',
    'Boostrix',
  ], about: 'tdap'),
  Shot('je', 'Japanese encephalitis (JE)', ['Jeev', 'Jenvac'], about: 'je'),
  Shot('mcv', 'Meningococcal (MCV)', ['Menveo', 'Menactra'], about: 'mcv'),
  Shot('ppsv', 'Pneumococcal (PPSV23)', [
    'Pneumovax 23',
    'Nukovax 23',
  ], about: 'ppsv'),
  Shot('cholera', 'Cholera', ['Hillchol'], about: 'cholera'),
];

Shot shotOf(String id) => shots.firstWhere((s) => s.id == id);

/// What is bought at each step of the IAP plan.
List<String> _bought(String id) => switch (id) {
  'v.birth' => ['bcg', 'hepb'],
  'v.6w' || 'v.10w' || 'v.14w' => ['six', 'rota', 'pcv'],
  'v.typhoid' => ['tcv'],
  'v.9m' => ['mmr'],
  'v.12m' => ['hepa'],
  'v.15m' => ['mmr', 'var', 'pcv'],
  'v.16m' => ['boost'],
  'v.18m' => ['var', 'hepa'],
  'v.4y' => ['boost2', 'mmr'],
  'v.hpv' || 'v.hpv2' => ['hpv'],
  'v.10y' => ['tdap'],
  'v.16y' => ['td'],
  'v.je1' || 'v.je2' => ['je'],
  'v.mcv1' || 'v.mcv2' => ['mcv'],
  'v.ppsv' => ['ppsv'],
  'v.chol1' || 'v.chol2' => ['cholera'],
  'v.6m' || 'v.7m' => ['flu'],
  _ when id.startsWith('v.flu') => ['flu'],
  _ => const [],
};

/// Not on the government list, so a family using it still pays for these.
const _neverAtCentre = {
  'flu', 'tcv', 'hepa', 'var', 'mcv', 'ppsv', 'cholera', //
};

/// Lowest and highest, in rupees.
typedef Span = (int, int);
Span _add(Span a, Span b) => (a.$1 + b.$1, a.$2 + b.$2);

class PriceVisit {
  PriceVisit(this.item, this.shots, this.cost, {this.centre = false});
  final PlanItem item;
  final List<Shot> shots;
  final Span cost;

  /// Given at a government centre, with nothing to pay.
  final bool centre;
}

/// What a child’s vaccines are likely to cost from today.
class PricePlan {
  PricePlan(
    this.member,
    DateTime now, {
    this.government = false,
    this.chosen = const {},
    this.fee = 0,
    this.babies = 1,
  }) : today = day(now) {
    final paid = [
      for (final i in CarePlan.forMember(member, government: false))
        if (_bought(i.id).isNotEmpty) i,
    ];
    final seen = <String>{};
    void put(PlanItem i, List<String> ids, {bool centre = false}) {
      if (!i.isOpen || !seen.add('${i.id}/$centre')) return;
      final late = i.to.isBefore(today);
      if (late && i.id.startsWith('v.flu')) return;
      final keep = [
        for (final x in ids)
          if (!late || _stillWorth(x)) shotOf(x),
      ];
      if (keep.isEmpty && !centre) return;
      (late ? missed : coming).add(
        PriceVisit(i, keep, centre ? (0, 0) : _visit(i, keep), centre: centre),
      );
    }

    if (government) {
      for (final i in CarePlan.forMember(member, government: true)) {
        if (i.kind != PlanKind.vaccine || !i.id.startsWith('v.')) continue;
        if (!_bought(i.id).any(_neverAtCentre.contains) || i.id == 'v.15m') {
          put(i, const [], centre: true);
        }
      }
      for (final i in paid) {
        put(i, [
          for (final x in _bought(i.id))
            if (_neverAtCentre.contains(x) ||
                (x == 'hpv' && member.sex == Sex.boy))
              x,
        ]);
      }
    } else {
      for (final i in paid) {
        put(i, _bought(i.id));
      }
    }
    int byDate(PriceVisit a, PriceVisit b) =>
        a.item.from.compareTo(b.item.from);
    coming.sort(byDate);
    missed.sort(byDate);
  }

  final Member member;
  final DateTime today;
  final bool government;

  /// Brand picked for each [Shot], by its id.
  final Map<String, String> chosen;

  /// What the clinic adds for each visit, and how many babies are due.
  final int fee, babies;
  final List<PriceVisit> coming = [], missed = [];

  /// Rotavirus is never started or finished late, and the others stop being
  /// useful for a healthy child after an age.
  bool _stillWorth(String shot) {
    final months = daysBetween(member.dob!, today) / 30.4375;
    return switch (shot) {
      'rota' => months < 8,
      'hepb' => false,
      'pcv' => months < 60,
      'six' || 'boost' => months < 84,
      _ => true,
    };
  }

  Choice? pick(Shot s) {
    for (final c in s.optionsFor(member.sex)) {
      if (c.name == chosen[s.id]) return c;
    }
    return null;
  }

  /// Doses of one choice at one visit. Some brands need fewer.
  int doses(Shot s, Choice c, PlanItem i) {
    if (c.name == 'Rotarix' && i.id == 'v.14w') return 0;
    if (c.name == 'Biovac-A' && i.id == 'v.18m') return 0;
    // Three in all from the fifteenth birthday.
    if (s.id == 'hpv' && i.id == 'v.hpv') {
      final from = i.from.isAfter(today) ? i.from : today;
      final b = member.dob!;
      if (!from.isBefore(DateTime(b.year + 15, b.month, b.day))) {
        return member.sex == Sex.boy ? 2 : 3;
      }
    }
    return 1;
  }

  List<Choice> _open(Shot s) {
    final p = pick(s);
    return p == null ? s.optionsFor(member.sex) : [p];
  }

  /// What one vaccine costs at one visit, for one child.
  Span priceAt(PlanItem i, Shot s) {
    final all = [
      for (final c in _open(s))
        if (doses(s, c, i) case final n when n > 0) (c.low * n, c.high * n),
    ];
    return all.isEmpty ? (0, 0) : _widest(all);
  }

  Span _visit(PlanItem i, List<Shot> l) {
    var sum = (0, 0);
    for (final s in l) {
      sum = _add(sum, priceAt(i, s));
    }
    if (sum.$2 > 0) sum = _add(sum, (fee, fee));
    return (sum.$1 * babies, sum.$2 * babies);
  }

  static Span _widest(Iterable<Span> l) => l.reduce(
    (a, b) => (a.$1 < b.$1 ? a.$1 : b.$1, a.$2 > b.$2 ? a.$2 : b.$2),
  );

  /// Added up brand by brand, so a course that needs fewer doses counts once.
  Span total(Iterable<PriceVisit> visits) {
    final l = visits.where((v) => !v.centre).toList();
    var sum = (0, 0);
    for (final s in shotsIn(l)) {
      sum = _add(
        sum,
        _widest([
          for (final c in _open(s))
            () {
              var n = 0;
              for (final v in l) {
                if (v.shots.contains(s)) n += doses(s, c, v.item);
              }
              return (c.low * n, c.high * n);
            }(),
        ]),
      );
    }
    final f = fee * l.where((v) => v.cost.$2 > 0).length;
    sum = _add(sum, (f, f));
    return (sum.$1 * babies, sum.$2 * babies);
  }

  List<Shot> shotsIn(Iterable<PriceVisit> l) => [
    for (final s in shots)
      if (l.any((v) => v.shots.contains(s))) s,
  ];

  /// Doses still to buy of one vaccine: fewest and most.
  Span left(Shot s) => _widest([
    for (final c in _open(s))
      if (dosesLeft(s, c) case final n) (n, n),
  ]);

  /// Doses still to buy if this brand is picked.
  int dosesLeft(Shot s, Choice c) => coming.fold(
    0,
    (n, v) => v.shots.contains(s) ? n + doses(s, c, v.item) : n,
  );

  /// The vaccines still to buy, the one needed first at the top.
  List<Shot> get toBuy => [
    ...{for (final v in coming) ...v.shots},
  ];

  List<PriceVisit> before(DateTime d) => [
    for (final v in coming)
      if (v.item.from.isBefore(d)) v,
  ];
}

String span(Span s) => s.$2 == 0 ? '₹0' : rupees(s.$1, s.$2);
