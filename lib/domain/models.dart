import 'places.dart';

// Plain data. Everything serialises to JSON so the same shapes can be stored on
// the device today and sent to a server later.

typedef Json = Map<String, dynamic>;

DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// Whole calendar days from [a] to [b]; safe across clock changes.
int daysBetween(DateTime a, DateTime b) => DateTime.utc(
  b.year,
  b.month,
  b.day,
).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

DateTime? _d(Object? v) => v == null ? null : DateTime.parse(v as String);
T _e<T extends Enum>(List<T> all, Object? v) =>
    all.firstWhere((e) => e.name == v, orElse: () => all.first);
List<T> _l<T>(Object? v, T Function(Json) f) =>
    ((v as List?) ?? []).map((e) => f(Map<String, dynamic>.from(e))).toList();

enum Sex { girl, boy, unset }

enum MemberRole { mother, child }

Map<String, DateTime> _days(Object? v) => ((v as Map?) ?? {}).map(
  (k, v) => MapEntry(k as String, DateTime.parse(v as String)),
);

class Member {
  Member({
    required this.id,
    required this.name,
    required this.role,
    this.dob,
    this.sex = Sex.unset,
    this.edd,
    this.birthDate,
    this.blood = '',
    this.allergies = '',
    this.conditions = '',
    this.pretermWeeks,
    this.pretermDays = 0,
    this.bornAt,
    this.birthId,
    this.babies = 1,
    this.photo = '',
    Map<String, DateTime>? done,
    Map<String, DateTime>? skipped,
    Set<String>? extras,
  }) : done = done ?? {},
       skipped = skipped ?? {},
       extras = extras ?? {};

  final String id;
  String name;
  final MemberRole role;
  DateTime? dob;
  Sex sex;

  /// Due date while pregnant.
  DateTime? edd;

  /// For a mother: date of the most recent birth, which starts postnatal care.
  DateTime? birthDate;
  String blood, allergies, conditions;

  /// Weeks at birth when born before 37 weeks.
  int? pretermWeeks;

  /// Days beyond those weeks, 0 to 6.
  int pretermDays;

  /// Minutes after midnight on the day of birth, when the family noted it.
  int? bornAt;

  /// The same for all children of one birth, whose birthdays may differ:
  /// one twin can arrive just before midnight and the other just after.
  String? birthId;

  /// How many babies she is expecting: 2 for twins, 3 for triplets.
  int babies;

  /// A small square profile photo as Base64 text. Empty shows a drawn face.
  String photo;

  /// Care-plan item id -> date completed.
  final Map<String, DateTime> done;

  /// Care-plan item id -> the day the family chose to skip it, after saying
  /// they understand the risk.
  final Map<String, DateTime> skipped;

  /// Vaccines only some children need, added because a doctor advised them.
  final Set<String> extras;

  /// Forgets everything ticked or skipped in these parts of the plan.
  void clearPlan(List<String> parts) {
    bool gone(String k, DateTime _) => parts.any(k.startsWith);
    done.removeWhere(gone);
    skipped.removeWhere(gone);
  }

  bool get isChild => role == MemberRole.child;
  bool get isPregnant => edd != null;
  bool get rhNegative => blood.endsWith('-');

