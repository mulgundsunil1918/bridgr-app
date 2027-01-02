import 'care_plan.dart';
import 'content.dart';
import 'cycle.dart';
import 'growth.dart';
import 'models.dart';
import 'store.dart';

/// What a family can be reminded about. Each person has only those that fit
/// them: see [kindsFor].
enum Nudging {
  vaccines('Vaccines', 'Before one is due, on the day, and again if missed'),
  checks('Check-ups, scans and tests', 'When it is time to book or go'),
  visits('Booked visits and follow-ups', 'So nobody forgets to go'),
  growth('Weight and height', 'At the ages children should be measured'),
  milestones('Milestones', 'When there are new things to look for'),
  memories('Memory book', 'A nudge to add a photo or a line'),
  period('Period', 'Two days before. The lock screen never says why'),
  daily('Tablets and drops', 'At the times on the daily list');

  const Nudging(this.label, this.about);
  final String label, about;
}

/// One reminder: shown in the app while it lasts, and rung by the phone at
/// [at] even with the app closed.
class Nudge {
  const Nudge(
    this.at,
    this.title,
    this.body,
    this.route, {
    this.daily = false,
    this.kind,
    this.memberId,
    this.subject = '',
    this.until,
    this.late = false,
    this.secret = false,
  });
  final DateTime at;
  final String title, body, route;

  /// Comes back every day at this time.
  final bool daily;

  final Nudging? kind;
  final String? memberId;

  /// Tells two visits of one person apart.
  final String subject;

  /// When it stops making sense.
  final DateTime? until;

  /// Its day has passed.
  final bool late;

  /// Never told on a locked phone.
  final bool secret;

  /// A new one each time it comes round, so it can be put away until then.
  String get key => '${kind?.name}.$memberId.$subject.${slotKey(at)}';

  @override
  String toString() => '$at $title | $body | $route${daily ? ' daily' : ''}';
}

/// iPhones keep at most 64 waiting reminders for one app.
const mostNudges = 50;

// ---- What a family chose ----------------------------------------------------

/// When reminders come, for the whole family. Kept on this device.
class NudgeTimes {
  NudgeTimes(this.s);
  final Store s;

  /// Minutes after midnight.
  int get at => int.tryParse(s.picks['rem.at'] ?? '') ?? 600;
  set at(int v) => s.pickFor('rem.at', '$v');

  /// Days before a vaccine or check-up is due.
  int get before => int.tryParse(s.picks['rem.before'] ?? '') ?? 3;
  set before(int v) => s.pickFor('rem.before', '$v');
  static const befores = {
    0: 'Only on the day',
    1: '1 day before',
    3: '3 days before',
    7: '1 week before',
  };

  /// Days until it asks again about something not done. 0 for never.
  int get again => int.tryParse(s.picks['rem.again'] ?? '') ?? 7;
  set again(int v) => s.pickFor('rem.again', '$v');
  static const agains = {0: 'Never', 7: 'Every week', 14: 'Every 2 weeks'};

  /// Hours before a booked visit. 24 stands for the evening before.
  Set<int> get visit => {
    for (final x in (s.picks['rem.visit'] ?? '24,1').split(','))
      ?int.tryParse(x),
  };
  void turnVisit(int hours) {
    final v = visit;
    v.contains(hours) ? v.remove(hours) : v.add(hours);
    s.pickFor('rem.visit', v.join(','));
  }

  static const visits = {
    48: '2 days before',
    24: 'The evening before',
    3: '3 hours before',
    1: '1 hour before',
  };

  /// How often to ask for a memory.
  String get memory =>
      memories.containsKey(s.picks['rem.memory']) ? s.picks['rem.memory']! : '';
  set memory(String v) => s.pickFor('rem.memory', v == '' ? null : v);
  static const memories = {
    '': 'To suit the age',
    'week': 'Every week',
    'two': 'Every 2 weeks',
    'month': 'Every month',
  };
}

/// What this person can be reminded about, from who they are today.
List<Nudging> kindsFor(Store s, Member m) {
  final plan = s.planFor(m);
  final sad = s.grieving(m), kid = m.isChild && m.dob != null;
  final old = kid ? Growth.ageOf(m, s.now) : 0;
  return [
    if (plan.any((i) => i.kind == PlanKind.vaccine)) Nudging.vaccines,
    if (plan.any((i) => i.kind != PlanKind.vaccine)) Nudging.checks,
    Nudging.visits,
    if (kid && old < 216) Nudging.growth,
    if (kid && old < milestones.last.month + 1) Nudging.milestones,
    if ((m.isChild || m.isPregnant) && !sad) Nudging.memories,
    if (cyclic(m, s.now) && !sad) Nudging.period,
    Nudging.daily,
  ];
}

