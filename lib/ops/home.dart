import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/content.dart';
import '../domain/desk.dart';
import '../domain/models.dart';
import '../domain/team.dart';
import '../family/shared.dart';
import '../practice/money.dart';
import 'ops.dart';
import 'parts.dart';

class OverviewPage extends StatefulWidget {
  const OverviewPage({super.key});
  @override
  State<OverviewPage> createState() => _OverviewPageState();
}

class _OverviewPageState extends State<OverviewPage> {
  int days = 30;
  int? week;

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, now = s.now;
    final a = Pulse(s, days), b = Pulse(s, days, days);
    final sales = s.sees(Area.bookings);
    final hour = now.hour;
    final tasks = s.cases
        .where((x) => x.who == s.staffId && x.lateAt(now))
        .length;
    final late = s.bills.where((x) => x.lateAt(now)).length;
    final needs = <(int, String, IconData, String)>[
      if (s.sees(Area.onboard))
        (
          waiting(s, '/o/onboard'),
          'Providers to check',
          Ph.sealCheck,
          '/o/onboard',
        ),
      if (s.sees(Area.bookings)) ...[
        (
          slowRequests(s).length,
          'Requests nobody answered',
          Ph.hourglass,
          '/o/bookings',
        ),
        (
          unclosed(s).length,
          'Past visits not closed',
          Ph.calendarCheck,
          '/o/bookings',
        ),
      ],
      if (s.sees(Area.money)) ...[
        (s.refundsDue.length, 'Refunds to send', Ph.wallet, '/o/money'),
        (late, 'Bills past their date', Ph.receipt, '/o/money?tab=bills'),
      ],
      if (s.sees(Area.support))
        (waiting(s, '/o/support'), 'Open questions', Ph.chatText, '/o/support'),
      if (s.sees(Area.safety))
        (waiting(s, '/o/safety'), 'Open reports', Ph.sealWarning, '/o/safety'),
      (tasks, 'Your work past its date', Ph.listChecks, '/o/work'),
    ];
    final busy = needs.where((x) => x.$1 > 0).toList();
    final monday = addDays(day(now), 1 - now.weekday);
    final weeks = [
      for (var i = 7; i >= 0; i--)
        () {
          final from = addDays(monday, -7 * i), to = addDays(from, 7);
          bool within(DateTime d) => !d.isBefore(from) && d.isBefore(to);
          return (
            from,
            s.bookings
                    .where(
                      (x) =>
                          x.status == BookingStatus.completed &&
                          within(x.start),
                    )
                    .fold<int>(0, (t, x) => t + x.kept) +
                s.orders
                    .where(
                      (o) =>
                          o.status == OrderStatus.delivered &&
                          within(o.createdAt),
                    )
                    .fold<int>(0, (t, o) => t + o.total),
          );
        }(),
    ];
    // Early in a week there is little to see, so last week opens first.
    final on = week ?? (now.weekday < 3 && weeks[6].$2 > 0 ? 6 : 7);
    final sold = a.care + a.goods, was = b.care + b.goods;
    final d = was == 0 ? 0 : ((sold - was) / was * 100).round();
    final span = days == 56 ? '8 weeks' : '$days days';
    final before = was == 0
        ? 'Nothing was sold in the $span before.'
        : d == 0
        ? 'Sales are the same as in the $span before.'
        : 'Sales are ${d.abs()}% ${d > 0 ? 'higher' : 'lower'} than in the $span before.';

    List<(String, int)> top(Iterable<String> all, [int n = 5]) {
      final by = <String, int>{};
      for (final x in all) {
        by[x] = (by[x] ?? 0) + 1;
      }
      final l = by.entries.map((e) => (e.key, e.value)).toList()
        ..sort((p, q) => q.$2.compareTo(p.$2));
      return l.take(n).toList();
    }

    Widget card(String title, Widget w) =>
        Section(title, children: [Tile(pad: 16, child: w)]);