  Json toJson() => {
    'id': id,
    'name': name,
    'role': role.name,
    'dob': dob?.toIso8601String(),
    'sex': sex.name,
    'edd': edd?.toIso8601String(),
    'birthDate': birthDate?.toIso8601String(),
    'blood': blood,
    'allergies': allergies,
    'conditions': conditions,
    'pretermWeeks': pretermWeeks,
    'pretermDays': pretermDays,
    'bornAt': ?bornAt,
    'birthId': ?birthId,
    'babies': babies,
    'photo': photo,
    'done': done.map((k, v) => MapEntry(k, v.toIso8601String())),
    'skipped': skipped.map((k, v) => MapEntry(k, v.toIso8601String())),
    'extras': extras.toList(),
  };
  static Member of(Json j) => Member(
    id: j['id'],
    name: j['name'],
    role: _e(MemberRole.values, j['role']),
    dob: _d(j['dob']),
    sex: _e(Sex.values, j['sex']),
    edd: _d(j['edd']),
    birthDate: _d(j['birthDate']),
    blood: j['blood'] ?? '',
    allergies: j['allergies'] ?? '',
    conditions: j['conditions'] ?? '',
    pretermWeeks: j['pretermWeeks'],
    pretermDays: j['pretermDays'] ?? 0,
    bornAt: j['bornAt'],
    birthId: j['birthId'],
    babies: j['babies'] ?? 1,
    photo: j['photo'] ?? '',
    done: _days(j['done']),
    skipped: _days(j['skipped']),
    extras: {...((j['extras'] as List?) ?? []).cast<String>()},
  );
}

/// One baby of a birth, as the family wrote it down.
class Newborn {
  const Newborn({
    this.photo = '',
    this.name = '',
    this.sex = Sex.unset,
    this.kg,
    this.on,
    this.at,
  });

  /// As on [Member].
  final String photo;
  final String name;
  final Sex sex;
  final double? kg;

  /// This baby’s own day and minute of birth, when they are not the first’s.
  final DateTime? on;
  final int? at;
}

/// Weeks and days at birth for a baby born [later] days after the first one,
/// or null from 37 weeks on.
(int, int)? earlyBy(int? weeks, int days, int later) {
  if (weeks == null) return null;
  final n = weeks * 7 + days + later;
  return n >= 259 ? null : (n ~/ 7, n % 7);
}

class Caregiver {
  Caregiver(this.name, this.relation, this.phone, this.canBook);
  final String name, relation, phone;
  bool canBook;
  Json toJson() => {'n': name, 'r': relation, 'p': phone, 'b': canBook};
  static Caregiver of(Json j) => Caregiver(j['n'], j['r'], j['p'], j['b']);
}

class Family {
  Family({
    required this.id,
    required this.name,
    required this.phone,
    required this.city,
    String? state,
    this.address = '',
    this.governmentSchedule = false,
    List<Member>? members,
    List<Caregiver>? caregivers,
    Set<String>? saved,
  }) : state = state ?? stateOf(city),
       members = members ?? [],
       caregivers = caregivers ?? [],
       saved = saved ?? {};

  final String id;
  String name, phone, city, state, address;

  /// National Immunisation Schedule instead of the IAP schedule.
  bool governmentSchedule;
  final List<Member> members;
  final List<Caregiver> caregivers;
  final Set<String> saved;

  Member? member(String id) {
    for (final m in members) {
      if (m.id == id) return m;
    }
    return null;
  }

  Member? get mother {
    for (final m in members) {
      if (!m.isChild) return m;
    }
    return null;
  }

  Iterable<Member> get children => members.where((m) => m.isChild);

  /// Grown-ups first and then the children, so twins stand together.
  List<Member> get inOrder => [
    ...members.where((m) => !m.isChild),
    ...children,
  ];

  Json toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'city': city,
    'state': state,
    'address': address,
    'gov': governmentSchedule,
    'members': [for (final m in members) m.toJson()],
    'caregivers': [for (final m in caregivers) m.toJson()],
    'saved': saved.toList(),
  };
  static Family of(Json j) => Family(
    id: j['id'],
    name: j['name'],
    phone: j['phone'],
    city: j['city'],
    state: j['state'],
    address: j['address'] ?? '',
    governmentSchedule: j['gov'] ?? false,
    members: _l(j['members'], Member.of),
    caregivers: _l(j['caregivers'], Caregiver.of),
    saved: {...((j['saved'] as List?) ?? []).cast<String>()},
  );
}

enum Mode { clinic, home, video }

