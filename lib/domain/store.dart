import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'care_plan.dart';
import 'cycle.dart';
import 'content.dart';
import 'find.dart' show fits;
import 'places.dart';
import 'models.dart';
import 'nudge.dart';
import 'seed.dart';
import 'team.dart';

enum Role { none, family, provider, ops }

String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
String slotKey(DateTime d) =>
    '${dayKey(d)}T${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// Six steps, on top of whatever size the phone is set to.
const textSizes = [.85, .92, 1.0, 1.15, 1.3, 1.5];
const normalText = 2;

/// The marketplace. Families, providers and the Bridgr team all act on this
/// one set of data, so a booking made in one workspace is real in the others.
class Store extends ChangeNotifier {
  Store({this.prefs, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  static const _key = 'bridgr.v1';
  static const freeCancelHours = 4;
  static const freeDeliveryFrom = 499;
  static const deliveryFee = 49;

  final SharedPreferences? prefs;
  final DateTime Function() _clock;
  DateTime get now => _clock();

  /// True for a signed-in account that shares data through the server; false
  /// for the sample world kept on this device.
  bool get live => false;

  /// Real money goes straight from family to provider, so nothing may look
  /// paid until the provider has seen it.
  List<PayWith> get ways => live ? const [PayWith.atVisit] : PayWith.values;

  /// Something the server refused, in words for the person. Shown once.
  String problem = '';

  // Session
  Role role = Role.none;
  String familyId = '', memberId = '', providerId = '';
  String lang = 'en';

  /// light, dark, or auto to follow the phone.
  String shade = 'light';

  /// Which of [textSizes] the words are shown at.
  int textSize = normalText;

  /// Which phone reminders are on, on this device only.
  Set<Nudging> nudging = {};

  /// False while we do not know yet who is using this device.
  bool get settledIn => true;

  /// True while the server cannot be reached. Everything still works, and is
  /// sent when the connection is back.
  bool get offline => false;

  // Data
  List<Family> families = [];
  List<Provider> providers = [];
  List<Booking> bookings = [];
  List<Order> orders = [];
  List<Product> products = [];
  List<Review> reviews = [];
  List<HealthRecord> records = [];
  List<Measure> measures = [];
  List<DiaryEntry> diary = [];
  List<Keep> keeps = [];
  List<Reminder> reminders = [];
  List<Message> messages = [];
  List<Grant> grants = [];
  List<Referral> referrals = [];
  List<Alert> alerts = [];
  List<Ticket> tickets = [];

  // How Bridgr itself is run
  List<Staff> staff = [];
  List<StaffInvite> staffInvites = [];
  List<Squad> squads = [];
  List<Case> cases = [];
  List<LogLine> log = [];
  List<Lead> leads = [];
  List<Report> reports = [];
  List<Bill> bills = [];
  List<Notice> notices = [];
  List<Stop> stops = [];
  List<Paper> papers = [];
  AppConfig config = AppConfig();

  /// `family_provider_f` when the family blocked the provider, and
  /// `family_provider_p` the other way round.
  Set<String> blocks = {};

  /// Notices closed on this device.
  Set<String> closed = {};

  /// Vaccine brands picked in the price planner on this device, by vaccine,
  /// and the clinic’s fee under `fee`.
  Map<String, String> brands = {};

  /// Small choices kept on this device only: `calm` for less movement, `bold`
  /// for thicker words, and `book.<member>` for how a memory book looks.
  Map<String, String> picks = {};
  void pickFor(String key, String? value) =>
      change(() => value == null ? picks.remove(key) : picks[key] = value);

  /// Which colleague is using the team side.
  String staffId = '';

  /// How to reach each family. On a server this is its own small page, so the
  /// team never opens the family's.
  List<Contact> get contacts => [
    for (final f in families) Contact(f.id, f.name, f.city, f.state, f.phone),
  ];

  /// A code that lets one colleague in. Null when the server said no.
  Future<StaffInvite?> inviteStaff(
    String name,
    TeamRole role,
    Set<Area> areas,
    Set<String> squads,
  ) async {
    const from = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
    final r = math.Random();
    final x = StaffInvite(
      List.generate(12, (_) => from[r.nextInt(from.length)]).join(),
      name,
      role,
      areas,
      squads,
      addDays(day(now), 7),
    );
    change(() => staffInvites.add(x));
    return x;
  }

  Future<void> dropInvite(StaffInvite x) async =>
      change(() => staffInvites.remove(x));

  /// Certificates are large, so they are fetched for one provider at a time.
  void openPapers(String providerId) {}

  /// family id -> product id -> quantity
  Map<String, Map<String, int>> carts = {};

  /// Times already taken, from the server: provider -> day -> 5-minute cells.
  /// Says when someone is busy without saying why or with whom.
  final Map<String, Map<String, Set<int>>> taken = {};
  static Iterable<int> cellsOf(DateTime start, int minutes) sync* {
    final a = start.hour * 60 + start.minute;
    for (var i = a ~/ 5; i <= (a + minutes - 1) ~/ 5; i++) {
      yield i;
    }
  }

  /// Milestones ticked: `memberId/milestoneId`.
  Set<String> reached = {};

  /// Percent Bridgr keeps, by kind of sale. Set by the operations team.
  Map<String, int> rates = {'visit': 10, 'home': 15, 'test': 12, 'shop': 12};

  int _seq = 0;
  String newId(String p) =>
      '$p${now.millisecondsSinceEpoch.toRadixString(36)}${_seq++}';

  // ── Lookups ──────────────────────────────────────────────────────────────
  Family get family => families.firstWhere(
    (f) => f.id == familyId,
    orElse: () => families.first,
  );
  Member get member =>
      family.member(memberId) ??
      (family.members.isEmpty
          ? Member(id: 'none', name: 'You', role: MemberRole.mother)
          : family.members.first);

  /// The woman a page is about: the one chosen, or else the first.
  Member? get mother =>
      families.isEmpty ? null : (member.isChild ? family.mother : member);

  /// The others of one birth: twins, triplets. Their birthdays may be a day
  /// apart, or more.
  List<Member> bornWith(Member m) => [
    if (m.isChild && m.dob != null)
      for (final x in family.members)
        if (x.id != m.id &&
            x.isChild &&
            x.dob != null &&
            (x.birthId != null && m.birthId != null
                ? x.birthId == m.birthId
                : daysBetween(x.dob!, m.dob!) == 0))
          x,
  ];

  Provider get me => providers.firstWhere(
    (p) => p.id == providerId,
    orElse: () => providers.first,
  );
  Family? familyBy(String id) => families.where((f) => f.id == id).firstOrNull;
  Provider? provider(String id) =>
      providers.where((p) => p.id == id).firstOrNull;
  Booking? booking(String id) => bookings.where((b) => b.id == id).firstOrNull;
  Order? order(String id) => orders.where((b) => b.id == id).firstOrNull;
  Product? product(String id) => products.where((b) => b.id == id).firstOrNull;

  void change([VoidCallback? f]) {
    f?.call();
    notifyListeners();
    _saveSoon();
  }

  void _alert(String to, String title, String body, String route) =>
      alerts.insert(0, Alert(to, title, body, route, now));

  /// The same, for rules kept in other files.
  void tell(String to, String title, String body, String route) =>
      _alert(to, title, body, route);

  // ── Session ──────────────────────────────────────────────────────────────
  void enterFamily(String id) => change(() {
    role = Role.family;
    familyId = id;
    memberId = family.members.isEmpty ? '' : family.members.first.id;
  });
  void enterProvider(String id) => change(() {
    role = Role.provider;
    providerId = id;
  });
  void enterOps() => change(() {
    role = Role.ops;
    staffId = staff.where((x) => x.isOwner).firstOrNull?.id ?? '';
  });
  void leave() => change(() => role = Role.none);

  // ── Care plan ────────────────────────────────────────────────────────────
  List<PlanItem> planFor(Member m, [Family? f]) =>
      CarePlan.forMember(m, government: (f ?? family).governmentSchedule);

  void setDone(Member m, String item, DateTime? on) => change(() {
    m.skipped.remove(item);
    on == null ? m.done.remove(item) : m.done[item] = day(on);
  });

  /// Skipping stops reminders for one step. It can be undone at any time.
  void setSkipped(Member m, String item, bool on) =>
      change(() => on ? m.skipped[item] = day(now) : m.skipped.remove(item));

  // ── Her cycle ────────────────────────────────────────────────────────────
  /// The first day of a period. A second start within ten days of one already
  /// there is a correction, not a new period.
  void logPeriod(Member m, DateTime first, [int days = 0]) => change(() {
    measures
      ..removeWhere(
        (x) =>
            x.memberId == m.id &&
            x.kind == 'period' &&
            daysBetween(x.at, first).abs() < 10,
      )
      ..add(Measure(m.id, 'period', day(first), days.toDouble()));
  });

  void dropPeriod(Member m, DateTime first) => change(
    () => measures.removeWhere(
      (x) =>
          x.memberId == m.id &&
          x.kind == 'period' &&
          daysBetween(x.at, first) == 0,
    ),
  );

  void setCycle(Member m, {int? usual, CycleGoal? goal}) => change(() {
    final was = Cycle.of(measures, m, now);
    measures
      ..removeWhere((x) => x.memberId == m.id && x.kind == 'cycle')
      ..add(
        Measure(
          m.id,
          'cycle',
          now,
          (usual ?? was.usual ?? was.length).toDouble(),
          (goal ?? was.goal).index.toDouble(),
        ),
      );
  });

  void startPregnancy(Member m, DateTime due, [int babies = 1]) => change(() {
    m
      ..edd = day(due)
      ..babies = babies
      ..birthDate = null
      ..clearPlan(['p.', 'm.']);
    memberId = m.id;
  });

  /// A pregnancy that ended without a baby. The plan, its reminders and every
  /// baby page stop at once; what she wrote and her records stay.
  void endPregnancy(Member m, DateTime on) => change(() {
    m
      ..edd = null
      ..babies = 1
      ..birthDate = null
      ..clearPlan(['p.', 'm.']);
    measures.add(Measure(m.id, 'loss', day(on), 1));
  });

  /// True for the eight weeks in which a loss is still close.
  bool grieving(Member m) =>
      !m.isPregnant &&
      measures.any(
        (x) =>
            x.memberId == m.id &&
            x.kind == 'loss' &&
            daysBetween(x.at, now) <= 56,
      );

  /// Birth closes the pregnancy and opens new records: recovery for the
  /// mother and a first page for each baby.
  List<Member> recordBirths(
    Member mother, {
    required DateTime on,
    required List<Newborn> babies,
  }) {
    DateTime bornOn(Newborn b) => day(b.on ?? on);
    int along(Newborn b) =>
        mother.edd == null ? 280 : 280 - daysBetween(bornOn(b), mother.edd!);
    final last = babies.map(bornOn).reduce((a, b) => b.isAfter(a) ? b : a);
    final birth = babies.length > 1 ? newId('b') : null;
    final born = [
      for (final (i, b) in babies.indexed)
        Member(
          id: newId('m'),
          name: b.name.trim().isNotEmpty
              ? b.name.trim()
              : (babies.length == 1 ? 'Baby' : 'Baby ${i + 1}'),
          role: MemberRole.child,
          dob: bornOn(b),
          bornAt: b.at,
          birthId: birth,
          sex: b.sex,
          photo: b.photo,
          pretermWeeks: along(b) < 259 ? along(b) ~/ 7 : null,
          pretermDays: along(b) < 259 ? along(b) % 7 : 0,
        ),
    ];
    change(() {
      mother
        ..edd = null
        ..babies = 1
        ..birthDate = last
        ..clearPlan(['m.']);
      family.members.insertAll(family.members.indexOf(mother) + 1, born);
      for (final (i, b) in babies.indexed) {
        if (b.kg != null) {
          measures.add(Measure(born[i].id, 'weight', bornOn(b), b.kg!));
        }
      }
      memberId = born.first.id;
    });
    return born;
  }

  Member recordBirth(
    Member mother, {
    required DateTime on,
    required String name,
    required Sex sex,
    double? weightKg,
  }) => recordBirths(
    mother,
    on: on,
    babies: [Newborn(name: name, sex: sex, kg: weightKg)],
  ).first;

  // ── Marketplace: finding care ────────────────────────────────────────────
  bool offers(Provider p, String need) =>
      p.specialty == (need == 'women' ? 'obgyn' : need) ||
      (need == 'childcare' && minds(p)) ||
      (need == 'vaccine' &&
          p.services.any((s) => s.name.toLowerCase().contains('vaccin'))) ||
      (need == 'scan' &&
          p.services.any((s) => s.name.toLowerCase().contains('scan'))) ||
      (need == 'hearing' &&
          p.services.any((s) => s.name.toLowerCase().contains('hearing')));

  /// What [p] does about this need. Someone who does only that offers all of it.
  static List<Service> servicesFor(Provider p, String? need) {
    final word = switch (need) {
      'vaccine' => 'vaccin',
      'scan' => 'scan',
      'hearing' => 'hearing',
      'women' => 'women',
      _ => null,
    };
    final some = word == null
        ? const <Service>[]
        : p.services.where((x) => x.name.toLowerCase().contains(word)).toList();
    return some.isEmpty ? p.services : some;
  }

  /// The lowest price for what was asked, not for anything at all.
  static int priceFor(Provider p, String? need) => servicesFor(
    p,
    need,
  ).fold(0, (a, x) => a == 0 || x.price < a ? x.price : a);

  /// Whether a family in this place can meet [p] in person. No city means
  /// anywhere in the state, and no state means anywhere.
  static bool inPlace(Provider p, String? city, String? state) => city == null
      ? state == null || state == '' || p.state == state
      : sameCity(p.city, p.state, city, state ?? '');

  /// Whether [p] works in the big city nearest to this place, or in a town
  /// that this city is the nearest one to.
  static bool nearBy(Provider p, String? city, String? state) =>
      city != null && closeBy(p.city, p.state, city, state ?? '');

  /// How near [p] is, nearest first: here, close by, this state, elsewhere.
  static int farness(Provider p, String? city, String? state) =>
      inPlace(p, city, state)
      ? 0
      : nearBy(p, city, state)
      ? 1
      : (inPlace(p, null, state) ? 2 : 3);

  List<Provider> search({
    String text = '',
    String? need,
    String? city,
    String? state,
    Mode? mode,
    bool savedOnly = false,
    String sort = 'soonest',
  }) {
    final q = text.trim().toLowerCase().replaceAll("'", '’');
    List<String> says(Provider p) => [
      needOf(p.specialty).say.toLowerCase(),
      if (p.specialty == 'obgyn') womenNeed.say.toLowerCase(),
    ];
    // “Child doctor” is one thing. Taken as two words it is every doctor.
    final named =
        q.length > 3 &&
        [...needs, womenNeed].any((n) => n.say.toLowerCase().contains(q));
    final out = providers.where((p) {
      if (!p.isLive || p.kind == ProviderKind.shop) return false;
      if (blocks.contains('${familyId}_${p.id}_f')) return false;
      if (savedOnly && !family.saved.contains(p.id)) return false;
      if (need != null && !offers(p, need)) return false;
      if (!inPlace(p, city, state) &&
          !nearBy(p, city, state) &&
          !p.modes.contains(Mode.video)) {
        return false;
      }
      if (mode != null && !p.modes.contains(mode)) return false;
      if (q.isEmpty) return true;
      final n = needOf(p.specialty);
      final all = [
        ...says(p),
        p.name, n.label, n.plain, p.area, p.city, p.state, p.place, p.about, //
        ...p.services.map((s) => s.name), ...p.languages,
      ];
      return all.any((s) => s.toLowerCase().contains(q)) ||
          (!named && fits(q, p.name, all.join(' ')) > 0);
    }).toList();
    int near(Provider p) => farness(p, city, state);
    int by(Provider a, Provider b) => switch (sort) {
      'price' => priceFor(a, need).compareTo(priceFor(b, need)),
      'rating' => (rating(b.id) ?? 0).compareTo(rating(a.id) ?? 0),
      _ => (nextSlot(a) ?? DateTime(2999)).compareTo(
        nextSlot(b) ?? DateTime(2999),
      ),
    };
    out.sort((a, b) {
      final n = near(a).compareTo(near(b));
      return n != 0 ? n : by(a, b);
    });
    return out;
  }

  Iterable<Review> reviewsOf(String providerId) =>
      reviews.where((r) => r.providerId == providerId && !r.hidden);
  double? rating(String providerId) {
    final r = reviewsOf(providerId);
    return r.isEmpty ? null : r.fold(0, (a, b) => a + b.stars) / r.length;
  }

  // ── Slots ────────────────────────────────────────────────────────────────
  List<DateTime> slots(Provider p, DateTime on, int minutes, {String? moving}) {
    final d = day(on);
    if (p.blocked.contains(dayKey(d))) return [];
    final h = p.hours[d.weekday] ?? const [];
    final busy = bookings
        .where(
          (b) =>
              b.providerId == p.id &&
              b.id != moving &&
              b.status.isOpen &&
              daysBetween(d, b.start) == 0,
        )
        .toList();
    final held = [
      for (final x in p.blocked)
        if (x.startsWith('${dayKey(d)}T')) DateTime.parse(x),
    ];
    final mine = moving == null ? null : booking(moving);
    final cells = {...?taken[p.id]?[dayKey(d)]};
    if (mine != null && daysBetween(d, mine.start) == 0) {
      cells.removeAll(cellsOf(mine.start, mine.minutes));
    }
    // A half or full day can begin on any hour.
    final step = minutes >= 120 ? 60 : math.max(15, minutes);
    final soonest = now.add(const Duration(minutes: 30));
    final out = <DateTime>[];
    for (var i = 0; i + 1 < h.length; i += 2) {
      for (var m = h[i]; m + minutes <= h[i + 1]; m += step) {
        final s = DateTime(d.year, d.month, d.day, m ~/ 60, m % 60);
        final e = s.add(Duration(minutes: minutes));
        if (s.isBefore(soonest)) continue;
        if (held.any((x) => !x.isBefore(s) && x.isBefore(e))) continue;
        if (busy.any((b) => s.isBefore(b.end) && e.isAfter(b.start))) continue;
        if (cells.isNotEmpty && cellsOf(s, minutes).any(cells.contains)) {
          continue;
        }
        out.add(s);
      }
    }
    return out;
  }

  DateTime? nextSlot(Provider p, [int? minutes]) {
    final min =
        minutes ??
        (p.services.isEmpty
            ? 20
            : p.services.map((s) => s.minutes).reduce(math.min));
    for (var i = 0; i < 21; i++) {
      final s = slots(p, addDays(day(now), i), min);
      if (s.isNotEmpty) return s.first;
    }
    return null;
  }

  // ── Booking lifecycle ────────────────────────────────────────────────────
  int rateFor(Provider p, Mode mode) => p.kind == ProviderKind.lab
      ? rates['test']!
      : (mode == Mode.home ? rates['home']! : rates['visit']!);

  /// Returns null when the slot was taken in the meantime.
  Future<Booking?> book({
    required Provider p,
    required List<Service> services,
    required DateTime start,
    required String forMember,
    required PayWith pay,
    String address = '',
    String reason = '',
    String? planItem,
    bool share = false,
  }) async {
    if (!p.isLive || services.isEmpty) return null;
    final minutes = services.map((s) => s.minutes).reduce(math.max);
    if (!slots(p, start, minutes).contains(start)) return null;
    final mode = services.first.mode;
    final b = Booking(
      id: newId('b'),
      familyId: familyId,
      memberId: forMember,
      providerId: p.id,
      lines: [for (final s in services) Line(s.name, s.price, ref: s.id)],
      start: start,
      minutes: minutes,
      mode: mode,
      createdAt: now,
      pay: pay,
      paid: pay != PayWith.atVisit,
      address: address,
      reason: reason,
      planItem: planItem,
      commissionPct: rateFor(p, mode),
    );
    change(() {
      bookings.add(b);
      if (share) _grant(forMember, p.id, 30);
      for (final r in referrals) {
        if (r.familyId == familyId && r.toId == p.id) r.closed = true;
      }
      _alert(
        'p:${p.id}',
        'New request',
        '${b.what} for ${_who(b)}',
        '/p/booking/${b.id}',
      );
    });
    return b;
  }

  String _who(Booking b) =>
      familyBy(b.familyId)?.member(b.memberId)?.name ?? 'a family member';

  void accept(Booking b) {
    if (b.status != BookingStatus.requested) return;
    change(() {
      b.status = BookingStatus.confirmed;
      _alert(
        'f:${b.familyId}',
        'Booking confirmed',
        '${provider(b.providerId)?.name} will see ${_who(b)}.',
        '/f/booking/${b.id}',
      );
    });
  }

  void decline(Booking b, String why) {
    if (b.status != BookingStatus.requested) return;
    change(() {
      b.status = BookingStatus.declined;
      _giveBack(b);
      _alert(
        'f:${b.familyId}',
        'This time did not work',
        '${provider(b.providerId)?.name}: $why'
            '${b.refunded || b.owed ? ' You get a full refund.' : ''}',
        '/f/booking/${b.id}',
      );
    });
  }

  /// Money taken through Bridgr goes back by itself. Money paid straight to a
  /// provider has to be sent back by them.
  static void _giveBack(Booking b) => b.pay == PayWith.atVisit
      ? b.owed = b.paid || b.told
      : b.refunded = b.paid;

  bool refundable(Booking b) =>
      (b.paid || b.told) &&
      b.start.difference(now).inMinutes >= freeCancelHours * 60;

  void cancel(Booking b, {required bool byFamily}) {
    if (!b.status.isOpen) return;
    final refund = (b.paid || b.told) && (!byFamily || refundable(b));
    change(() {
      b.status = BookingStatus.cancelled;
      if (refund) _giveBack(b);
      byFamily
          ? _alert(
              'p:${b.providerId}',
              'Booking cancelled',
              '${_who(b)} cancelled ${b.what}.'
                  '${b.owed ? ' Please send their payment back.' : ''}',
              '/p/booking/${b.id}',
            )
          : _alert(
              'f:${b.familyId}',
              'Booking cancelled',
              '${provider(b.providerId)?.name} had to cancel.'
                  '${refund ? ' You get a full refund.' : ''}',
              '/f/booking/${b.id}',
            );
    });
  }

  // ── Paying a provider directly ───────────────────────────────────────────
  /// Open to the family once the provider has said yes, until it is settled.
  bool canPay(Booking b) {
    final p = provider(b.providerId);
    return p != null &&
        b.pay == PayWith.atVisit &&
        !b.paid &&
        !b.told &&
        (b.status == BookingStatus.confirmed ||
            b.status == BookingStatus.started) &&
        (live ? p.upi != '' : true);
  }

  void sayPaid(Booking b) {
    if (!canPay(b)) return;
    change(() {
      b.told = true;
      _alert(
        'p:${b.providerId}',
        'Check a payment',
        '${_who(b)} says they paid you by UPI for ${b.what}.',
        '/p/booking/${b.id}',
      );
    });
  }

  void gotMoney(Booking b) {
    if (!b.told || b.paid || !b.status.isOpen) return;
    change(() {
      b.paid = true;
      _alert(
        'f:${b.familyId}',
        'Payment received',
        '${provider(b.providerId)?.name} has your payment for ${b.what}.',
        '/f/booking/${b.id}',
      );
    });
  }

  void noMoney(Booking b) {
    if (!b.told || b.paid || !b.status.isOpen) return;
    change(() {
      b.told = false;
      _alert(
        'f:${b.familyId}',
        'Your payment has not arrived',
        'Check your UPI app before you pay ${provider(b.providerId)?.name} again.',
        '/f/booking/${b.id}',
      );
    });
  }

  void sentBack(Booking b) {
    if (!b.owed) return;
    change(() {
      b
        ..owed = false
        ..refunded = true;
      _alert(
        'f:${b.familyId}',
        'Your money was sent back',
        '${provider(b.providerId)?.name} returned your payment for ${b.what}.',
        '/f/booking/${b.id}',
      );
    });
  }

  Future<bool> move(Booking b, DateTime to, {required bool byFamily}) async {
    final p = provider(b.providerId);
    if (p == null ||
        !(b.status == BookingStatus.requested ||
            b.status == BookingStatus.confirmed) ||
        !slots(p, to, b.minutes, moving: b.id).contains(to)) {
      return false;
    }
    change(() {
      b.start = to;
      if (byFamily) {
        b.status = BookingStatus.requested;
        _alert(
          'p:${b.providerId}',
          'New time requested',
          '${_who(b)} asked to move ${b.what}.',
          '/p/booking/${b.id}',
        );
      } else {
        _alert(
          'f:${b.familyId}',
          'Your booking has a new time',
          '${p.name} moved ${b.what}.',
          '/f/booking/${b.id}',
        );
      }
    });
    return true;
  }

  /// Where a video visit happens. The provider pastes their own meeting link.
  void setLink(Booking b, String link) => change(() {
    b.link = link.trim();
    if (b.link.isEmpty) return;
    _alert(
      'f:${b.familyId}',
      'Your video link is ready',
      '${provider(b.providerId)?.name} added the link for ${b.what}.',
      '/f/booking/${b.id}',
    );
  });

  void begin(Booking b) {
    if (b.status != BookingStatus.confirmed) return;
    change(() => b.status = BookingStatus.started);
  }

  void missed(Booking b) {
    if (b.status != BookingStatus.confirmed) return;
    change(() {
      b.status = BookingStatus.missed;
      _alert(
        'f:${b.familyId}',
        'You missed a visit',
        'Book ${b.what} again when you are ready.',
        '/f/booking/${b.id}',
      );
    });
  }

  /// Completing a visit is what connects the ecosystem: it writes the record,
  /// ticks the care plan and sets the follow-up.
  void complete(
    Booking b, {
    required String note,
    DateTime? followUp,
    String? image,
  }) {
    if (b.status != BookingStatus.started &&
        b.status != BookingStatus.confirmed) {
      return;
    }
    final p = provider(b.providerId)!;
    final f = familyBy(b.familyId);
    final m = f?.member(b.memberId);
    final kind = needOf(p.specialty).id;
    change(() {
      b
        ..status = BookingStatus.completed
        ..paid = true
        ..visitNote = note
        ..followUp = followUp;
      if (m != null && b.planItem != null) m.done[b.planItem!] = day(b.start);
      // A day with a nanny is not a health record.
      if (!minds(p))
        records.add(
          HealthRecord(
            id: 'r_${b.id}',
            memberId: b.memberId,
            type: switch (kind) {
              'lab' => RecordType.lab,
              'scan' => RecordType.scan,
              _ =>
                b.what.toLowerCase().contains('vaccin')
                    ? RecordType.vaccine
                    : RecordType.visit,
            },
            title: b.what,
            date: b.start,
            note: note,
            from: p.name,
            image: image,
          ),
        );
      _alert(
        'f:${b.familyId}',
        kind == 'lab' ? 'Your report is ready' : 'Visit note added',
        minds(p)
            ? '${p.name} wrote about ${m == null ? 'the day' : '${m.name}’s day'}.'
            : '${p.name} added a note to ${m?.name ?? 'your'} records.',
        '/f/booking/${b.id}',
      );
    });
  }

  Review? reviewFor(String bookingId) =>
      reviews.where((r) => r.bookingId == bookingId).firstOrNull;

  void review(Booking b, int stars, String text) {
    if (b.status != BookingStatus.completed || reviewFor(b.id) != null) return;
    change(() {
      reviews.insert(
        0,
        Review(
          id: 'v_${b.id}',
          providerId: b.providerId,
          bookingId: b.id,
          author: family.name.split(' ').first,
          stars: stars,
          text: text,
          at: now,
        ),
      );
      _alert(
        'p:${b.providerId}',
        'New review',
        '$stars out of 5',
        '/p/reviews',
      );
    });
  }

  // ── Consent ──────────────────────────────────────────────────────────────
  void _grant(String memberId, String providerId, int days) {
    final until = addDays(day(now), days);
    final g = grants
        .where((g) => g.memberId == memberId && g.providerId == providerId)
        .firstOrNull;
    g == null
        ? grants.add(Grant(familyId, memberId, providerId, until))
        : g.until = until;
  }

  void share(String memberId, String providerId, int days) =>
      change(() => _grant(memberId, providerId, days));
  void unshare(Grant g) => change(() => grants.remove(g));
  bool canSee(String providerId, String memberId) => grants.any(
    (g) =>
        g.providerId == providerId &&
        g.memberId == memberId &&
        !g.until.isBefore(day(now)),
  );

  // ── Shop ─────────────────────────────────────────────────────────────────
  Map<String, int> get cart => carts.putIfAbsent(familyId, () => {});

  /// How many of a thing in the cart can still be bought. None once it has
  /// sold out or left the shop.
  int inCart(String id) {
    final p = product(id);
    return p == null || !p.listed ? 0 : math.min(cart[id] ?? 0, p.stock);
  }

  int get cartCount => cart.keys.fold(0, (a, id) => a + inCart(id));
  int get cartGoods =>
      cart.keys.fold(0, (a, id) => a + (product(id)?.price ?? 0) * inCart(id));

  /// Delivery is charged once per seller, free above the threshold.
  int deliveryFrom(String seller) {
    final goods = cart.keys
        .where((id) => product(id)?.sellerId == seller)
        .fold(0, (a, id) => a + product(id)!.price * inCart(id));
    return goods == 0 || goods >= freeDeliveryFrom ? 0 : deliveryFee;
  }

  int get cartDelivery => {
    for (final id in cart.keys) ?product(id)?.sellerId,
  }.fold(0, (a, x) => a + deliveryFrom(x));

  void setQty(String id, int q) => change(() {
    final max = product(id)?.stock ?? 0;
    final n = q.clamp(0, max);
    n == 0 ? cart.remove(id) : cart[id] = n;
  });

  Future<List<Order>> checkout(String address, PayWith pay) async {
    final by = <String, List<Line>>{};
    cart.forEach((id, q) {
      final p = product(id);
      if (p == null || !p.listed || p.stock <= 0) return;
      final n = math.min(q, p.stock);
      p.stock -= n;
      (by[p.sellerId] ??= []).add(Line(p.name, p.price, qty: n, ref: id));
    });
    final made = <Order>[];
    by.forEach((seller, lines) {
      final goods = lines.fold(0, (a, l) => a + l.total);
      made.add(
        Order(
          id: newId('o'),
          familyId: familyId,
          sellerId: seller,
          lines: lines,
          address: address,
          createdAt: now,
          commissionPct: rates['shop']!,
          pay: pay,
          delivery: goods >= freeDeliveryFrom ? 0 : deliveryFee,
        ),
      );
    });
    change(() {
      orders.addAll(made);
      cart.clear();
      for (final o in made) {
        _alert(
          'p:${o.sellerId}',
          'New order',
          '${o.lines.length} ${o.lines.length == 1 ? 'item' : 'items'} to pack',
          '/p/order/${o.id}',
        );
      }
    });
    return made;
  }

  void advance(Order o) {
    final i = o.status.index;
    if (i >= OrderStatus.delivered.index) return;
    change(() {
      o.status = OrderStatus.values[i + 1];
      _alert(
        'f:${o.familyId}',
        'Order ${o.status.name}',
        o.lines.map((l) => l.name).join(', '),
        '/f/order/${o.id}',
      );
    });
  }

  bool canCancel(Order o) => o.status.index < OrderStatus.shipped.index;
  void cancelOrder(Order o) {
    if (!canCancel(o)) return;
    change(() {
      o.status = OrderStatus.cancelled;
      for (final l in o.lines) {
        product(l.ref)?.stock += l.qty;
      }
      _alert(
        'p:${o.sellerId}',
        'Order cancelled',
        o.lines.map((l) => l.name).join(', '),
        '/p/order/${o.id}',
      );
    });
  }

  // ── Messages, referrals, support ─────────────────────────────────────────
  List<Message> thread(String f, String p) =>
      messages.where((m) => m.familyId == f && m.providerId == p).toList()
        ..sort((a, b) => a.at.compareTo(b.at));

  void send(String f, String p, String text, {required bool fromFamily}) {
    if (text.trim().isEmpty) return;
    change(() => messages.add(Message(f, p, fromFamily, text.trim(), now)));
  }

  void readThread(String f, String p, {required bool asFamily}) {
    final un = messages.where(
      (m) =>
          m.familyId == f &&
          m.providerId == p &&
          m.fromFamily != asFamily &&
          !m.read,
    );
    if (un.isEmpty) return;
    change(() {
      for (final m in un.toList()) {
        m.read = true;
      }
    });
  }

  int get unread => role == Role.family
      ? messages
            .where((m) => m.familyId == familyId && !m.fromFamily && !m.read)
            .length
      : messages
            .where((m) => m.providerId == providerId && m.fromFamily && !m.read)
            .length;

  void refer(Booking b, String toId, String why) => change(() {
    referrals.add(
      Referral(
        newId('x'),
        b.familyId,
        b.memberId,
        b.providerId,
        toId,
        why,
        now,
      ),
    );
    _alert(
      'f:${b.familyId}',
      'You have a referral',
      '${provider(b.providerId)?.name} suggests ${provider(toId)?.name}.',
      '/f/provider/$toId',
    );
  });

  String get who => switch (role) {
    Role.family => 'f:$familyId',
    Role.provider => 'p:$providerId',
    _ => 'ops',
  };
  Iterable<Alert> get myAlerts => alerts.where(
    (a) => a.to == who || (role == Role.ops && a.to == 's:$staffId'),
  );

  void clearAlerts(List<Alert> list) =>
      change(() => alerts.removeWhere(list.contains));

  /// Undoes [clearAlerts]. They come back as new ones, because the old are
  /// already being deleted.
  void bringBack(List<Alert> list) =>
      change(() => alerts.addAll([for (final a in list) Alert.of(a.toJson())]));

  void ask(String text, [String topic = '']) => change(() {
    final id = newId('t');
    tickets.insert(
      0,
      Ticket(
        id,
        who,
        role == Role.provider ? me.name : family.name,
        text.trim(),
        now,
        topic: topic,
      ),
    );
    _alert('ops', 'New question', text.trim(), '/o/ticket/$id');
  });

  /// The person writes again. It opens the question once more.
  void askMore(Ticket t, String text) => change(() {
    t
      ..turns = [...t.turns, Turn(false, text.trim(), now)]
      ..open = true;
    _alert('ops', 'Wrote again', text.trim(), '/o/ticket/${t.id}');
  });

  void answer(Ticket t, String reply, {bool close = true}) => change(() {
    t
      ..reply = reply.trim()
      ..turns = [...t.turns, Turn(true, reply.trim(), now)]
      ..open = !close;
    _alert(
      t.from,
      'Bridgr replied',
      t.reply,
      t.from.startsWith('f') ? '/f/support' : '/p/support',
    );
  });

  // ── Verification ─────────────────────────────────────────────────────────
  void submit(Provider p) => change(() {
    p
      ..status = Verification.submitted
      ..reviewNote = ''
      ..submittedAt = now;
    _alert('ops', 'Ready to verify', p.name, '/o/provider/${p.id}');
  });

  void verify(Provider p, Verification to, [String note = '']) => change(() {
    p
      ..status = to
      ..reviewNote = note;
    if (to == Verification.live) {
      if (minds(p)) p.checkedOn = day(now);
      for (final x in leads) {
        if (x.phone != '' && x.phone == p.phone) x.stage = LeadStage.joined;
      }
    }
    _alert(
      'p:${p.id}',
      switch (to) {
        Verification.live => 'You are live on Bridgr',
        Verification.changes => 'We need something from you',
        _ => 'Your listing is paused',
      },
      note.isEmpty ? 'Families can now find and book you.' : note,
      '/p/practice',
    );
  });

  // ── Money ────────────────────────────────────────────────────────────────
  Iterable<Booking> earned(String providerId) => bookings.where(
    (b) => b.providerId == providerId && b.status == BookingStatus.completed,
  );
  Iterable<Order> sold(String providerId) => orders.where(
    (o) => o.sellerId == providerId && o.status == OrderStatus.delivered,
  );

  /// Monday of the week -> net amount, for the last [weeks] weeks.
  List<(DateTime, int)> weekly(String providerId, [int weeks = 8]) {
    final monday = addDays(day(now), 1 - now.weekday);
    return [
      for (var i = weeks - 1; i >= 0; i--)
        () {
          final a = addDays(monday, -7 * i), b = addDays(a, 7);
          bool within(DateTime d) => !d.isBefore(a) && d.isBefore(b);
          return (
            a,
            earned(providerId)
                    .where((x) => within(x.start))
                    .fold<int>(0, (s, x) => s + x.net) +
                sold(providerId)
                    .where((x) => within(x.createdAt))
                    .fold<int>(0, (s, x) => s + x.net),
          );
        }(),
    ];
  }

  // ── Keeping it ───────────────────────────────────────────────────────────
  Timer? _timer;
  void _saveSoon() {
    if (prefs == null) return;
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 250), save);
  }

