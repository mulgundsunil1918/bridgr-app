import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/content.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import '../family/faces.dart';
import '../family/shared.dart';
import 'practice.dart';
import 'workday.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});
  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late DateTime on = day(context.act.now);

  /// One person of a clinic's team, or nobody for all of them.
  String? only;

  @override
  Widget build(BuildContext context) {
    final s = context.store, me = s.me;
    final ids = desk(s), clinic = me.kind == ProviderKind.clinic;
    List<Booking> of(DateTime d) =>
        s.bookings
            .where(
              (b) =>
                  ids.contains(b.providerId) &&
                  daysBetween(d, b.start) == 0 &&
                  b.status != BookingStatus.cancelled &&
                  b.status != BookingStatus.declined,
            )
            .toList()
          ..sort((a, b) => a.start.compareTo(b.start));
    final all = of(on);
    final list = only == null
        ? all
        : all.where((b) => b.providerId == only).toList();
    final off = me.blocked.contains(dayKey(on));
    final works = clinic || (me.hours[on.weekday] ?? const []).isNotEmpty;
    final gone = on.isBefore(day(s.now));
    final team = [
      for (final p in s.providers)
        if (p.id != me.id && ids.contains(p.id)) p,
    ];
    final name = '${weekdays[on.weekday - 1]} ${When.date(on)}';
    final near = daysBetween(s.now, on).abs() < 2;
    return Screen(
      back: false,
      width: deskWidth,
      tone: needOf(me.specialty).tone,
      title: tr('Calendar'),
      seam: _Week(
        on,
        (d) => setState(() => on = d),
        count: (d) => of(d).length,
        off: (d) =>
            !clinic &&
            (me.blocked.contains(dayKey(d)) ||
                (me.hours[d.weekday] ?? const []).isEmpty),
      ),
      children: [
        Cols(flex: 5, [
          if (clinic && team.isNotEmpty)
            Side(
              Section(
                'Whose day',
                top: 12,
                children: [
                  Rows([
                    _Who(
                      'Everyone',
                      all.length,
                      only == null,
                      () => setState(() => only = null),
                      lead: const Glyph(Ph.usersThree, size: 40),
                    ),
                    for (final p in team)
                      _Who(
                        p.name,
                        all.where((b) => b.providerId == p.id).length,
                        only == p.id,
                        () => setState(() => only = p.id),
                        lead: ProviderFace(p, size: 48),
                      ),
                  ], indent: 78),
                ],
              ),
            ),
          Section(
            near ? '${When.near(on, s.now)}, $name' : name,
            top: 12,
            children: [
              if (list.isNotEmpty)
                DayLine(list, who: clinic && only == null, on: on)
              else
                Blank(
                  gone
                      ? 'Nobody came this day'
                      : off
                      ? 'A day off'
                      : !works
                      ? 'Not a working day'
                      : 'Nobody booked yet',
                  gone
                      ? 'Visits you finish stay here.'
                      : off
                      ? 'Rest well.'
                      : !works
                      ? 'It is outside your working hours.'
                      : clinic
                      ? 'New bookings show up here on their own.'
                      : 'Families can book any open time.',
                  doodle: off || !works ? Dood.sun : Dood.kite,
                ),
            ],
          ),
          if (!clinic && !gone)
            Side(
              Section(
                'Times families can book',
                top: 12,
                children: [_Open(on, off: off, works: works, booked: all)],
              ),
            ),
        ]),
      ],
    );
  }
}

