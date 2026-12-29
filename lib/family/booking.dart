import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app/news.dart';
import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/content.dart';
import '../domain/cycle.dart';
import '../domain/desk.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import '../domain/team.dart';
import 'care.dart';
import 'keeps.dart';
import 'pay.dart';
import 'guard.dart';
import 'paper.dart';
import 'shared.dart';

class BookPage extends StatefulWidget {
  const BookPage(
    this.id, {
    super.key,
    this.service,
    this.plan,
    this.about,
    this.need,
  });
  final String id;
  final String? service, plan, about, need;
  @override
  State<BookPage> createState() => _BookPageState();
}

class _BookPageState extends State<BookPage> {
  late final Set<String> chosen;
  late String who;
  DateTime? on, slot;
  late PayWith pay = context.act.ways.first;
  bool sending = false;
  _Again again = _Again.once;
  late bool share;
  late final reason = TextEditingController(text: widget.about ?? '');
  final address = TextEditingController();
  String? problem;

  @override
  void initState() {
    super.initState();
    final s = context.act, p = s.provider(widget.id);
    final plan = widget.plan;
    chosen = {
      if (p != null && p.services.isNotEmpty)
        p.services.where((x) => x.id == widget.service).firstOrNull?.id ??
            _guess(p, plan ?? (cyclic(s.member, s.now) ? 'women' : null)) ??
            // Tests are chosen, never guessed.
            (p.kind == ProviderKind.lab
                ? null
                : Store.servicesFor(p, widget.need).first.id),
    }.nonNulls.toSet();
    who = p == null
        ? s.member.id
        : plan == null
        ? _seenBy(s, p)
        : _planned(s, plan);
    // Someone who minds a child has no need of the health records.
    share = p != null && !minds(p);
    address.text = s.family.address;
  }

  static const _child = {
    'paediatrician', 'neonatologist', 'specialist', 'development', 'hearing', //
  };
  static const _grown = {'obgyn', 'fertility', 'scan', 'lactation'};

  /// Whoever is on screen, unless this person does not see them: a child
  /// doctor’s visit is not for the mother.
  static String _seenBy(Store s, Provider p) {
    bool fit(Member m) => minds(p) || _child.contains(p.specialty)
        ? m.isChild
        : !_grown.contains(p.specialty) || !m.isChild;
    return (fit(s.member) ? s.member : s.family.members.where(fit).firstOrNull)
            ?.id ??
        s.member.id;
  }

  /// Whoever is on screen, unless this step is in someone else’s plan.
  static String _planned(Store s, String plan) {
    bool has(Member m) => s.planFor(m).any((i) => i.id == plan && i.isOpen);
    return has(s.member)
        ? s.member.id
        : s.family.members.where(has).firstOrNull?.id ?? s.member.id;
  }

  /// Match the plan item to the service a parent would expect to see selected.
  static String? _guess(Provider p, String? plan) {
    final word = switch (plan) {
      'women' => 'women',
      'p.nt' => 'early scan',
      'p.anomaly' => 'detailed scan',
      'p.ogtt' => 'sugar',
      'p.bloods' => 'first pregnancy panel',
      'p.visit1' => 'first visit',
      'p.class' => 'class',
      'n.screen' => 'newborn screening',
      'n.hearing' => 'newborn hearing',
      'c.6m' => 'solids',
      final x? when x.startsWith('v.') => 'vaccin',
      _ => null,
    };
    return word == null
        ? null
        : p.services
              .where((x) => x.name.toLowerCase().contains(word))
              .firstOrNull
              ?.id;
  }