String _offKey(Member m) => 'rem.off.${m.id}';

/// Everything that fits is on until someone switches it off.
bool nudgeOn(Store s, Member m, Nudging k) =>
    !(s.picks[_offKey(m)] ?? '').split(',').contains(k.name);

void setNudge(Store s, Member m, Iterable<Nudging> kinds, bool on) {
  final off = (s.picks[_offKey(m)] ?? '').split(',').toSet()..remove('');
  for (final k in kinds) {
    on ? off.remove(k.name) : off.add(k.name);
  }
  s.pickFor(_offKey(m), off.isEmpty ? null : off.join(','));
}

// ---- Visits to a hospital ---------------------------------------------------

List<HealthRecord> visitsOf(Store s, Member m) =>
    s.records
        .where((r) => r.memberId == m.id && r.type == RecordType.hospital)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

/// A follow-up that nobody has gone to yet. After a month it is let go.
List<HealthRecord> followUps(Store s, Member m) => [
  for (final r in visitsOf(s, m))
    if (r.again case final d?)
      if (daysBetween(d, s.now) <= 30 &&
          !visitsOf(
            s,
            m,
          ).any((x) => x.id != r.id && !x.date.isBefore(addDays(d, -7))))
        r,
];

// ---- Working them out -------------------------------------------------------

String _clock(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  return '$h:${t.minute.toString().padLeft(2, '0')} ${t.hour < 12 ? 'am' : 'pm'}';
}

const _mon = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];
String _date(DateTime d) => '${d.day} ${_mon[d.month - 1]}';

/// Some titles have a comma of their own.
String _few(List<String> x) => x.length < 4
    ? x.join('; ')
    : '${x.take(2).join('; ')}; and ${x.length - 2} more';

/// Repeats all fall on a Saturday, so a family is asked once in a week and not
/// about one thing each day.
final _saturday = DateTime(2024, 1, 6);
DateTime _gridFrom(DateTime d, int step) {
  final n = daysBetween(_saturday, d);
  return addDays(_saturday, (n / step).ceil() * step);
}

/// The ages for weighing and measuring: at each vaccine visit, then twice a
/// year, then yearly from 9 (IAP guidelines for parents, growth).
final _measureAt = <num>[
  1.5, 2.5, 3.5, 6, 9, 12, 15, 18, //
  for (var m = 24; m <= 108; m += 6) m,
  for (var m = 120; m < 216; m += 12) m,
];

/// A span of days in which one thing should happen, asked about again until
/// it has.
class _Span {
  const _Span(this.from, this.to, this.title, this.body, this.done);
  final DateTime from, to;
  final String title, body;
  final bool done;
}

class _Maker {
  _Maker(this.s) : t = NudgeTimes(s);
  final Store s;
  final NudgeTimes t;
  final out = <Nudge>[];
  DateTime get now => s.now;

  DateTime _at(DateTime d) => DateTime(d.year, d.month, d.day, 0, t.at);

  /// Days on which one step of the plan is asked about.
  Set<DateTime> _days(PlanItem i) {
    final again = t.again;
    final out = {if (t.before > 0) addDays(i.from, -t.before), i.from};
    if (again > 0) {
      var d = _gridFrom(addDays(i.from, 3), again);
      for (var n = 0; n < 4 && d.isBefore(i.to); n++) {
        out.add(d);
        d = addDays(d, again);
      }
    }
    if (daysBetween(i.from, i.to) >= 21) out.add(addDays(i.to, -5));
    // Catching up on a vaccine always helps. Other checks are let go.
    if (again > 0) {
      if (i.kind == PlanKind.vaccine) {
        final near = addDays(day(now), -60);
        var d = _gridFrom(i.to.isAfter(near) ? addDays(i.to, 1) : near, 28);
        for (; daysBetween(now, d) < 120; d = addDays(d, 28)) {
          out.add(d);
        }
      } else if (i.kind != PlanKind.check && i.kind != PlanKind.prepare) {
        out.add(addDays(i.to, 1));
      }
    }
    return out;
  }