extension ModeText on Mode {
  String get label => switch (this) {
    Mode.clinic => 'At the clinic',
    Mode.home => 'At home',
    Mode.video => 'Video call',
  };
}

/// What a provider supplies decides which workspace they get.
enum ProviderKind { person, lab, shop, clinic }

enum Verification { draft, submitted, changes, live, paused }

/// `45 min`, `4 hours`.
String lasts(int minutes) => minutes >= 120 && minutes % 60 == 0
    ? '${minutes ~/ 60} hours'
    : '$minutes min';

class Service {
  Service({
    required this.id,
    required this.name,
    required this.price,
    this.minutes = 20,
    this.mode = Mode.clinic,
    this.note = '',
  });
  final String id;
  String name, note;
  int price, minutes;
  Mode mode;
  Json toJson() => {
    'id': id,
    'name': name,
    'price': price,
    'min': minutes,
    'mode': mode.name,
    'note': note,
  };
  static Service of(Json j) => Service(
    id: j['id'],
    name: j['name'],
    price: j['price'],
    minutes: j['min'],
    mode: _e(Mode.values, j['mode']),
    note: j['note'] ?? '',
  );
}

class Provider {
  Provider({
    required this.id,
    required this.name,
    required this.kind,
    required this.specialty,
    required this.city,
    String? state,
    this.area = '',
    this.qualification = '',
    this.registration = '',
    this.years = 0,
    this.about = '',
    this.place = '',
    this.phone = '',
    this.upi = '',
    this.clinicId,
    this.status = Verification.draft,
    this.reviewNote = '',
    this.sample = false,
    this.submittedAt,
    this.checkedOn,
    List<String>? languages,
    List<Service>? services,
    Map<int, List<int>>? hours,
    Set<String>? blocked,
  }) : state = state ?? stateOf(city),
       languages = languages ?? languagesOf(state ?? stateOf(city)),
       services = services ?? [],
       hours = hours ?? {},
       blocked = blocked ?? {};

  final String id;
  String name,
      specialty,
      city,
      state,
      area,
      qualification,
      registration,
      about,
      place;
  String phone;

  /// Where families pay this provider directly, like `clinic@bank`.
  String upi;
  final ProviderKind kind;
  int years;
  String? clinicId;
  Verification status;
  String reviewNote;
  final bool sample;
  DateTime? submittedAt;

  /// When the Bridgr team last saw the papers of someone who minds children.
  DateTime? checkedOn;
  List<String> languages;
  final List<Service> services;

  /// ISO weekday -> [start, end, start, end...] in minutes from midnight.
  final Map<int, List<int>> hours;

  /// `yyyy-MM-dd` for a day off, `yyyy-MM-ddTHH:mm` for one slot.
  final Set<String> blocked;

  bool get isLive => status == Verification.live;
  Set<Mode> get modes => {for (final s in services) s.mode};
  int get fromPrice => services.isEmpty
      ? 0
      : services.map((s) => s.price).reduce((a, b) => a < b ? a : b);

