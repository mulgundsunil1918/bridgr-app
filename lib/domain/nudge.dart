import 'cycle.dart';
import 'models.dart';
import 'store.dart';

/// Kinds of phone reminder someone can switch on.
enum Nudging { daily, visits, plan, period }

Set<Nudging> nudgingOf(Object? saved) => {
  for (final x in Nudging.values)
    if (saved is List && saved.contains(x.name)) x,
};

/// One reminder the phone will show by itself, even with the app closed.
class Nudge {
  const Nudge(this.at, this.title, this.body, this.route, {this.daily = false});
  final DateTime at;
  final String title, body, route;

  /// Comes back every day at this time.
  final bool daily;

  @override
  String toString() => '$at $title | $body | $route${daily ? ' daily' : ''}';
}

/// iPhones keep at most 64 waiting reminders for one app.
const mostNudges = 50;

/// Everything the phone should remind this person about, soonest first. Worked
/// out again on every change, so a finished or cancelled thing never rings.
///
/// Anyone may see a locked phone. A provider's reminder never names the
/// patient, and a period reminder says only that there is something to open.
List<Nudge> nudgesFor(Store s) {
  final now = s.now, on = s.nudging, out = <Nudge>[];
  void add(DateTime at, String title, String body, String route) {
    if (at.isAfter(now)) out.add(Nudge(at, title, body, route));
  }

  DateTime atHour(DateTime d, int h) => DateTime(d.year, d.month, d.day, h);
  String clock(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    return '$h:${t.minute.toString().padLeft(2, '0')} ${t.hour < 12 ? 'am' : 'pm'}';
  }

  if (s.role == Role.provider && on.contains(Nudging.visits)) {
    for (final b in s.bookings) {
      if (b.providerId != s.providerId || b.status != BookingStatus.confirmed) {
        continue;
      }
      add(
        b.start.subtract(const Duration(minutes: 30)),
        'Next visit at ${clock(b.start)}',
        'Open Bridgr to see who is coming.',
        '/p/booking/${b.id}',
      );
    }
  }

  if (s.role == Role.family) {
    final f = s.family;
    if (on.contains(Nudging.daily)) {
      for (final r in s.reminders) {
        if (r.familyId != f.id || !r.on) continue;
        final today = DateTime(now.year, now.month, now.day, 0, r.minutes);
        final gone = !today.isAfter(now) || r.taken.contains(dayKey(now));
        final who = f.member(r.memberId)?.name;
        out.add(
          Nudge(
            DateTime(
              now.year,
              now.month,
              now.day + (gone ? 1 : 0),
              0,
              r.minutes,
            ),
            r.title,
            who == null ? 'Tap to tick it off.' : 'For $who',
            '/f/reminders',
            daily: true,
          ),
        );
      }
    }
    if (on.contains(Nudging.visits)) {
      for (final b in s.bookings) {
        if (b.familyId != f.id) continue;
        final p = s.provider(b.providerId)?.name ?? 'Your booking';
        final who = f.member(b.memberId)?.name ?? 'you';
        if (b.status == BookingStatus.confirmed) {
          add(
            atHour(addDays(b.start, -1), 18),
            'Tomorrow at ${clock(b.start)}',
            '$p, for $who',
            '/f/booking/${b.id}',
          );
          add(
            b.start.subtract(const Duration(hours: 1)),
            'In one hour, at ${clock(b.start)}',
            '$p, for $who',
            '/f/booking/${b.id}',
          );
        }
        if (b.followUp case final d?) {
          add(
            atHour(d, 10),
            'Time for a follow-up',
            '$p, for $who',
            '/f/booking/${b.id}',
          );
        }
      }
    }
    if (on.contains(Nudging.plan)) {
      for (final m in f.members) {
        for (final i in s.planFor(m, f)) {
          if (!i.isOpen) continue;
          add(
            atHour(i.from, 10),
            '${i.title} for ${m.name}',
            'It is time. Tap to book or to mark it done.',
            '/f/journey',
          );
          if (daysBetween(i.from, i.to) >= 14) {
            add(
              atHour(addDays(i.to, -5), 10),
              'Not done yet: ${i.title}',
              'For ${m.name}, best done in the next 5 days.',
              '/f/journey',
            );
          }
        }
      }
    }
    if (on.contains(Nudging.period)) {
      for (final m in f.members) {
        if (m.isChild || m.isPregnant) continue;
        final y = Cycle.of(s.measures, m, now);
        if (!y.known || y.stale || y.late > 0) continue;
        add(
          atHour(addDays(y.next, -2), 10),
          'Bridgr',
          'Something is coming up. Open the app to see it.',
          '/f/period',
        );
      }
    }
  }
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
      ),
  ];
}