  void _plan(Member m, Nudging kind) {
    final booked = {
      for (final b in s.bookings)
        if (b.memberId == m.id && b.status.isOpen) b.planItem,
    };
    final items = [
      for (final i in s.planFor(m))
        if (i.isOpen &&
            (i.kind == PlanKind.vaccine) == (kind == Nudging.vaccines) &&
            !booked.contains(i.id))
          i,
    ];
    final what = kind == Nudging.vaccines ? 'vaccines' : 'checks';
    void add(DateTime at, List<PlanItem> list, {DateTime? until}) {
      if (list.isEmpty) return;
      final d = day(at);
      final late = list.where((i) => d.isAfter(i.to)).toList();
      final one = list.length == 1 ? list.single : null;
      out.add(
        Nudge(
          at,
          one == null
              ? '${list.length} $what for ${m.name}'
              : '${m.name}: ${one.title}',
          one == null
              ? '${_few([for (final i in list) i.title])}.'
                    '${late.isEmpty ? '' : ' Tick what is done, or book.'}'
              : late.isNotEmpty
              ? 'Was due by ${_date(one.to)}. Book it, or tick it if it is done.'
              : d.isBefore(one.from)
              ? 'From ${_date(one.from)}. Book early for a time that suits you.'
              : 'It is time. Best by ${_date(one.to)}.',
          kind == Nudging.vaccines && m.isChild
              ? '/f/vaccines/${m.id}'
              : '/f/journey',
          kind: kind,
          memberId: m.id,
          until: until,
          late: late.isNotEmpty,
        ),
      );
    }

    // Everything that wants doing now, as one.
    final t0 = day(now), due = CarePlan.due(items, now);
    final open = [
      for (final i in items)
        if (due.contains(i) ||
            (t0.isBefore(i.from) && daysBetween(t0, i.from) <= t.before))
          i,
    ];
    DateTime? last;
    final ready = <PlanItem>[];
    final coming = <DateTime, List<PlanItem>>{};
    for (final i in items) {
      final days = _days(i);
      if (open.contains(i)) {
        final gone = days.map(_at).where((d) => !d.isAfter(now)).toList()
          ..sort();
        if (gone.isNotEmpty) {
          ready.add(i);
          if (last == null || gone.last.isAfter(last)) last = gone.last;
        }
      }
      for (final d in days) {
        final at = _at(d);
        if (at.isAfter(now)) (coming[at] ??= []).add(i);
      }
    }
    if (last != null) add(last, ready, until: addDays(now, 1));
    coming.forEach(add);
  }

  /// Asks at the start, and once more later if it is still not done.
  void _spans(Member m, Nudging kind, String route, Iterable<_Span> list) {
    for (final x in list) {
      if (x.done || !x.to.isAfter(now)) continue;
      final more = t.again == 0
          ? null
          : _gridFrom(addDays(x.from, 3), t.again < 14 ? 7 : 14);
      for (final d in [
        x.from,
        if (more != null && more.isBefore(x.to) && kind != Nudging.memories)
          more,
      ]) {
        out.add(
          Nudge(
            _at(d),
            x.title,
            x.body,
            route,
            kind: kind,
            memberId: m.id,
            until: x.to,
          ),
        );
      }
    }
  }

  bool _soon(DateTime d) => daysBetween(now, d) < 200;

  Iterable<_Span> _growth(Member m) sync* {
    final mine = s.measures.where(
      (x) => x.memberId == m.id && (x.kind == 'weight' || x.kind == 'length'),
    );
    for (final (n, a) in _measureAt.indexed) {
      final from = monthsAfter(m.dob!, a);
      if (!_soon(from)) return;
      var to = addDays(from, 45);
      if (n + 1 < _measureAt.length) {
        final next = monthsAfter(m.dob!, _measureAt[n + 1]);
        if (next.isBefore(to)) to = next;
      }
      yield _Span(
        from,
        to,
        'Weigh and measure ${m.name}',
        'Two minutes, and the growth chart shows how it is going.',
        mine.any((x) => !x.at.isBefore(addDays(from, -14))),
      );
    }
  }