  Json toJson() => {
    'id': id,
    'name': name,
    'kind': kind.name,
    'specialty': specialty,
    'city': city,
    'state': state,
    'area': area,
    'qualification': qualification,
    'registration': registration,
    'years': years,
    'about': about,
    'place': place,
    'phone': phone,
    'upi': upi,
    'clinicId': clinicId,
    'status': status.name,
    'reviewNote': reviewNote,
    'sample': sample,
    'submittedAt': submittedAt?.toIso8601String(),
    'checkedOn': checkedOn?.toIso8601String(),
    'languages': languages,
    'services': [for (final s in services) s.toJson()],
    'hours': hours.map((k, v) => MapEntry('$k', v)),
    'blocked': blocked.toList(),
  };
  static Provider of(Json j) => Provider(
    id: j['id'],
    name: j['name'],
    kind: _e(ProviderKind.values, j['kind']),
    specialty: j['specialty'],
    city: j['city'],
    state: j['state'],
    area: j['area'] ?? '',
    qualification: j['qualification'] ?? '',
    registration: j['registration'] ?? '',
    years: j['years'] ?? 0,
    about: j['about'] ?? '',
    place: j['place'] ?? '',
    phone: j['phone'] ?? '',
    upi: j['upi'] ?? '',
    clinicId: j['clinicId'],
    status: _e(Verification.values, j['status']),
    reviewNote: j['reviewNote'] ?? '',
    sample: j['sample'] ?? false,
    submittedAt: _d(j['submittedAt']),
    checkedOn: _d(j['checkedOn']),
    languages: ((j['languages'] as List?) ?? []).cast<String>(),
    services: _l(j['services'], Service.of),
    hours: ((j['hours'] as Map?) ?? {}).map(
      (k, v) => MapEntry(int.parse(k), (v as List).cast<int>()),
    ),
    blocked: {...((j['blocked'] as List?) ?? []).cast<String>()},
  );
}

enum BookingStatus {
  requested,
  confirmed,
  started,
  completed,
  cancelled,
  declined,
  missed,
}

extension BookingStatusX on BookingStatus {
  bool get isOpen =>
      this == BookingStatus.requested ||
      this == BookingStatus.confirmed ||
      this == BookingStatus.started;
}

enum PayWith { upi, card, atVisit }

extension PayWithText on PayWith {
  String get label => switch (this) {
    PayWith.upi => 'UPI',
    PayWith.card => 'Card',
    PayWith.atVisit => 'Pay at the visit',
  };
}

class Line {
  Line(this.name, this.price, {this.qty = 1, this.ref = ''});
  final String name, ref;
  final int price;
  int qty;
  int get total => price * qty;
  Json toJson() => {'n': name, 'p': price, 'q': qty, 'r': ref};
  static Line of(Json j) => Line(j['n'], j['p'], qty: j['q'], ref: j['r']);
}

class Booking {
  Booking({
    required this.id,
    required this.familyId,
    required this.memberId,
    required this.providerId,
    required this.lines,
    required this.start,
    required this.minutes,
    required this.mode,
    required this.createdAt,
    this.status = BookingStatus.requested,
    this.pay = PayWith.atVisit,
    this.paid = false,
    this.refunded = false,
    this.told = false,
    this.owed = false,
    this.back,
    this.address = '',
    this.reason = '',
    this.planItem,
    this.visitNote = '',
    this.commissionPct = 0,
    this.followUp,
    this.link = '',
  });
  final String id, familyId, memberId, providerId;

  /// Meeting address for a video visit, added by the provider.
  String link;
  final List<Line> lines;
  DateTime start;
  final int minutes;
  final Mode mode;
  final DateTime createdAt;
  BookingStatus status;
  PayWith pay;
  bool paid, refunded;

  /// The family says the money was sent; the provider has not confirmed yet.
  bool told;

  /// Paid straight to the provider, then cancelled in time: the provider
  /// still has to send it back.
  bool owed;

  /// How much goes back when it is not the whole amount.
  int? back;
  String address, reason, visitNote;
  String? planItem;

  /// Frozen at booking time so a later rate change never rewrites history.
  int commissionPct;
  DateTime? followUp;

  int get total => lines.fold(0, (a, l) => a + l.total);

  /// What a refund for this comes to.
  int get refund => back ?? total;

  /// What stays with the provider and Bridgr after any refund.
  int get kept => total - (owed || refunded ? refund : 0);
  int get commission => (kept * commissionPct / 100).round();
  int get net => kept - commission;
  DateTime get end => start.add(Duration(minutes: minutes));
  String get what => lines.length == 1
      ? lines.first.name
      : '${lines.first.name} and ${lines.length - 1} more';

