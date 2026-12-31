import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/content.dart';
import '../domain/desk.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import '../domain/team.dart';

/// One place on the team side, shown only to people whose role opens it.
class Place {
  const Place(this.path, this.label, this.icon, this.sub, [this.area]);
  final String path, label, sub;
  final IconData icon;
  final Area? area;
}

const teamPlaces = [
  Place('/o/overview', 'Overview', Ph.chartLineUp, 'How Bridgr is doing'),
  Place('/o/work', 'My work', Ph.listChecks, 'What was given to you'),
  Place(
    '/o/onboard',
    'Onboarding',
    Ph.sealCheck,
    'Invite, check and approve providers',
    Area.onboard,
  ),
  Place(
    '/o/bookings',
    'Appointments',
    Ph.calendarCheck,
    'Confirm, move and cancel',
    Area.bookings,
  ),
  Place(
    '/o/money',
    'Payments',
    Ph.wallet,
    'Refunds and monthly bills',
    Area.money,
  ),
  Place('/o/orders', 'Orders', Ph.package, 'Follow every order', Area.shop),
  Place(
    '/o/families',
    'Families',
    Ph.usersThree,
    'Contact details and bookings',
    Area.bookings,
  ),
  Place(
    '/o/support',
    'Questions',
    Ph.chatText,
    'From families and providers',
    Area.support,
  ),
  Place(
    '/o/safety',
    'Safety',
    Ph.sealWarning,
    'Reports, reviews and holds',
    Area.safety,
  ),
  Place(
    '/o/supply',
    'Cities',
    Ph.mapPin,
    'Where care is missing',
    Area.onboard,
  ),
  Place('/o/rates', 'Rates', Ph.percent, 'What Bridgr keeps', Area.money),
  Place(
    '/o/notices',
    'Notices',
    Ph.bellRinging,
    'Tell everyone something',
    Area.notices,
  ),
  Place(
    '/o/app',
    'App switches',
    Ph.gear,
    'Pause parts of the app, contact details',
    Area.notices,
  ),
  Place(
    '/o/team',
    'Team and roles',
    Ph.identificationCard,
    'Colleagues, teams, who can do what',
    Area.team,
  ),
  Place(
    '/o/log',
    'Activity log',
    Ph.clockClockwise,
    'Who did what, and when',
    Area.team,
  ),
  Place('/o/me', 'My settings', Ph.userCircle, 'Text size, colours, language'),
];

bool opens(Store s, Place p) =>
    p.area == null ||
    s.sees(p.area!) ||
    (p.path == '/o/families' && s.sees(Area.shop));

List<Place> placesFor(Store s) => [
  for (final p in teamPlaces)
    if (opens(s, p)) p,
];

/// Whether this address is one this role may open. Pages about one thing
/// follow the list they come from.
Area? areaOf(String path) => switch (path.split('/').elementAtOrNull(2)) {
  'onboard' || 'verify' || 'lead' || 'provider' || 'supply' => Area.onboard,
  'bookings' || 'booking' || 'families' || 'family' => Area.bookings,
  'money' || 'bill' || 'rates' => Area.money,
  'orders' || 'order' => Area.shop,
  'support' || 'ticket' => Area.support,
  'safety' || 'reviews' => Area.safety,
  'notices' || 'app' => Area.notices,
  'team' || 'staff' || 'squad' || 'log' => Area.team,
  _ => null,
};

bool mayOpen(Store s, String path) {
  final a = areaOf(path);
  final what = path.split('/').elementAtOrNull(2);
  return a == null ||
      s.sees(a) ||
      // A provider's page is useful to anyone who follows a booking or a bill.
      (what == 'provider' && Area.values.any(s.sees)) ||
      ((what == 'families' || what == 'family') && s.sees(Area.shop));
}

/// How many things wait in one place.
int waiting(Store s, String path) => switch (path) {
  '/o/work' =>
    s.cases
        .where((x) => x.who == s.staffId && x.state == CaseState.open)
        .length,
  '/o/onboard' =>
    s.providers
        .where(
          (p) => p.status == Verification.submitted || recheckDue(p, s.now),
        )
        .length,
  '/o/bookings' => slowRequests(s).length + unclosed(s).length,
  '/o/money' =>
    s.refundsDue.length +
        s.reports.where((r) => r.open && r.area == Area.money).length +
        s.bills.where((b) => b.state == BillState.said).length,
  '/o/support' => s.tickets.where((t) => t.open).length,
  '/o/safety' => s.reports.where((r) => r.open && r.area == Area.safety).length,
  _ => 0,
};

