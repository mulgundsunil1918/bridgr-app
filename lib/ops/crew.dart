import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/desk.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import '../domain/team.dart';
import '../family/shared.dart';
import 'home.dart';
import 'parts.dart';

/// Colleagues, the teams they form, and what each role can do.
class CrewPage extends StatelessWidget {
  const CrewPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, mine = s.can(Area.team);
    final here = s.staff.where((x) => x.active).toList()
      ..sort((a, b) => a.role.index.compareTo(b.role.index));
    final gone = s.staff.where((x) => !x.active).toList();
    Widget row(Staff x) => Item(
      lead: StaffFace(x, size: 48),
      title: x.id == s.staffId ? '${x.name} (you)' : x.name,
      sub: x.custom ? '${x.role.label}, changed' : x.role.label,
      note: _load(s, x),
      go: true,
      onTap: () => context.push('/o/staff/${x.id}'),
    );
    return Screen(
      back: false,
      width: deskWidth,
      tone: ToneName.plain,
      title: 'Team and roles',
      lead: 'Who works at Bridgr, and what each of them can open.',
      children: [
        Cols([
          Section(
            'People',
            top: 12,
            action: mine ? 'Invite a colleague' : null,
            onAction: () => _invite(context),
            children: [
              Rows([for (final x in here) row(x)], indent: 78),
            ],
          ),
          if (s.staffInvites.isNotEmpty)
            Section(
              'Invited',
              children: [
                Rows([
                  for (final x in s.staffInvites)
                    Item(
                      lead: const Glyph(Ph.hourglass, size: 48),
                      title: x.name.isEmpty ? 'Someone' : x.name,
                      sub: '${x.role.label}, code ${x.spaced}',
                      note: x.until.isBefore(s.now)
                          ? 'Ran out'
                          : 'Works until ${When.date(x.until)}',
                      trail: mine
                          ? Quiet('Cancel', () => context.act.dropInvite(x))
                          : null,
                    ),
                ], indent: 78),
              ],
            ),
          Side(
            Section(
              'Teams',
              top: twoCols(context) ? 12 : 18,
              action: mine ? 'Make a team' : null,
              onAction: () => squadSheet(context),
              children: [
                if (s.squads.isEmpty)
                  Pad(
                    child: Text(
                      'Make a team for each kind of work, such as onboarding or refunds.',
                      style: T.body.copyWith(color: c.soft),
                    ),
                  )
                else
                  Rows([
                    for (final x in s.squads)
                      Item(
                        lead: const Glyph(Ph.usersThree, size: 48),
                        title: x.name,
                        sub:
                            '${count(s.staff.where((p) => p.active && p.squads.contains(x.id)).length, 'person', 'people')}, '
                            '${s.cases.where((k) => k.squad == x.id && k.state != CaseState.done).length} open',
                        note: x.about.isEmpty ? null : x.about,
                        go: true,
                        onTap: () => context.push('/o/squad/${x.id}'),
                      ),
                  ], indent: 78),
              ],
            ),
          ),
          if (gone.isNotEmpty)
            Section(
              'No longer here',
              children: [
                Rows([for (final x in gone) row(x)], indent: 78),
              ],
            ),
          Side(
            Section(
              'What each role can do',
              children: [
                for (final r in TeamRole.values)
                  Fold(
                    r.label,
                    child: Pad(
                      bottom: 12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.does, style: T.body.copyWith(color: c.ink)),
                          for (final a in r.areas)
                            FactRow(Ph.check, '${a.label}: ${a.does}'),
                        ],
                      ),
                    ),
                  ),
                gap(12),
                const Note(
                  'No role opens health details, notes, records or chats. The server refuses it, not only the app.',
                  icon: Ph.lock,
                ),
              ],
            ),
          ),
        ]),
      ],
    );
  }

  static String? _load(Store s, Staff x) {
    final n = s.cases
        .where((k) => k.who == x.id && k.state != CaseState.done)
        .length;
    final late = s.cases.where((k) => k.who == x.id && k.lateAt(s.now)).length;
    return n == 0
        ? null
        : '${count(n, 'thing')} to do${late > 0 ? ', $late late' : ''}';
  }

  void _invite(BuildContext context) {
    final s = context.act, name = TextEditingController();
    var role = TeamRole.support;
    var areas = {...role.areas}, squads = <String>{};
    var busy = false;
    sheet(
      context,
      title: 'Invite a colleague',
      body: (ctx, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Labelled(
            'Name',
            Input(name, label: 'Name', max: 60, onChanged: (_) => set(() {})),
          ),
          RolePick(
            role: role,
            areas: areas,
            onChanged: (r, a) => set(() => (role = r, areas = a)),
          ),
          if (s.squads.isNotEmpty)
            Labelled(
              'Teams',
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final x in s.squads)
                    Pick(
                      x.name,
                      squads.contains(x.id),
                      () => set(
                        () => squads.contains(x.id)
                            ? squads.remove(x.id)
                            : squads.add(x.id),
                      ),
                    ),
                ],
              ),
            ),
          Btn(
            busy ? 'One moment' : 'Make the code',
            busy || name.text.trim().isEmpty || !s.mayGive(role, areas)
                ? null
                : () async {
                    set(() => busy = true);
                    final x = await s.inviteStaff(
                      name.text.trim(),
                      role,
                      areas,
                      squads,
                    );
                    if (!ctx.mounted) return;
                    Navigator.pop(ctx);
                    if (x != null && context.mounted) _code(context, x);
                  },
          ),
        ],
      ),
    );
  }

  void _code(BuildContext context, StaffInvite x) => sheet(
    context,
    title: 'Code for ${x.name}',
    body: (ctx, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'They create their own Bridgr account, choose “Join the Bridgr team” and type this. It works once, for 7 days, as ${x.role.label}.',
          style: T.body.copyWith(color: ctx.c.soft),
        ),
        gap(16),
        SelectableText(
          x.spaced,
          textAlign: TextAlign.center,
          style: T.title.copyWith(color: ctx.c.ink, letterSpacing: 1.5),
        ),
        gap(16),
        Btn('Copy the code', () {
          Clipboard.setData(ClipboardData(text: x.spaced));
          Navigator.pop(ctx);
          say(context, 'Copied. Send it only to them.');
        }, icon: Ph.copy),
      ],
    ),
  );
}