  Json toJson() => {
    'id': id,
    'f': familyId,
    'm': memberId,
    'p': providerId,
    'lines': [for (final l in lines) l.toJson()],
    'start': start.toIso8601String(),
    'min': minutes,
    'mode': mode.name,
    'at': createdAt.toIso8601String(),
    'status': status.name,
    'pay': pay.name,
    'paid': paid,
    'refunded': refunded,
    'told': told,
    'owed': owed,
    'back': back,
    'address': address,
    'reason': reason,
    'planItem': planItem,
    'note': visitNote,
    'pct': commissionPct,
    'followUp': followUp?.toIso8601String(),
    'link': link,
  };
  static Booking of(Json j) => Booking(
    id: j['id'],
    familyId: j['f'],
    memberId: j['m'],
    providerId: j['p'],
    lines: _l(j['lines'], Line.of),
    start: _d(j['start'])!,
    minutes: j['min'],
    mode: _e(Mode.values, j['mode']),
    createdAt: _d(j['at'])!,
    status: _e(BookingStatus.values, j['status']),
    pay: _e(PayWith.values, j['pay']),
    paid: j['paid'],
    refunded: j['refunded'] ?? false,
    told: j['told'] ?? false,
    owed: j['owed'] ?? false,
    back: j['back'],
    address: j['address'] ?? '',
    reason: j['reason'] ?? '',
    planItem: j['planItem'],
    visitNote: j['note'] ?? '',
    commissionPct: j['pct'],
    followUp: _d(j['followUp']),
    link: j['link'] ?? '',
  );
}

enum OrderStatus { placed, packed, shipped, delivered, cancelled }

class Order {
  Order({
    required this.id,
    required this.familyId,
    required this.sellerId,
    required this.lines,
    required this.address,
    required this.createdAt,
    required this.commissionPct,
    this.status = OrderStatus.placed,
    this.pay = PayWith.upi,
    this.delivery = 0,
  });
  final String id, familyId, sellerId, address;
  final List<Line> lines;
  final DateTime createdAt;
  final int commissionPct, delivery;
  final PayWith pay;
  OrderStatus status;
  int get goods => lines.fold(0, (a, l) => a + l.total);
  int get total => goods + delivery;
  int get commission => (goods * commissionPct / 100).round();
  int get net => total - commission;
  Json toJson() => {
    'id': id,
    'f': familyId,
    's': sellerId,
    'lines': [for (final l in lines) l.toJson()],
    'address': address,
    'at': createdAt.toIso8601String(),
    'pct': commissionPct,
    'status': status.name,
    'pay': pay.name,
    'delivery': delivery,
  };
  static Order of(Json j) => Order(
    id: j['id'],
    familyId: j['f'],
    sellerId: j['s'],
    lines: _l(j['lines'], Line.of),
    address: j['address'],
    createdAt: _d(j['at'])!,
    commissionPct: j['pct'],
    status: _e(OrderStatus.values, j['status']),
    pay: _e(PayWith.values, j['pay']),
    delivery: j['delivery'],
  );
}

enum Shelf { mother, newborn, child, bundle }

extension ShelfText on Shelf {
  String get label => switch (this) {
    Shelf.mother => 'Mother care',
    Shelf.newborn => 'Newborn care',
    Shelf.child => 'Baby & child',
    Shelf.bundle => 'Bundles',
  };
}

class Product {
  Product({
    required this.id,
    required this.sellerId,
    required this.name,
    required this.price,
    required this.shelf,
    this.about = '',
    this.inside = const [],
    this.stages = const [],
    this.icon = 'package',
    this.stock = 20,
    this.listed = true,
  });
  final String id, sellerId;
  String icon;
  String name, about;
  int price, stock;
  final Shelf shelf;
  final List<String> inside, stages;
  bool listed;
  Json toJson() => {
    'id': id,
    's': sellerId,
    'name': name,
    'price': price,
    'shelf': shelf.name,
    'about': about,
    'inside': inside,
    'stages': stages,
    'icon': icon,
    'stock': stock,
    'listed': listed,
  };
  static Product of(Json j) => Product(
    id: j['id'],
    sellerId: j['s'],
    name: j['name'],
    price: j['price'],
    shelf: _e(Shelf.values, j['shelf']),
    about: j['about'],
    inside: (j['inside'] as List).cast<String>(),
    stages: (j['stages'] as List).cast<String>(),
    icon: j['icon'],
    stock: j['stock'],
    listed: j['listed'],
  );
}