  /// False when the device is out of room, usually because of photos.
  bool lastSaveFailed = false;
  Future<void> save() async {
    try {
      final ok = await prefs?.setString(_key, jsonEncode(toJson())) ?? true;
      lastSaveFailed = !ok;
    } catch (_) {
      lastSaveFailed = true;
    }
    if (lastSaveFailed) notifyListeners();
  }

  void start() {
    final raw = prefs?.getString(_key);
    if (raw != null) {
      try {
        final j = Map<String, dynamic>.from(jsonDecode(raw));
        fromJson(j);
        if ((j['world'] ?? 1) < _world) _catchUp();
        return;
      } catch (e) {
        debugPrint('Saved data could not be read, starting fresh: $e');
        fromJson({});
      }
    }
    seed(this);
  }

  /// Which sample world the saved data came from.
  static const _world = 6;

  /// Someone who visited before gets the newer sample people and services
  /// too, without losing anything they entered.
  void _catchUp() {
    final fresh = Store(clock: _clock);
    seed(fresh);
    final had = {for (final f in families) f.id};
    for (final f in fresh.families.where((f) => f.id == 'f3')) {
      if (had.contains(f.id)) continue;
      families.add(f);
      final ids = {for (final m in f.members) m.id};
      measures.addAll(fresh.measures.where((x) => ids.contains(x.memberId)));
    }
    for (final p in providers.where((p) => p.sample)) {
      final now = fresh.provider(p.id);
      if (now == null) continue;
      final names = {for (final x in p.services) x.name};
      for (final x in now.services) {
        if (!x.name.startsWith('Women’s') || names.contains(x.name)) continue;
        p.services.add(
          Service(
            id: newId('s'),
            name: x.name,
            price: x.price,
            minutes: x.minutes,
            mode: x.mode,
          ),
        );
      }
    }
    final known = {for (final p in providers) p.id};
    providers.addAll(
      fresh.providers.where(
        (p) => (minds(p) || p.id.startsWith('z')) && !known.contains(p.id),
      ),
    );
    final sold = {for (final p in products) p.id};
    products.addAll(
      fresh.products.where((p) => p.id.startsWith('z') && !sold.contains(p.id)),
    );
    final said = {for (final r in reviews) r.id};
    reviews.addAll(
      fresh.reviews.where((r) => r.id.startsWith('z') && !said.contains(r.id)),
    );
    for (final p in products) {
      p.icon = fresh.product(p.id)?.icon ?? p.icon;
    }
    if (staff.isEmpty) {
      staff = fresh.staff;
      squads = fresh.squads;
      cases = fresh.cases;
      log = fresh.log;
      leads = fresh.leads;
      reports = fresh.reports;
      bills = fresh.bills;
      staffId = fresh.staffId;
    }
    if (keeps.isEmpty) {
      keeps.addAll(fresh.keeps.where((k) => familyBy(k.familyId) != null));
    }
  }