/// Visits that ended hours ago and that nobody marked as finished or missed.
List<Booking> unclosed(Store s) => s.bookings
    .where(
      (b) =>
          b.status == BookingStatus.confirmed &&
          b.end.isBefore(s.now.subtract(const Duration(hours: 3))),
    )
    .toList();

/// Requests nobody answered for a day, or that start within a day.
List<Booking> slowRequests(Store s) =>
    s.bookings
        .where(
          (b) =>
              b.status == BookingStatus.requested &&
              b.start.isAfter(s.now) &&
              (s.now.difference(b.createdAt).inHours > 24 ||
                  b.start.difference(s.now).inHours < 24),
        )
        .toList()
      ..sort((a, b) => a.start.compareTo(b.start));

/// A search box over a list.
class SearchBox extends StatelessWidget {
  const SearchBox(this.ctrl, this.hint, this.onChanged, {super.key});
  final TextEditingController ctrl;
  final String hint;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => Pad(
    bottom: 8,
    child: Input(ctrl, label: hint, hint: hint, onChanged: onChanged),
  );
}

/// The top of a list: which part of it, a search, one more choice, and what
/// can be added. On a phone they stand under each other.
class ListHead extends StatelessWidget {
  const ListHead({
    super.key,
    this.picks = const [],
    this.search,
    this.filters = const [],
    this.add,
  });
  final List<Widget> picks, filters;
  final SearchBox? search;
  final (String, VoidCallback)? add;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) {
      final wide = box.maxWidth >= 720;
      Widget btn(bool full) => Btn(add!.$1, add!.$2, icon: Ph.plus, wide: full);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (add != null && !wide) Pad(bottom: 12, child: btn(true)),
          if (picks.isNotEmpty || (wide && add != null))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Expanded(child: PickRow(picks)),
                  if (add != null && wide)
                    Padding(
                      padding: const EdgeInsets.only(right: gutter),
                      child: btn(false),
                    ),
                ],
              ),
            ),
          if (search != null || filters.isNotEmpty)
            wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (search != null) Expanded(child: search!),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          search == null ? gutter : 0,
                          0,
                          filters.isEmpty ? 0 : gutter,
                          filters.isEmpty ? 0 : 12,
                        ),
                        child: Wrap(spacing: 8, children: filters),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ?search,
                      if (filters.isNotEmpty)
                        Pad(
                          bottom: 12,
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: filters,
                          ),
                        ),
                    ],
                  ),
        ],
      );
    },
  );
}

/// One choice out of many, opened from a button that shows what is chosen.
class DropPick<X extends Object> extends StatelessWidget {
  const DropPick(
    this.title,
    this.on,
    this.options,
    this.onPick, {
    super.key,
    this.all,
  });
  final String title;
  final X? on;
  final Map<X, String> options;
  final ValueChanged<X?> onPick;

  /// What stands for "no choice made". Without it there is always a choice.
  final String? all;
  @override
  Widget build(BuildContext context) => Pick(
    on == null ? all ?? title : options[on] ?? title,
    all != null && on != null,
    () => sheet(
      context,
      title: title,
      body: (ctx, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (X? x, String t) in [
            if (all != null) (null, all!),
            for (final e in options.entries) (e.key, e.value),
          ])
            Item(
              title: t,
              trail: x == on
                  ? Icon(Ph.check, size: 20, color: ctx.c.ink)
                  : null,
              onTap: () {
                Navigator.pop(ctx);
                onPick(x);
              },
            ),
        ],
      ),
    ),
    drop: true,
  );
}

/// Amounts or counts side by side, longest first, one colour.
class Bars extends StatelessWidget {
  const Bars(this.rows, {super.key, this.show, this.of});
  final List<(String, int)> rows;