class Review {
  Review({
    required this.id,
    required this.providerId,
    required this.bookingId,
    required this.author,
    required this.stars,
    required this.text,
    required this.at,
    this.reply = '',
    this.hidden = false,
  });
  final String id, providerId, bookingId, author, text;
  final int stars;
  final DateTime at;
  String reply;
  bool hidden;
  Json toJson() => {
    'id': id,
    'p': providerId,
    'b': bookingId,
    'author': author,
    'stars': stars,
    'text': text,
    'at': at.toIso8601String(),
    'reply': reply,
    'hidden': hidden,
  };
  static Review of(Json j) => Review(
    id: j['id'],
    providerId: j['p'],
    bookingId: j['b'],
    author: j['author'],
    stars: j['stars'],
    text: j['text'],
    at: _d(j['at'])!,
    reply: j['reply'],
    hidden: j['hidden'],
  );
}

enum RecordType { scan, lab, prescription, visit, vaccine, other, hospital }

extension RecordTypeText on RecordType {
  String get label => switch (this) {
    RecordType.scan => 'Scan',
    RecordType.lab => 'Lab report',
    RecordType.prescription => 'Prescription',
    RecordType.visit => 'Visit note',
    RecordType.vaccine => 'Vaccine',
    RecordType.other => 'Other',
    RecordType.hospital => 'Hospital visit',
  };

  /// For a list that holds only these.
  String get many => switch (this) {
    RecordType.scan => 'Scans',
    RecordType.lab => 'Lab reports',
    RecordType.prescription => 'Prescriptions',
    RecordType.visit => 'Visit notes',
    RecordType.vaccine => 'Vaccines',
    RecordType.other => 'Other',
    RecordType.hospital => 'Hospital visits',
  };
}

class HealthRecord {
  HealthRecord({
    required this.id,
    required this.memberId,
    required this.type,
    required this.title,
    required this.date,
    this.note = '',
    this.from = '',
    this.image,
    this.kind = '',
    this.doctor = '',
    this.until,
    this.again,
  });
  final String id, memberId, title, note, from;

  /// For a hospital visit: what kind it was, and who saw them.
  final String kind, doctor;

  /// The day they went home after a stay, and the day to come back.
  final DateTime? until, again;
  final RecordType type;
  final DateTime date;

  /// Base64 photo, resized before saving.
  final String? image;
  Json toJson() => {
    'id': id,
    'm': memberId,
    'type': type.name,
    'title': title,
    'date': date.toIso8601String(),
    'note': note,
    'from': from,
    'image': image,
    if (kind.isNotEmpty) 'kind': kind,
    if (doctor.isNotEmpty) 'doctor': doctor,
    'until': ?until?.toIso8601String(),
    'again': ?again?.toIso8601String(),
  };
  static HealthRecord of(Json j) => HealthRecord(
    id: j['id'],
    memberId: j['m'],
    type: _e(RecordType.values, j['type']),
    title: j['title'],
    date: _d(j['date'])!,
    note: j['note'],
    from: j['from'],
    image: j['image'],
    kind: j['kind'] ?? '',
    doctor: j['doctor'] ?? '',
    until: _d(j['until']),
    again: _d(j['again']),
  );
}

class Measure {
  Measure(this.memberId, this.kind, this.at, this.value, [this.value2]);

  /// Set when the measure is stored on the server.
  String id = '';