  void reset() {
    final l = lang, d = shade, z = textSize;
    final look = {
      for (final k in ['calm', 'bold']) k: ?picks[k],
    };
    fromJson({});
    seed(this);
    change(() {
      lang = l;
      shade = d;
      textSize = z;
      picks = look;
    });
  }

  /// The older setting was only a night switch.
  @protected
  void readLook(Map<dynamic, dynamic> j) {
    shade = j['shade'] ?? (j['dusk'] == true ? 'dark' : 'light');
    textSize = (j['textSize'] as int? ?? normalText).clamp(
      0,
      textSizes.length - 1,
    );
  }

  /// Removes one family and everything that belongs to it.
  void eraseFamily(String id) => change(() {
    final ids = {...?familyBy(id)?.members.map((m) => m.id)};
    families.removeWhere((f) => f.id == id);
    bookings.removeWhere((b) => b.familyId == id);
    orders.removeWhere((b) => b.familyId == id);
    records.removeWhere((b) => ids.contains(b.memberId));
    measures.removeWhere((b) => ids.contains(b.memberId));
    diary.removeWhere((b) => ids.contains(b.memberId));
    keeps.removeWhere((b) => b.familyId == id || ids.contains(b.memberId));
    reached.removeWhere((r) => ids.contains(r.split('/').first));
    reminders.removeWhere((b) => b.familyId == id);
    messages.removeWhere((b) => b.familyId == id);
    grants.removeWhere((b) => b.familyId == id);
    referrals.removeWhere((b) => b.familyId == id);
    alerts.removeWhere((b) => b.to == 'f:$id');
    tickets.removeWhere((b) => b.from == 'f:$id');
    carts.remove(id);
    role = Role.none;
    familyId = '';
    memberId = '';
  });

