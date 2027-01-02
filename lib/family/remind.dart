import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/nudges.dart';
import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/models.dart';
import '../domain/nudge.dart';
import '../domain/store.dart';
import 'shared.dart';

IconData nudgeIcon(Nudging? k) => switch (k) {
  Nudging.vaccines => Ph.syringe,
  Nudging.checks => Ph.stethoscope,
  Nudging.visits => Ph.calendarCheck,
  Nudging.growth => Ph.ruler,
  Nudging.milestones => Ph.star,
  Nudging.memories => Ph.camera,
  Nudging.period => Ph.drop,
  Nudging.daily => Ph.pill,
  null => Ph.bellRinging,
};

/// Opens a reminder on the right person.
void openNudge(BuildContext context, Nudge n) {
  final s = context.act, who = n.memberId;
  if (who != null && s.memberId != who && s.family.member(who) != null) {
    s.change(() => s.memberId = who);
  }
  context.push(n.route);
}

/// One thing to do now. It can wait until it comes round again.
class NudgeRow extends StatelessWidget {
  const NudgeRow(this.n, {super.key, this.size = 36});
  final Nudge n;
  final double size;
  @override
  Widget build(BuildContext context) {
    final s = context.store, m = s.family.member(n.memberId ?? '');
    return Item(
      lead: Glyph(
        nudgeIcon(n.kind),
        tone: m == null ? ToneName.plain : toneOf(m, s.now),
        size: size,
      ),
      title: n.title,
      flag: n.late ? tr('Overdue') : null,
      sub: n.body,
      trail: IconAct(Ph.x, 'Not now: ${n.title}', () {
        final s = context.act;
        putAway(s, n);
        say(
          context,
          'Put away until next time',
          undo: 'Undo',
          onUndo: () => bringNudge(s, n),
        );
      }),
      onTap: () => openNudge(context, n),
    );
  }
}

/// What is waiting for the family, on the Alerts page. A long list starts
/// short.
class DueNudges extends StatefulWidget {
  const DueNudges({super.key, this.top = 12});
  final double top;
  @override
  State<DueNudges> createState() => _DueNudgesState();
}

class _DueNudgesState extends State<DueNudges> {
  bool all = false;
  static const first = 5;
  @override
  Widget build(BuildContext context) {
    final list = dueNow(context.store);
    if (list.isEmpty) return const SizedBox.shrink();
    final short = !all && list.length > first + 1;
    return Section(
      'Reminders for now',
      top: widget.top,
      action: short ? 'Show all ${list.length}' : null,
      onAction: () => setState(() => all = true),
      children: [
        Rows([
          for (final n in short ? list.take(first) : list) NudgeRow(n),
        ], indent: 64),
      ],
    );
  }
}

/// The next few days and weeks, so a family can see that it works.
class NextNudges extends StatelessWidget {
  const NextNudges({super.key, this.only, this.top = 18});
  final Member? only;
  final double top;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final list = laterOn(s, only).take(4).toList();
    return Section(
      'Coming up',
      top: top,
      children: [
        if (list.isEmpty)
          Pad(
            child: Text(
              'Nothing planned for now.',
              style: T.small.copyWith(color: c.soft),
            ),
          )
        else
          Rows([
            for (final n in list)
              Item(
                lead: Glyph(
                  nudgeIcon(n.kind),
                  tone: switch (s.family.member(n.memberId ?? '')) {
                    final m? => toneOf(m, s.now),
                    _ => ToneName.plain,
                  },
                ),
                title: n.title,
                sub: When.both(n.at, s.now),
                onTap: () => openNudge(context, n),
              ),
          ], indent: 64),
      ],
    );
  }
}

/// Whether this phone may ring. The phone's own question comes only when
/// someone switches it on.
class RingSwitch extends StatelessWidget {
  const RingSwitch({super.key, required this.sub});
  final String sub;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Rows([
          SwitchListTile(
            contentPadding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            value: s.rings,
            onChanged: (v) async {
              if (v && Nudges.possible && !await Nudges.it.ask()) {
                if (context.mounted) {
                  say(
                    context,
                    'Your phone is blocking Bridgr. Allow notifications in its settings.',
                  );
                }
                return;
              }
              s.change(() => s.rings = v);
            },
            title: Text(
              'Ring on this phone',
              style: T.strong.copyWith(color: c.ink),
            ),
            subtitle: Text(sub, style: T.small.copyWith(color: c.soft)),
          ),
        ]),
        if (!Nudges.possible)
          Pad(
            top: 8,
            child: Text(
              s.role == Role.family
                  ? 'A web page cannot ring once it is closed. Here, reminders wait for you under Alerts and on the Overview. They ring in the phone app.'
                  : 'A web page cannot ring once it is closed. Your choice is kept, and works in the phone app.',
              style: T.small.copyWith(color: c.soft),
            ),
          ),
      ],
    );
  }
}