/// A role, and the exact parts it opens when they differ.
class RolePick extends StatelessWidget {
  const RolePick({
    super.key,
    required this.role,
    required this.areas,
    required this.onChanged,
  });
  final TeamRole role;
  final Set<Area> areas;
  final void Function(TeamRole, Set<Area>) onChanged;
  @override
  Widget build(BuildContext context) {
    final s = context.act, fixed = role == TeamRole.owner;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Labelled(
          'Role',
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final r in TeamRole.values)
                if (s.mayGive(r, r.areas) || r == role)
                  Pick(r.label, r == role, () => onChanged(r, {...r.areas})),
            ],
          ),
          help: role.does,
        ),
        if (!fixed && role != TeamRole.viewer)
          Labelled(
            'What they can change',
            Column(
              children: [
                for (final a in Area.values)
                  if (s.self.isOwner || s.self.areas.contains(a))
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: context.c.action,
                      checkColor: context.c.onAction,
                      value: areas.contains(a),
                      onChanged: (v) => onChanged(
                        role,
                        v! ? {...areas, a} : ({...areas}..remove(a)),
                      ),
                      title: Text(
                        a.label,
                        style: T.body.copyWith(color: context.c.ink),
                      ),
                      subtitle: Text(
                        a.does,
                        style: T.small.copyWith(color: context.c.soft),
                      ),
                    ),
              ],
            ),
          ),
      ],
    );
  }
}

