import 'models.dart';

/// The parts of running Bridgr. What someone may change follows from these;
/// `server/firestore.rules` checks the same names.
enum Area { onboard, bookings, shop, money, support, safety, notices, team }

extension AreaText on Area {
  String get label => switch (this) {
    Area.onboard => 'Onboarding',
    Area.bookings => 'Appointments',
    Area.shop => 'Orders',
    Area.money => 'Payments',
    Area.support => 'Support',
    Area.safety => 'Safety',
    Area.notices => 'Notices and app',
    Area.team => 'Team',
  };
  String get does => switch (this) {
    Area.onboard => 'Invite, check and approve providers',
    Area.bookings => 'Confirm, move and cancel appointments',
    Area.shop => 'Follow orders and listings',
    Area.money => 'Refunds, fee bills and rates',
    Area.support => 'Answer questions',
    Area.safety => 'Reports, reviews and pausing accounts',
    Area.notices => 'Tell people things, and switch parts of the app off',
    Area.team => 'Invite colleagues and choose what they can do',
  };

  /// Which areas may open this one's lists. Someone answering a question has to
  /// see the appointment it is about, but cannot change it.
  Set<Area> get openTo => switch (this) {
    Area.bookings => const {
      Area.bookings,
      Area.support,
      Area.money,
      Area.safety,
    },
    Area.shop => const {Area.shop, Area.support, Area.money},
    _ => {this},
  };
}

enum TeamRole {
  owner,
  manager,
  onboarding,
  desk,
  payments,
  support,
  safety,
  viewer,
}

extension TeamRoleText on TeamRole {
  String get label => switch (this) {
    TeamRole.owner => 'Owner',
    TeamRole.manager => 'Manager',
    TeamRole.onboarding => 'Onboarding',
    TeamRole.desk => 'Appointments desk',
    TeamRole.payments => 'Payments',
    TeamRole.support => 'Support',
    TeamRole.safety => 'Trust and safety',
    TeamRole.viewer => 'Viewer',
  };
  String get does => switch (this) {
    TeamRole.owner => 'Everything, and the only one who can make owners',
    TeamRole.manager => 'Everything except owners',
    TeamRole.onboarding => 'Brings providers in and checks them',
    TeamRole.desk => 'Helps with appointments and orders',
    TeamRole.payments => 'Refunds, fee bills and rates',
    TeamRole.support => 'Answers families and providers',
    TeamRole.safety => 'Handles reports and reviews',
    TeamRole.viewer => 'Can look at everything, change nothing',
  };
  Set<Area> get areas => switch (this) {
    TeamRole.owner || TeamRole.manager => {...Area.values},
    TeamRole.onboarding => {Area.onboard},
    TeamRole.desk => {Area.bookings, Area.shop},
    TeamRole.payments => {Area.money},
    TeamRole.support => {Area.support},
    TeamRole.safety => {Area.safety},
    TeamRole.viewer => {},
  };
}

DateTime? _d(Object? v) => v == null ? null : DateTime.parse(v as String);
T _e<T extends Enum>(List<T> all, Object? v, T or) =>
    all.firstWhere((e) => e.name == v, orElse: () => or);
Set<Area> _areas(Object? v) => {
  for (final a in Area.values)
    if (v is List && v.contains(a.name)) a,
};
List<String> _names(Set<Area> v) => [
  for (final a in Area.values)
    if (v.contains(a)) a.name,
];

/// Someone who works at Bridgr.
class Staff {
  Staff({
    required this.id,
    required this.name,
    this.email = '',
    this.role = TeamRole.viewer,
    Set<Area>? areas,
    Set<String>? squads,
    this.active = true,
    this.since,
  }) : areas = areas ?? {...role.areas},
       squads = squads ?? {};
  final String id;
  String name, email;
  TeamRole role;
  Set<Area> areas;
  Set<String> squads;
  bool active;
  DateTime? since;

  bool get isOwner => active && role == TeamRole.owner;
  bool can(Area a) => active && (isOwner || areas.contains(a));
  bool sees(Area a) =>
      active &&
      (isOwner ||
          role == TeamRole.viewer ||
          areas.any((x) => a.openTo.contains(x)));

  /// The role's usual areas were changed by hand.
  bool get custom =>
      role != TeamRole.owner &&
      !(areas.length == role.areas.length && areas.containsAll(role.areas));