  @override
  void dispose() {
    reason.dispose();
    address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, p = s.provider(widget.id);
    if (p == null || !p.isLive || p.services.isEmpty)
      return const Missing(home: '/f/care');
    final lab = p.kind == ProviderKind.lab, childcare = minds(p);
    final kids = s.family.children;
    final only =
        kids.isNotEmpty &&
        (childcare || (widget.plan == null && _child.contains(p.specialty)));
    final sv = p.services.where((x) => chosen.contains(x.id)).toList();
    final minutes = sv.isEmpty
        ? 15
        : sv.map((x) => x.minutes).reduce((a, b) => a > b ? a : b);
    final days = [
      for (var i = 0; i < 28; i++)
        if (s.slots(p, addDays(day(s.now), i), minutes).isNotEmpty)
          addDays(day(s.now), i),
    ].take(10).toList();
    final d = days.contains(on) ? on : days.firstOrNull;
    final slots = d == null ? <DateTime>[] : s.slots(p, d, minutes);
    final pick = slots.contains(slot) ? slot : null;
    final visits = pick == null || !childcare
        ? [?pick]
        : _times(s, p, pick, minutes, again);
    final total =
        sv.fold(0, (a, x) => a + x.price) *
        (visits.isEmpty ? 1 : visits.length);
    final home = homeVisit(p, sv);
    final shut = cannotBook(s, p);
    final ready =
        shut == null &&
        pick != null &&
        sv.isNotEmpty &&
        (!home || address.text.trim().length > 8);

    // With room for two columns the last step stands beside the first three,
    // with the price and the button at its foot.
    final two = twoCols(context);
    final said = sv.isEmpty
        ? 'Choose a test'
        : pick == null
        ? 'Choose a time'
        : visits.length > 1
        ? '${visits.length} visits, from ${When.both(pick, s.now)}'
        : When.both(pick, s.now);
    final cost = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (sv.isNotEmpty)
          Text(money(total), style: T.head.copyWith(color: c.ink)),
        Text(
          said,
          style: sv.isEmpty
              ? T.strong.copyWith(color: c.ink)
              : T.small.copyWith(color: c.soft),
        ),
      ],
    );
    final ask = Btn(
      'Request booking',
      ready ? () => _book(context, p, sv, visits, home) : null,
      wide: two,
    );
    final rules = Text(
      '${childcare ? 'New to each other? Start with one trial visit. ' : ''}Free to cancel until ${Store.freeCancelHours} hours before. After that, visits paid in advance are not refunded.',
      style: T.small.copyWith(color: c.soft),
    );

    return Screen(
      home: '/f/provider/${p.id}',
      width: deskWidth,
      tone: needOf(p.specialty).tone,
      title: lab ? 'Book a home collection' : 'Book a visit',
      lead: 'With ${p.name}',
      art: Padding(
        padding: const EdgeInsets.only(right: 8, bottom: 0),
        child: ProviderFace(p, size: 104),
      ),
      bottom: two
          ? null
          : Row(
              children: [
                Expanded(child: cost),
                gap(12),
                ask,
              ],
            ),
      children: [
        if (problem != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Note(problem!, tone: ToneName.alert, icon: Ph.warning),
          ),
        Cols([
          _Sheet([
            if ((only ? kids : s.family.members).length > 1 || only)
              _Part(
                'Who is it for?',
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final m in only ? kids : s.family.members)
                      _Who(m, who == m.id, () => setState(() => who = m.id)),
                  ],
                ),
              ),
            _Part(
              lab ? 'Which tests?' : 'What do you need?',
              Column(
                children: [
                  for (final x in p.services)
                    _Service(
                      x,
                      chosen.contains(x.id),
                      many: lab,
                      onTap: () => setState(() {
                        if (lab) {
                          chosen.contains(x.id)
                              ? chosen.remove(x.id)
                              : chosen.add(x.id);
                        } else {
                          chosen
                            ..clear()
                            ..add(x.id);
                        }
                      }),
                    ),
                ],
              ),
              flush: true,
            ),
            _Part(
              'When?',
              SlotPicker(
                days: days,
                on: d,
                slots: slots,
                slot: pick,
                now: s.now,
                onDay: (x) => setState(() => (on = x, slot = null)),
                onSlot: (x) => setState(() => (on = d, slot = x)),
              ),
              flush: true,
            ),
            if (childcare && pick != null)
              _Part(
                'More than once?',
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final x in _Again.values)
                          Pick(
                            x.label,
                            again == x,
                            () => setState(() => again = x),
                          ),
                      ],
                    ),
                    if (visits.length > 1) ...[
                      gap(8),
                      Text(
                        '${visits.map((x) => When.date(x)).join(', ')}, at ${When.time(pick)}. Each day can be moved or cancelled on its own.',
                        style: T.small.copyWith(color: c.soft),
                      ),
                    ],
                    if (again != _Again.once && visits.length < again.many) ...[
                      gap(8),
                      Text(
                        'Not free at this time on every day, so only ${count(visits.length, 'visit')} can be asked for.',
                        style: T.small.copyWith(color: c.soft),
                      ),
                    ],
                  ],
                ),
              ),
          ]),
          Side(
            Padding(
              padding: EdgeInsets.only(top: two ? 0 : 12),
              child: _Sheet([
                _Part(
                  'Last details',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (home)
                        Labelled(
                          'Address',
                          Input(
                            address,
                            label: 'Address',
                            lines: 2,
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      Labelled(
                        'Anything they should know?',
                        Input(
                          reason,
                          label: 'Reason',
                          lines: 2,
                          hint: childcare
                              ? 'Age, allergies, naps, and what you would like done'
                              : 'Symptoms, worries or questions',
                          max: 300,
                        ),
                      ),
                      Labelled(
                        'Payment',
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final x in s.ways)
                              Pick(
                                x.label,
                                pay == x,
                                () => setState(() => pay = x),
                              ),
                          ],
                        ),
                        help: s.live
                            ? 'Cash or UPI, straight to your provider. Once they confirm, you can pay from the booking page.'
                            : 'This is a preview, so no money is taken.',
                      ),
                      if (!childcare)
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: share,
                          onChanged: (v) => setState(() => share = v),
                          title: Text(
                            'Share ${s.family.member(who)?.name ?? ''}’s records',
                            style: T.strong.copyWith(color: c.ink),
                          ),
                          subtitle: Text(
                            'For 30 days, so you do not have to explain everything again. You can stop at any time.',
                            style: T.small.copyWith(color: c.soft),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(gutter),
                  child: two
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [cost, gap(12), ask, gap(12), rules],
                        )
                      : rules,
                ),
              ]),
            ),
          ),
        ]),
      ],
    );
  }

  void _book(
    BuildContext context,
    Provider p,
    List<Service> sv,
    List<DateTime> times,
    bool home,
  ) async {
    final s = context.act;
    final plan =
        widget.plan != null &&
            s.family.member(who) != null &&
            s.planFor(s.family.member(who)!).any((i) => i.id == widget.plan)
        ? widget.plan
        : null;
    if (sending) return;
    setState(() => sending = true);
    Booking? b;
    var made = 0;
    for (final at in times) {
      final x = await s.book(
        p: p,
        services: sv,
        start: at,
        forMember: who,
        pay: pay,
        reason: reason.text.trim(),
        address: home ? address.text.trim() : '',
        planItem: plan,
        share: share,
      );
      if (x == null) break;
      made++;
      b ??= x;
    }
    if (!context.mounted) return;
    setState(() => sending = false);
    if (b == null) {
      setState(() {
        slot = null;
        problem = s.live
            ? 'This was not booked. Please choose a time again.'
            : 'Someone just took that time. Please choose another.';
      });
      return;
    }
    if (home && s.family.address.isEmpty)
      s.change(() => s.family.address = address.text.trim());
    context.go('/f/today');
    if (times.length == 1) {
      context.push('/f/booking/${b.id}');
      return;
    }
    context.push('/f/bookings');
    say(
      context,
      made == times.length
          ? 'Asked for $made visits'
          : 'Asked for $made of ${times.length} visits. The next time was just taken.',
    );
  }
}