class StaffPage extends StatelessWidget {
  const StaffPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, x = s.colleague(id);
    if (x == null) return const Missing(home: '/o/team');
    final may = s.mayManage(x), log = s.log.where((l) => l.by == id).take(12);
    final work = s.cases
        .where((k) => k.who == id && k.state != CaseState.done)
        .toList();
    return Screen(
      home: '/o/team',
      width: deskWidth,
      tone: ToneName.plain,
      art: StaffFace(x, size: 78),
      title: x.name,
      lead: x.active ? x.role.label : 'No longer has access',
      children: [
        Cols([
          Side(
            Section(
              'Details',
              top: 12,
              children: [
                Rows([
                  if (x.email.isNotEmpty)
                    Item(lead: const Glyph(Ph.chatText), title: x.email),
                  if (x.since != null)
                    Item(
                      lead: const Glyph(Ph.calendarBlank),
                      title: 'Joined ${When.full(x.since!)}',
                    ),
                  Item(
                    lead: const Glyph(Ph.identificationCard),
                    title: x.role.label,
                    sub: x.custom
                        ? 'Changed from the usual: ${x.areas.isEmpty ? 'can only look' : x.areas.map((a) => a.label).join(', ')}'
                        : x.role.does,
                    go: may,
                    onTap: may ? () => _role(context, x) : null,
                  ),
                  Item(
                    lead: const Glyph(Ph.usersThree),
                    title: x.squads.isEmpty
                        ? 'Not in a team yet'
                        : [
                            for (final k in s.squads)
                              if (x.squads.contains(k.id)) k.name,
                          ].join(', '),
                    go: s.can(Area.team),
                    onTap: s.can(Area.team) ? () => _squads(context, x) : null,
                  ),
                ], indent: 78),
              ],
            ),
          ),
          Section(
            'Working on',
            top: twoCols(context) ? 12 : 18,
            children: [
              if (work.isEmpty)
                Pad(
                  child: Text(
                    'Nothing at the moment.',
                    style: T.body.copyWith(color: c.soft),
                  ),
                )
              else
                Rows([
                  for (final k in work)
                    Item(
                      title: k.title,
                      sub: k.area.label,
                      note: k.due == null ? null : dueText(k.due!, s.now),
                      flag: k.urgent
                          ? 'Urgent'
                          : (k.lateAt(s.now) ? 'Late' : null),
                      go: true,
                      onTap: () => context.push(k.route),
                    ),
                ]),
            ],
          ),
          if (log.isNotEmpty)
            Section(
              'What they did',
              children: [
                Rows([for (final l in log) LogRow(l)], indent: 78),
              ],
            ),
          if (may)
            Side(
              Pad(
                top: 16,
                child: Btn(
                  x.active ? 'End their access' : 'Let them back in',
                  () async {
                    final s = context.act;
                    if (await confirm(
                      context,
                      title: x.active
                          ? 'End ${x.name}’s access?'
                          : 'Let ${x.name} back in?',
                      text: x.active
                          ? 'It ends at once on every device. Their open work goes back to the team.'
                          : 'They can open everything their role opens.',
                      yes: x.active ? 'End access' : 'Let them in',
                      danger: x.active,
                    )) {
                      final k = s.colleague(id);
                      if (k != null) s.setActive(k, !k.active);
                    }
                  },
                  second: true,
                  danger: x.active,
                ),
              ),
            )
          else if (x.id == s.staffId)
            Side(
              Pad(
                top: 12,
                child: Text(
                  'Nobody can change their own role. Ask another owner.',
                  style: T.small.copyWith(color: c.soft),
                ),
              ),
            ),
        ]),
      ],
    );
  }

  void _role(BuildContext context, Staff x) {
    final s = context.act;
    var role = x.role, areas = {...x.areas};
    sheet(
      context,
      title: 'Role for ${x.name}',
      body: (ctx, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RolePick(
            role: role,
            areas: areas,
            onChanged: (r, a) => set(() => (role = r, areas = a)),
          ),
          Btn(
            tr('Save'),
            s.mayGive(role, areas)
                ? () {
                    final k = s.colleague(x.id);
                    if (k != null) s.setRole(k, role, areas);
                    Navigator.pop(ctx);
                  }
                : null,
          ),
        ],
      ),
    );
  }

  void _squads(BuildContext context, Staff x) => sheet(
    context,
    title: 'Teams for ${x.name}',
    body: (ctx, set) {
      final s = context.act, k = s.colleague(x.id) ?? x;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final q in s.squads)
                Pick(q.name, k.squads.contains(q.id), () {
                  s.setSquads(
                    k,
                    k.squads.contains(q.id)
                        ? ({...k.squads}..remove(q.id))
                        : {...k.squads, q.id},
                  );
                  set(() {});
                }),
            ],
          ),
          gap(16),
          Btn('Done', () => Navigator.pop(ctx)),
        ],
      );
    },
  );
}