  Json toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role.name,
    'areas': _names(areas),
    'squads': squads.toList(),
    'active': active,
    'since': since?.toIso8601String(),
  };

  /// The first owner is added by hand in the Firebase console, where a bare
  /// entry is enough.
  static Staff of(Json j) => Staff(
    id: j['id'] ?? '',
    name: j['name'] ?? 'Owner',
    email: j['email'] ?? '',
    role: _e(TeamRole.values, j['role'] ?? 'owner', TeamRole.viewer),
    areas: _areas(j['areas']),
    squads: {...((j['squads'] as List?) ?? []).cast<String>()},
    active: j['active'] ?? true,
    since: _d(j['since']),
  );
}

/// A code that lets one colleague in, with the role already decided.
class StaffInvite {
  StaffInvite(
    this.code,
    this.name,
    this.role,
    this.areas,
    this.squads,
    this.until,
  );
  final String code, name;
  final TeamRole role;
  final Set<Area> areas;
  final Set<String> squads;
  final DateTime until;
  String get spaced => code.length < 12
      ? code
      : '${code.substring(0, 4)}-${code.substring(4, 8)}-${code.substring(8)}';
  Json toJson() => {
    'code': code,
    'name': name,
    'role': role.name,
    'areas': _names(areas),
    'squads': squads.toList(),
    'until': until.toIso8601String(),
  };
  static StaffInvite of(Json j) => StaffInvite(
    j['code'],
    j['name'] ?? '',
    _e(TeamRole.values, j['role'], TeamRole.viewer),
    _areas(j['areas']),
    {...((j['squads'] as List?) ?? []).cast<String>()},
    _d(j['until'])!,
  );
}

/// A team inside Bridgr: people who share one kind of work.
class Squad {
  Squad(this.id, this.name, {this.about = '', this.lead = '', this.area});
  final String id;
  String name, about, lead;

  /// New work of this kind goes to this team.
  Area? area;
  Json toJson() => {
    'id': id,
    'name': name,
    'about': about,
    'lead': lead,
    'area': area?.name,
  };
  static Squad of(Json j) => Squad(
    j['id'],
    j['name'],
    about: j['about'] ?? '',
    lead: j['lead'] ?? '',
    area: _areas([j['area']]).firstOrNull,
  );
}

class CaseNote {
  CaseNote(this.by, this.text, this.at);
  final String by, text;
  final DateTime at;
  Json toJson() => {'by': by, 't': text, 'at': at.toIso8601String()};
  static CaseNote of(Json j) => CaseNote(j['by'], j['t'], _d(j['at'])!);
}

enum CaseState { open, waiting, done }

/// Who is on something, by when, and what the team has said about it. One for
/// each provider, appointment, refund, question or report that needs work, and
/// for plain tasks.
class Case {
  Case({
    required this.id,
    required this.area,
    required this.title,
    required this.route,
    required this.at,
    this.state = CaseState.open,
    this.who = '',
    this.squad = '',
    this.urgent = false,
    this.due,
    List<CaseNote>? notes,
    Set<String>? ticks,
  }) : notes = notes ?? [],
       ticks = ticks ?? {};
  final String id, route;
  final Area area;
  final DateTime at;
  String title, who, squad;
  CaseState state;
  bool urgent;
  DateTime? due;
  List<CaseNote> notes;

  /// Checks already made, so a colleague can carry on.
  Set<String> ticks;

  bool get isTask => id.startsWith('task_');
  bool lateAt(DateTime now) =>
      state != CaseState.done && due != null && due!.isBefore(day(now));

  Json toJson() => {
    'id': id,
    'area': area.name,
    'title': title,
    'route': route,
    'at': at.toIso8601String(),
    'state': state.name,
    'who': who,
    'squad': squad,
    'urgent': urgent,
    'due': due?.toIso8601String(),
    'notes': [for (final n in notes) n.toJson()],
    'ticks': ticks.toList(),
  };
  static Case of(Json j) => Case(
    id: j['id'],
    area: _e(Area.values, j['area'], Area.support),
    title: j['title'],
    route: j['route'] ?? '',
    at: _d(j['at'])!,
    state: _e(CaseState.values, j['state'], CaseState.open),
    who: j['who'] ?? '',
    squad: j['squad'] ?? '',
    urgent: j['urgent'] ?? false,
    due: _d(j['due']),
    notes: [
      for (final n in (j['notes'] as List?) ?? const [])
        CaseNote.of(Map<String, dynamic>.from(n)),
    ],
    ticks: {...((j['ticks'] as List?) ?? []).cast<String>()},
  );
}