/// How often someone who minds a child should come.
enum _Again {
  once('Just once', 1),
  days('Next 5 days they work', 5),
  weeks('Same day, 4 weeks', 4);

  const _Again(this.label, this.many);
  final String label;
  final int many;
}

/// The times that are really free. Days off are passed over when the days run
/// on, and left out when it is the same day each week.
List<DateTime> _times(
  Store s,
  Provider p,
  DateTime first,
  int minutes,
  _Again how,
) {
  final out = [first];
  for (
    var i = 1;
    i <= (how == _Again.weeks ? 3 : 14) && out.length < how.many;
    i++
  ) {
    final d = addDays(day(first), how == _Again.weeks ? 7 * i : i);
    final at = DateTime(d.year, d.month, d.day, first.hour, first.minute);
    if (s.slots(p, d, minutes).contains(at)) out.add(at);
  }
  return out;
}

/// The questions of a booking on one card, a line between them.
class _Sheet extends StatelessWidget {
  const _Sheet(this.parts);
  final List<Widget> parts;
  @override
  Widget build(BuildContext context) => Tile(
    pad: 0,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, x) in parts.indexed) ...[if (i > 0) const Rule(), x],
      ],
    ),
  );
}

class _Part extends StatelessWidget {
  const _Part(this.title, this.child, {this.flush = false});
  final String title;
  final Widget child;

  /// Lets rows run to the edges of the card.
  final bool flush;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(gutter, 16, gutter, 8),
        child: Text(title, style: T.head.copyWith(color: context.c.ink)),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(
          flush ? 0 : gutter,
          0,
          flush ? 0 : gutter,
          16,
        ),
        child: child,
      ),
    ],
  );
}