  Json toJson() => {
    'world': _world,
    'role': role.name,
    'familyId': familyId,
    'memberId': memberId,
    'providerId': providerId,
    'lang': lang,
    'shade': shade,
    'textSize': textSize,
    'nudging': [for (final x in nudging) x.name],
    'families': [for (final x in families) x.toJson()],
    'providers': [for (final x in providers) x.toJson()],
    'bookings': [for (final x in bookings) x.toJson()],
    'orders': [for (final x in orders) x.toJson()],
    'products': [for (final x in products) x.toJson()],
    'reviews': [for (final x in reviews) x.toJson()],
    'records': [for (final x in records) x.toJson()],
    'measures': [for (final x in measures) x.toJson()],
    'diary': [for (final x in diary) x.toJson()],
    'keeps': [for (final x in keeps) x.toJson()],
    'reminders': [for (final x in reminders) x.toJson()],
    'messages': [for (final x in messages) x.toJson()],
    'grants': [for (final x in grants) x.toJson()],
    'referrals': [for (final x in referrals) x.toJson()],
    'alerts': [for (final x in alerts) x.toJson()],
    'tickets': [for (final x in tickets) x.toJson()],
    'carts': carts,
    'reached': reached.toList(),
    'rates': rates,
    'staffId': staffId,
    'staff': [for (final x in staff) x.toJson()],
    'staffInvites': [for (final x in staffInvites) x.toJson()],
    'squads': [for (final x in squads) x.toJson()],
    'cases': [for (final x in cases) x.toJson()],
    'log': [for (final x in log) x.toJson()],
    'leads': [for (final x in leads) x.toJson()],
    'reports': [for (final x in reports) x.toJson()],
    'bills': [for (final x in bills) x.toJson()],
    'notices': [for (final x in notices) x.toJson()],
    'stops': [for (final x in stops) x.toJson()],
    'papers': [for (final x in papers) x.toJson()],
    'config': config.toJson(),
    'blocks': blocks.toList(),
    'closed': closed.toList(),
    'brands': brands,
    'picks': picks,
  };

