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
    who = p == null || plan != null ? s.member.id : _seenBy(s, p);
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

    return Screen(
      home: '/f/provider/${p.id}',
      tone: needOf(p.specialty).tone,
      title: lab ? 'Book a home collection' : 'Book a visit',
      lead: 'With ${p.name}',
      art: Padding(
        padding: const EdgeInsets.only(right: 8, bottom: 0),
        child: ProviderFace(p, size: 104),
      ),
      bottom: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(money(total), style: T.head.copyWith(color: c.ink)),
                Text(
                  sv.isEmpty
                      ? 'Choose a test'
                      : pick == null
                      ? 'Choose a time'
                      : (visits.length > 1
                            ? '${visits.length} visits, from ${When.both(pick, s.now)}'
                            : When.both(pick, s.now)),
                  style: T.small.copyWith(color: c.soft),
                ),
              ],
            ),
          ),
          gap(12),
          Btn(
            'Request booking',
            ready ? () => _book(context, p, sv, visits, home) : null,
            wide: false,
          ),
        ],
      ),
      children: [
        if (problem != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Note(problem!, tone: ToneName.alert, icon: Ph.warning),
          ),
        if ((only ? kids : s.family.members).length > 1 || only)
          _Part(
            'Who is it for?',
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final m in only ? kids : s.family.members)
                    _Who(m, who == m.id, () => setState(() => who = m.id)),
                ],
              ),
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
                      Pick(x.label, pay == x, () => setState(() => pay = x)),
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
        Pad(
          child: Text(
            '${childcare ? 'New to each other? Start with one trial visit. ' : ''}Free to cancel until ${Store.freeCancelHours} hours before. After that, visits paid in advance are not refunded.',
            style: T.small.copyWith(color: c.faint),
          ),
        ),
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

/// One question of the booking, on its own card.
class _Part extends StatelessWidget {
  const _Part(this.title, this.child, {this.flush = false});
  final String title;
  final Widget child;

  /// Lets a swipeable row run to the edges of the card.
  final bool flush;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Tile(
      pad: 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(gutter, 16, gutter, 8),
            child: Text(title, style: T.head.copyWith(color: context.c.ink)),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(flush ? 0 : 16, 0, flush ? 0 : 16, 16),
            child: child,
          ),
        ],
      ),
    ),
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
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(R.md),
            border: Border.all(
              color: on ? c.ink : c.line,
              width: on ? 2.5 : 1.4,
            ),
          ),
          child: Row(
            children: [
              MemberFace(m, context.store.now, size: 48),
              gap(8),
              Text(m.name, style: T.strong.copyWith(color: c.ink)),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        selected: on,
        button: true,
        child: Material(
          color: on ? c.plain.bold : c.ground,
          borderRadius: BorderRadius.circular(R.md),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                            style: T.small.copyWith(color: on ? c.ink : c.soft),
                          ),
                      ],
                    ),
                  ),
                  Text(money(x.price), style: T.strong.copyWith(color: c.ink)),
                ],
              ),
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
        PickRow([
          for (final d in days)
            Pick(
              switch (daysBetween(now, d)) {
                0 => 'Today',
                1 => 'Tomorrow',
                _ => '${When.weekday(d)} ${d.day}',
              },
              d == on,
              () => onDay(d),
            ),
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
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final x in list)
                        Pick(When.time(x), x == slot, () => onSlot(x)),
                    ],
                  ),
                ],
              ),
            ),
      ],
    );
  }
}