    return Screen(
      back: false,
      width: deskWidth,
      tone: ToneName.plain,
      title:
          '${hour < 12 ? 'Good morning' : (hour < 17 ? 'Good afternoon' : 'Good evening')}, ${s.self.name.split(' ').first}',
      lead: '${s.self.role.label} at Bridgr. ${When.full(now)}',
      actions: [
        IconAct(
          Ph.bell,
          'Alerts',
          () => context.push('/o/alerts'),
          badge: s.myAlerts.where((a) => !a.read).length,
          round: true,
        ),
      ],
      children: [
        Cols([
          Section(
            'Needs you',
            top: 12,
            children: [
              if (busy.isEmpty)
                const Note(
                  'All clear. Nothing is waiting in your area.',
                  icon: Ph.sealCheck,
                )
              else
                Rows([
                  for (final (n, what, icon, path) in busy)
                    Item(
                      lead: Glyph(icon),
                      title: what,
                      trail: Text(
                        '$n',
                        style: T.head.copyWith(
                          color: c.ink,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      go: true,
                      onTap: () => context.go(path),
                    ),
                ], indent: 78),
            ],
          ),
          if (sales)
            Side(
              Section(
                'Sold each week',
                top: 12,
                children: [
                  Tile(
                    pad: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          money(weeks[on].$2),
                          style: T.title.copyWith(color: c.ink),
                        ),
                        Text(
                          on == 7
                              ? 'This week so far'
                              : on == 6
                              ? 'Last week'
                              : 'Week of ${When.date(weeks[on].$1)}',
                          style: T.small.copyWith(color: c.soft),
                        ),
                        gap(8),
                        WeekBars(weeks, on, (i) => setState(() => week = i)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ]),
        if (sales) ...[
          Section(
            'How it is going',
            children: [
              PickRow([
                for (final (n, t) in const [
                  (7, '7 days'),
                  (30, '30 days'),
                  (56, '8 weeks'),
                ])
                  Pick(t, days == n, () => setState(() => days = n)),
              ]),
              gap(12),
              Figures([
                Figure('${a.done.length}', 'Visits finished'),
                Figure('${a.active}', 'Families active'),
                Figure(money(a.care + a.goods), 'Sold on Bridgr'),
                Figure(money(a.share), 'Bridgr’s share'),
              ]),
              Pad(
                top: 8,
                child: Text(before, style: T.small.copyWith(color: c.soft)),
              ),
            ],
          ),
          Cols([
            card(
              'How well it works',
              Bars(
                [
                  ('Visits that took place', (a.completion * 100).round()),
                  ('Families who came back', (a.repeat * 100).round()),
                  ('Families who bought something', (a.buyers * 100).round()),
                ],
                of: 100,
                show: (v) => '$v%',
              ),
            ),
            card(
              'What families book',
              Bars(
                top(
                  a.done.map((x) {
                    final p = s.provider(x.providerId);
                    return p == null ? 'Other' : needOf(p.specialty).say;
                  }),
                ),
              ),
            ),
            Side(
              card(
                'How visits end',
                Bars([
                  for (final x in BookingStatus.values)
                    if (a.all.where((k) => k.status == x).length case final n
                        when n > 0)
                      (bookingTag(x).$1, n),
                ]),
              ),
            ),
            Side(
              card(
                'Busiest cities',
                Bars(
                  top(a.done.map((x) => s.provider(x.providerId)?.city ?? '')),
                ),
              ),
            ),
          ]),
        ],
        Cols([
          if (s.sees(Area.onboard))
            card(
              'From first contact to live',
              Bars([
                (
                  'Being contacted',
                  s.leads
                      .where(
                        (x) =>
                            x.stage != LeadStage.joined &&
                            x.stage != LeadStage.no,
                      )
                      .length,
                ),
                for (final (v, t) in const [
                  (Verification.submitted, 'Waiting for a check'),
                  (Verification.changes, 'Asked for changes'),
                  (Verification.live, 'Live'),
                  (Verification.paused, 'Paused'),
                ])
                  (t, s.providers.where((p) => p.status == v).length),
              ]),
            ),
          if (s.sees(Area.team) && s.log.isNotEmpty)
            Side(
              Section(
                'What the team did',
                action: 'See all',
                onAction: () => context.go('/o/log'),
                children: [
                  Rows([for (final l in s.log.take(5)) LogRow(l)], indent: 78),
                ],
              ),
            ),
        ]),
        if (!s.live) const _SeeAs(),
        if (!context.isWide)
          Pad(
            top: 16,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Quiet('Back to the start page', () {
                context.act.leave();
                context.go('/');
              }),
            ),
          ),
      ],
    );
  }
}

class LogRow extends StatelessWidget {
  const LogRow(this.l, {super.key});
  final LogLine l;
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    return Item(
      lead: Glyph(switch (l.area) {
        Area.onboard => Ph.sealCheck,
        Area.bookings => Ph.calendarCheck,
        Area.shop => Ph.package,
        Area.money => Ph.wallet,
        Area.support => Ph.chatText,
        Area.safety => Ph.sealWarning,
        Area.notices => Ph.bellRinging,
        Area.team => Ph.identificationCard,
      }),
      title: l.what,
      sub: '${l.name}, ${When.ago(l.at, s.now)}',
      go: l.route.isNotEmpty,
      onTap: l.route.isEmpty ? null : () => context.push(l.route),
    );
  }
}

/// Only in the preview: try the same dashboard with another role.
class _SeeAs extends StatelessWidget {
  const _SeeAs();
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    return Section(
      'Try another role',
      children: [
        Pad(
          child: Text(
            'This is the sample team. Choose a person to see what their role opens.',
            style: T.small.copyWith(color: context.c.soft),
          ),
        ),
        gap(8),
        Pad(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final x in s.staff.where((x) => x.active))
                Pick(
                  x.role.label,
                  x.id == s.staffId,
                  () => context.act.change(() => context.act.staffId = x.id),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

enum _Whose { mine, squads, everyone }

class WorkPage extends StatefulWidget {
  const WorkPage({super.key});
  @override
  State<WorkPage> createState() => _WorkPageState();
}

class _WorkPageState extends State<WorkPage> {
  _Whose whose = _Whose.mine;
  bool done = false;
  @override
  Widget build(BuildContext context) {
    final s = context.store, me = s.self;
    final all =
        s.cases
            .where((x) => (x.state == CaseState.done) == done)
            .where(
              (x) => switch (whose) {
                _Whose.mine => x.who == s.staffId,
                _Whose.squads => me.squads.contains(x.squad),
                _Whose.everyone => true,
              },
            )
            .toList()
          ..sort((a, b) {
            if (a.urgent != b.urgent) return a.urgent ? -1 : 1;
            return (a.due ?? DateTime(2999)).compareTo(b.due ?? DateTime(2999));
          });
    final mine = Area.values.where(s.can).toList();
    return Screen(
      back: false,
      width: deskWidth,
      tone: ToneName.plain,
      title: 'My work',
      lead: 'Everything someone is on, with the soonest first.',
      children: [
        ListHead(
          picks: [
            for (final (v, t) in const [
              (_Whose.mine, 'Mine'),
              (_Whose.squads, 'My teams'),
              (_Whose.everyone, 'Everyone'),
            ])
              Pick(
                t,
                !done && whose == v,
                () => setState(() => (whose = v, done = false)),
              ),
            Pick(
              'Finished',
              done,
              () => setState(() => (whose = _Whose.everyone, done = true)),
            ),
          ],
          add: mine.isEmpty ? null : ('Add a task', () => _add(context, mine)),
        ),
        if (all.isEmpty)
          Blank(
            done ? 'Nothing finished yet' : 'Nothing here',
            done
                ? 'Work you finish is kept here.'
                : 'Take something from Onboarding, Payments or Questions, or add a task.',
          )
        else
          Rows([
            for (final x in all)
              Item(
                lead: s.colleague(x.who) == null
                    ? const Glyph(Ph.circleDashed, size: 44)
                    : StaffFace(s.colleague(x.who)!),
                title: x.title,
                sub: [
                  s.colleague(x.who)?.name ?? 'Nobody yet',
                  x.area.label,
                  if (x.state == CaseState.waiting) 'waiting for them',
                ].join(', '),
                note: x.due == null ? null : dueText(x.due!, s.now),
                flag: done
                    ? null
                    : x.urgent
                    ? 'Urgent'
                    : (x.lateAt(s.now) ? 'Late' : null),
                go: true,
                onTap: () => context.push(x.route),
              ),
          ], indent: 74),
      ],
    );
  }

  void _add(BuildContext context, List<Area> mine) {
    final s = context.act, t = TextEditingController();
    var area = mine.first, who = s.staffId;
    var urgent = false;
    int? n = 3;
    sheet(
      context,
      title: 'Add a task',
      body: (ctx, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Labelled(
            'What needs doing?',
            Input(t, label: 'Task', onChanged: (_) => set(() {}), max: 200),
          ),
          Labelled(
            'Part of',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in mine)
                  Pick(
                    a.label,
                    area == a,
                    () => set(() {
                      area = a;
                      if (!(s.colleague(who)?.can(a) ?? false)) {
                        who = s.staffId;
                      }
                    }),
                  ),
              ],
            ),
          ),
          Labelled(
            'Who',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in s.staff.where((p) => p.can(area)))
                  Pick(p.name, who == p.id, () => set(() => who = p.id)),
              ],
            ),
          ),
          Labelled(
            'By',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (v, l) in const [
                  (null, 'No date'),
                  (0, 'Today'),
                  (1, 'Tomorrow'),
                  (3, 'In 3 days'),
                  (7, 'In a week'),
                ])
                  Pick(l, n == v, () => set(() => n = v)),
              ],
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: urgent,
            onChanged: (v) => set(() => urgent = v),
            title: Text('Urgent', style: T.body.copyWith(color: ctx.c.ink)),
          ),
          gap(8),
          Btn(
            'Add the task',
            t.text.trim().isEmpty
                ? null
                : () {
                    s.addTask(
                      area,
                      t.text,
                      who: who,
                      squad:
                          s.squads
                              .where((x) => x.area == area)
                              .firstOrNull
                              ?.id ??
                          '',
                      due: n == null ? null : addDays(day(s.now), n!),
                      urgent: urgent,
                    );
                    Navigator.pop(ctx);
                    say(context, 'Added');
                  },
          ),
        ],
      ),
    );
  }
}