  Iterable<_Span> _steps(Member m) sync* {
    final w = m.pretermWeeks;
    final early = w == null ? 0 : 280 - w * 7 - m.pretermDays;
    final ages = {for (final x in milestones) x.month}.toList();
    for (final (n, a) in ages.indexed) {
      DateTime on(int a) =>
          addDays(monthsAfter(m.dob!, a), a <= 24 ? early : 0);
      final from = on(a);
      if (!_soon(from)) return;
      var to = addDays(from, 45);
      if (n + 1 < ages.length && on(ages[n + 1]).isBefore(to)) {
        to = on(ages[n + 1]);
      }
      yield _Span(
        from,
        to,
        'What can ${m.name} do now?',
        'Look at the steps for ${a < 24 ? '$a months' : '${a ~/ 12} years'} and tick what you see.',
        milestones.any(
          (x) => x.month == a && s.reached.contains('${m.id}/${x.id}'),
        ),
      );
    }
  }

  Iterable<_Span> _memories(Member m) sync* {
    final how = t.memory;
    final kept = [
      for (final k in s.keeps)
        if (k.memberId == m.id &&
            k.familyId == s.familyId &&
            (k.kind == KeepKind.moment || k.kind == KeepKind.letter))
          k.at,
    ];
    bool has(DateTime from, int near) =>
        kept.any((d) => !d.isBefore(addDays(from, -near)) && !d.isAfter(now));
    final start = m.isChild ? m.dob! : addDays(m.edd!, -280); // day 0 of week 0
    final step = switch (how) {
      'two' => 14,
      _ => 7,
    };
    final age = daysBetween(start, now);
    final weekly = how == 'week' || how == 'two';
    _Span week(DateTime from, int n, [int by = 7]) {
      return _Span(
        from,
        addDays(from, by),
        m.isChild
            ? 'A memory of ${m.name}'
            : '${m.name}: week $n for the memory book',
        m.isChild
            ? 'A photo or one line from this week is enough.'
            : 'Write a line or add a picture, for your ${m.babies > 1 ? 'babies' : 'baby'} to see one day.',
        has(from, by ~/ 2),
      );
    }

    // By the week: all through a pregnancy, and a baby's first three months.
    if (!m.isChild || weekly) {
      final by = how == 'month' ? 28 : step;
      for (var d = age ~/ by * by; d < age + by * 6; d += by) {
        if (d < (m.isChild ? by : 28)) continue;
        if (!m.isChild && d > 287) return;
        yield week(addDays(start, d), d ~/ 7, by);
      }
      return;
    }
    if (how == '') {
      for (var d = age ~/ 7 * 7; d < 91 && d < age + 42; d += 7) {
        if (d > 0) yield week(addDays(start, d), d ~/ 7);
      }
    }
    // By the month. After five years twice a year is enough.
    for (var a = how == '' ? 3 : 1; a <= 216; a++) {
      if (how == '' && a > 60 && a % 6 != 0) continue;
      final from = monthsAfter(start, a);
      if (!_soon(from)) return;
      final to = monthsAfter(start, how == '' && a >= 60 ? a + 6 : a + 1);
      if (!to.isAfter(now)) continue;
      yield _Span(
        from,
        to.isAfter(addDays(from, 45)) ? addDays(from, 45) : to,
        a % 12 == 0
            ? '${m.name} turns ${a ~/ 12}'
            : a < 24
            ? '${m.name} at ${a == 1 ? '1 month' : '$a months'}'
            : a % 12 == 6
            ? '${m.name} at ${a ~/ 12} and a half'
            : 'A memory of ${m.name}',
        a % 12 == 0
            ? 'Add a birthday photo and a few words to the memory book.'
            : 'Add a photo or a line to the memory book.',
        has(from, 10),
      );
    }
  }

