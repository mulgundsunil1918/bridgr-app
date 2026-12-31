import 'dart:async';

import 'package:flutter/material.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/models.dart';
import 'also.dart';
import 'shared.dart';
import 'learn.dart';

/// Made for one hand in the dark: three large targets, nothing to type.
class DiaryPage extends StatefulWidget {
  const DiaryPage(this.id, {super.key});
  final String id;
  @override
  State<DiaryPage> createState() => _DiaryPageState();
}

class _DiaryPageState extends State<DiaryPage> {
  Timer? tick;
  @override
  void initState() {
    super.initState();
    tick = Timer.periodic(const Duration(seconds: 20), (_) => setState(() {}));
  }

  @override
  void dispose() {
    tick?.cancel();
    super.dispose();
  }

  static String long(Duration d) => d.inMinutes < 60
      ? '${d.inMinutes} min'
      : '${d.inHours} h ${d.inMinutes % 60} min';

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final m = s.family.member(widget.id);
    if (m == null) return const Missing(home: '/f/today');
    final all = s.diary.where((e) => e.memberId == m.id).toList()
      ..sort((a, b) => b.start.compareTo(a.start));
    DiaryEntry? last(DiaryKind k) => all.where((e) => e.kind == k).firstOrNull;
    final feed = last(DiaryKind.feed),
        sleep = last(DiaryKind.sleep),
        nappy = last(DiaryKind.nappy);
    final recent = all.where((e) => s.now.difference(e.start).inHours < 24);
    final feeds = recent.where((e) => e.kind == DiaryKind.feed).length;
    final wet = recent
        .where((e) => e.kind == DiaryKind.nappy && e.detail != 'Dirty')
        .length;
    final slept = recent
        .where((e) => e.kind == DiaryKind.sleep)
        .fold(
          Duration.zero,
          (a, e) => a + (e.end ?? s.now).difference(e.start),
        );
    final age = m.dob == null ? 99 : daysBetween(m.dob!, s.now);

    bool running(DiaryEntry? e) =>
        e != null && e.kind != DiaryKind.nappy && e.end == null;
    final twins = AlsoBar.of(s, m, 'diary');
    DiaryEntry? live(Member x, DiaryKind k) => s.diary
        .where((e) => e.memberId == x.id && e.kind == k && running(e))
        .firstOrNull;
    void add(DiaryKind k, String detail, {bool open = false}) => s.change(() {
      for (final x in [m, ...twins]) {
        if (x.id != m.id && live(x, k) != null) continue;
        s.diary.add(
          DiaryEntry(
            s.newId('e'),
            x.id,
            k,
            s.now,
            open ? null : (k == DiaryKind.nappy ? null : s.now),
            // Two at once drink from one side each.
            x.id == m.id || twins.length > 1
                ? detail
                : switch (detail) {
                    'Left' => 'Right',
                    'Right' => 'Left',
                    _ => detail,
                  },
          ),
        );
      }
    });
    void stop(DiaryKind k) => s.change(() {
      for (final x in [m, ...twins]) {
        live(x, k)?.end = s.now;
      }
    });