/// One line of who did what. Never changed or removed.
class LogLine {
  LogLine(
    this.id,
    this.by,
    this.name,
    this.area,
    this.what,
    this.at, [
    this.route = '',
  ]);
  final String id, by, name, what, route;
  final Area area;
  final DateTime at;
  Json toJson() => {
    'id': id,
    'by': by,
    'name': name,
    'area': area.name,
    'what': what,
    'at': at.toIso8601String(),
    'route': route,
  };
  static LogLine of(Json j) => LogLine(
    j['id'],
    j['by'],
    j['name'],
    _e(Area.values, j['area'], Area.team),
    j['what'],
    _d(j['at'])!,
    j['route'] ?? '',
  );
}

enum LeadStage { found, talking, invited, joined, no }

extension LeadStageText on LeadStage {
  String get label => switch (this) {
    LeadStage.found => 'To contact',
    LeadStage.talking => 'Talking',
    LeadStage.invited => 'Invited',
    LeadStage.joined => 'Joined',
    LeadStage.no => 'Not now',
  };
}

/// A doctor, lab, clinic or seller we would like on Bridgr.
class Lead {
  Lead({
    required this.id,
    required this.name,
    required this.specialty,
    required this.city,
    required this.state,
    required this.at,
    this.phone = '',
    this.email = '',
    this.from = '',
    this.stage = LeadStage.found,
    this.next,
  });
  final String id;
  String name, specialty, city, state, phone, email, from;
  LeadStage stage;
  final DateTime at;

  /// When to get back to them.
  DateTime? next;
  Json toJson() => {
    'id': id,
    'name': name,
    'specialty': specialty,
    'city': city,
    'state': state,
    'phone': phone,
    'email': email,
    'from': from,
    'stage': stage.name,
    'at': at.toIso8601String(),
    'next': next?.toIso8601String(),
  };
  static Lead of(Json j) => Lead(
    id: j['id'],
    name: j['name'],
    specialty: j['specialty'],
    city: j['city'] ?? '',
    state: j['state'] ?? '',
    phone: j['phone'] ?? '',
    email: j['email'] ?? '',
    from: j['from'] ?? '',
    stage: _e(LeadStage.values, j['stage'], LeadStage.found),
    at: _d(j['at'])!,
    next: _d(j['next']),
  );
}

/// What someone told us is wrong: with a provider, a message, a review, or a
/// visit they want their money back for.
class Report {
  Report({
    required this.id,
    required this.area,
    required this.from,
    required this.fromName,
    required this.about,
    required this.aboutName,
    required this.why,
    required this.at,
    this.text = '',
    this.open = true,
    this.answer = '',
  });

  /// [Area.money] for a refund, or else [Area.safety].
  final Area area;

  /// `f:<id>` or `p:<id>`.
  final String id, from, fromName;

  /// `p:<id>`, `f:<id>`, `b:<booking>`, `v:<review>` or `x:<product>`.
  final String about, aboutName, why, text;
  final DateTime at;
  bool open;
  String answer;
  String get ref => about.substring(2);
  Json toJson() => {
    'id': id,
    'area': area.name,
    'from': from,
    'n': fromName,
    'about': about,
    'an': aboutName,
    'why': why,
    't': text,
    'at': at.toIso8601String(),
    'open': open,
    'answer': answer,
  };
  static Report of(Json j) => Report(
    id: j['id'],
    area: _e(Area.values, j['area'], Area.safety),
    from: j['from'],
    fromName: j['n'],
    about: j['about'],
    aboutName: j['an'] ?? '',
    why: j['why'],
    text: j['t'] ?? '',
    at: _d(j['at'])!,
    open: j['open'] ?? true,
    answer: j['answer'] ?? '',
  );
}

enum BillState { due, said, paid, waived }

extension BillStateText on BillState {
  String get label => switch (this) {
    BillState.due => 'Due',
    BillState.said => 'Says paid',
    BillState.paid => 'Settled',
    BillState.waived => 'Waived',
  };
}

/// One provider's month with Bridgr: what was sold, and what is owed to whom.
class Bill {
  Bill({
    required this.id,
    required this.providerId,
    required this.month,
    required this.sales,
    required this.fee,
    required this.held,
    required this.due,
    this.state = BillState.due,
    this.ref = '',
    this.paidOn,
  });
  final String id, providerId;

  /// The first day of the month it covers.
  final DateTime month, due;

  /// Rupees. [held] is what families paid through Bridgr, which is nothing
  /// while providers are paid directly.
  final int sales, fee, held;
  BillState state;

  /// The UPI or bank reference.
  String ref;
  DateTime? paidOn;