  void _visits(Member m) {
    final f = s.family;
    for (final b in s.bookings) {
      if (b.familyId != f.id || b.memberId != m.id) continue;
      final p = s.provider(b.providerId)?.name ?? 'Your booking';
      void add(DateTime at, String title, String body, DateTime until) =>
          out.add(
            Nudge(
              at,
              title,
              body,
              '/f/booking/${b.id}',
              kind: Nudging.visits,
              memberId: m.id,
              subject: b.id,
              until: until,
            ),
          );
      if (b.status == BookingStatus.confirmed) {
        final when = 'Visit on ${_date(b.start)} at ${_clock(b.start)}';
        for (final h in t.visit) {
          final eve = addDays(b.start, h == 48 ? -2 : -1);
          add(
            h >= 24
                ? DateTime(eve.year, eve.month, eve.day, 18)
                : b.start.subtract(Duration(hours: h)),
            '${m.name}: $p',
            when,
            b.start,
          );
        }
      }
      if (b.followUp case final d?) {
        final gone = s.bookings.any(
          (x) =>
              x.id != b.id &&
              x.memberId == m.id &&
              x.providerId == b.providerId &&
              (x.status.isOpen || x.status == BookingStatus.completed) &&
              !x.start.isBefore(addDays(d, -7)),
        );
        if (gone) continue;
        for (final n in {t.before, 0}) {
          add(
            _at(addDays(d, -n)),
            'Follow-up for ${m.name}',
            '$p asked to see ${m.isChild ? m.name : 'you'} around ${_date(d)}. Book a time.',
            addDays(d, 15),
          );
        }
      }
    }
    for (final r in followUps(s, m)) {
      final d = r.again!;
      for (final n in {t.before, 0}) {
        out.add(
          Nudge(
            _at(addDays(d, -n)),
            'Follow-up for ${m.name}',
            '${[r.title, if (r.from.isNotEmpty) r.from].join(', ')}, on ${_date(d)}.',
            '/f/record/${r.id}',
            kind: Nudging.visits,
            memberId: m.id,
            subject: r.id,
            until: addDays(d, 30),
            late: daysBetween(d, now) > 0,
          ),
        );
      }
    }
  }

  void _period(Member m) {
    final y = Cycle.of(s.measures, m, now);
    if (!y.known || y.stale || y.late > 0) return;
    out.add(
      Nudge(
        _at(addDays(y.next, -2)),
        '${m.name}: period expected around ${_date(y.next)}',
        'Keep what you need close by.',
        '/f/period',
        kind: Nudging.period,
        memberId: m.id,
        until: addDays(y.next, 1),
        secret: true,
      ),
    );
  }

  void _daily(Reminder r, Member? m) {
    final at = DateTime(now.year, now.month, now.day, 0, r.minutes);
    final gone = !at.isAfter(now), ticked = r.taken.contains(dayKey(now));
    Nudge make(DateTime at, bool daily) => Nudge(
      at,
      r.title,
      m == null ? 'Tap to tick it off.' : 'For ${m.name}',
      '/f/reminders',
      daily: daily,
      kind: Nudging.daily,
      memberId: r.memberId,
      subject: r.id,
      until: daily ? null : addDays(day(now), 1),
    );
    if (gone && !ticked) out.add(make(at, false));
    out.add(
      make(
        DateTime(
          now.year,
          now.month,
          now.day + (gone || ticked ? 1 : 0),
          0,
          r.minutes,
        ),
        true,
      ),
    );
  }

  List<Nudge> all() {
    if (s.role != Role.family || s.families.isEmpty) return out;
    final f = s.family;
    for (final m in f.members) {
      for (final k in kindsFor(s, m)) {
        if (!nudgeOn(s, m, k)) continue;
        switch (k) {
          case Nudging.vaccines || Nudging.checks:
            _plan(m, k);
          case Nudging.visits:
            _visits(m);
          case Nudging.growth:
            _spans(m, k, '/f/growth/${m.id}', _growth(m));
          case Nudging.milestones:
            _spans(m, k, '/f/milestones/${m.id}', _steps(m));
          case Nudging.memories:
            if (!m.isChild || m.dob != null) {
              _spans(m, k, '/f/memories/${m.id}', _memories(m));
            }
          case Nudging.period:
            _period(m);
          case Nudging.daily:
            for (final r in s.reminders) {
              if (r.familyId == f.id && r.on && r.memberId == m.id) {
                _daily(r, m);
              }
            }
        }
      }
    }
    return out;
  }
}

// ---- In the app -------------------------------------------------------------