    final dark = Theme.of(context).brightness == Brightness.dark;
    Widget line(DiaryEntry e) => Item(
      lead: Icon(
        switch (e.kind) {
          DiaryKind.feed => Ph.drop,
          DiaryKind.sleep => Ph.moon,
          _ => Ph.baby,
        },
        size: 24,
        color: c.tone(switch (e.kind) {
          DiaryKind.feed => ToneName.child,
          DiaryKind.sleep => ToneName.child,
          _ => ToneName.child,
        }).deep,
      ),
      title: switch (e.kind) {
        DiaryKind.feed =>
          'Feed${e.detail.isEmpty ? '' : ', ${e.detail.toLowerCase()}'}',
        DiaryKind.sleep => 'Sleep',
        _ => 'Nappy, ${e.detail.toLowerCase()}',
      },
      sub:
          '${When.both(e.start, s.now)}${e.end != null && e.end != e.start ? ', ${long(e.end!.difference(e.start))}' : (running(e) ? ', now' : '')}',
      trail: IconAct(Ph.trash, 'Remove', () {
        s.change(() => s.diary.remove(e));
        say(
          context,
          'Removed',
          undo: 'Undo',
          onUndo: () => s.change(() => s.diary.add(e)),
        );
      }),
    );
    return Screen(
      home: '/f/today',
      tone: ToneName.child,
      width: deskWidth,
      doodles: const [Dood.moon, Dood.star],
      title: '${m.name}’s diary',
      actions: [
        IconAct(
          dark ? Ph.sun : Ph.moon,
          dark ? 'Day colours' : 'Night colours',
          () => context.act.change(() => s.shade = dark ? 'light' : 'dark'),
          round: true,
        ),
      ],
      children: [
        AlsoBar(m, 'diary'),
        Cols([
          _Track(
            tone: ToneName.child,
            icon: Ph.drop,
            title: running(feed)
                ? 'Feeding, ${feed!.detail.toLowerCase()} side'
                : 'Feed',
            sub: running(feed)
                ? long(s.now.difference(feed!.start))
                : (feed == null
                      ? 'None yet'
                      : 'Last started ${When.ago(feed.start, s.now)}${feed.detail.isEmpty ? '' : ', ${feed.detail.toLowerCase()}'}'),
            live: running(feed),
            actions: running(feed)
                ? [('Stop', () => stop(DiaryKind.feed))]
                : [
                    ('Left', () => add(DiaryKind.feed, 'Left', open: true)),
                    ('Right', () => add(DiaryKind.feed, 'Right', open: true)),
                    ('Expressed', () => add(DiaryKind.feed, 'Expressed milk')),
                  ],
            hint:
                feed != null &&
                    !running(feed) &&
                    (feed.detail == 'Left' || feed.detail == 'Right')
                ? 'Start with ${feed.detail == 'Left' ? 'right' : 'left'} this time'
                : null,
          ),
          _Track(
            tone: ToneName.child,
            icon: Ph.moon,
            title: running(sleep) ? 'Sleeping' : 'Sleep',
            sub: running(sleep)
                ? long(s.now.difference(sleep!.start))
                : (sleep == null
                      ? 'None yet'
                      : 'Woke ${When.ago(sleep.end!, s.now)}'),
            live: running(sleep),
            actions: running(sleep)
                ? [('Awake', () => stop(DiaryKind.sleep))]
                : [('Fell asleep', () => add(DiaryKind.sleep, '', open: true))],
          ),
          _Track(
            tone: ToneName.child,
            icon: Ph.baby,
            title: 'Nappy',
            sub: nappy == null
                ? 'None yet'
                : 'Last ${When.ago(nappy.start, s.now)}, ${nappy.detail.toLowerCase()}',
            actions: [
              ('Wet', () => add(DiaryKind.nappy, 'Wet')),
              ('Dirty', () => add(DiaryKind.nappy, 'Dirty')),
              ('Both', () => add(DiaryKind.nappy, 'Both')),
            ],
          ),
          Side(
            Section(
              'Last 24 hours',
              top: twoCols(context) ? 0 : 18,
              children: [
                Figures([
                  Figure('$feeds', 'feeds'),
                  Figure('${slept.inHours} h', 'asleep'),
                  Figure('$wet', 'wet nappies'),
                ]),
              ],
            ),
          ),
          if (all.any((e) => daysBetween(e.start, s.now) > 0))
            Side(_Week(all, s.now)),
          if (age <= 28)
            const Side(
              Padding(
                padding: EdgeInsets.only(top: 8),
                child: Note(
                  'Most newborns feed 8 to 12 times a day and have 6 or more wet nappies after day 5. Fewer than that, or a baby too sleepy to feed, needs a doctor today.',
                  tone: ToneName.child,
                ),
              ),
            ),
          Section(
            'Entries',
            children: [
              if (all.isEmpty)
                const Blank('Nothing yet', 'Tap a button above to begin.')
              else
                Rows([for (final e in all.take(4)) line(e)], indent: 58),
              if (all.length > 4) ...[
                gap(8),
                More(
                  'Earlier',
                  'The last ${all.length > 30 ? 30 : all.length} entries',
                  icon: Ph.clock,
                  tone: ToneName.child,
                  child: Column(
                    children: [for (final e in all.take(30).skip(4)) line(e)],
                  ),
                ),
              ],
            ],
          ),
          Side(
            LearnMore(
              m.dob != null && daysBetween(m.dob!, s.now) > 170
                  ? const ['solids', 'nappies', 'safe-sleep']
                  : const ['latch', 'nappies', 'safe-sleep'],
            ),
          ),
        ]),
      ],
    );
  }
}

