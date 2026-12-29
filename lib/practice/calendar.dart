import 'package:flutter/material.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import 'workday.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});
  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late DateTime on = day(context.act.now);

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, me = s.me;
    final ids = desk(s), clinic = me.kind == ProviderKind.clinic;
    final week = addDays(on, 1 - on.weekday);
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
    final list = of(on);
    final off = me.blocked.contains(dayKey(on));
    final minutes = me.services.isEmpty
        ? 20
        : me.services.map((x) => x.minutes).reduce((a, b) => a < b ? a : b);
    final free = clinic || me.services.isEmpty
        ? <DateTime>[]
        : s.slots(me, on, minutes);
    final held = me.blocked
        .where((b) => b.startsWith('${dayKey(on)}T'))
        .map(DateTime.parse)
        .toList();
    return Screen(
      back: false,
      width: 820,
      tone: ToneName.care,
      doodles: const [Dood.plane],
      title: tr('Calendar'),
      top: Builder(
        builder: (context) {
          final c = context.c;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    IconAct(
                      Ph.caretLeft,
                      'Week before',
                      () => setState(() => on = addDays(on, -7)),
                    ),
                    Expanded(
                      child: Text(
                        '${When.date(week)} to ${When.date(addDays(week, 6))}',
                        textAlign: TextAlign.center,
                        style: T.strong.copyWith(color: c.ink),
                      ),
                    ),
                    IconAct(
                      Ph.caretRight,
                      'Week after',
                      () => setState(() => on = addDays(on, 7)),
                    ),
                  ],
                ),
              ),
              Pad(
                top: 8,
                child: Row(
                  children: [
                    for (var i = 0; i < 7; i++)
                      Expanded(
                        child: Builder(
                          builder: (_) {
                            final d = addDays(week, i),
                                sel = daysBetween(d, on) == 0,
                                n = of(d).length;
                            return Semantics(
                              button: true,
                              selected: sel,
                              label: '${When.full(d)}, ${count(n, 'booking')}',
                              excludeSemantics: true,
                              child: InkWell(
                                onTap: () => setState(() => on = d),
                                borderRadius: BorderRadius.circular(R.md),
                                child: Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: sel ? c.ink : c.surface,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(R.md),
                                      bottom: Radius.circular(R.sm),
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        When.weekday(d),
                                        textScaler: TextScaler.noScaling,
                                        style: T.label.copyWith(
                                          fontSize: T.least,
                                          color: sel ? c.onAction : c.ink,
                                        ),
                                      ),
                                      gap(2),
                                      Text(
                                        '${d.day}',
                                        textScaler: TextScaler.noScaling,
                                        style: T.head.copyWith(
                                          color: sel
                                              ? c.onAction
                                              : (daysBetween(d, s.now) == 0
                                                    ? c.plain.deep
                                                    : c.ink),
                                        ),
                                      ),
                                      gap(4),
                                      Container(
                                        width: (n * 5.0).clamp(0, 26),
                                        height: 4,
                                        decoration: BoxDecoration(
                                          color: sel ? c.onAction : c.ink,
                                          borderRadius: BorderRadius.circular(
                                            2,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
              gap(16),
            ],
          );
        },
      ),
      children: [
        Section(
          When.near(on, s.now),
          top: 4,
          children: [
            if (list.isEmpty)
              Blank(
                off ? 'You are off this day.' : 'Nothing booked.',
                off
                    ? 'Rest well.'
                    : 'Families can still book the open times below.',
                doodle: off ? Dood.sun : Dood.cloud,
              )
            else
              DayLine(list, who: clinic, on: on),
          ],
        ),
        if (!clinic && !on.isBefore(day(s.now))) ...[
          Section(
            'Open times',
            children: [
              Tile(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      off
                          ? 'Families cannot book this day.'
                          : (free.isEmpty && held.isEmpty
                                ? 'No open times.'
                                : 'Tap a time to close it. Families will not see it.'),
                      style: T.small.copyWith(color: c.soft),
                    ),
                    gap(8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (!off) ...[
                          for (final x in {...free, ...held}.toList()..sort())
                            Pick(
                              When.time(x),
                              held.contains(x),
                              () => context.act.change(
                                () => held.contains(x)
                                    ? me.blocked.remove(slotKey(x))
                                    : me.blocked.add(slotKey(x)),
                              ),
                              icon: held.contains(x) ? Ph.lock : null,
                            ),
                        ],
                      ],
                    ),
                    gap(16),
                    Btn(
                      off ? 'Open this day again' : 'Take this day off',
                      () {
                        context.act.change(
                          () => off
                              ? me.blocked.remove(dayKey(on))
                              : me.blocked.add(dayKey(on)),
                        );
                        if (!off && list.any((b) => b.status.isOpen))
                          say(
                            context,
                            'No new bookings. Visits already booked stay unless you move or cancel them.',
                          );
                      },
                      second: true,
                      small: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