/// What wants doing now, late ones first. Each person has one line for each
/// kind, so a list never fills up with the same thing.
List<Nudge> dueNow(Store s, [Member? only]) {
  final best = <String, Nudge>{};
  for (final n in _Maker(s).all()) {
    if (n.daily || n.at.isAfter(s.now)) continue;
    if (only != null && n.memberId != only.id) continue;
    if (!(n.until?.isAfter(s.now) ?? true)) continue;
    final k = '${n.kind}.${n.memberId}.${n.subject}';
    if (best[k] == null || n.at.isAfter(best[k]!.at)) best[k] = n;
  }
  return best.values.where((n) => !s.closed.contains('rem:${n.key}')).toList()
    ..sort((a, b) {
      if (a.late != b.late) return a.late ? -1 : 1;
      if (a.kind != b.kind) return a.kind!.index.compareTo(b.kind!.index);
      return b.at.compareTo(a.at);
    });
}

/// What comes next, soonest first. Tablets ring every day and are left out.
List<Nudge> laterOn(Store s, [Member? only]) =>
    _Maker(s)
        .all()
        .where(
          (n) =>
              !n.daily &&
              n.at.isAfter(s.now) &&
              (only == null || n.memberId == only.id),
        )
        .toList()
      ..sort((a, b) => a.at.compareTo(b.at));

/// How many have come since Alerts was last open.
int newNudges(Store s) => s.role != Role.family
    ? 0
    : dueNow(s).where((n) => !s.closed.contains('seen:${n.key}')).length;

/// What the bell shows.
int onTheBell(Store s) =>
    s.myAlerts.where((a) => !a.read).length + newNudges(s);

/// Keeps only what still matters, so the list does not grow for years.
void _mark(Store s, String how, Iterable<Nudge> list) {
  final old = {
    for (final x in s.closed)
      if (x.startsWith('rem:') || x.startsWith('seen:'))
        // The day is the last part of the key.
        if (DateTime.tryParse(x.split('.').last) case final d?)
          if (daysBetween(d, s.now) > 400) x,
  };
  s.change(
    () => s.closed
      ..removeAll(old)
      ..addAll([for (final n in list) '$how:${n.key}']),
  );
}

/// Away until the next time it comes round.
void putAway(Store s, Nudge n) => _mark(s, 'rem', [n]);
void bringNudge(Store s, Nudge n) =>
    s.change(() => s.closed.remove('rem:${n.key}'));
void sawNudges(Store s, Iterable<Nudge> list) => _mark(s, 'seen', list);

// ---- On the phone -----------------------------------------------------------

/// Everything the phone should ring for, soonest first. Worked out again on
/// every change, so a finished or cancelled thing never rings. Those that fall
/// on the same minute ring once, as one.
///
/// Anyone may see a locked phone. A provider's reminder never names the
/// patient, and a period reminder says only that there is something to open.
List<Nudge> nudgesFor(Store s) {
  if (!s.rings) return const [];
  final now = s.now, out = <Nudge>[];
  if (s.role == Role.provider) {
    for (final b in s.bookings) {
      if (b.providerId != s.providerId || b.status != BookingStatus.confirmed) {
        continue;
      }
      final at = b.start.subtract(const Duration(minutes: 30));
      if (at.isAfter(now)) {
        out.add(
          Nudge(
            at,
            'Next visit at ${_clock(b.start)}',
            'Open Bridgr to see who is coming.',
            '/p/booking/${b.id}',
          ),
        );
      }
    }
  }
  final same = <DateTime, List<Nudge>>{};
  for (final n in _Maker(s).all()) {
    if (!n.at.isAfter(now)) continue;
    n.daily ? out.add(n) : (same[n.at] ??= []).add(n);
  }
  same.forEach((at, list) {
    if (list.length == 1) {
      final n = list.single;
      out.add(
        n.secret
            ? Nudge(
                at,
                'Bridgr',
                'Something is coming up. Open the app to see it.',
                n.route,
                memberId: n.memberId,
              )
            : n,
      );
      return;
    }
    out.add(
      Nudge(
        at,
        '${list.length} reminders',
        '${_few([for (final n in list) n.secret ? 'Something coming up' : n.title])}.',
        '/f/alerts',
      ),
    );
  });
  out.sort((a, b) {
    // Daily ones first: a tablet matters more than a visit months away.
    if (a.daily != b.daily) return a.daily ? -1 : 1;
    return a.at.compareTo(b.at);
  });
  final list = out.take(mostNudges);
  if (s.picks['quiet'] == null) return list.toList();
  return [
    for (final n in list)
      Nudge(
        n.at,
        'Bridgr',
        'You have a reminder. Open the app to see it.',
        n.route,
        daily: n.daily,
        memberId: n.memberId,
      ),
  ];
}