/// "Everything", "Nothing", or how many of the kinds that fit this person.
String nudgeLine(Store s, Member m) {
  final kinds = kindsFor(s, m), on = kinds.where((k) => nudgeOn(s, m, k));
  return on.length == kinds.length
      ? 'Everything on'
      : on.isEmpty
      ? 'Everything off'
      : '${on.length} of ${kinds.length} on';
}

/// Everyone in the family. Each opens a list of what fits them.
class NudgePeople extends StatelessWidget {
  const NudgePeople({super.key, this.top = 18});
  final double top;
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    return Section(
      'For each person',
      top: top,
      children: [
        Rows([
          for (final m in s.family.inOrder)
            Item(
              lead: MemberFace(m, s.now, size: 42),
              title: m.name,
              sub: nudgeLine(s, m),
              go: true,
              onTap: () => context.push('/f/reminders/${m.id}'),
            ),
        ], indent: 70),
      ],
    );
  }
}

/// The time of day and how far ahead, for the whole family.
class NudgeWhen extends StatelessWidget {
  const NudgeWhen({super.key, this.top = 18});
  final double top;
  @override
  Widget build(BuildContext context) {
    final s = context.store, t = NudgeTimes(context.act);
    final kinds = {for (final m in s.family.members) ...kindsFor(s, m)};
    Widget one<X>(Map<X, String> all, X on, ValueChanged<X> to) => Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final e in all.entries)
          Pick(e.value, e.key == on, () => to(e.key)),
      ],
    );
    return Section(
      'When',
      top: top,
      children: [
        Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Labelled(
                'Time of day',
                Align(
                  alignment: Alignment.centerLeft,
                  child: Pick(When.minutes(t.at), false, () async {
                    final x = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(
                        hour: t.at ~/ 60,
                        minute: t.at % 60,
                      ),
                    );
                    if (x != null) t.at = x.hour * 60 + x.minute;
                  }, icon: Ph.clock),
                ),
                help: 'Visits and tablets keep their own times.',
              ),
              if (kinds.contains(Nudging.vaccines) ||
                  kinds.contains(Nudging.checks))
                Labelled(
                  'Before a vaccine or check-up is due',
                  one(NudgeTimes.befores, t.before, (v) => t.before = v),
                ),
              Labelled(
                'Ask again if it is not done',
                one(NudgeTimes.agains, t.again, (v) => t.again = v),
              ),
              Labelled(
                'Before a booked visit',
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final e in NudgeTimes.visits.entries)
                      Pick(
                        e.value,
                        t.visit.contains(e.key),
                        () => t.turnVisit(e.key),
                      ),
                  ],
                ),
                help: 'Choose as many as you like.',
              ),
              if (kinds.contains(Nudging.memories))
                Labelled(
                  'Add a memory',
                  one(NudgeTimes.memories, t.memory, (v) => t.memory = v),
                  help:
                      'To suit the age means weekly in pregnancy and for a new baby, then monthly.',
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// What one person is reminded about. Only what fits them is listed.
class PersonNudges extends StatelessWidget {
  const PersonNudges(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, m = s.family.member(id);
    if (m == null) return const Missing(home: '/f/reminders');
    final kinds = kindsFor(s, m), act = context.act;
    final any = kinds.any((k) => nudgeOn(s, m, k));
    return Screen(
      home: '/f/settings/alerts',
      width: deskWidth,
      tone: toneOf(m, s.now),
      title: 'Reminders for ${m.name}',
      lead: 'This list changes by itself as ${m.name}’s stage changes.',
      children: [
        gap(8),
        Cols([
          Section(
            'Remind us about',
            top: 12,
            action: any ? 'Turn all off' : 'Turn all on',
            onAction: () => setNudge(act, m, kinds, !any),
            children: [
              Rows([
                for (final k in kinds)
                  SwitchListTile(
                    contentPadding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                    secondary: Glyph(nudgeIcon(k), tone: toneOf(m, s.now)),
                    value: nudgeOn(s, m, k),
                    onChanged: (v) => setNudge(act, m, [k], v),
                    title: Text(
                      k.label,
                      style: T.strong.copyWith(color: c.ink),
                    ),
                    subtitle: Text(
                      k.about,
                      style: T.small.copyWith(color: c.soft),
                    ),
                  ),
              ], indent: 68),
            ],
          ),
          Side(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NextNudges(only: m, top: twoCols(context) ? 12 : 18),
                gap(12),
                Rows([
                  Item(
                    lead: const Glyph(Ph.clock),
                    title: 'Change when they come',
                    sub: 'Time of day, days before, how often',
                    go: true,
                    onTap: () => context.push('/f/settings/alerts'),
                  ),
                ]),
              ],
            ),
          ),
        ]),
      ],
    );
  }
}