class TaskPage extends StatelessWidget {
  const TaskPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final x = s.cases.where((x) => x.id == id).firstOrNull;
    if (x == null) return const Missing(home: '/o/work');
    final done = x.state == CaseState.done;
    void edit(void Function(Case) f) => context.act.change(() => f(x));
    final finish = !s.can(x.area)
        ? null
        : Btn(
            done ? 'Open it again' : 'Mark as done',
            () => edit((k) => k.state = done ? CaseState.open : CaseState.done),
            second: done,
          );
    return Screen(
      home: '/o/work',
      width: deskWidth,
      tone: ToneName.plain,
      title: x.title,
      lead: '${x.area.label}, added ${When.ago(x.at, s.now)}',
      bottom: twoCols(context) ? null : finish,
      children: [
        Cols([
          Side(
            Section(
              'Who and when',
              top: 12,
              children: [
                Rows([
                  Item(
                    lead: s.colleague(x.who) == null
                        ? const Glyph(Ph.circleDashed, size: 44)
                        : StaffFace(s.colleague(x.who)!),
                    title: s.colleague(x.who)?.name ?? 'Nobody yet',
                    sub: s.squad(x.squad)?.name,
                    go: s.can(x.area),
                    onTap: s.can(x.area)
                        ? () => workSheet(context, x.area, x, edit)
                        : null,
                  ),
                  if (x.due != null)
                    Item(
                      lead: const Glyph(Ph.clock, size: 44),
                      title: dueText(x.due!, s.now),
                      sub: x.urgent ? 'Urgent' : null,
                    ),
                ], indent: 74),
                if (finish != null && twoCols(context))
                  Pad(top: 16, child: finish),
              ],
            ),
          ),
          Section(
            'Notes',
            top: 12,
            action: s.can(x.area) ? 'Add' : null,
            onAction: () => writeSheet(
              context,
              title: 'Add a note',
              label: 'Only the team sees this',
              yes: 'Add',
              done: (t) => edit(
                (k) => k.notes = [...k.notes, CaseNote(s.self.name, t, s.now)],
              ),
            ),
            children: [
              if (x.notes.isEmpty)
                Pad(
                  child: Text(
                    'Nothing written yet.',
                    style: T.body.copyWith(color: c.soft),
                  ),
                ),
              Rows([
                for (final n in x.notes)
                  Item(title: n.text, sub: '${n.by}, ${When.ago(n.at, s.now)}'),
              ]),
            ],
          ),
        ]),
      ],
    );
  }
}

/// Everything else, on a phone.
class MorePage extends StatelessWidget {
  const MorePage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    return Screen(
      back: false,
      width: deskWidth,
      tone: ToneName.plain,
      title: 'Everything',
      lead: '${s.self.name}, ${s.self.role.label}',
      children: [
        Rows([
          for (final p in placesFor(s))
            Item(
              lead: Glyph(p.icon),
              title: p.label,
              sub: p.sub,
              trail: waiting(s, p.path) > 0
                  ? Tag('${waiting(s, p.path)}')
                  : null,
              go: true,
              onTap: () => context.go(p.path),
            ),
        ], indent: 78),
      ],
    );
  }
}