class BookingsPage extends StatelessWidget {
  const BookingsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final all = s.myBookings;
    final open = all.where((b) => b.status.isOpen).toList().reversed.toList();
    final past = all.where((b) => !b.status.isOpen).toList();
    return Screen(
      home: '/f/care',
      tone: ToneName.care,
      doodles: const [Dood.heart, Dood.star, Dood.cloud],
      title: tr('My bookings'),
      children: [
        if (open.isEmpty)
          Blank(
            'Nothing booked',
            'Find a doctor, a test or home care.',
            action: 'Find care',
            onAction: () => context.go('/f/care'),
          )
        else
          Rows([for (final b in open) BookingRow(b)], indent: 84),
        if (past.isNotEmpty)
          Section(
            'Earlier',
            children: [
              Rows([for (final b in past) BookingRow(b)], indent: 84),
            ],
          ),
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
      BookingStatus.completed => 4,
      _ => 0,
    };
    return Screen(
      home: '/f/bookings',
      tone: needOf(p.specialty).tone,
      art: ProviderFace.look(p) == null
          ? null
          : Person(ProviderFace.look(p)!, width: 112),
      doodles: const [Dood.heart, Dood.star, Dood.spark],
      title: When.near(b.start, s.now),
      lead: '${When.time(b.start)}, ${b.mode.label.toLowerCase()}',
      top: Padding(
        padding: const EdgeInsets.fromLTRB(gutter, 0, gutter, 20),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Tag(label, tone: tone),
        ),
      ),
      children: [
        if (at > 0)
          Tile(
            child: Column(
              children: [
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
            ),
          ),
        if (b.status.isOpen)
          if (moneyLine(b, p.name) case final x?)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Note(x, icon: Ph.wallet),
            ),
        if (s.canPay(b))
          Pad(
            top: 12,
            child: Btn(
              'Pay ${money(b.total)} by UPI',
              () => paySheet(context, b),
              icon: Ph.wallet,
            ),
          ),
        if (b.status == BookingStatus.requested)
          Note(
            '${p.name} usually replies within a few hours. You will see it under alerts.',
          ),
        if (b.status == BookingStatus.requested) const NewsOffer(),
        if (b.status == BookingStatus.requested && p.sample)
          Pad(
            top: 4,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Quiet('Preview: open ${p.name}’s side and reply', () {
                context.act.enterProvider(p.id);
                context.go('/p/today');
                context.push('/p/booking/${b.id}');
              }),
            ),
          ),
        if (b.status == BookingStatus.declined ||
            b.status == BookingStatus.cancelled ||
            b.status == BookingStatus.missed)
          Note(switch (b.status) {
            BookingStatus.missed => 'This visit was marked as missed.',
            _ =>
              moneyLine(b, p.name) ??
                  (b.refunded
                      ? 'Your payment of ${money(b.refund)} goes back to where it came from.'
                      : (b.paid
                            ? 'This was cancelled less than ${Store.freeCancelHours} hours before, so it is not refunded.'
                            : 'Nothing was charged.')),
          }),
        if (b.visitNote.isNotEmpty)
          Section(
            'Notes from ${p.name}',
            top: 20,
            children: [
              Panel(
                tone: ToneName.care,
                child: SelectableText(
                  b.visitNote,
                  style: T.body.copyWith(color: c.ink),
                ),
              ),
              Pad(
                top: 8,
                bottom: 0,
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
          ),
        if (b.followUp != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Item(
              lead: const Glyph(Ph.arrowClockwise, tone: ToneName.care),
              title: 'Follow-up around ${When.nearIn(b.followUp!, s.now)}',
              sub: 'Suggested by ${p.name}',
              trail: Btn(
                tr('Book'),
                () => context.push('/f/book/${p.id}'),
                small: true,
              ),
            ),
          ),
        Section(
          'Details',
          top: 20,
          children: [
            Tile(
              child: Column(
                children: [
                  Item(
                    lead: ProviderFace(p, size: 58),
                    title: p.name,
                    sub: roleOf(p),
                    go: true,
                    onTap: () => context.push('/f/provider/${p.id}'),
                  ),
                  Pad(
                    child: Column(
                      children: [
                        FactRow(Ph.user, 'For ${m?.name ?? 'a family member'}'),
                        FactRow(
                          b.mode == Mode.video ? Ph.videoCamera : Ph.mapPin,
                          switch (b.mode) {
                            Mode.home => b.address,
                            Mode.video =>
                              b.link.isEmpty
                                  ? 'By video. ${p.name} adds the link here before the visit.'
                                  : 'By video',
                            _ => '${p.place}, ${p.area}, ${p.city}',
                          },
                        ),
                        if (b.reason.isNotEmpty) FactRow(Ph.note, b.reason),
                      ],
                    ),
                  ),
                  gap(8),
                  Pad(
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
                ],
              ),
            ),
          ],
        ),
        if (asked != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Note(
              asked.open
                  ? 'You asked for a refund ${When.ago(asked.at, s.now)}. The Bridgr team is looking at it with ${p.name}.'
                  : 'Your refund request: ${asked.answer}',
              icon: Ph.receipt,
            ),
          ),
        if (b.status.isOpen && m != null)
          Section(
            'Questions to ask',
            top: 16,
            action: 'Edit',
            onAction: () {
              context.act.change(() => context.act.memberId = m.id);
              context.push('/f/ask');
            },
            children: [
              if (asks.isEmpty)
                Pad(
                  child: Text(
                    'Write them down before you go. They show here.',
                    style: T.body.copyWith(color: c.soft),
                  ),
                )
              else
                Rows([
                  for (final x in asks)
                    TickRow(
                      x.text,
                      x.done,
                      () => s.change(() => x.done = !x.done),
                    ),
                ], indent: 58),
            ],
          ),
        gap(20),
        if (b.status == BookingStatus.completed && rev == null) _WriteReview(b),
        if (rev != null)
          Section('Your review', top: 10, children: [ReviewRow(rev)]),
        Pad(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (b.mode == Mode.video &&
                  (b.status == BookingStatus.confirmed ||
                      b.status == BookingStatus.started)) ...[
                Btn(
                  'Join video call',
                  b.link.isEmpty ? null : () => openLink(context, b.link),
                  icon: Ph.videoCamera,
                ),
                gap(8),
              ],
              Btn(
                'Message ${p.name}',
                () => context.push('/f/chat/${p.id}'),
                second: true,
                icon: Ph.chatCircle,
              ),
              if (canMove) ...[
                gap(8),
                Btn(
                  'Change the time',
                  () => moveSheet(context, b, byFamily: true),
                  second: true,
                  icon: Ph.clockClockwise,
                ),
                gap(8),
                Btn(
                  'Cancel this booking',
                  () => _cancel(context, b),
                  second: true,
                  danger: true,
                ),
              ],
              if (b.paid && b.status == BookingStatus.completed) ...[
                gap(8),
                Btn(
                  'Save the receipt',
                  () => receiptPdf(context, b),
                  second: true,
                  icon: Ph.filePdf,
                ),
              ],
              if (s.canRefund(b) &&
                  asked == null &&
                  !b.status.isOpen &&
                  daysBetween(b.start, s.now) <= 60) ...[
                gap(8),
                Btn(
                  'Ask for a refund',
                  () => reportSheet(
                    context,
                    about: 'b:${b.id}',
                    name: '${b.what}, ${When.date(b.start)}',
                    title: 'Ask for a refund',
                    area: Area.money,
                  ),
                  second: true,
                  icon: Ph.receipt,
                ),
              ],
              if (!b.status.isOpen) ...[
                gap(8),
                Btn(
                  'Book again',
                  () => context.push(
                    '/f/book/${p.id}?service=${b.lines.first.ref}',
                  ),
                  second: true,
                  icon: Ph.arrowClockwise,
                ),
              ],
            ],
          ),
        ),
      ],
    );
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
    padding: const EdgeInsets.only(bottom: 20),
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
