import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/place.dart';
import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/content.dart';
import '../app/start.dart' show licenseOf;
import '../domain/models.dart';
import '../domain/store.dart';
import '../domain/places.dart';
import '../family/care.dart';
import '../family/pay.dart';
import '../family/faces.dart';
import 'workday.dart';

class PracticePage extends StatelessWidget {
  const PracticePage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, me = s.me;
    final n = needOf(me.specialty);
    final person =
        me.kind == ProviderKind.person || me.kind == ProviderKind.lab;
    final revs = desk(s).expand(s.reviewsOf).toList();
    final visits = desk(s).expand(s.earned).toList();
    final byFamily = <String, int>{};
    for (final b in visits) {
      byFamily[b.familyId] = (byFamily[b.familyId] ?? 0) + 1;
    }
    final back = byFamily.values.where((v) => v > 1).length;
    final papers = s.papers.where((p) => p.providerId == me.id).length;
    final goods = s.products.where((p) => p.sellerId == me.id).toList();
    final low = goods.where((p) => p.listed && p.stock < 6).length;
    return Screen(
      back: false,
      width: 1040,
      tone: n.tone,
      art: ProviderFace.look(me) == null
          ? null
          : Person(ProviderFace.look(me)!, width: 124),
      doodles: const [Dood.star],
      title: me.name,
      lead: n.label,
      top: me.isLive
          ? const Padding(
              padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 24),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Tag('Live on Bridgr', tone: ToneName.care),
              ),
            )
          : null,
      children: [
        const StatusBanner(),
        Bento([
          if (me.kind != ProviderKind.shop)
            Cell(
              'Reviews',
              icon: Ph.star,
              tone: ToneName.plain,
              value: revs.isEmpty
                  ? 'None yet'
                  : (revs.fold(0, (a, r) => a + r.stars) / revs.length)
                        .toStringAsFixed(1),
              sub: revs.where((r) => r.reply.isEmpty).isEmpty
                  ? 'All answered'
                  : '${revs.where((r) => r.reply.isEmpty).length} without a reply',
              doodle: Dood.star,
              onTap: () => context.push('/p/reviews'),
            ),
          Cell(
            'Profile',
            icon: Ph.userCircle,
            sub: 'How families see you',
            doodle: Dood.heart,
            onTap: () => context.push('/p/profile'),
          ),
          Cell(
            'Papers',
            icon: Ph.identificationCard,
            sub: papers == 0
                ? 'Add your certificates'
                : '${count(papers, 'certificate')} sent',
            onTap: () => context.push('/p/papers'),
          ),
          if (me.kind == ProviderKind.shop) ...[
            Cell(
              'Products',
              icon: Ph.package,
              tone: ToneName.care,
              value: '${goods.where((p) => p.listed).length}',
              sub: low == 0 ? 'in the shop' : '$low running low',
              onTap: () => context.go('/p/products'),
            ),
            Cell(
              'Delivered',
              icon: Ph.truck,
              value: '${s.sold(me.id).length}',
              sub: count(
                {for (final o in s.sold(me.id)) o.familyId}.length,
                'family',
                'families',
              ),
              doodle: Dood.duck,
              onTap: () => context.go('/p/today'),
            ),
          ],
          if (person)
            Cell(
              me.kind == ProviderKind.lab
                  ? 'Tests and prices'
                  : 'Services and prices',
              icon: Ph.listBullets,
              tone: ToneName.care,
              value: '${me.services.length}',
              sub: me.services.isEmpty
                  ? 'Add one so families can book'
                  : 'from ${money(me.services.map((x) => x.price).reduce((a, b) => a < b ? a : b))}',
              onTap: () => context.push('/p/services'),
            ),
          if (person)
            Cell(
              'Working hours',
              icon: Ph.clock,
              tone: ToneName.care,
              sub: me.hours.values.every((x) => x.isEmpty)
                  ? 'Not set, so no one can book'
                  : null,
              onTap: () => context.push('/p/hours'),
              child: Semantics(
                label: _days(me),
                excludeSemantics: true,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (var d = 1; d <= 7; d++)
                      Column(
                        children: [
                          Container(
                            width: 13,
                            height: 34,
                            decoration: BoxDecoration(
                              color: (me.hours[d] ?? const []).isEmpty
                                  ? c.surface.withValues(alpha: .5)
                                  : c.ink,
                              borderRadius: BorderRadius.circular(R.sm),
                            ),
                          ),
                          gap(4),
                          Text(
                            weekdays[d - 1][0],
                            textScaler: TextScaler.noScaling,
                            style: T.label.copyWith(
                              fontSize: T.least,
                              color: c.ink,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          if (me.kind == ProviderKind.clinic)
            Cell(
              'Team',
              icon: Ph.usersThree,
              tone: ToneName.care,
              value: '${desk(s).length - 1}',
              sub: 'working here',
              doodle: Dood.flower,
              onTap: () => context.push('/p/team'),
            ),
          if (me.kind != ProviderKind.shop)
            Cell(
              'Families seen',
              icon: Ph.heart,
              tone: ToneName.plain,
              value: '${byFamily.length}',
              sub: '$back came back',
              doodle: Dood.heart,
              onTap: () => context.go('/p/patients'),
            ),
        ]),
        gap(12),
        Rows([
          Item(
            lead: const Glyph(Ph.question, tone: ToneName.plain),
            title: 'Ask Bridgr',
            sub: 'Payments, bookings or your listing',
            go: true,
            onTap: () => context.push('/p/support'),
          ),
          Item(
            lead: const Glyph(Ph.gear, tone: ToneName.plain),
            title: tr('Settings'),
            go: true,
            onTap: () => context.push('/p/settings'),
          ),
        ], indent: 78),
        if (const {
          'obgyn',
          'fertility',
          'paediatrician',
          'neonatologist',
        }.contains(me.specialty)) ...[
          gap(24),
          Note(
            me.specialty == 'obgyn' || me.specialty == 'fertility'
                ? 'For calculators, protocols and drug references, use ObgAid. This workspace is for your bookings and families.'
                : 'For calculators, growth charts and drug doses, use PediAid. This workspace is for your bookings and families.',
            tone: ToneName.plain,
            icon: Ph.firstAidKit,
          ),
        ],
      ],
    );
  }

  static String _days(Provider p) {
    final d = p.hours.keys.where((k) => p.hours[k]!.isNotEmpty).toList()
      ..sort();
    if (d.isEmpty) return 'Not set, so no one can book';
    return d.map((x) => weekdays[x - 1].substring(0, 3)).join(', ');
  }
}

const weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, me = s.me;
    final lab = me.kind == ProviderKind.lab;
    return Screen(
      home: '/p/practice',
      tone: ToneName.care,
      doodles: const [Dood.leaf, Dood.star, Dood.spark],
      title: lab ? 'Tests and prices' : 'Services and prices',
      bottom: Btn(
        lab ? 'Add a test' : 'Add a service',
        () => _edit(context, null),
        icon: Ph.plus,
      ),
      children: [
        if (me.services.isEmpty)
          const Blank(
            'Nothing to book yet',
            'Add one thing families can book.',
          ),
        Rows([
          for (final x in me.services)
            Item(
              title: x.name,
              sub: '${x.mode.label}, ${lasts(x.minutes)}',
              trail: Text(
                money(x.price),
                style: T.strong.copyWith(color: c.ink),
              ),
              go: true,
              onTap: () => _edit(context, x),
            ),
        ]),
      ],
    );
  }

  void _edit(BuildContext context, Service? x) {
    final s = context.act, me = s.me, lab = me.kind == ProviderKind.lab;
    final childcare = minds(me);
    final name = TextEditingController(text: x?.name),
        price = TextEditingController(text: x == null ? '' : '${x.price}');
    var mode = x?.mode ?? (lab || childcare ? Mode.home : Mode.clinic),
        min = x?.minutes ?? (lab ? 15 : (childcare ? 240 : 20));
    String? err;
    sheet(
      context,
      title: x == null ? 'Add' : 'Edit',
      body: (ctx, set) {
        final p = int.tryParse(price.text) ?? 0;
        final pct = s.rateFor(me, mode);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Labelled('Name', Input(name, label: 'Name', error: err)),
            Labelled(
              'Price',
              Input(
                price,
                label: 'Price',
                prefix: '₹ ',
                type: TextInputType.number,
                onChanged: (_) => set(() {}),
              ),
              help: p > 0
                  ? 'You keep ${money(p - (p * pct / 100).round())}. Bridgr’s share is $pct%.'
                  : null,
            ),
            if (!lab && !childcare)
              Labelled(
                'Where',
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final m in Mode.values)
                      Pick(m.label, mode == m, () => set(() => mode = m)),
                  ],
                ),
              ),
            Labelled(
              'How long',
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in {
                    if (childcare) ...[
                      120,
                      180,
                      240,
                      480,
                      600,
                    ] else ...[
                      15,
                      20,
                      30,
                      45,
                      60,
                    ],
                    min,
                  })
                    Pick(lasts(m), min == m, () => set(() => min = m)),
                ],
              ),
            ),
            Btn(tr('Save'), () {
              if (name.text.trim().isEmpty || p <= 0) {
                set(() => err = 'Add a name and a price above zero');
                return;
              }
              s.change(() {
                if (x == null) {
                  me.services.add(
                    Service(
                      id: s.newId('s'),
                      name: name.text.trim(),
                      price: p,
                      minutes: min,
                      mode: mode,
                    ),
                  );
                } else {
                  x
                    ..name = name.text.trim()
                    ..price = p
                    ..minutes = min
                    ..mode = mode;
                }
              });
              Navigator.pop(ctx);
            }),
            if (x != null) ...[
              gap(8),
              Btn(
                'Remove',
                () {
                  s.change(() => me.services.remove(x));
                  Navigator.pop(ctx);
                  say(
                    context,
                    'Removed. Visits already booked are not affected.',
                    undo: 'Undo',
                    onUndo: () => s.change(() => me.services.add(x)),
                  );
                },
                second: true,
                danger: true,
              ),
            ],
          ],
        );
      },
    );
  }
}