  /// What a full bar stands for. The longest row, unless given.
  final int? of;
  final String Function(int)? show;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final top = of ?? rows.fold<int>(1, (a, r) => r.$2 > a ? r.$2 : a);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, (name, v)) in rows.indexed) ...[
          if (i > 0) gap(8),
          Row(
            children: [
              Expanded(
                child: Text(name, style: T.small.copyWith(color: c.ink)),
              ),
              Text(
                show?.call(v) ?? '$v',
                style: T.small.copyWith(
                  fontWeight: FontWeight.w600,
                  color: c.ink,
                ),
              ),
            ],
          ),
          gap(4),
          ExcludeSemantics(
            child: Container(
              height: 8,
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: v == 0 ? 0 : (v / top).clamp(.02, 1),
                child: Container(
                  decoration: BoxDecoration(
                    color: c.plain.mark,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

String initialsOf(String name) => name
    .split(' ')
    .where((x) => x.isNotEmpty)
    .take(2)
    .map((x) => x.characters.first)
    .join();

class StaffFace extends StatelessWidget {
  const StaffFace(this.x, {super.key, this.size = 44});
  final Staff x;
  final double size;
  @override
  Widget build(BuildContext context) => ArchPortrait(
    name: x.name,
    tone: context.c.tone(ToneName.plain),
    size: size,
  );
}

/// A date, for work: "Today", "3 days late".
String dueText(DateTime d, DateTime now) {
  final n = daysBetween(now, d);
  return n < 0 ? '${count(-n, 'day')} late' : 'Due ${When.nearIn(d, now)}';
}

/// Who is on this, by when, and what the team has said. The same card sits
/// under a provider, a booking, a refund, a question and a report.
class CaseCard extends StatelessWidget {
  const CaseCard(
    this.area,
    this.ref, {
    super.key,
    required this.title,
    required this.route,
  });
  final Area area;
  final String ref, title, route;

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    if (!(s.can(area) || s.self.role == TeamRole.viewer)) {
      return const SizedBox.shrink();
    }
    final x = s.caseOf(area, ref);
    final who = x == null ? null : s.colleague(x.who);
    void edit(void Function(Case) f) =>
        s.work(area, ref, title: title, route: route, edit: f);
    return Section(
      'Team notes',
      children: [
        Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Tag(who == null ? 'Nobody yet' : who.name),
                  if (x != null && s.squad(x.squad) != null)
                    Tag(s.squad(x.squad)!.name),
                  if (x?.due != null)
                    x!.lateAt(s.now)
                        ? Tag.late(dueText(x.due!, s.now))
                        : Tag(dueText(x.due!, s.now)),
                  if (x?.urgent ?? false) const Tag.late('Urgent'),
                  if (x?.state == CaseState.waiting)
                    const Tag('Waiting for them'),
                  if (x?.state == CaseState.done) const Tag('Done'),
                ],
              ),
              for (final n in x?.notes ?? const <CaseNote>[]) ...[
                gap(12),
                Text(
                  '${n.by}, ${When.ago(n.at, s.now)}',
                  style: T.small.copyWith(color: c.soft),
                ),
                CopyText(n.text, style: T.body.copyWith(color: c.ink)),
              ],
              if (s.can(area)) ...[
                gap(16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (x?.who != s.staffId)
                      Btn(
                        'Take it',
                        () => edit((k) => k.who = s.staffId),
                        small: true,
                      ),
                    Btn(
                      'Give to',
                      () => workSheet(context, area, x, edit),
                      small: true,
                      second: true,
                    ),
                    Btn(
                      'Add a note',
                      () => writeSheet(
                        context,
                        title: 'Add a note',
                        label: 'Only the team sees this',
                        yes: 'Add',
                        help: 'Do not write health details here.',
                        done: (t) => context.act.work(
                          area,
                          ref,
                          title: title,
                          route: route,
                          edit: (k) => k.notes = [
                            ...k.notes,
                            CaseNote(context.act.self.name, t, context.act.now),
                          ],
                        ),
                      ),
                      small: true,
                      second: true,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Who, which team, by when, how pressing, and how far it is.
Future<void> workSheet(
  BuildContext context,
  Area area,
  Case? x,
  void Function(void Function(Case)) edit,
) {
  final s = context.act;
  var who = x?.who ?? '', squad = x?.squad ?? '';
  var urgent = x?.urgent ?? false, state = x?.state ?? CaseState.open;
  DateTime? due = x?.due;
  return sheet(
    context,
    title: 'Who does this?',
    body: (ctx, set) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Labelled(
          'Person',
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Pick('Nobody', who == '', () => set(() => who = '')),
              for (final p in s.staff.where((p) => p.can(area)))
                Pick(p.name, who == p.id, () => set(() => who = p.id)),
            ],
          ),
        ),
        if (s.squads.isNotEmpty)
          Labelled(
            'Team',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Pick('None', squad == '', () => set(() => squad = '')),
                for (final t in s.squads)
                  Pick(t.name, squad == t.id, () => set(() => squad = t.id)),
              ],
            ),
          ),
        Labelled(
          'By',
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (n, t) in const [
                (null, 'No date'),
                (0, 'Today'),
                (1, 'Tomorrow'),
                (3, 'In 3 days'),
                (7, 'In a week'),
              ])
                Pick(
                  t,
                  n == null
                      ? due == null
                      : due != null && daysBetween(s.now, due!) == n,
                  () => set(
                    () => due = n == null ? null : addDays(day(s.now), n),
                  ),
                ),
            ],
          ),
        ),
        Labelled(
          'How far',
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (v, t) in const [
                (CaseState.open, 'To do'),
                (CaseState.waiting, 'Waiting for them'),
                (CaseState.done, 'Done'),
              ])
                Pick(t, state == v, () => set(() => state = v)),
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
        Btn(tr('Save'), () {
          edit(
            (k) => k
              ..who = who
              ..squad = squad
              ..due = due
              ..urgent = urgent
              ..state = state,
          );
          Navigator.pop(ctx);
        }),
      ],
    ),
  );
}