Future<void> squadSheet(BuildContext context, [Squad? was]) {
  final s = context.act;
  final name = TextEditingController(text: was?.name),
      about = TextEditingController(text: was?.about);
  var lead = was?.lead ?? '';
  Area? area = was?.area;
  final people = {
    for (final p in s.staff)
      if (was != null && p.squads.contains(was.id)) p.id,
  };
  return sheet(
    context,
    title: was == null ? 'Make a team' : 'Change the team',
    body: (ctx, set) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Labelled(
          'Name',
          Input(name, label: 'Name', max: 60, onChanged: (_) => set(() {})),
        ),
        Labelled(
          'What it does',
          Input(about, label: 'What it does', max: 160, lines: 2),
        ),
        Labelled(
          'New work comes from',
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Pick('Nowhere', area == null, () => set(() => area = null)),
              for (final a in Area.values)
                Pick(a.label, area == a, () => set(() => area = a)),
            ],
          ),
          help: 'New work of this kind goes to this team by itself.',
        ),
        Labelled(
          'People',
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in s.staff.where((p) => p.active))
                Pick(
                  p.name,
                  people.contains(p.id),
                  () => set(() {
                    if (!people.add(p.id)) {
                      people.remove(p.id);
                      if (lead == p.id) lead = '';
                    }
                  }),
                ),
            ],
          ),
        ),
        if (people.isNotEmpty)
          Labelled(
            'Who leads it',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in s.staff.where((p) => people.contains(p.id)))
                  Pick(p.name, lead == p.id, () => set(() => lead = p.id)),
              ],
            ),
          ),
        Btn(
          was == null ? 'Make the team' : tr('Save'),
          name.text.trim().isEmpty
              ? null
              : () {
                  final x = was ?? Squad(s.newId('u'), '');
                  x
                    ..name = name.text.trim()
                    ..about = about.text.trim()
                    ..area = area
                    ..lead = lead;
                  s.saveSquad(x, isNew: was == null);
                  s.change(() {
                    for (final p in s.staff) {
                      final on = people.contains(p.id);
                      if (on == p.squads.contains(x.id)) continue;
                      p.squads = on
                          ? {...p.squads, x.id}
                          : ({...p.squads}..remove(x.id));
                    }
                  });
                  Navigator.pop(ctx);
                },
        ),
      ],
    ),
  );
}