class HoursPage extends StatelessWidget {
  const HoursPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, me = s.me;
    final away = stretches(me.blocked, s.now);
    return Screen(
      home: '/p/practice',
      tone: ToneName.care,
      doodles: const [Dood.sun, Dood.moon, Dood.star],
      title: 'Working hours',
      lead:
          'Families only see times inside these hours. Close single days or times from the calendar.',
      children: [
        Rows([
          for (var d = 1; d <= 7; d++)
            Builder(
              builder: (_) {
                final h = me.hours[d] ?? const <int>[];
                return Pad(
                  top: 12,
                  bottom: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              weekdays[d - 1],
                              style: T.strong.copyWith(
                                color: h.isEmpty ? c.faint : c.ink,
                              ),
                            ),
                          ),
                          Semantics(
                            label: 'Work on ${weekdays[d - 1]}',
                            child: Switch(
                              value: h.isNotEmpty,
                              onChanged: (v) => context.act.change(
                                () => v
                                    ? me.hours[d] = [600, 780, 1020, 1200]
                                    : me.hours.remove(d),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (h.isNotEmpty)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            for (var i = 0; i + 1 < h.length; i += 2)
                              Pick(
                                '${When.minutes(h[i])} to ${When.minutes(h[i + 1])}',
                                false,
                                () => _edit(context, me, d, i),
                              ),
                            if (h.length < 6)
                              Quiet(
                                'Add hours',
                                () => _edit(context, me, d, h.length),
                              ),
                          ],
                        ),
                    ],
                  ),
                );
              },
            ),
        ]),
        Section(
          'Time away',
          action: 'Add',
          onAction: () => _away(context),
          children: [
            if (away.isEmpty)
              Pad(
                child: Text(
                  'Going on leave? Add the days here, and no one can book them.',
                  style: T.body.copyWith(color: c.soft),
                ),
              ),
            Rows([
              for (final (a, b) in away)
                Item(
                  lead: const Glyph(Ph.suitcaseSimple, size: 44),
                  title: a == b
                      ? When.full(a)
                      : '${When.date(a)} to ${When.full(b)}',
                  sub: count(daysBetween(a, b) + 1, 'day'),
                  trail: IconAct(
                    Ph.trash,
                    'Remove this time away',
                    () => context.act.change(() {
                      for (var d = a; !d.isAfter(b); d = addDays(d, 1)) {
                        context.act.me.blocked.remove(dayKey(d));
                      }
                    }),
                  ),
                ),
            ], indent: 74),
          ],
        ),
      ],
    );
  }

  /// Whole days closed from today on, joined into stretches.
  static List<(DateTime, DateTime)> stretches(
    Iterable<String> keys,
    DateTime now,
  ) {
    final days = [
      for (final k in keys)
        if (!k.contains('T')) DateTime.parse(k),
    ].where((d) => daysBetween(now, d) >= 0).toList()..sort();
    final out = <(DateTime, DateTime)>[];
    for (final d in days) {
      out.isNotEmpty && daysBetween(out.last.$2, d) == 1
          ? out.last = (out.last.$1, d)
          : out.add((d, d));
    }
    return out;
  }

  void _away(BuildContext context) {
    final s = context.act, today = day(s.now);
    var a = addDays(today, 1), b = addDays(today, 1);
    sheet(
      context,
      title: 'Time away',
      body: (ctx, set) {
        final hit = s.bookings
            .where(
              (x) =>
                  x.providerId == s.me.id &&
                  x.status.isOpen &&
                  daysBetween(a, x.start) >= 0 &&
                  daysBetween(x.start, b) >= 0,
            )
            .length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Labelled(
              'First day',
              DateField(
                a,
                (d) => set(() {
                  a = d;
                  if (b.isBefore(a)) b = a;
                }),
                first: today,
                last: addDays(today, 365),
                show: When.full,
              ),
            ),
            Labelled(
              'Last day',
              DateField(
                b,
                (d) => set(() => b = d.isBefore(a) ? a : d),
                first: a,
                last: addDays(today, 365),
                show: When.full,
              ),
            ),
            if (hit > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Note(
                  'You have ${count(hit, 'booking')} on these days. They stay booked until you move or cancel them.',
                  tone: ToneName.alert,
                  icon: Ph.warning,
                ),
              ),
            Btn(tr('Save'), () {
              s.change(() {
                for (var d = a; !d.isAfter(b); d = addDays(d, 1)) {
                  s.me.blocked.add(dayKey(d));
                }
              });
              Navigator.pop(ctx);
            }),
          ],
        );
      },
    );
  }

  void _edit(BuildContext context, Provider me, int d, int i) {
    final s = context.act;
    final h = [...?me.hours[d]];
    final fresh = i >= h.length;
    var a = fresh ? 840 : h[i], b = fresh ? 960 : h[i + 1];
    String? err;
    sheet(
      context,
      title: weekdays[d - 1],
      body: (ctx, set) {
        Future<void> pick(int v, void Function(int) f) async {
          final x = await showTimePicker(
            context: ctx,
            initialTime: TimeOfDay(hour: v ~/ 60, minute: v % 60),
          );
          if (x != null) set(() => f(x.hour * 60 + x.minute));
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Labelled(
                    'From',
                    Pick(
                      When.minutes(a),
                      false,
                      () => pick(a, (v) => a = v),
                      icon: Ph.clock,
                    ),
                  ),
                ),
                gap(12),
                Expanded(
                  child: Labelled(
                    'To',
                    Pick(
                      When.minutes(b),
                      false,
                      () => pick(b, (v) => b = v),
                      icon: Ph.clock,
                    ),
                  ),
                ),
              ],
            ),
            if (err != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(err!, style: T.small.copyWith(color: ctx.c.danger)),
              ),
            Btn(tr('Save'), () {
              if (b - a < 15) {
                set(() => err = 'The end must be after the start');
                return;
              }
              final parts = [
                for (var k = 0; k + 1 < h.length; k += 2)
                  if (k != i) (h[k], h[k + 1]),
                (a, b),
              ]..sort((x, y) => x.$1.compareTo(y.$1));
              for (var k = 1; k < parts.length; k++) {
                if (parts[k].$1 < parts[k - 1].$2) {
                  set(
                    () => err =
                        'These hours overlap with your other hours that day',
                  );
                  return;
                }
              }
              s.change(
                () => me.hours[d] = [
                  for (final x in parts) ...[x.$1, x.$2],
                ],
              );
              Navigator.pop(ctx);
            }),
            if (!fresh) ...[
              gap(8),
              Btn(
                'Remove these hours',
                () {
                  h.removeRange(i, i + 2);
                  s.change(
                    () => h.isEmpty ? me.hours.remove(d) : me.hours[d] = h,
                  );
                  Navigator.pop(ctx);
                },
                second: true,
                danger: true,
              ),
            ],
          ],
        );
      },
    );
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  /// Looked up each time, because an approval may arrive while this is open.
  Provider get me => context.act.me;
  late final name = TextEditingController(text: me.name),
      qual = TextEditingController(text: me.qualification),
      reg = TextEditingController(text: me.registration),
      about = TextEditingController(text: me.about),
      place = TextEditingController(text: me.place),
      area = TextEditingController(text: me.area),
      years = TextEditingController(text: me.years == 0 ? '' : '${me.years}'),
      upi = TextEditingController(text: me.upi);
  late String city = me.city, state = me.state;
  late String? clinic = me.clinicId;
  late final langs = {...me.languages};

  @override
  void dispose() {
    for (final c in [name, qual, reg, about, place, area, years, upi]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.act;
    final clinics = s.providers.where(
      (p) =>
          p.kind == ProviderKind.clinic &&
          p.isLive &&
          (sameCity(p.city, p.state, city, state) || p.id == clinic),
    );
    return Screen(
      home: '/p/practice',
      width: 560,
      tone: ToneName.care,
      doodles: const [Dood.heart, Dood.star, Dood.spark],
      title: 'Profile',
      bottom: Btn(
        me.isLive ? tr('Save') : 'Save and send for checking',
        city == '' ||
                [name, qual, reg, area].any((t) => t.text.trim().isEmpty) ||
                langs.isEmpty ||
                (upi.text.trim().isNotEmpty &&
                    !upiShape.hasMatch(upi.text.trim()))
            ? null
            : () {
                final recheck =
                    me.isLive &&
                    (name.text.trim() != me.name ||
                        qual.text.trim() != me.qualification ||
                        reg.text.trim() != me.registration);
                final send = recheck || !me.isLive;
                s.change(() {
                  me
                    ..name = name.text.trim()
                    ..qualification = qual.text.trim()
                    ..registration = reg.text.trim()
                    ..about = about.text.trim()
                    ..place = place.text.trim()
                    ..area = area.text.trim()
                    ..years = int.tryParse(years.text) ?? 0
                    ..upi = upi.text.trim()
                    ..city = city
                    ..state = state
                    ..clinicId = clinic
                    ..languages = langs.toList();
                });
                if (send) s.submit(me);
                say(context, send ? 'Sent to Bridgr for checking' : 'Saved');
                context.canPop() ? context.pop() : context.go('/p/practice');
              },
      ),
      children: [
        Pad(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Labelled(
                'Name',
                Input(name, label: 'Name', onChanged: (_) => setState(() {})),
              ),
              Labelled(
                me.kind == ProviderKind.person
                    ? 'Qualifications'
                    : 'Type of business',
                Input(
                  qual,
                  label: 'Qualifications',
                  onChanged: (_) => setState(() {}),
                ),
              ),
              Labelled(
                licenseOf(me.specialty),
                Input(
                  reg,
                  label: 'Registration number',
                  onChanged: (_) => setState(() {}),
                ),
                help:
                    'Changing your name, qualifications or registration sends your listing for checking again.',
              ),
              Labelled(
                me.kind == ProviderKind.person
                    ? 'Years of experience'
                    : 'Years open',
                Input(years, label: 'Years', type: TextInputType.number),
              ),
              Labelled(
                'About',
                Input(about, label: 'About', lines: 4, max: 300),
              ),
              PlaceFields(
                state: state,
                city: city,
                onPick: (s, c) => setState(() => (state = s, city = c)),
              ),
              Labelled(
                'Area',
                Input(area, label: 'Area', onChanged: (_) => setState(() {})),
              ),
              if (me.kind == ProviderKind.person &&
                  (clinics.isNotEmpty || clinic != null))
                Labelled(
                  'Works with a clinic on Bridgr',
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Pick(
                        'None',
                        clinic == null,
                        () => setState(() => clinic = null),
                      ),
                      for (final x in clinics)
                        Pick(
                          x.name,
                          clinic == x.id,
                          () => setState(() => clinic = x.id),
                        ),
                    ],
                  ),
                  help:
                      'The clinic’s front desk can then see and manage your bookings, including notes. It cannot open records families share with you.',
                ),
              Labelled(
                me.kind == ProviderKind.person
                    ? 'Clinic or place name'
                    : 'Building and street',
                Input(place, label: 'Place'),
              ),
              Labelled(
                'UPI ID for payments',
                Input(
                  upi,
                  label: 'UPI ID',
                  hint: 'name@bank',
                  error:
                      upi.text.trim().isEmpty ||
                          upiShape.hasMatch(upi.text.trim())
                      ? null
                      : 'It should look like name@bank',
                  onChanged: (_) => setState(() {}),
                ),
                help:
                    '${me.kind == ProviderKind.shop ? 'Families can pay for an order' : 'Families with a confirmed booking can pay'} straight into this account. Leave it empty to take cash only.',
              ),
              Labelled(
                'Languages',
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final x in {
                      'English',
                      'Kannada',
                      'Hindi',
                      'Marathi',
                      'Tulu',
                      'Konkani',
                      'Urdu',
                      'Tamil',
                      'Telugu',
                      'Malayalam',
                      'Gujarati',
                      'Bengali',
                      'Odia',
                      'Punjabi',
                      'Assamese',
                      ...me.languages,
                    })
                      Pick(
                        x,
                        langs.contains(x),
                        () => setState(
                          () => langs.contains(x)
                              ? langs.remove(x)
                              : langs.add(x),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ReviewsPage extends StatelessWidget {
  const ReviewsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store,
        list = desk(s).expand(s.reviewsOf).toList()
          ..sort((a, b) => b.at.compareTo(a.at));
    return Screen(
      home: '/p/practice',
      tone: ToneName.care,
      doodles: const [Dood.star, Dood.heart, Dood.sun],
      title: 'Reviews',
      lead: 'Only families who completed a visit can write one.',
      children: [
        if (list.isEmpty)
          const Blank(
            'No reviews yet',
            'They appear after your first completed visits.',
          ),
        Rows([
          for (final r in list)
            ReviewRow(
              r,
              trail: r.reply.isNotEmpty
                  ? null
                  : Transform.translate(
                      offset: const Offset(-8, 0),
                      child: Quiet('Reply', () {
                        final t = TextEditingController();
                        sheet(
                          context,
                          title: 'Reply to ${r.author}',
                          body: (ctx, set) => Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Labelled(
                                'Your reply',
                                Input(
                                  t,
                                  label: 'Your reply',
                                  lines: 3,
                                  focus: true,
                                  max: 300,
                                ),
                                help:
                                    'Everyone can read this. Do not mention health details.',
                              ),
                              Btn('Post reply', () {
                                if (t.text.trim().isEmpty) return;
                                s.change(() => r.reply = t.text.trim());
                                Navigator.pop(ctx);
                              }),
                            ],
                          ),
                        );
                      }),
                    ),
            ),
        ]),
      ],
    );
  }
}

class TeamPage extends StatelessWidget {
  const TeamPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final team = s.providers.where((p) => p.clinicId == s.me.id).toList();
    final others = s.providers
        .where(
          (p) =>
              p.clinicId == null &&
              p.kind == ProviderKind.person &&
              sameCity(p.city, p.state, s.me.city, s.me.state) &&
              p.isLive,
        )
        .toList();
    return Screen(
      home: '/p/practice',
      tone: ToneName.care,
      doodles: const [Dood.flower, Dood.heart, Dood.star],
      title: 'Team',
      lead: 'Bookings for everyone here appear on the clinic’s day list.',
      children: [
        if (team.isEmpty)
          Blank(
            'No one yet',
            s.live
                ? 'Ask your doctors to open Practice, then Profile, and choose your clinic.'
                : 'Add people who already have a Bridgr listing.',
          ),
        Rows([
          for (final p in team)
            Item(
              lead: ArchPortrait(
                name: p.name,
                tone: c.tone(needOf(p.specialty).tone),
              ),
              title: p.name,
              sub: specialtyOf(p),
              note:
                  '${s.bookings.where((b) => b.providerId == p.id && b.status.isOpen && daysBetween(s.now, b.start) >= 0).length} upcoming',
              trail: IconAct(Ph.x, 'Remove ${p.name} from the team', () {
                s.change(() => p.clinicId = null);
                say(
                  context,
                  'Removed from the team',
                  undo: s.live ? null : 'Undo',
                  onUndo: () => s.change(() => p.clinicId = s.me.id),
                );
              }),
            ),
        ], indent: 80),
        if (others.isNotEmpty && !s.live)
          Section(
            'Working nearby',
            children: [
              Rows([
                for (final p in others)
                  Item(
                    lead: ArchPortrait(
                      name: p.name,
                      tone: c.tone(needOf(p.specialty).tone),
                    ),
                    title: p.name,
                    sub: specialtyOf(p),
                    trail: Btn(
                      'Add',
                      () => s.change(() => p.clinicId = s.me.id),
                      small: true,
                      second: true,
                    ),
                  ),
              ], indent: 80),
            ],
          ),
      ],
    );
  }
}
