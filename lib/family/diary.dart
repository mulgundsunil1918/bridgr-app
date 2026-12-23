import 'dart:async';

import 'package:flutter/material.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/models.dart';
import 'shared.dart';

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

    void add(DiaryKind k, String detail, {bool open = false}) => s.change(
      () => s.diary.add(
        DiaryEntry(
          s.newId('e'),
          m.id,
          k,
          s.now,
          open ? null : (k == DiaryKind.nappy ? null : s.now),
          detail,
        ),
      ),
    );
    bool running(DiaryEntry? e) =>
        e != null && e.kind != DiaryKind.nappy && e.end == null;

    return Screen(
      home: '/f/today',
      title: '${m.name}’s diary',
      actions: [
        IconAct(
          s.dusk ? Ph.sun : Ph.moon,
          s.dusk ? 'Day colours' : 'Night colours',
          () => context.act.change(() => s.dusk = !s.dusk),
        ),
      ],
      children: [
        _Track(
          tone: ToneName.coral,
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
              ? [('Stop', () => s.change(() => feed!.end = s.now))]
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
          tone: ToneName.blue,
          icon: Ph.moon,
          title: running(sleep) ? 'Sleeping' : 'Sleep',
          sub: running(sleep)
              ? long(s.now.difference(sleep!.start))
              : (sleep == null
                    ? 'None yet'
                    : 'Woke ${When.ago(sleep.end!, s.now)}'),
          live: running(sleep),
          actions: running(sleep)
              ? [('Awake', () => s.change(() => sleep!.end = s.now))]
              : [('Fell asleep', () => add(DiaryKind.sleep, '', open: true))],
        ),
        _Track(
          tone: ToneName.amber,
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
        Section(
          'Last 24 hours',
          children: [
            Figures([
              Figure('$feeds', 'feeds'),
              Figure('${slept.inHours} h', 'asleep'),
              Figure('$wet', 'wet nappies'),
            ]),
          ],
        ),
        if (age <= 28)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Note(
              'Most newborns feed 8 to 12 times a day and have 6 or more wet nappies after day 5. Fewer than that, or a baby too sleepy to feed, needs a doctor today.',
              tone: ToneName.amber,
            ),
          ),
        Section(
          'Entries',
          children: [
            if (all.isEmpty)
              const Blank('Nothing yet', 'Tap a button above to begin.')
            else
              Rows([
                for (final e in all.take(20))
                  Item(
                    lead: Icon(
                      switch (e.kind) {
                        DiaryKind.feed => Ph.drop,
                        DiaryKind.sleep => Ph.moon,
                        _ => Ph.baby,
                      },
                      size: 24,
                      color: c.tone(switch (e.kind) {
                        DiaryKind.feed => ToneName.coral,
                        DiaryKind.sleep => ToneName.blue,
                        _ => ToneName.amber,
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
                  ),
              ], indent: 58),
          ],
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Panel(
        tone: tone,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, size: 28, color: t.deep),
                gap(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: T.head.copyWith(color: c.ink)),
                      Text(
                        sub,
                        style: T.small.copyWith(
                          color: t.deep,
                          fontWeight: live ? FontWeight.w700 : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (hint != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(hint!, style: T.small.copyWith(color: c.ink)),
              ),
            gap(14),
            Row(
              children: [
                for (final (i, (label, go)) in actions.indexed) ...[
                  if (i > 0) gap(8),
                  Expanded(
                    child: Material(
                      color: live ? t.deep : c.surface,
                      borderRadius: BorderRadius.circular(12),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: go,
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 60),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.all(4),
                          child: Text(
                            label,
                            textAlign: TextAlign.center,
                            style: T.strong.copyWith(
                              color: live ? c.ground : t.deep,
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
      ),
    );
  }
}