/// One box to write in, one button to send it.
Future<void> writeSheet(
  BuildContext context, {
  required String title,
  required String label,
  required String yes,
  required void Function(String) done,
  String help = '',
  List<String> ready = const [],
  String start = '',
  bool danger = false,
}) {
  final t = TextEditingController(text: start);
  return sheet(
    context,
    title: title,
    body: (ctx, set) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (ready.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in ready)
                  Pick(r, t.text == r, () => set(() => t.text = r)),
              ],
            ),
          ),
        Labelled(
          label,
          Input(
            t,
            label: label,
            lines: 3,
            max: 1500,
            onChanged: (_) => set(() {}),
          ),
          help: help.isEmpty ? null : help,
        ),
        Btn(
          yes,
          t.text.trim().isEmpty
              ? null
              : () {
                  Navigator.pop(ctx);
                  done(t.text.trim());
                },
          danger: danger,
        ),
      ],
    ),
  );
}

/// Rows with tabs between them, which Excel and Google Sheets paste as a table.
Future<void> copyTable(
  BuildContext context,
  List<String> head,
  List<List<Object>> rows,
) async {
  String cell(Object x) => '$x'.replaceAll(RegExp(r'[\t\n]'), ' ');
  await Clipboard.setData(
    ClipboardData(
      text: [
        head.join('\t'),
        for (final r in rows) r.map(cell).join('\t'),
      ].join('\n'),
    ),
  );
  if (context.mounted) {
    say(context, 'Copied. Paste it into Excel or Google Sheets.');
  }
}

/// A phone number stays hidden until someone needs it, and that is noted.
class PhoneRow extends StatefulWidget {
  const PhoneRow(this.phone, this.name, this.route, {super.key});
  final String phone, name, route;
  @override
  State<PhoneRow> createState() => _PhoneRowState();
}

class _PhoneRowState extends State<PhoneRow> {
  bool shown = false;
  @override
  Widget build(BuildContext context) => Item(
    lead: const Glyph(Ph.phone),
    title: widget.phone.isEmpty
        ? 'No phone number'
        : (shown ? '+91 ${widget.phone}' : 'Phone number'),
    sub: widget.phone.isEmpty || shown
        ? widget.name
        : '${widget.name}. Opening it is noted in the log',
    trail: widget.phone.isEmpty || shown
        ? null
        : Btn(
            'Show',
            () {
              context.act.logged(
                Area.support,
                'Opened the phone number of ${widget.name}',
                widget.route,
              );
              setState(() => shown = true);
            },
            small: true,
            second: true,
          ),
  );
}

/// Shown when a role does not open a page.
class NotYours extends StatelessWidget {
  const NotYours({super.key});
  @override
  Widget build(BuildContext context) => Screen(
    home: '/o/overview',
    title: 'Not part of your role',
    children: [
      Blank(
        'You cannot open this',
        'Your role is ${context.store.self.role.label}. Ask an owner if you need this page.',
        action: 'Go to the overview',
        onAction: () => context.go('/o/overview'),
      ),
    ],
  );
}

/// Words that can be selected and copied, and are still read out as words
/// rather than as a field to type in.
class CopyText extends StatelessWidget {
  const CopyText(this.text, {super.key, required this.style});
  final String text;
  final TextStyle style;
  @override
  Widget build(BuildContext context) =>
      SelectionArea(child: Text(text, style: style));
}