  /// More than zero: the provider pays Bridgr. Less: Bridgr pays the provider.
  int get owes => fee - held;
  bool lateAt(DateTime now) =>
      (state == BillState.due || state == BillState.said) &&
      due.isBefore(day(now));
  Json toJson() => {
    'id': id,
    'p': providerId,
    'month': month.toIso8601String(),
    'sales': sales,
    'fee': fee,
    'held': held,
    'due': due.toIso8601String(),
    'state': state.name,
    'ref': ref,
    'paidOn': paidOn?.toIso8601String(),
  };
  static Bill of(Json j) => Bill(
    id: j['id'],
    providerId: j['p'],
    month: _d(j['month'])!,
    sales: j['sales'],
    fee: j['fee'],
    held: j['held'] ?? 0,
    due: _d(j['due'])!,
    state: _e(BillState.values, j['state'], BillState.due),
    ref: j['ref'] ?? '',
    paidOn: _d(j['paidOn']),
  );
}

/// Something Bridgr tells everyone, shown at the top of their first page.
class Notice {
  Notice({
    required this.id,
    required this.title,
    required this.text,
    required this.to,
    required this.at,
    required this.until,
    this.state = '',
  });
  final String id, title, text;

  /// `all`, `families` or `providers`.
  final String to;

  /// Only people in this state of India, or empty for everyone.
  final String state;
  final DateTime at, until;
  Json toJson() => {
    'id': id,
    'title': title,
    'text': text,
    'to': to,
    'state': state,
    'at': at.toIso8601String(),
    'until': until.toIso8601String(),
  };
  static Notice of(Json j) => Notice(
    id: j['id'],
    title: j['title'],
    text: j['text'],
    to: j['to'] ?? 'all',
    state: j['state'] ?? '',
    at: _d(j['at'])!,
    until: _d(j['until'])!,
  );
}

/// How to reach a family. Nothing about their health.
class Contact {
  Contact(this.id, this.name, this.city, this.state, this.phone);
  final String id, name, city, state, phone;
  Json toJson() => {
    'id': id,
    'name': name,
    'city': city,
    'state': state,
    'phone': phone,
  };
  static Contact of(Json j) => Contact(
    j['id'],
    j['name'] ?? '',
    j['city'] ?? '',
    j['state'] ?? '',
    j['phone'] ?? '',
  );
}

/// A family that may not book or order for now, and why.
class Stop {
  Stop(this.id, this.why, this.at);
  final String id, why;
  final DateTime at;
  Json toJson() => {'id': id, 'why': why, 'at': at.toIso8601String()};
  static Stop of(Json j) => Stop(j['id'], j['why'] ?? '', _d(j['at'])!);
}

/// A certificate a provider sent so that we can check them.
class Paper {
  Paper(this.id, this.providerId, this.kind, this.image, this.at);
  final String id, providerId, kind, image;
  final DateTime at;
  static const kinds = [
    'Registration certificate',
    'Degree or qualification',
    'Photo identity',
    'Clinic, lab or shop licence',
  ];
  Json toJson() => {
    'id': id,
    'p': providerId,
    'kind': kind,
    'image': image,
    'at': at.toIso8601String(),
  };
  static Paper of(Json j) =>
      Paper(j['id'], j['p'], j['kind'], j['image'], _d(j['at'])!);
}

/// Switches and contact details the whole app reads.
class AppConfig {
  AppConfig({
    this.bookings = true,
    this.shop = true,
    this.joining = true,
    this.note = '',
    this.email = '',
    this.phone = '',
    this.hours = '',
    this.upi = '',
    this.officer = '',
  });

  /// Whether new bookings, orders and providers are being taken.
  bool bookings, shop, joining;

  /// Shown when something is switched off.
  String note;

  /// How to reach Bridgr, and where providers pay their fee.
  String email, phone, hours, upi;

  /// Who answers for complaints. Indian law asks for a name.
  String officer;
  Json toJson() => {
    'bookings': bookings,
    'shop': shop,
    'joining': joining,
    'note': note,
    'email': email,
    'phone': phone,
    'hours': hours,
    'upi': upi,
    'officer': officer,
  };
  static AppConfig of(Json j) => AppConfig(
    bookings: j['bookings'] ?? true,
    shop: j['shop'] ?? true,
    joining: j['joining'] ?? true,
    note: j['note'] ?? '',
    email: j['email'] ?? '',
    phone: j['phone'] ?? '',
    hours: j['hours'] ?? '',
    upi: j['upi'] ?? '',
    officer: j['officer'] ?? '',
  );
}
