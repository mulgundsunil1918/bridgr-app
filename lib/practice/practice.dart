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
    final s = context.store, me = s.me;
    final n = needOf(me.specialty);
    final shop = me.kind == ProviderKind.shop,
        lab = me.kind == ProviderKind.lab,
        clinic = me.kind == ProviderKind.clinic;
    final revs = desk(s).expand(s.reviewsOf).toList();
    final byFamily = <String, int>{};
    for (final b in desk(s).expand(s.earned)) {
      byFamily[b.familyId] = (byFamily[b.familyId] ?? 0) + 1;
    }
    final back = byFamily.values.where((v) => v > 1).length;
    final papers = s.papers.where((p) => p.providerId == me.id).length;
    final goods = s.products
        .where((p) => p.sellerId == me.id && p.listed)
        .toList();
    final low = goods.where((p) => p.stock < 6).length;
    final sold = s.sold(me.id).toList();
    final stars = revs.isEmpty
        ? null
        : (revs.fold(0, (a, r) => a + r.stars) / revs.length).toStringAsFixed(
            1,
          );
    void to(String x) => context.push(x);
    final left = [
      if (!shop && !clinic && me.services.isEmpty)
        (
          Ph.listBullets,
          lab ? 'Add your tests' : 'Add your services',
          'Families cannot book without one',
          '/p/services',
        ),
      if (!shop && !clinic && me.hours.values.every((x) => x.isEmpty))
        (
          Ph.clock,
          'Set your working hours',
          'No one can book until you do',
          '/p/hours',
        ),
      if (papers == 0)
        (
          Ph.identificationCard,
          'Add your certificates',
          'Only the Bridgr team sees them',
          '/p/papers',
        ),
      if (me.about.trim().isEmpty)
        (
          Ph.note,
          shop || clinic ? 'Say what you do' : 'Say a little about yourself',
          'Families read it before they book',
          '/p/profile',
        ),
      if (me.upi.trim().isEmpty)
        (
          Ph.wallet,
          'Add a UPI ID',
          'So families can pay you directly',
          '/p/profile',
        ),
    ];
    final silent = revs.where((r) => r.reply.isEmpty).length;
    return Screen(
      back: false,
      width: deskWidth,
      tone: n.tone,
      art: ProviderFace.look(me) == null
          ? null
          : Person(ProviderFace.look(me)!, width: 124),
      title: me.name,
      lead: '${n.label}. ${me.area}, ${me.city}',
      top: me.isLive
          ? const Padding(
              padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 24),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Tag('Live on Bridgr', tone: ToneName.care),
              ),
            )
          : null,
      seam: OneCard([
        Choice(
          Ph.userCircle,
          'Profile',
          () => to('/p/profile'),
          sub: 'Your listing',
          tone: n.tone,
        ),
        if (shop) ...[
          Choice(
            Ph.package,
            'Products',
            () => context.go('/p/products'),
            sub: low == 0 ? '${goods.length} in the shop' : '$low running low',
            tone: n.tone,
          ),
          Choice(
            Ph.truck,
            'Orders',
            () => context.go('/p/today'),
            sub: '${sold.length} delivered',
            tone: n.tone,
          ),
        ] else if (clinic) ...[
          Choice(
            Ph.usersThree,
            'Team',
            () => to('/p/team'),
            sub: '${desk(s).length - 1} working here',
            tone: n.tone,
          ),
          Choice(
            Ph.star,
            'Reviews',
            () => to('/p/reviews'),
            sub: stars == null ? 'None yet' : '$stars from ${revs.length}',
            tone: n.tone,
          ),
        ] else ...[
          Choice(
            Ph.listBullets,
            lab ? 'Tests' : 'Services',
            () => to('/p/services'),
            sub: me.services.isEmpty
                ? 'None yet'
                : '${me.services.length}, from ${money(me.services.map((x) => x.price).reduce((a, b) => a < b ? a : b))}',
            tone: n.tone,
          ),
          Choice(
            Ph.clock,
            'Working hours',
            () => to('/p/hours'),
            sub: daysOf(me),
            tone: n.tone,
          ),
          Choice(
            Ph.star,
            'Reviews',
            () => to('/p/reviews'),
            sub: stars == null ? 'None yet' : '$stars from ${revs.length}',
            tone: n.tone,
          ),
        ],
      ]),
      children: [
        if (!me.isLive || recheckDue(me, s.now)) ...[
          gap(16),
          const StatusBanner(),
        ],
        Cols(flex: 5, [
          if (left.isNotEmpty || silent > 0)
            Section(
              'Worth doing',
              top: 12,
              children: [
                Rows([
                  for (final (icon, title, sub, path) in left)
                    Item(
                      lead: Glyph(icon, tone: n.tone),
                      title: title,
                      sub: sub,
                      go: true,
                      onTap: () => to(path),
                    ),
                  if (silent > 0 && !shop)
                    Item(
                      lead: Glyph(Ph.chatCircle, tone: n.tone),
                      title: 'Answer ${count(silent, 'review')}',
                      sub: 'A short thank you is enough',
                      go: true,
                      onTap: () => to('/p/reviews'),
                    ),
                ], indent: 78),
              ],
            ),
          Side(
            Section(
              'So far',
              top: 12,
              children: [
                Figures(
                  shop
                      ? [
                          Figure('${sold.length}', 'Orders delivered'),
                          Figure(
                            '${{for (final o in sold) o.familyId}.length}',
                            'Families',
                          ),
                        ]
                      : [
                          Figure('${byFamily.length}', 'Families seen'),
                          Figure('$back', 'Came back'),
                        ],
                ),
              ],
            ),
          ),
          Side(
            Section(
              'More',
              children: [
                Rows([
                  if (papers > 0)
                    Item(
                      lead: const Glyph(Ph.identificationCard),
                      title: 'Papers',
                      sub: '${count(papers, 'certificate')} sent',
                      go: true,
                      onTap: () => to('/p/papers'),
                    ),
                  Item(
                    lead: const Glyph(Ph.question),
                    title: 'Ask Bridgr',
                    sub: 'Payments, bookings or your listing',
                    go: true,
                    onTap: () => to('/p/support'),
                  ),
                  Item(
                    lead: const Glyph(Ph.gear),
                    title: tr('Settings'),
                    go: true,
                    onTap: () => to('/p/settings'),
                  ),
                ], indent: 78),
              ],
            ),
          ),
          if (const {
            'obgyn',
            'fertility',
            'paediatrician',
            'neonatologist',
          }.contains(me.specialty)) ...[
            gap(16),
            Note(
              me.specialty == 'obgyn' || me.specialty == 'fertility'
                  ? 'For calculators, protocols and drug references, use ObgAid. This workspace is for your bookings and families.'
                  : 'For calculators, growth charts and drug doses, use PediAid. This workspace is for your bookings and families.',
              icon: Ph.firstAidKit,
            ),
          ],
        ]),
      ],
    );
  }
}