  void fromJson(Json j) {
    List<X> l<X>(String k, X Function(Json) f) => [
      for (final e in (j[k] as List?) ?? const [])
        f(Map<String, dynamic>.from(e)),
    ];
    role = Role.values.firstWhere(
      (r) => r.name == j['role'],
      orElse: () => Role.none,
    );
    familyId = j['familyId'] ?? '';
    memberId = j['memberId'] ?? '';
    providerId = j['providerId'] ?? '';
    lang = j['lang'] ?? 'en';
    readLook(j);
    nudging = nudgingOf(j['nudging']);
    families = l('families', Family.of);
    providers = l('providers', Provider.of);
    bookings = l('bookings', Booking.of);
    orders = l('orders', Order.of);
    products = l('products', Product.of);
    reviews = l('reviews', Review.of);
    records = l('records', HealthRecord.of);
    measures = l('measures', Measure.of);
    diary = l('diary', DiaryEntry.of);
    keeps = l('keeps', Keep.of);
    reminders = l('reminders', Reminder.of);
    messages = l('messages', Message.of);
    grants = l('grants', Grant.of);
    referrals = l('referrals', Referral.of);
    alerts = l('alerts', Alert.of);
    tickets = l('tickets', Ticket.of);
    carts = {
      for (final e in ((j['carts'] as Map?) ?? {}).entries)
        e.key as String: Map<String, int>.from(e.value),
    };
    reached = {...((j['reached'] as List?) ?? []).cast<String>()};
    rates = {
      'visit': 10, 'home': 15, 'test': 12, 'shop': 12, //
      ...Map<String, int>.from((j['rates'] as Map?) ?? {}),
    };
    staffId = j['staffId'] ?? '';
    staff = l('staff', Staff.of);
    staffInvites = l('staffInvites', StaffInvite.of);
    squads = l('squads', Squad.of);
    cases = l('cases', Case.of);
    log = l('log', LogLine.of);
    leads = l('leads', Lead.of);
    reports = l('reports', Report.of);
    bills = l('bills', Bill.of);
    notices = l('notices', Notice.of);
    stops = l('stops', Stop.of);
    papers = l('papers', Paper.of);
    config = AppConfig.of(
      Map<String, dynamic>.from((j['config'] as Map?) ?? {}),
    );
    blocks = {...((j['blocks'] as List?) ?? []).cast<String>()};
    closed = {...((j['closed'] as List?) ?? []).cast<String>()};
    brands = {...((j['brands'] as Map?) ?? {}).cast<String, String>()};
    picks = {...((j['picks'] as Map?) ?? {}).cast<String, String>()};
  }
}