class SquadPage extends StatelessWidget {
  const SquadPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, x = s.squad(id);
    if (x == null) return const Missing(home: '/o/team');
    final people = s.staff
        .where((p) => p.active && p.squads.contains(id))
        .toList();
    final all = s.cases.where((k) => k.squad == id).toList();
    final open = all.where((k) => k.state != CaseState.done).toList()
      ..sort(
        (a, b) => (a.due ?? DateTime(2999)).compareTo(b.due ?? DateTime(2999)),
      );
    return Screen(
      home: '/o/team',
      width: deskWidth,
      tone: ToneName.plain,
      title: x.name,
      lead: x.about.isEmpty ? null : x.about,
      children: [
        Figures([
          Figure('${people.length}', people.length == 1 ? 'person' : 'people'),
          Figure('${open.length}', 'open'),
          Figure('${all.length - open.length}', 'finished'),
        ]),
        Cols([
          Side(
            Section(
              'People',
              children: [
                if (people.isEmpty)
                  Pad(
                    child: Text(
                      'Nobody yet.',
                      style: T.body.copyWith(color: c.soft),
                    ),
                  )
                else
                  Rows([
                    for (final p in people)
                      Item(
                        lead: StaffFace(p),
                        title: p.name,
                        sub: p.role.label,
                        trail: x.lead == p.id ? const Tag('Leads') : null,
                        go: true,
                        onTap: () => context.push('/o/staff/${p.id}'),
                      ),
                  ], indent: 74),
              ],
            ),
          ),
          Section(
            'Open work',
            children: [
              if (open.isEmpty)
                Pad(
                  child: Text(
                    'Nothing is waiting.',
                    style: T.body.copyWith(color: c.soft),
                  ),
                )
              else
                Rows([
                  for (final k in open)
                    Item(
                      title: k.title,
                      sub: s.colleague(k.who)?.name ?? 'Nobody yet',
                      note: k.due == null ? null : dueText(k.due!, s.now),
                      flag: k.lateAt(s.now) ? 'Late' : null,
                      go: true,
                      onTap: () => context.push(k.route),
                    ),
                ]),
            ],
          ),
          if (s.can(Area.team))
            Side(
              Pad(
                top: 16,
                child: Row(
                  children: [
                    Quiet('Change the team', () => squadSheet(context, x)),
                    const Spacer(),
                    Quiet('Remove', () async {
                      final s = context.act;
                      if (await confirm(
                        context,
                        title: 'Remove ${x.name}?',
                        text:
                            'The people stay. Their open work stays with them, without a team.',
                        yes: 'Remove',
                        danger: true,
                      )) {
                        if (context.mounted) context.go('/o/team');
                        final k = s.squad(id);
                        if (k != null) s.dropSquad(k);
                      }
                    }, danger: true),
                  ],
                ),
              ),
            ),
        ]),
      ],
    );
  }
}

class LogPage extends StatefulWidget {
  const LogPage({super.key});
  @override
  State<LogPage> createState() => _LogPageState();
}