  /// weight, length, head, bp, mumWeight, mood, period (first day, days of
  /// bleeding), cycle (usual length, goal), sign (which one, from [Sign]),
  /// water (glasses), strip (ovulation test, 1 or 0), loss
  final String memberId, kind;
  final DateTime at;
  final double value;
  final double? value2;
  Json toJson() => {
    'm': memberId,
    'k': kind,
    'at': at.toIso8601String(),
    'v': value,
    'w': value2,
  };
  static Measure of(Json j) => Measure(
    j['m'],
    j['k'],
    _d(j['at'])!,
    (j['v'] as num).toDouble(),
    (j['w'] as num?)?.toDouble(),
  );
}

/// Never part of what a provider can open, even when records are shared.
const privateKinds = {
  'mood',
  'period',
  'cycle',
  'sign',
  'water',
  'strip',
  'loss',
};

enum DiaryKind { feed, sleep, nappy, contraction }

class DiaryEntry {
  DiaryEntry(
    this.id,
    this.memberId,
    this.kind,
    this.start,
    this.end,
    this.detail,
  );
  final String id, memberId, detail;
  final DiaryKind kind;
  final DateTime start;
  DateTime? end;
  Json toJson() => {
    'id': id,
    'm': memberId,
    'k': kind.name,
    's': start.toIso8601String(),
    'e': end?.toIso8601String(),
    'd': detail,
  };
  static DiaryEntry of(Json j) => DiaryEntry(
    j['id'],
    j['m'],
    _e(DiaryKind.values, j['k']),
    _d(j['s'])!,
    _d(j['e']),
    j['d'],
  );
}

/// Small things a family keeps: a question for the doctor, a line on the
/// hospital-bag list, a wish for the birth, a first step, a tooth, a job
/// someone can take on. Only the family ever sees them.
enum KeepKind {
  ask,
  bag,
  wish,
  moment,
  tooth,
  task,

  /// A line or a photo for a baby not born yet.
  letter,

  /// A name on the shortlist.
  name,

  /// A first food; `who` holds how it went.
  food,

  /// A medicine that was given; `who` holds by whom.
  medicine,

  /// Money to keep ready; `who` holds the amount in rupees.
  cost,
}

class Keep {
  Keep(
    this.id,
    this.familyId,
    this.memberId,
    this.kind,
    this.text,
    this.at, {
    this.done = false,
    this.who = '',
    this.image,
  });
  final String id, familyId, memberId;
  final KeepKind kind;
  final String text;
  final DateTime at;
  bool done;

  /// Who has offered to do it.
  String who;
  final String? image;
  Json toJson() => {
    'id': id,
    'f': familyId,
    'm': memberId,
    'k': kind.name,
    't': text,
    'at': at.toIso8601String(),
    'done': done,
    'who': who,
    'image': image,
  };
  static Keep of(Json j) => Keep(
    j['id'],
    j['f'],
    j['m'],
    _e(KeepKind.values, j['k']),
    j['t'],
    _d(j['at'])!,
    done: j['done'] ?? false,
    who: j['who'] ?? '',
    image: j['image'],
  );
}

class Reminder {
  Reminder(
    this.id,
    this.familyId,
    this.memberId,
    this.title,
    this.minutes, {
    this.on = true,
    Set<String>? taken,
  }) : taken = taken ?? {};
  final String id, familyId, memberId, title;
  final int minutes;
  bool on;

  /// Dates (`yyyy-MM-dd`) ticked off.
  final Set<String> taken;
  Json toJson() => {
    'id': id,
    'f': familyId,
    'm': memberId,
    't': title,
    'min': minutes,
    'on': on,
    'taken': taken.toList(),
  };
  static Reminder of(Json j) => Reminder(
    j['id'],
    j['f'],
    j['m'],
    j['t'],
    j['min'],
    on: j['on'],
    taken: {...(j['taken'] as List).cast<String>()},
  );
}