class _Who extends StatelessWidget {
  const _Who(this.m, this.on, this.onTap);
  final Member m;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      button: true,
      selected: on,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(R.md),
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(R.md),
            border: Border.all(
              color: on ? c.ink : c.line,
              width: on ? 2.5 : 1.4,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              MemberFace(m, context.store.now, size: 40),
              gap(8),
              Flexible(
                child: Text(m.name, style: T.strong.copyWith(color: c.ink)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Service extends StatelessWidget {
  const _Service(this.x, this.on, {required this.many, required this.onTap});
  final Service x;
  final bool on, many;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      selected: on,
      button: true,
      child: Material(
        color: on ? c.plain.tint : c.surface,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(
              horizontal: gutter,
              vertical: 8,
            ),
            child: Row(
              children: [
                Icon(
                  on
                      ? (many ? PhFill.checkSquare : PhFill.radioButton)
                      : (many ? Ph.square : Ph.circle),
                  size: 25,
                  color: on ? c.ink : c.faint,
                ),
                gap(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(x.name, style: T.strong.copyWith(color: c.ink)),
                      if (!many)
                        Text(
                          '${x.mode.label}, ${lasts(x.minutes)}',
                          style: T.small.copyWith(color: c.soft),
                        ),
                    ],
                  ),
                ),
                gap(8),
                Text(money(x.price), style: T.strong.copyWith(color: c.ink)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SlotPicker extends StatelessWidget {
  const SlotPicker({
    super.key,
    required this.days,
    required this.on,
    required this.slots,
    required this.slot,
    required this.now,
    required this.onDay,
    required this.onSlot,
  });
  final List<DateTime> days, slots;
  final DateTime? on, slot;
  final DateTime now;
  final ValueChanged<DateTime> onDay, onSlot;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    if (days.isEmpty)
      return const Blank(
        'No free times',
        'There is nothing open in the next four weeks.',
      );
    final parts = [
      ('Morning', slots.where((x) => x.hour < 12)),
      ('Afternoon', slots.where((x) => x.hour >= 12 && x.hour < 17)),
      ('Evening', slots.where((x) => x.hour >= 17)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (context.isWide)
          Pad(
            child: _Even(92, [
              for (final d in days) _Day(d, now, d == on, () => onDay(d)),
            ]),
          )
        else
          PickRow([
            for (final d in days) _Day(d, now, d == on, () => onDay(d)),
          ]),
        for (final (name, list) in parts)
          if (list.isNotEmpty)
            Pad(
              top: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: T.small.copyWith(color: c.soft)),
                  gap(8),
                  _Even(100, [
                    for (final x in list)
                      Pick(When.time(x), x == slot, () => onSlot(x)),
                  ]),
                ],
              ),
            ),
      ],
    );
  }
}

/// Boxes of one width, as many beside each other as fit.
class _Even extends StatelessWidget {
  const _Even(this.least, this.children);
  final double least;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) {
      final k = MediaQuery.textScalerOf(context).scale(16) / 16;
      final n = ((box.maxWidth + 8) ~/ (least * (k > 1 ? k : 1) + 8)).clamp(
        1,
        7,
      );
      final w = (box.maxWidth - (n - 1) * 8) / n - .01;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [for (final x in children) SizedBox(width: w, child: x)],
      );
    },
  );
}

/// One day to choose: its name, and its date under it.
class _Day extends StatelessWidget {
  const _Day(this.d, this.now, this.on, this.onTap);
  final DateTime d, now;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      button: true,
      selected: on,
      child: Material(
        color: on ? c.ink : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(R.md),
          side: BorderSide(color: on ? c.ink : c.line, width: 1.2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56, minWidth: 64),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  switch (daysBetween(now, d)) {
                    0 => 'Today',
                    1 => 'Tomorrow',
                    _ => When.weekday(d),
                  },
                  textAlign: TextAlign.center,
                  style: T.label.copyWith(color: on ? c.onAction : c.ink),
                ),
                Text(
                  When.date(d),
                  textAlign: TextAlign.center,
                  style: T.small.copyWith(color: on ? c.onAction : c.soft),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BookingsPage extends StatefulWidget {
  const BookingsPage({super.key});
  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  /// Whose visits to show. Everyone's when empty.
  String who = '';
  @override
  Widget build(BuildContext context) {
    final s = context.store, every = s.myBookings;
    final people = s.family.members
        .where((m) => every.any((b) => b.memberId == m.id))
        .toList();
    if (!people.any((m) => m.id == who)) who = '';
    final all = who == ''
        ? every
        : every.where((b) => b.memberId == who).toList();
    final open = all.where((b) => b.status.isOpen).toList().reversed.toList();
    final past = all.where((b) => !b.status.isOpen).toList();
    return Screen(
      home: '/f/care',
      width: deskWidth,
      tone: ToneName.care,
      doodles: const [Dood.heart, Dood.star, Dood.cloud],
      title: tr('My bookings'),
      seam: OneCard([
        Choice(
          Ph.stethoscope,
          'Book a visit',
          () => context.go('/f/care'),
          sub: 'Doctors, tests, home care',
        ),
        Choice(
          Ph.hospital,
          'Hospital visits',
          () => context.push('/f/visits/${s.member.id}'),
          sub: 'Booked anywhere else',
        ),
        Choice(
          Ph.folderOpen,
          tr('Records'),
          () => context.go('/f/records'),
          sub: 'Notes and reports',
        ),
      ]),
      children: [
        if (people.length > 1 && every.length > 3 || who != '')
          Pad(
            top: 12,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Pick('Everyone', who == '', () => setState(() => who = '')),
                for (final m in people)
                  Pick(m.name, who == m.id, () => setState(() => who = m.id)),
              ],
            ),
          ),
        Cols([
          Section(
            'Coming up',
            children: [
              if (open.isEmpty)
                Tile(
                  child: Blank(
                    'Nothing booked',
                    'Find a doctor, a test or home care.',
                    action: 'Find care',
                    onAction: () => context.go('/f/care'),
                  ),
                )
              else
                Rows([for (final b in open) BookingRow(b)], indent: 84),
            ],
          ),
          if (past.isNotEmpty)
            Side(
              Section(
                'Earlier',
                children: [
                  Rows([for (final b in past) BookingRow(b)], indent: 84),
                ],
              ),
            ),
        ]),
      ],
    );
  }
}