class _LogPageState extends State<LogPage> {
  String who = '';
  Area? area;
  int show = 60;
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final names = {for (final l in s.log) l.by: l.name};
    final list = [
      for (final l in s.log)
        if ((who == '' || l.by == who) && (area == null || l.area == area)) l,
    ]..sort((a, b) => b.at.compareTo(a.at));
    return Screen(
      back: false,
      width: deskWidth,
      tone: ToneName.plain,
      title: 'Activity log',
      lead: 'Written by itself. Nobody can change or delete a line.',
      children: [
        ListHead(
          filters: [
            DropPick(
              'Who',
              who == '' ? null : who,
              names,
              (x) => setState(() => who = x ?? ''),
              all: 'Everyone',
            ),
            DropPick(
              'Part',
              area,
              {
                for (final a in Area.values)
                  if (s.log.any((l) => l.area == a)) a: a.label,
              },
              (x) => setState(() => area = x),
              all: 'Everything',
            ),
          ],
        ),
        if (list.isEmpty)
          const Blank('Nothing here yet', 'What the team does is noted here.')
        else
          Rows([for (final l in list.take(show)) LogRow(l)], indent: 78),
        if (list.length > show)
          Pad(
            top: 12,
            child: Btn(
              'Show more',
              () => setState(() => show += 60),
              second: true,
            ),
          ),
        if (list.isNotEmpty)
          Pad(
            top: 8,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Quiet(
                'Copy for a spreadsheet',
                () => copyTable(
                  context,
                  const ['When', 'Who', 'Part', 'What'],
                  [
                    for (final l in list)
                      [
                        '${When.full(l.at)} ${When.time(l.at)}',
                        l.name,
                        l.area.label,
                        l.what,
                      ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class NoticesPage extends StatelessWidget {
  const NoticesPage({super.key});
  static String to(Notice n) =>
      '${switch (n.to) {
        'families' => 'Families',
        'providers' => 'Providers',
        _ => 'Everyone',
      }}${n.state == '' ? '' : ' in ${n.state}'}';

  @override
  Widget build(BuildContext context) {
    final s = context.store, mine = s.can(Area.notices);
    final list = [...s.notices]..sort((a, b) => b.at.compareTo(a.at));
    return Screen(
      back: false,
      width: deskWidth,
      tone: ToneName.plain,
      title: 'Notices',
      lead:
          'A short message at the top of the app, such as holiday hours or a vaccine camp.',
      children: [
        if (mine) ListHead(add: ('Write a notice', () => _write(context))),
        if (list.isEmpty)
          const Blank('No notices', 'What you write is shown until its date.')
        else
          Rows([
            for (final n in list)
              Item(
                lead: const Glyph(Ph.bellRinging, size: 44),
                title: n.title,
                sub: n.text,
                note: '${to(n)}, until ${When.date(n.until)}',
                trail: n.until.isBefore(day(s.now))
                    ? const Tag('Over')
                    : (mine
                          ? Quiet('Take down', () => context.act.unpost(n))
                          : null),
              ),
          ], indent: 74),
      ],
    );
  }

  void _write(BuildContext context) {
    final s = context.act;
    final title = TextEditingController(), text = TextEditingController();
    var who = 'all', state = '';
    var until = addDays(day(s.now), 7);
    final states = {
      for (final p in s.providers) p.state,
      for (final f in s.contacts) f.state,
    }.where((x) => x != '').toList()..sort();
    sheet(
      context,
      title: 'Write a notice',
      body: (ctx, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Labelled(
            'Heading',
            Input(
              title,
              label: 'Heading',
              max: 60,
              onChanged: (_) => set(() {}),
            ),
          ),
          Labelled(
            'Message',
            Input(
              text,
              label: 'Message',
              lines: 3,
              max: 300,
              onChanged: (_) => set(() {}),
            ),
          ),
          Labelled(
            'Who sees it',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (v, t) in const [
                  ('all', 'Everyone'),
                  ('families', 'Families'),
                  ('providers', 'Providers'),
                ])
                  Pick(t, who == v, () => set(() => who = v)),
              ],
            ),
          ),
          if (states.length > 1)
            Labelled(
              'Where',
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Pick('Everywhere', state == '', () => set(() => state = '')),
                  for (final x in states)
                    Pick(x, state == x, () => set(() => state = x)),
                ],
              ),
            ),
          Labelled(
            'Until',
            DateField(
              until,
              (d) => set(() => until = d),
              first: day(s.now),
              last: addDays(day(s.now), 90),
              show: When.full,
            ),
          ),
          Btn(
            'Show it',
            title.text.trim().isEmpty || text.text.trim().isEmpty
                ? null
                : () {
                    s.post(
                      Notice(
                        id: s.newId('no'),
                        title: title.text.trim(),
                        text: text.text.trim(),
                        to: who,
                        state: state,
                        at: s.now,
                        until: until,
                      ),
                    );
                    Navigator.pop(ctx);
                  },
          ),
        ],
      ),
    );
  }
}

/// Parts of the app that can be paused, and how people reach Bridgr.
class AppPage extends StatefulWidget {
  const AppPage({super.key});
  @override
  State<AppPage> createState() => _AppPageState();
}