/// Sleep as bars and feeds as numbers, a day at a time.
class _Week extends StatelessWidget {
  const _Week(this.all, this.now);
  final List<DiaryEntry> all;
  final DateTime now;

  /// Hours asleep that fall inside one day, also when a sleep crosses midnight.
  double _asleep(DateTime d) {
    final end = addDays(d, 1);
    var m = 0;
    for (final e in all.where((e) => e.kind == DiaryKind.sleep)) {
      final a = e.start.isBefore(d) ? d : e.start;
      final till = e.end ?? now;
      final b = till.isAfter(end) ? end : till;
      if (b.isAfter(a)) m += b.difference(a).inMinutes;
    }
    return m / 60;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final days = [for (var i = 6; i >= 0; i--) addDays(day(now), -i)];
    return Section(
      'This week',
      children: [
        Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hours asleep, with the number of feeds below',
                style: T.small.copyWith(color: c.soft),
              ),
              gap(8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final d in days)
                    Expanded(
                      child: Builder(
                        builder: (_) {
                          final h = _asleep(d);
                          final f = all
                              .where(
                                (e) =>
                                    e.kind == DiaryKind.feed &&
                                    daysBetween(e.start, d) == 0,
                              )
                              .length;
                          return Semantics(
                            label:
                                '${When.weekday(d)}, ${h.round()} hours asleep, $f feeds',
                            excludeSemantics: true,
                            child: Column(
                              children: [
                                Text(
                                  h < .5 ? '' : '${h.round()}',
                                  style: T.label.copyWith(color: c.ink),
                                ),
                                const SizedBox(height: 3),
                                Container(
                                  height: 3 + h.clamp(0, 24) * 3.4,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: h < .5
                                        ? c.line
                                        : c.tone(ToneName.child).bold,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  When.weekday(d)[0],
                                  style: T.small.copyWith(color: c.soft),
                                ),
                                Text(
                                  f == 0 ? '–' : '$f',
                                  style: T.label.copyWith(color: c.ink),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Track extends StatelessWidget {
  const _Track({
    required this.tone,
    required this.icon,
    required this.title,
    required this.sub,
    required this.actions,
    this.live = false,
    this.hint,
  });
  final ToneName tone;
  final IconData icon;
  final String title, sub;
  final String? hint;
  final bool live;
  final List<(String, VoidCallback)> actions;
  @override
  Widget build(BuildContext context) {
    final c = context.c, t = c.tone(tone);
    return Tile(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      color: t.bold,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Glyph(icon, tone: ToneName.plain),
              gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: T.head.copyWith(color: c.ink)),
                    Text(
                      sub,
                      style: T.small.copyWith(
                        color: c.ink,
                        fontWeight: live ? FontWeight.w600 : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (hint != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(hint!, style: T.small.copyWith(color: c.ink)),
            ),
          gap(16),
          Row(
            children: [
              for (final (i, (label, go)) in actions.indexed) ...[
                if (i > 0) gap(8),
                Expanded(
                  child: Material(
                    color: live ? c.ink : c.surface,
                    borderRadius: BorderRadius.circular(R.md),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: go,
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 48),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(4),
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: T.strong.copyWith(
                            color: live ? c.surface : c.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