class Message {
  Message(
    this.familyId,
    this.providerId,
    this.fromFamily,
    this.text,
    this.at, {
    this.read = false,
  });
  String id = '';
  final String familyId, providerId, text;
  final bool fromFamily;
  final DateTime at;
  bool read;
  Json toJson() => {
    'f': familyId,
    'p': providerId,
    'ff': fromFamily,
    't': text,
    'at': at.toIso8601String(),
    'r': read,
  };
  static Message of(Json j) =>
      Message(j['f'], j['p'], j['ff'], j['t'], _d(j['at'])!, read: j['r']);
}

/// Permission for one provider to read one person's records until a date.
class Grant {
  Grant(this.familyId, this.memberId, this.providerId, this.until);
  final String familyId, memberId, providerId;
  DateTime until;
  Json toJson() => {
    'f': familyId,
    'm': memberId,
    'p': providerId,
    'u': until.toIso8601String(),
  };
  static Grant of(Json j) => Grant(j['f'], j['m'], j['p'], _d(j['u'])!);
}

class Referral {
  Referral(
    this.id,
    this.familyId,
    this.memberId,
    this.fromId,
    this.toId,
    this.reason,
    this.at, {
    this.closed = false,
  });
  final String id, familyId, memberId, fromId, toId, reason;
  final DateTime at;
  bool closed;
  Json toJson() => {
    'id': id,
    'f': familyId,
    'm': memberId,
    'from': fromId,
    'to': toId,
    'why': reason,
    'at': at.toIso8601String(),
    'c': closed,
  };
  static Referral of(Json j) => Referral(
    j['id'],
    j['f'],
    j['m'],
    j['from'],
    j['to'],
    j['why'],
    _d(j['at'])!,
    closed: j['c'],
  );
}

class Alert {
  Alert(
    this.to,
    this.title,
    this.body,
    this.route,
    this.at, {
    this.read = false,
  });

  String id = '';

  /// `f:<id>`, `p:<id>` or `ops`.
  final String to, title, body, route;
  final DateTime at;
  bool read;
  Json toJson() => {
    'to': to,
    't': title,
    'b': body,
    'r': route,
    'at': at.toIso8601String(),
    'read': read,
  };
  static Alert of(Json j) =>
      Alert(j['to'], j['t'], j['b'], j['r'], _d(j['at'])!, read: j['read']);
}

/// One more message in a question, from the person or from the team.
class Turn {
  Turn(this.byTeam, this.text, this.at);
  final bool byTeam;
  final String text;
  final DateTime at;
  Json toJson() => {'b': byTeam, 't': text, 'at': at.toIso8601String()};
  static Turn of(Json j) => Turn(j['b'] == true, j['t'], _d(j['at'])!);
}

class Ticket {
  Ticket(
    this.id,
    this.from,
    this.fromName,
    this.text,
    this.at, {
    this.reply = '',
    this.open = true,
    this.topic = '',
    List<Turn>? turns,
  }) : turns = turns ?? [];
  static const topics = [
    'A booking',
    'A payment or refund',
    'An order',
    'My account',
    'Something not working',
    'Something else',
  ];
  final String id, from, fromName, text, topic;
  final DateTime at;

  /// The latest answer.
  String reply;
  bool open;

  /// Everything after the first question.
  List<Turn> turns;
  Json toJson() => {
    'id': id,
    'from': from,
    'n': fromName,
    't': text,
    'at': at.toIso8601String(),
    'reply': reply,
    'open': open,
    'topic': topic,
    'turns': [for (final x in turns) x.toJson()],
  };
  static Ticket of(Json j) => Ticket(
    j['id'],
    j['from'],
    j['n'],
    j['t'],
    _d(j['at'])!,
    reply: j['reply'],
    open: j['open'],
    topic: j['topic'] ?? '',
    turns: _l(j['turns'], Turn.of),
  );
}