/// Seven days to choose from, with how full each one is.
class _Week extends StatelessWidget {
  const _Week(this.on, this.go, {required this.count, required this.off});
  final DateTime on;
  final ValueChanged<DateTime> go;
  final int Function(DateTime) count;
  final bool Function(DateTime) off;

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final first = addDays(on, 1 - on.weekday), last = addDays(first, 6);
    final now = day(s.now);
    final here = !now.isBefore(first) && !now.isAfter(last);
    return Tile(
      margin: EdgeInsets.zero,
      pad: 8,
      child: Column(
        children: [
          Row(
            children: [
              IconAct(Ph.caretLeft, 'Week before', () => go(addDays(on, -7))),
              IconAct(Ph.caretRight, 'Week after', () => go(addDays(on, 7))),
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Tooltip(
                    message: 'Go to a date',
                    child: InkWell(
                      borderRadius: R.all,
                      onTap: () async {
                        final d = await showDatePicker(
                          context: context,
                          helpText: 'Go to a date',
                          initialDate: on,
                          firstDate: DateTime(now.year - 3),
                          lastDate: DateTime(now.year + 3),
                        );
                        if (d != null) go(day(d));
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 12,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                '${first.month == last.month ? '${first.day}' : When.date(first)} to ${When.date(last)}',
                                style: T.strong.copyWith(color: c.ink),
                              ),
                            ),
                            gap(4),
                            Icon(Ph.caretDown, size: 16, color: c.soft),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (!here) Quiet('Today', () => go(now)),
            ],
          ),
          gap(4),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(child: _cell(context, addDays(first, i), now)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cell(BuildContext context, DateTime d, DateTime now) {
    final c = context.c, tone = c.tone(Wearing.of(context));
    final sel = daysBetween(d, on) == 0, today = daysBetween(d, now) == 0;
    final n = count(d), shut = off(d), wide = context.isWide;
    final ink = sel ? c.onAction : (shut && n == 0 ? c.soft : c.ink);
    return Semantics(
      button: true,
      selected: sel,
      label:
          '${When.full(d)}${today ? ', today' : ''}, ${n == 0 && shut ? 'off' : countOf(n)}',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => go(d),
        borderRadius: R.all,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: sel ? c.ink : (today ? tone.tint : null),
            borderRadius: R.all,
          ),
          child: Column(
            children: [
              Text(
                When.weekday(d),
                textScaler: TextScaler.noScaling,
                style: T.label.copyWith(fontSize: T.least, color: ink),
              ),
              gap(4),
              Text(
                '${d.day}',
                textScaler: TextScaler.noScaling,
                style: T.head.copyWith(color: ink),
              ),
              gap(4),
              SizedBox(
                height: 16,
                child: n == 0 || wide
                    ? Text(
                        n > 0 ? countOf(n) : (shut ? 'Off' : ''),
                        textScaler: TextScaler.noScaling,
                        style: T.label.copyWith(
                          fontSize: T.least,
                          height: 1.3,
                          color: sel ? c.onAction : c.soft,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < n.clamp(0, 4); i++)
                            Container(
                              width: 5,
                              height: 5,
                              margin: const EdgeInsets.symmetric(horizontal: 1),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: sel ? c.onAction : tone.deep,
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String countOf(int n) => n == 0 ? 'no visits' : _visits(n);
}

String _visits(int n) => count(n, 'visit');

/// One of a clinic's team, and how many they see that day.
class _Who extends StatelessWidget {
  const _Who(this.name, this.n, this.on, this.onTap, {required this.lead});
  final String name;
  final int n;
  final bool on;
  final VoidCallback onTap;
  final Widget lead;
  @override
  Widget build(BuildContext context) => Semantics(
    selected: on,
    child: Item(
      lead: lead,
      title: name,
      sub: n == 0 ? 'No visits' : _visits(n),
      trail: on ? Icon(Ph.check, size: 20, color: context.c.ink) : null,
      onTap: onTap,
    ),
  );
}

/// The open times of one day by part of the day. A tap closes one.
class _Open extends StatelessWidget {
  const _Open(
    this.on, {
    required this.off,
    required this.works,
    required this.booked,
  });
  final DateTime on;
  final bool off, works;
  final List<Booking> booked;

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, me = s.me;
    final least = me.services.isEmpty
        ? null
        : me.services.map((x) => x.minutes).reduce((a, b) => a < b ? a : b);
    final free = least == null ? <DateTime>[] : s.slots(me, on, least);
    final held = {
      for (final b in me.blocked)
        if (b.startsWith('${dayKey(on)}T'))
          if (DateTime.parse(b) case final t when t.isAfter(s.now)) t,
    };
    final times = {...free, ...held}.toList()..sort();
    final parts = [
      ('Morning', times.where((x) => x.hour < 12)),
      ('Afternoon', times.where((x) => x.hour >= 12 && x.hour < 17)),
      ('Evening', times.where((x) => x.hour >= 17)),
    ];

    /// Closes or opens some times, and can be taken back.
    void flip(Iterable<String> keys, bool shut, [String? word]) {
      final a = context.act, p = a.me;
      final was = {...p.blocked};
      a.change(() => shut ? p.blocked.addAll(keys) : p.blocked.removeAll(keys));
      if (word == null) return;
      say(
        context,
        word,
        undo: 'Undo',
        onUndo: () => a.change(() {
          for (final k in keys) {
            was.contains(k) ? p.blocked.add(k) : p.blocked.remove(k);
          }
        }),
      );
    }

    final when = When.nearIn(on, s.now);
    if (off) {
      return _words(
        context,
        'You are taking this day off. Families cannot book it.',
        Btn(
          'Open this day again',
          () => flip([dayKey(on)], false),
          small: true,
          wide: false,
        ),
      );
    }
    if (least == null || !works) {
      return _words(
        context,
        least == null
            ? 'Add a service first. Families then see the times you are free.'
            : 'Your working hours have no time on a ${weekdays[on.weekday - 1]}.',
        Btn(
          least == null ? 'My services' : 'Working hours',
          () => context.push(least == null ? '/p/services' : '/p/hours'),
          small: true,
          second: true,
          wide: false,
        ),
      );
    }
    final open = booked.where((b) => b.status.isOpen).length;
    return Tile(
      pad: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            times.isEmpty
                ? 'No open times are left.'
                : 'Tap a time to close it. Tap again to open it.',
            style: T.small.copyWith(color: c.soft),
          ),
          for (final (name, x) in parts)
            if (x.isNotEmpty) ...[
              gap(8),
              Row(
                children: [
                  Expanded(
                    child: Text(name, style: T.strong.copyWith(color: c.ink)),
                  ),
                  if (x.every(held.contains))
                    Quiet(
                      'Open all',
                      () => flip([for (final t in x) slotKey(t)], false),
                    )
                  else
                    Quiet(
                      'Close all',
                      () => flip(
                        [for (final t in x) slotKey(t)],
                        true,
                        '$name closed',
                      ),
                    ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in x)
                    _Time(
                      t,
                      held.contains(t),
                      () => flip([slotKey(t)], !held.contains(t)),
                    ),
                ],
              ),
            ],
          gap(16),
          Divider(height: 1, thickness: 1, color: c.line),
          gap(8),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Late today there is nothing left to take off.
              if (times.isNotEmpty || daysBetween(s.now, on) != 0)
                Btn(
                  'Take this day off',
                  () => flip(
                    [dayKey(on)],
                    true,
                    open == 0
                        ? 'No one can book $when'
                        : 'No new bookings. ${open == 1 ? 'The visit' : 'The $open visits'} already booked ${open == 1 ? 'stays' : 'stay'}.',
                  ),
                  second: true,
                  small: true,
                  wide: false,
                ),
              Quiet('Working hours', () => context.push('/p/hours')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _words(BuildContext context, String text, Widget act) => Tile(
    pad: 16,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(text, style: T.body.copyWith(color: context.c.ink)),
        gap(12),
        act,
      ],
    ),
  );
}

/// One time: plain while families can book it, greyed with a lock when shut.
class _Time extends StatelessWidget {
  const _Time(this.at, this.shut, this.onTap);
  final DateTime at;
  final bool shut;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      button: true,
      label: '${When.time(at)}, ${shut ? 'closed' : 'open'}',
      excludeSemantics: true,
      child: Material(
        color: shut ? c.band : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: R.all,
          side: BorderSide(color: shut ? c.band : c.line, width: 1.2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 96),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (shut) ...[Icon(Ph.lock, size: 16, color: c.soft), gap(4)],
                  Flexible(
                    child: Text(
                      When.time(at),
                      style: T.label.copyWith(
                        fontSize: 14,
                        color: shut ? c.soft : c.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