class BookingPage extends StatelessWidget {
  const BookingPage(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, b = s.booking(id);
    if (b == null || b.familyId != s.familyId)
      return const Missing(home: '/f/bookings');
    final p = s.provider(b.providerId)!, m = s.family.member(b.memberId);
    final (label, tone) = bookingTag(b.status);
    final rev = s.reviewFor(b.id);
    final asked = s.reports.where((r) => r.about == 'b:${b.id}').firstOrNull;
    final asks = keepsOf(
      s,
      KeepKind.ask,
      b.memberId,
    ).where((x) => !x.done).toList();
    final canMove =
        b.status == BookingStatus.requested ||
        b.status == BookingStatus.confirmed;
    final steps = [
      'Requested',
      'Confirmed',
      p.kind == ProviderKind.lab ? 'Collected' : 'Visit',
      p.kind == ProviderKind.lab ? 'Report' : 'Notes',
    ];
    final at = switch (b.status) {
      BookingStatus.requested => 1,
      BookingStatus.confirmed => 2,
      BookingStatus.started => 3,
      // Nothing left to wait for once it is over.
      _ => 0,
    };
    final open = b.status.isOpen, done = b.status == BookingStatus.completed;
    final grant = s.grants
        .where(
          (g) =>
              g.providerId == p.id &&
              g.memberId == b.memberId &&
              !g.until.isBefore(day(s.now)),
        )
        .firstOrNull;
    // What there is to know now, in the order it matters.
    final news = [
      ?moneyLine(b, p.name),
      ...switch (b.status) {
        BookingStatus.requested => [
          '${p.name} usually replies within a few hours. You will see it under alerts.',
        ],
        BookingStatus.missed => ['This visit was marked as missed.'],
        BookingStatus.declined ||
        BookingStatus.cancelled when moneyLine(b, p.name) == null => [
          b.refunded
              ? 'Your payment of ${money(b.refund)} goes back to where it came from.'
              : b.paid
              ? 'This was cancelled less than ${Store.freeCancelHours} hours before, so it is not refunded.'
              : 'Nothing was charged.',
        ],
        _ => <String>[],
      },
      if (asked != null)
        asked.open
            ? 'You asked for a refund ${When.ago(asked.at, s.now)}. The Bridgr team is looking at it with ${p.name}.'
            : 'Your refund request: ${asked.answer}',
    ];
    final join =
        b.mode == Mode.video &&
        (b.status == BookingStatus.confirmed ||
            b.status == BookingStatus.started);
    final place = [p.place, p.area, p.city].where((x) => x != '').join(', ');
    return Screen(
      home: '/f/bookings',
      width: deskWidth,
      tone: needOf(p.specialty).tone,
      art: ProviderFace.look(p) == null
          ? null
          : Person(ProviderFace.look(p)!, width: 112),
      title: When.near(b.start, s.now),
      lead: '${When.time(b.start)}, ${b.mode.label.toLowerCase()}',
      top: Padding(
        padding: const EdgeInsets.fromLTRB(gutter, 0, gutter, 20),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Tag(label, tone: tone),
        ),
      ),
      seam: OneCard([
        Choice(
          Ph.chatCircle,
          'Message',
          () => context.push('/f/chat/${p.id}'),
          sub: p.name,
        ),
        if (canMove)
          Choice(
            Ph.clockClockwise,
            'Change the time',
            () => moveSheet(context, b, byFamily: true),
            sub: 'See what is free',
          ),
        if (open && b.mode == Mode.clinic)
          Choice(
            Ph.mapPin,
            'Directions',
            () => openLink(
              context,
              // A made-up clinic is on no map, so only its area is looked up.
              Uri.https('www.google.com', '/maps/search/', {
                'api': '1',
                'query': p.sample ? '${p.area}, ${p.city}' : place,
              }).toString(),
            ),
            sub: 'Opens the map',
          ),
        if (!open)
          Choice(
            Ph.arrowClockwise,
            'Book again',
            () => context.push('/f/book/${p.id}?service=${b.lines.first.ref}'),
            sub: 'Same visit, new time',
          ),
        if (b.paid && done)
          Choice(
            Ph.filePdf,
            'Receipt',
            () => receiptPdf(context, b),
            sub: 'Save as PDF',
          ),
      ]),
      children: [
        Cols([
          if (at > 0 || news.isNotEmpty || s.canPay(b) || join)
            Section(
              'Right now',
              children: [
                Tile(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (at > 0) ...[
                        Viaduct(
                          current: at,
                          progress: at == 3 ? .5 : 0,
                          tones: List.filled(4, c.plain.mark),
                          height: 34,
                        ),
                        Container(height: 2, color: c.ink),
                        gap(4),
                        Row(
                          children: [
                            for (final (i, x) in steps.indexed)
                              Expanded(
                                child: Text(
                                  x,
                                  textAlign: TextAlign.center,
                                  style: T.label.copyWith(
                                    fontSize: T.least,
                                    color: i < at ? c.ink : c.faint,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                      for (final (i, x) in news.indexed) ...[
                        if (i > 0 || at > 0) gap(12),
                        Text(x, style: T.body.copyWith(color: c.ink)),
                      ],
                      if (s.canPay(b)) ...[
                        gap(12),
                        Btn(
                          'Pay ${money(b.total)} by UPI',
                          () => paySheet(context, b),
                          icon: Ph.wallet,
                        ),
                      ],
                      if (join) ...[
                        gap(12),
                        Btn(
                          'Join video call',
                          b.link.isEmpty
                              ? null
                              : () => openLink(context, b.link),
                          icon: Ph.videoCamera,
                        ),
                      ],
                      if (b.status == BookingStatus.requested && p.sample)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Transform.translate(
                            offset: const Offset(-8, 8),
                            child: Quiet(
                              'Preview: open ${p.name}’s side and reply',
                              () {
                                context.act.enterProvider(p.id);
                                context.go('/p/today');
                                context.push('/p/booking/${b.id}');
                              },
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          if (b.status == BookingStatus.requested) const NewsOffer(),
          if (b.visitNote.isNotEmpty || b.followUp != null)
            Section(
              'Notes from ${p.name}',
              children: [
                Tile(
                  pad: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (b.visitNote.isNotEmpty) ...[
                        Pad(
                          top: 16,
                          child: SelectableText(
                            b.visitNote,
                            style: T.body.copyWith(color: c.ink),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Wrap(
                            spacing: 8,
                            children: [
                              if (s.records.any(
                                (r) => r.id == 'r_${b.id}' && r.image != null,
                              ))
                                Quiet(
                                  'Open the photo',
                                  () => context.push('/f/record/r_${b.id}'),
                                ),
                              Quiet('Save as PDF', () => visitPdf(context, b)),
                            ],
                          ),
                        ),
                      ],
                      if (b.followUp != null) ...[
                        if (b.visitNote.isNotEmpty) const Rule(),
                        Item(
                          lead: const Glyph(
                            Ph.arrowClockwise,
                            tone: ToneName.care,
                          ),
                          title:
                              'Follow-up around ${When.nearIn(b.followUp!, s.now)}',
                          sub: 'Suggested by ${p.name}',
                          trail: Btn(
                            tr('Book'),
                            () => context.push('/f/book/${p.id}'),
                            small: true,
                            wide: false,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          if (done && rev == null) ...[gap(16), _WriteReview(b)],
          if (rev != null) Section('Your review', children: [ReviewRow(rev)]),
          if (open && m != null)
            Section(
              'Questions to ask',
              action: asks.isEmpty ? 'Add' : 'Edit',
              onAction: () => _questions(context, m),
              children: [
                Rows([
                  if (asks.isEmpty)
                    Item(
                      lead: const Glyph(Ph.note),
                      title: 'Write them down before you go',
                      sub: 'They show here at the visit',
                      go: true,
                      onTap: () => _questions(context, m),
                    ),
                  for (final x in asks)
                    TickRow(
                      x.text,
                      x.done,
                      () => s.change(() => x.done = !x.done),
                    ),
                ], indent: asks.isEmpty ? 64 : 58),
              ],
            ),
          Side(
            Section(
              'Details',
              children: [
                Tile(
                  pad: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      gap(8),
                      Item(
                        lead: ProviderFace(p, size: 52),
                        title: p.name,
                        sub: roleOf(p),
                        go: true,
                        onTap: () => context.push('/f/provider/${p.id}'),
                      ),
                      Pad(
                        bottom: 8,
                        child: Column(
                          children: [
                            FactRow(
                              Ph.user,
                              'For ${m?.name ?? 'a family member'}',
                            ),
                            FactRow(
                              b.mode == Mode.video ? Ph.videoCamera : Ph.mapPin,
                              switch (b.mode) {
                                Mode.home => b.address,
                                Mode.video =>
                                  b.link.isEmpty
                                      ? 'By video. ${p.name} adds the link here before the visit.'
                                      : 'By video',
                                _ => place,
                              },
                            ),
                            if (b.reason.isNotEmpty) FactRow(Ph.note, b.reason),
                          ],
                        ),
                      ),
                      const Rule(),
                      Pad(
                        top: 4,
                        bottom: 4,
                        child: Column(
                          children: [
                            for (final l in b.lines) _Money(l.name, l.total),
                            _Money(
                              b.refunded && b.refund == b.total
                                  ? 'Refunded'
                                  : (b.paid
                                        ? 'Paid by ${b.pay == PayWith.atVisit ? 'you at the visit' : b.pay.label}'
                                        : (b.told
                                              ? 'Paid, being checked'
                                              : 'To pay')),
                              b.total,
                              strong: true,
                            ),
                            if ((b.owed || b.refunded) && b.refund != b.total)
                              _Money(
                                b.refunded ? 'Sent back to you' : 'Coming back',
                                b.refund,
                              ),
                          ],
                        ),
                      ),
                      if (!minds(p) &&
                          m != null &&
                          (open || grant != null)) ...[
                        const Rule(),
                        _Shared(p, m, grant),
                      ],
                    ],
                  ),
                ),
                if (s.canRefund(b) &&
                    asked == null &&
                    !open &&
                    daysBetween(b.start, s.now) <= 60) ...[
                  gap(12),
                  Rows([
                    Item(
                      lead: const Glyph(Ph.receipt),
                      title: 'Ask for a refund',
                      sub: 'The Bridgr team looks at it with ${p.name}',
                      go: true,
                      onTap: () => reportSheet(
                        context,
                        about: 'b:${b.id}',
                        name: '${b.what}, ${When.date(b.start)}',
                        title: 'Ask for a refund',
                        area: Area.money,
                      ),
                    ),
                  ]),
                ],
                if (canMove) ...[
                  gap(12),
                  Pad(
                    child: Btn(
                      'Cancel this booking',
                      () => _cancel(context, b),
                      second: true,
                      danger: true,
                    ),
                  ),
                  Pad(
                    top: 8,
                    child: Text(
                      s.refundable(b) || !(b.paid || b.told)
                          ? 'Free until ${Store.freeCancelHours} hours before.'
                          : 'Less than ${Store.freeCancelHours} hours to go, so what you paid is not refunded.',
                      textAlign: TextAlign.center,
                      style: T.small.copyWith(color: c.soft),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ]),
      ],
    );
  }

  void _questions(BuildContext context, Member m) {
    context.act.change(() => context.act.memberId = m.id);
    context.push('/f/ask');
  }

  Future<void> _cancel(BuildContext context, Booking b) async {
    final s = context.act;
    final ok = await confirm(
      context,
      title: 'Cancel this booking?',
      text: !b.paid && !b.told
          ? 'You have not paid, so there is nothing to refund.'
          : (s.refundable(b)
                ? 'You will get ${money(b.total)} back in full.'
                : 'It is less than ${Store.freeCancelHours} hours away, so ${money(b.total)} will not be refunded.'),
      yes: 'Cancel booking',
      no: 'Keep it',
      danger: true,
    );
    if (ok) s.cancel(b, byFamily: true);
  }
}

/// Whether this provider may read the records, and the way to change it.
class _Shared extends StatelessWidget {
  const _Shared(this.p, this.m, this.g);
  final Provider p;
  final Member m;
  final Grant? g;
  @override
  Widget build(BuildContext context) {
    final s = context.act, g = this.g;
    return Item(
      lead: Glyph(g == null ? Ph.lock : Ph.folderOpen),
      title: g == null
          ? '${m.name}’s records are private'
          : '${m.name}’s records are shared',
      sub: g == null
          ? '${p.name} cannot see them'
          : '${p.name} can see them until ${When.full(g.until)}',
      trail: Btn(
        g == null ? 'Share' : 'Stop',
        g == null
            ? () {
                s.share(m.id, p.id, 30);
                say(context, 'Shared for 30 days');
              }
            : () {
                s.unshare(g);
                say(
                  context,
                  'Stopped sharing',
                  undo: 'Undo',
                  onUndo: () => s.change(() => s.grants.add(g)),
                );
              },
        small: true,
        second: true,
        wide: false,
      ),
    );
  }
}

/// The notes of one visit on paper, for another doctor or for keeping.
Future<void> visitPdf(BuildContext context, Booking b) {
  final s = context.act, p = s.provider(b.providerId)!;
  final m = s.familyBy(b.familyId)?.member(b.memberId);
  final lab = p.kind == ProviderKind.lab;
  return savePages(
    context,
    '${lab ? 'Report' : 'Visit'} ${m?.name ?? ''} ${When.full(b.start)}',
    [
      [
        PaperHead(lab ? 'Report' : 'Visit summary', b.what),
        PaperPart('For', [
          ('Name', m?.name ?? 'Removed'),
          if (m?.dob case final d?) ('Born', When.full(d)),
          if (m != null && m.allergies.isNotEmpty) ('Allergies', m.allergies),
          ('Date', '${When.full(b.start)}, ${When.time(b.start)}'),
        ]),
        PaperPart('By', [
          ('Name', p.name),
          if (p.qualification.isNotEmpty) ('Qualification', p.qualification),
          if (!p.sample) ('Registration', p.registration),
          ('Place', [p.place, p.area, p.city].where((x) => x != '').join(', ')),
        ]),
        gap(20),
        Text(
          lab ? 'Results' : 'Notes',
          style: T.head.copyWith(color: Palette.day.ink),
        ),
        gap(8),
        Text(b.visitNote, style: T.body.copyWith(color: Palette.day.ink)),
        if (b.followUp != null) ...[
          gap(16),
          Text(
            'Come back around ${When.full(b.followUp!)}.',
            style: T.strong.copyWith(color: Palette.day.ink),
          ),
        ],
      ],
    ],
  );
}

/// What was paid, to whom and for what: for a claim or for keeping.
Future<void> receiptPdf(BuildContext context, Booking b) {
  final s = context.act, p = s.provider(b.providerId)!;
  final back = b.owed || b.refunded ? b.refund : 0;
  return savePages(context, 'Receipt ${p.name} ${When.full(b.start)}', [
    [
      PaperHead('Receipt', p.name),
      PaperPart('Given by', [
        ('Name', p.name),
        if (p.qualification.isNotEmpty) ('Qualification', p.qualification),
        if (!p.sample) ('Registration', p.registration),
        ('Place', [p.place, p.area, p.city].where((x) => x != '').join(', ')),
      ]),
      PaperPart('For', [
        ('Name', s.family.member(b.memberId)?.name ?? s.family.name),
        ('Date', '${When.full(b.start)}, ${When.time(b.start)}'),
        ('Receipt number', b.id.toUpperCase()),
      ]),
      PaperPart('Paid', [
        for (final l in b.lines) (l.name, money(l.total)),
        if (back > 0) ('Returned', money(back)),
        ('Total', money(b.total - back)),
        (
          'How',
          b.pay == PayWith.atVisit ? 'Directly to the provider' : b.pay.label,
        ),
      ]),
    ],
  ]);
}

class _Money extends StatelessWidget {
  const _Money(this.k, this.v, {this.strong = false});
  final String k;
  final int v;
  final bool strong;
  @override
  Widget build(BuildContext context) => MoneyRow(k, v, strong: strong);
}

class MoneyRow extends StatelessWidget {
  const MoneyRow(
    this.k,
    this.v, {
    super.key,
    this.strong = false,
    this.minus = false,
    this.zero,
  });

  /// Said in place of ₹0.
  final String? zero;
  final String k;
  final int v;
  final bool strong, minus;
  @override
  Widget build(BuildContext context) {
    final st = (strong ? T.strong : T.body).copyWith(
      color: strong ? context.c.ink : context.c.soft,
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: strong
          ? BoxDecoration(
              border: Border(top: BorderSide(color: context.c.line)),
            )
          : null,
      child: Row(
        children: [
          Expanded(child: Text(k, style: st)),
          gap(12),
          Text(
            v == 0 && zero != null ? zero! : '${minus ? '−' : ''}${money(v)}',
            style: st.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _WriteReview extends StatefulWidget {
  const _WriteReview(this.b);
  final Booking b;
  @override
  State<_WriteReview> createState() => _WriteReviewState();
}

class _WriteReviewState extends State<_WriteReview> {
  int stars = 0;
  final text = TextEditingController();
  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Panel(
      tone: ToneName.care,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('How was it?', style: T.head.copyWith(color: context.c.ink)),
          gap(4),
          Align(
            alignment: Alignment.centerLeft,
            child: Stars(
              stars.toDouble(),
              size: 32,
              onPick: (v) => setState(() => stars = v),
            ),
          ),
          if (stars > 0) ...[
            gap(8),
            Input(
              text,
              label: 'Your review',
              lines: 2,
              max: 400,
              hint: 'What should other parents know?',
            ),
            gap(12),
            Btn('Post review', () {
              context.act.review(widget.b, stars, text.text.trim());
              say(context, 'Thank you');
            }),
          ],
        ],
      ),
    ),
  );
}

Future<void> moveSheet(
  BuildContext context,
  Booking b, {
  required bool byFamily,
  Future<bool> Function(DateTime)? how,
}) {
  final s = context.act, p = s.provider(b.providerId)!;
  DateTime? on, slot;
  return sheet(
    context,
    title: 'Choose a new time',
    body: (ctx, set) {
      final days = [
        for (var i = 0; i < 28; i++)
          if (s
              .slots(p, addDays(day(s.now), i), b.minutes, moving: b.id)
              .isNotEmpty)
            addDays(day(s.now), i),
      ].take(8).toList();
      final d = days.contains(on) ? on : days.firstOrNull;
      final slots = d == null
          ? <DateTime>[]
          : s.slots(p, d, b.minutes, moving: b.id);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Now ${When.bothIn(b.start, s.now)}',
            style: T.body.copyWith(color: ctx.c.soft),
          ),
          gap(12),
          Transform.translate(
            offset: Offset.zero,
            child: SlotPicker(
              days: days,
              on: d,
              slots: slots,
              slot: slot,
              now: s.now,
              onDay: (x) => set(() => (on = x, slot = null)),
              onSlot: (x) => set(() => (on = d, slot = x)),
            ),
          ),
          gap(20),
          Btn(
            'Move booking',
            slot == null
                ? null
                : () async {
                    final to = slot!;
                    Navigator.pop(ctx);
                    final ok = how == null
                        ? await s.move(b, to, byFamily: byFamily)
                        : await how(to);
                    if (!context.mounted) return;
                    say(
                      context,
                      ok
                          ? 'Moved to ${When.bothIn(to, s.now)}'
                          : 'That time was just taken. Try another.',
                    );
                  },
          ),
        ],
      );
    },
  );
}

/// Opens a provider's meeting link outside the app. Only secure web links.
Future<void> openLink(BuildContext context, String link) async {
  final u = Uri.tryParse(link);
  var ok = false;
  if (u != null && u.scheme == 'https' && u.host.isNotEmpty) {
    try {
      ok = await launchUrl(u, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }
  if (!ok && context.mounted) say(context, 'This link does not open: $link');
}