/// `Mon to Sat`, `Mon, Wed, Fri`, or that no hours are set.
String daysOf(Provider p) {
  final d = [
    for (var i = 1; i <= 7; i++)
      if ((p.hours[i] ?? const []).isNotEmpty) i,
  ];
  if (d.isEmpty) return 'Not set';
  String short(int x) => weekdays[x - 1].substring(0, 3);
  if (d.length == 7) return 'Every day';
  return d.length > 2 && d.last - d.first == d.length - 1
      ? '${short(d.first)} to ${short(d.last)}'
      : d.map(short).join(', ');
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
    final side = twoCols(context);
    final add = Btn(
      lab ? 'Add a test' : 'Add a service',
      () => _edit(context, null),
      icon: Ph.plus,
    );
    int keep(Service x) =>
        x.price - (x.price * s.rateFor(me, x.mode) / 100).round();
    return Screen(
      home: '/p/practice',
      width: deskWidth,
      tone: needOf(me.specialty).tone,
      title: lab ? 'Tests and prices' : 'Services and prices',
      lead: 'What families can book, and what they pay.',
      bottom: side ? null : add,
      children: [
        Cols(flex: 6, [
          if (me.services.isEmpty)
            const Blank(
              'Nothing to book yet',
              'Add one thing families can book.',
            ),
          for (final m in Mode.values)
            if (me.services.where((x) => x.mode == m).toList() case final list
                when list.isNotEmpty)
              Section(
                m.label,
                top: 12,
                children: [
                  Rows([
                    for (final x in list)
                      Item(
                        title: x.name,
                        sub: '${lasts(x.minutes)}. You keep ${money(keep(x))}',
                        trail: Text(
                          money(x.price),
                          style: T.strong.copyWith(color: c.ink),
                        ),
                        go: true,
                        onTap: () => _edit(context, x),
                      ),
                  ]),
                ],
              ),
          if (side)
            Side(
              Section(
                'Add another',
                top: 12,
                children: [
                  Tile(
                    pad: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Use words families use, such as “First visit” or “Vaccination”. A new price is for new bookings only.',
                          style: T.body.copyWith(color: c.ink),
                        ),
                        gap(16),
                        add,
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
    final works = [
      for (var d = 1; d <= 7; d++)
        if ((me.hours[d] ?? const []).isNotEmpty) d,
    ];
    final uneven = works.any(
      (d) => me.hours[d]!.join(',') != me.hours[works.first]!.join(','),
    );
    return Screen(
      home: '/p/practice',
      width: deskWidth,
      tone: needOf(me.specialty).tone,
      title: 'Working hours',
      lead: 'Families can book inside these hours.',
      children: [
        Cols(flex: 6, [
          Section(
            'Every week',
            top: 12,
            children: [
              Rows([for (var d = 1; d <= 7; d++) _day(context, me, d)]),
            ],
          ),
          if (uneven)
            Side(
              Section(
                'Same hours every day?',
                top: 12,
                children: [
                  Tile(
                    pad: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'This changes only the days you work.',
                          style: T.body.copyWith(color: c.ink),
                        ),
                        gap(12),
                        Btn(
                          'Copy ${weekdays[works.first - 1]} to the others',
                          () => _copy(context, works),
                          small: true,
                          second: true,
                          wide: false,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Side(
            Section(
              'Time away',
              top: uneven ? 18 : 12,
              action: 'Add',
              onAction: () => _away(context),
              children: [
                if (away.isEmpty)
                  Tile(
                    pad: 16,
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
                Pad(
                  top: 8,
                  child: Text(
                    'To close one day or a few times, use the calendar.',
                    style: T.small.copyWith(color: c.soft),
                  ),
                ),
              ],
            ),
          ),
        ]),
      ],
    );
  }

  /// One day on one line where there is room: name, hours, switch.
  Widget _day(BuildContext context, Provider me, int d) {
    final c = context.c, h = me.hours[d] ?? const <int>[];
    final name = Text(
      weekdays[d - 1],
      style: T.strong.copyWith(color: h.isEmpty ? c.soft : c.ink),
    );
    final hours = Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (h.isEmpty) Text('Closed', style: T.body.copyWith(color: c.soft)),
        for (var i = 0; i + 1 < h.length; i += 2)
          Pick(
            '${When.minutes(h[i])} to ${When.minutes(h[i + 1])}',
            false,
            () => _edit(context, me, d, i),
          ),
      ],
    );
    final more = h.isEmpty || h.length >= 6
        ? null
        : IconAct(
            Ph.plus,
            'Add hours on ${weekdays[d - 1]}',
            () => _edit(context, me, d, h.length),
          );
    final onOff = Semantics(
      label: 'Work on ${weekdays[d - 1]}',
      child: Switch(
        value: h.isNotEmpty,
        onChanged: (v) => context.act.change(
          () => v ? me.hours[d] = [600, 780, 1020, 1200] : me.hours.remove(d),
        ),
      ),
    );
    return LayoutBuilder(
      builder: (_, box) => Pad(
        top: 8,
        bottom: 8,
        child:
            box.maxWidth >= 560 &&
                MediaQuery.textScalerOf(context).scale(16) <= 20
            ? Row(
                children: [
                  SizedBox(width: 104, child: name),
                  Expanded(child: hours),
                  ?more,
                  gap(8),
                  onOff,
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: name),
                      ?more,
                      gap(8),
                      onOff,
                    ],
                  ),
                  if (h.isNotEmpty) hours,
                ],
              ),
      ),
    );
  }

  void _copy(BuildContext context, List<int> works) {
    final s = context.act, me = s.me;
    final was = {
      for (final d in works) d: [...me.hours[d]!],
    };
    s.change(() {
      for (final d in works) {
        me.hours[d] = [...was[works.first]!];
      }
    });
    say(
      context,
      'Same hours on every day you work',
      undo: 'Undo',
      onUndo: () => s.change(() => me.hours.addAll(was)),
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
    final side = twoCols(context);
    final save = Btn(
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
    );
    return Screen(
      home: '/p/practice',
      width: deskWidth,
      tone: needOf(me.specialty).tone,
      title: 'Profile',
      lead: 'What families read before they book.',
      bottom: side ? null : save,
      children: [
        Cols(flex: 5, [
          Section(
            me.kind == ProviderKind.person ? 'About you' : 'About the place',
            top: 12,
            children: [
              Pad(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Labelled(
                      'Name',
                      Input(
                        name,
                        label: 'Name',
                        onChanged: (_) => setState(() {}),
                      ),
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
                    if (side) save,
                  ],
                ),
              ),
            ],
          ),
          Side(
            Section(
              'Where, and how families pay',
              top: 12,
              children: [
                Pad(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PlaceFields(
                        state: state,
                        city: city,
                        onPick: (s, c) => setState(() => (state = s, city = c)),
                      ),
                      Labelled(
                        'Area',
                        Input(
                          area,
                          label: 'Area',
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      if (me.kind == ProviderKind.person &&
                          (clinics.isNotEmpty || clinic != null))
                        Labelled(
                          'Works with a clinic on Bridgr',
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  s.provider(clinic ?? '')?.name ?? 'None',
                                  style: T.strong.copyWith(
                                    color: context.c.ink,
                                  ),
                                ),
                              ),
                              gap(8),
                              Quiet('Change', () => _clinic(context, clinics)),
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
            ),
          ),
        ]),
      ],
    );
  }

  void _clinic(BuildContext context, Iterable<Provider> clinics) => sheet(
    context,
    title: 'Your clinic',
    body: (ctx, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (id, name) in <(String?, String)>[
          (null, 'None'),
          for (final x in clinics) (x.id, x.name),
        ])
          Item(
            title: name,
            trail: clinic == id
                ? Icon(Ph.check, size: 20, color: ctx.c.ink)
                : null,
            onTap: () {
              setState(() => clinic = id);
              Navigator.pop(ctx);
            },
          ),
      ],
    ),
  );
}

class ReviewsPage extends StatefulWidget {
  const ReviewsPage({super.key});
  @override
  State<ReviewsPage> createState() => _ReviewsPageState();
}

class _ReviewsPageState extends State<ReviewsPage> {
  var open = false;

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final all = desk(s).expand(s.reviewsOf).toList()
      ..sort((a, b) => b.at.compareTo(a.at));
    final silent = all.where((r) => r.reply.isEmpty).length;
    final list = open ? all.where((r) => r.reply.isEmpty).toList() : all;
    final mean = all.isEmpty
        ? 0.0
        : all.fold(0, (a, r) => a + r.stars) / all.length;
    return Screen(
      home: '/p/practice',
      width: deskWidth,
      tone: needOf(s.me.specialty).tone,
      title: 'Reviews',
      lead: 'Only families who completed a visit can write one.',
      children: [
        if (all.isEmpty)
          const Blank(
            'No reviews yet',
            'They appear after your first completed visits.',
            doodle: Dood.star,
          )
        else
          Cols(flex: 6, [
            Side(
              Section(
                'In all',
                top: 12,
                children: [
                  Tile(
                    pad: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          mean.toStringAsFixed(1),
                          style: T.display.copyWith(color: c.ink),
                        ),
                        Text(
                          'From ${count(all.length, 'review')}',
                          style: T.small.copyWith(color: c.soft),
                        ),
                        gap(12),
                        for (var n = 5; n > 0; n--)
                          _StarLine(
                            n,
                            all.where((r) => r.stars == n).length,
                            all.length,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Section(
              'What families say',
              top: 12,
              children: [
                if (silent > 0 && silent < all.length)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: PickRow([
                      Pick('All', !open, () => setState(() => open = false)),
                      Pick(
                        'Not answered, $silent',
                        open,
                        () => setState(() => open = true),
                      ),
                    ]),
                  ),
                if (list.isEmpty)
                  const Blank('All answered', 'Families notice a reply.'),
                Rows([
                  for (final r in list)
                    ReviewRow(
                      r,
                      trail: r.reply.isNotEmpty
                          ? null
                          : Transform.translate(
                              offset: const Offset(-8, 0),
                              child: Quiet('Reply', () => _reply(context, r)),
                            ),
                    ),
                ]),
              ],
            ),
          ]),
      ],
    );
  }

  void _reply(BuildContext context, Review r) {
    final s = context.act, t = TextEditingController();
    sheet(
      context,
      title: 'Reply to ${r.author}',
      body: (ctx, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Labelled(
            'Your reply',
            Input(t, label: 'Your reply', lines: 3, focus: true, max: 300),
            help: 'Everyone can read this. Do not mention health details.',
          ),
          Btn('Post reply', () {
            if (t.text.trim().isEmpty) return;
            s.change(() => r.reply = t.text.trim());
            Navigator.pop(ctx);
          }),
        ],
      ),
    );
  }
}

/// How many gave this many stars.
class _StarLine extends StatelessWidget {
  const _StarLine(this.stars, this.n, this.of);
  final int stars, n, of;
  @override
  Widget build(BuildContext context) {
    final c = context.c, tone = c.tone(Wearing.of(context));
    return Semantics(
      label: '$stars stars: $n of $of',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(
              width: 64,
              child: Text(
                count(stars, 'star'),
                style: T.small.copyWith(color: c.soft),
              ),
            ),
            Expanded(
              child: Container(
                height: 8,
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: tone.tint,
                  borderRadius: BorderRadius.circular(R.sm),
                ),
                child: FractionallySizedBox(
                  widthFactor: n / of,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: tone.mark,
                      borderRadius: BorderRadius.circular(R.sm),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 32,
              child: Text(
                '$n',
                textAlign: TextAlign.end,
                style: T.small.copyWith(color: c.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TeamPage extends StatefulWidget {
  const TeamPage({super.key});
  @override
  State<TeamPage> createState() => _TeamPageState();
}

class _TeamPageState extends State<TeamPage> {
  final q = TextEditingController();
  @override
  void dispose() {
    q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final team = s.providers.where((p) => p.clinicId == s.me.id).toList();
    final near = s.providers
        .where(
          (p) =>
              p.clinicId == null &&
              p.kind == ProviderKind.person &&
              sameCity(p.city, p.state, s.me.city, s.me.state) &&
              p.isLive,
        )
        .toList();
    final t = q.text.trim().toLowerCase();
    final others = near
        .where(
          (p) =>
              p.name.toLowerCase().contains(t) ||
              specialtyOf(p).toLowerCase().contains(t),
        )
        .toList();
    int ahead(Provider p) => s.bookings
        .where(
          (b) =>
              b.providerId == p.id &&
              b.status.isOpen &&
              daysBetween(s.now, b.start) >= 0,
        )
        .length;
    return Screen(
      home: '/p/practice',
      width: deskWidth,
      tone: needOf(s.me.specialty).tone,
      title: 'Team',
      lead: 'Their bookings appear on the clinic’s day.',
      children: [
        Cols(flex: 5, [
          Section(
            'Working here',
            top: 12,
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
                    lead: ProviderFace(p, size: 52),
                    title: p.name,
                    sub: specialtyOf(p),
                    note: ahead(p) == 0
                        ? 'Nothing booked'
                        : '${count(ahead(p), 'visit')} coming up',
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
              ], indent: 78),
            ],
          ),
          if (near.isNotEmpty && !s.live)
            Side(
              Section(
                'Add someone nearby',
                top: 12,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                    child: Input(
                      q,
                      label: 'Search people nearby',
                      hint: 'Name or kind of work',
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  Rows([
                    if (others.isEmpty) const Item(title: 'Nobody found'),
                    for (final p in others.take(6))
                      Item(
                        lead: ProviderFace(p, size: 52),
                        title: p.name,
                        sub: specialtyOf(p),
                        trail: Btn(
                          'Add',
                          () => s.change(() => p.clinicId = s.me.id),
                          small: true,
                          second: true,
                          wide: false,
                        ),
                      ),
                  ], indent: 78),
                  if (others.length > 6)
                    Pad(
                      top: 8,
                      child: Text(
                        '${others.length - 6} more. Search to find them.',
                        style: T.small.copyWith(color: context.c.soft),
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