class _AppPageState extends State<AppPage> {
  final email = TextEditingController(),
      phone = TextEditingController(),
      hours = TextEditingController(),
      upi = TextEditingController(),
      officer = TextEditingController(),
      note = TextEditingController();
  bool filled = false;

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, x = s.config;
    final mine = s.can(Area.notices);
    if (!filled) {
      filled = true;
      email.text = x.email;
      phone.text = x.phone;
      hours.text = x.hours;
      upi.text = x.upi;
      officer.text = x.officer;
      note.text = x.note;
    }
    Widget flick(
      String title,
      String sub,
      bool on,
      void Function(AppConfig, bool) set,
    ) => SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: gutter),
      value: on,
      onChanged: mine
          ? (v) async {
              final s = context.act;
              if (!v &&
                  !await confirm(
                    context,
                    title: 'Pause $title?',
                    text: 'Nobody can use it until you switch it on again.',
                    yes: 'Pause it',
                    danger: true,
                  )) {
                return;
              }
              s.configure(
                (k) => set(k, v),
                '${v ? 'Switched on' : 'Paused'}: $title',
              );
            }
          : null,
      title: Text(title, style: T.strong.copyWith(color: c.ink)),
      subtitle: Text(sub, style: T.small.copyWith(color: c.soft)),
    );
    final changed =
        email.text.trim() != x.email ||
        phone.text.trim() != x.phone ||
        hours.text.trim() != x.hours ||
        upi.text.trim() != x.upi ||
        officer.text.trim() != x.officer ||
        note.text.trim() != x.note;
    return Screen(
      back: false,
      width: deskWidth,
      tone: ToneName.plain,
      title: 'App switches',
      lead: 'Pause a part of the app if something goes wrong.',
      children: [
        Cols([
          Section(
            'What is on',
            top: 12,
            children: [
              Rows([
                flick(
                  'New bookings',
                  'Visits already booked go on',
                  x.bookings,
                  (k, v) => k.bookings = v,
                ),
                flick(
                  'Shop orders',
                  'Orders already placed go on',
                  x.shop,
                  (k, v) => k.shop = v,
                ),
                flick(
                  'New providers',
                  'People can still save a listing, but not send it',
                  x.joining,
                  (k, v) => k.joining = v,
                ),
              ]),
            ],
          ),
          Side(
            Section(
              'What people see',
              top: twoCols(context) ? 12 : 18,
              children: [
                Pad(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Labelled(
                        'Message while something is paused',
                        Input(
                          note,
                          label: 'Message',
                          hint:
                              'We are fixing a problem. Please try again tonight.',
                          lines: 2,
                          max: 200,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      Labelled(
                        'Email for questions',
                        Input(
                          email,
                          label: 'Email',
                          type: TextInputType.emailAddress,
                          max: 80,
                          onChanged: (_) => setState(() {}),
                        ),
                        help:
                            'Shown to families and providers under Ask Bridgr.',
                      ),
                      Labelled(
                        'Phone for questions',
                        Input(
                          phone,
                          label: 'Phone',
                          type: TextInputType.phone,
                          max: 16,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      Labelled(
                        'When someone answers',
                        Input(
                          hours,
                          label: 'Hours',
                          hint: 'Monday to Saturday, 9 am to 6 pm',
                          max: 80,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      Labelled(
                        'Grievance officer',
                        Input(
                          officer,
                          label: 'Grievance officer',
                          hint: 'Full name',
                          max: 80,
                          onChanged: (_) => setState(() {}),
                        ),
                        help:
                            'The person who answers for complaints. Indian law asks for a name, shown under Ask Bridgr.',
                      ),
                      Labelled(
                        'UPI address for monthly bills',
                        Input(
                          upi,
                          label: 'UPI address',
                          hint: 'bridgr@bank',
                          max: 80,
                          onChanged: (_) => setState(() {}),
                        ),
                        help: 'Providers see it on their bill.',
                      ),
                      if (mine)
                        Btn(
                          tr('Save'),
                          changed
                              ? () {
                                  context.act.configure(
                                    (k) => k
                                      ..email = email.text.trim()
                                      ..phone = phone.text.trim()
                                      ..hours = hours.text.trim()
                                      ..upi = upi.text.trim()
                                      ..officer = officer.text.trim()
                                      ..note = note.text.trim(),
                                    'Changed the contact details',
                                  );
                                  say(context, 'Saved');
                                }
                              : null,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ]),
      ],
    );
  }
}
