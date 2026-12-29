import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/place.dart';
import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/content.dart';
import '../domain/cycle.dart';
import '../domain/models.dart';
import '../domain/places.dart';
import '../domain/store.dart';
import 'guard.dart';
import 'shared.dart';

/// Starts from who a parent would like to see, in the words they would use.
class CarePage extends StatelessWidget {
  const CarePage({super.key});

  static const _tests = ['lab', 'scan', 'vaccine', 'hearing'];
  static const _help = [
    'fertility',
    'nurse',
    'lactation',
    'nutrition',
    'physio',
    'development',
    'counsellor',
    'neonatologist',
    'specialist',
    'clinic',
  ];

  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final m = s.member;
    final open = s.myBookings.where((b) => b.status.isOpen).toList();
    final next = open.where((b) => !b.end.isBefore(s.now)).lastOrNull;
    // What the plan asks for now and somebody here can do.
    final asked = {
      for (final b in open)
        if (b.memberId == m.id) b.planItem,
    };
    final due = CarePlan.due(
      s.planFor(m),
      s.now,
    ).where((i) => i.need != null && !asked.contains(i.id)).take(2).toList();
    final first = m.isChild
        ? 'paediatrician'
        : cyclic(m, s.now)
        ? 'women'
        : 'obgyn';
    final little = s.family.members.any((x) => x.isChild || x.isPregnant);
    final team = {
      for (final b in s.bookings)
        if (b.familyId == s.familyId && b.status == BookingStatus.completed)
          b.providerId,
      ...s.family.saved,
    }.map(s.provider).nonNulls.where((p) => p.isLive).toList();
    void to(String x) => context.push(x);
    Widget rows(List<String> ids) => Column(
      children: [
        for (final id in ids)
          if (needOf(id) case final n)
            Item(
              lead: Glyph(n.icon, tone: n.tone),
              title: n.say,
              sub: n.plain,
              go: true,
              onTap: () => to('/f/find?need=$id'),
            ),
      ],
    );
    return Screen(
      back: false,
      width: 960,
      tone: ToneName.care,
      title: tr('Services'),
      lead: 'Who would you like to see?',
      top: Builder(
        builder: (context) {
          final c = context.c;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!InFrame.of(context))
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Material(
                    color: c.surface,
                    shape: R.shape,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => to('/f/find'),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        child: Row(
                          children: [
                            Icon(Ph.magnifyingGlass, color: c.ink),
                            gap(12),
                            Expanded(
                              child: Text(
                                'Doctor, test, service or area',
                                style: T.body.copyWith(color: c.faint),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              const WhoRow(),
            ],
          );
        },
      ),
      children: [
        gap(12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: LayoutBuilder(
            builder: (_, box) {
              final k = MediaQuery.textScalerOf(context).scale(16) / 16;
              final doctors = [
                for (final (label, sub, need, tone, look) in [
                  ..._doctors.where((d) => d.$3 == first),
                  ..._doctors.where((d) => d.$3 != first),
                ])
                  _Doctor(label, sub, need, tone, look),
              ];
              if (k > 1.35) {
                return Column(
                  children: [
                    for (final d in doctors)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: SizedBox(width: box.maxWidth, child: d),
                      ),
                  ],
                );
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, d) in doctors.indexed) ...[
                      if (i > 0) gap(8),
                      Expanded(child: d),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
        gap(8),
        Choices([
          Choice(
            Ph.calendarCheck,
            tr('My bookings'),
            () => to('/f/bookings'),
            sub: next != null
                // The time stays in one piece on a narrow tile.
                ? When.both(
                    next.start,
                    s.now,
                  ).replaceAll(' am', '\u00a0am').replaceAll(' pm', '\u00a0pm')
                : open.isEmpty
                ? 'Nothing booked'
                : '${open.length} open',
          ),
          Choice(
            Ph.chatCircle,
            tr('Messages'),
            () => to('/f/messages'),
            sub: s.unread == 0 ? 'Talk to your doctor' : '${s.unread} new',
          ),
        ]),
        gap(8),
        Cols([
          if (due.isNotEmpty)
            Section(
              'Due for ${m.name}',
              top: 8,
              children: [
                Rows([
                  for (final i in due)
                    Item(
                      lead: Glyph(needOf(i.need!).icon, tone: toneOf(m, s.now)),
                      title: i.title,
                      flag: i.stateAt(s.now) == PlanState.overdue
                          ? tr('Overdue')
                          : null,
                      sub: window(i, s.now),
                      go: true,
                      onTap: () => to('/f/find?need=${i.need}&plan=${i.id}'),
                    ),
                ], indent: 78),
                gap(8),
              ],
            ),
          if (team.isNotEmpty) Side(_again(context, team)),
          if (little)
            Tile(
              pad: 0,
              margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Item(
                lead: const Glyph(Ph.smiley, tone: ToneName.child, size: 42),
                title: 'Nanny or manny',
                sub: 'Identity, police and training papers checked',
                go: true,
                onTap: () => to('/f/find?need=childcare'),
              ),
            ),
          More(
            tr('Tests, scans and vaccines'),
            'Blood tests, scans, vaccines, hearing',
            icon: Ph.testTube,
            roomy: true,
            child: Column(
              children: [
                rows(_tests),
                Item(
                  lead: const Glyph(Ph.wallet, tone: ToneName.child),
                  title: 'Vaccine prices',
                  sub: 'Compare brands before you book',
                  go: true,
                  onTap: () => to('/f/prices'),
                ),
              ],
            ),
          ),
          Side(
            More(
              tr('Other help'),
              'Fertility, nurse at home, feeding, diet, therapy',
              icon: Ph.heart,
              roomy: true,
              child: rows([..._help, if (!little) 'childcare']),
            ),
          ),
          Side(
            Tile(
              pad: 0,
              margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Item(
                lead: const Glyph(Ph.bag, size: 42),
                title: tr('Shop'),
                sub: 'Only what each stage needs',
                go: true,
                onTap: () => to('/f/shop'),
              ),
            ),
          ),
        ]),
      ],
    );
  }

  /// Faces already known, one tap from the next visit.
  static Widget _again(BuildContext context, List<Provider> team) {
    final c = context.c;
    void to(String x) => context.push(x);
    return Section(
      'See again',
      top: 8,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final p in team)
                Semantics(
                  button: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(R.md),
                    onTap: () => to('/f/provider/${p.id}'),
                    child: SizedBox(
                      width: 104,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          children: [
                            ProviderFace(p, size: 76),
                            gap(8),
                            Text(
                              p.name,
                              textAlign: TextAlign.center,
                              style: T.small.copyWith(
                                fontSize: T.least,
                                height: 1.2,
                                fontWeight: FontWeight.w400,
                                color: c.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

const _doctors = [
  (
    'Pregnancy doctor',
    'Visits, scans, birth',
    'obgyn',
    ToneName.mother,
    Look(hair: Hair.bun, coat: true),
  ),
  (
    'Women’s doctor',
    'Periods, planning, health',
    'women',
    ToneName.cycle,
    Look(hair: Hair.bob, coat: true, glasses: true),
  ),
  (
    'Child doctor',
    'Fever, vaccines, growth',
    'paediatrician',
    ToneName.child,
    Look(hair: Hair.short, coat: true),
  ),
];

class _Doctor extends StatelessWidget {
  const _Doctor(this.label, this.sub, this.need, this.tone, this.look);
  final String label, sub, need;
  final ToneName tone;
  final Look look;
  @override
  Widget build(BuildContext context) {
    final c = context.c, deep = c.tone(tone).deep;
    return Semantics(
      button: true,
      child: Material(
        color: c.tone(tone).bold,
        borderRadius: BorderRadius.circular(R.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/f/find?need=$need'),
          child: context.isWide
              ? SizedBox(
                  height: 176,
                  child: Stack(
                    children: [
                      Positioned(
                        right: 12,
                        bottom: 0,
                        child: Person(look, width: 124, tone: tone),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 120, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(label, style: T.head.copyWith(color: deep)),
                            gap(4),
                            Text(sub, style: T.small.copyWith(color: c.ink)),
                            const Spacer(),
                            Row(
                              children: [
                                Text(
                                  'See doctors',
                                  style: T.label.copyWith(color: deep),
                                ),
                                gap(4),
                                Icon(Ph.arrowRight, size: 16, color: deep),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 16, 8, 12),
                      child: Column(
                        children: [
                          Text(
                            label,
                            textAlign: TextAlign.center,
                            style: T.strong.copyWith(
                              fontSize: 14,
                              height: 1.15,
                              color: deep,
                            ),
                          ),
                          gap(4),
                          Text(
                            sub,
                            textAlign: TextAlign.center,
                            style: T.small.copyWith(
                              fontSize: T.least,
                              height: 1.2,
                              color: c.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Person(look, width: 96, tone: tone),
                  ],
                ),
        ),
      ),
    );
  }
}

class FindPage extends StatefulWidget {
  const FindPage({super.key, this.need, this.text = '', this.plan, this.about});
  final String? need, plan, about;
  final String text;
  @override
  State<FindPage> createState() => _FindPageState();
}

class _FindPageState extends State<FindPage> {
  late final q = TextEditingController(text: widget.text);
  late String? need = widget.need;
  late String? city = context.act.family.city, state = context.act.family.state;
  Mode? mode;
  String sort = 'soonest';
  bool saved = false;
  late String? about = widget.about;

  @override
  void dispose() {
    q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final list = s.search(
      text: q.text,
      need: need,
      city: city,
      state: state,
      mode: mode,
      sort: sort,
      savedOnly: saved,
    );
    final childcare = need == 'childcare' || mindsKind(need);
    // Two beside each other once there is room for both.
    final two = MediaQuery.sizeOf(context).width >= 1180;
    final plan = widget.plan == null
        ? null
        : s.planFor(s.member).where((i) => i.id == widget.plan).firstOrNull;
    return Screen(
      home: '/f/care',
      width: two ? deskWidth : 720,
      tone: need == null ? ToneName.care : needOf(need!).tone,
      doodles: const [Dood.heart, Dood.star, Dood.spark],
      title: need == null ? 'Find care' : needOf(need!).say,
      lead: plan == null
          ? (need == null ? null : needOf(need!).plain)
          : 'For ${s.member.name}: ${plan.title.toLowerCase()}. ${window(plan, s.now)}.',
      children: [
        if (childcare) ...[
          PickRow([
            for (final (id, label) in const [
              ('childcare', 'Anyone'),
              ('nanny', 'Nanny'),
              ('manny', 'Manny'),
            ])
              Pick(label, need == id, () => setState(() => need = id)),
          ]),
          gap(16),
        ],
        if (reasons[childcare ? 'childcare' : need] case final list?
            when plan == null) ...[
          Pad(
            bottom: 8,
            child: Text(
              'What is it about?',
              style: T.strong.copyWith(color: c.ink),
            ),
          ),
          PickRow([
            for (final x in list)
              Pick(
                x,
                about == x,
                () => setState(() => about = about == x ? null : x),
              ),
          ]),
          gap(16),
        ],
        Pad(
          bottom: 12,
          child: Input(
            q,
            label: 'Search',
            hint: 'Name, service, area or language',
            onChanged: (_) => setState(() {}),
            focus: widget.need == null,
          ),
        ),
        PickRow([
          Pick(_where, state != null, () => _city(context), icon: Ph.mapPin),
          if (!childcare)
            for (final m in Mode.values)
              Pick(
                m.label,
                mode == m,
                () => setState(() => mode = mode == m ? null : m),
              ),
          Pick(
            'Saved',
            saved,
            () => setState(() => saved = !saved),
            icon: Ph.heart,
          ),
        ]),
        Padding(
          padding: const EdgeInsets.fromLTRB(gutter, 8, 12, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  count(list.length, 'result'),
                  style: T.small.copyWith(color: c.soft),
                ),
              ),
              Quiet(
                'Sort: ${_sorts[sort]!.toLowerCase()}',
                () => _order(context),
              ),
            ],
          ),
        ),
        if (list.isEmpty)
          Blank(
            'No one matches yet',
            state == null
                ? 'Try a different word or remove a filter.'
                : 'Bridgr is still growing in ${city ?? state}. Look across India, or try a video call.',
            action: 'Clear filters',
            onAction: () => setState(() {
              city = state = null;
              mode = null;
              saved = false;
              q.clear();
            }),
          )
        else
          for (var i = 0; i < list.length; i += two ? 2 : 1)
            if (two)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _row(list[i], EdgeInsets.zero)),
                    gap(8),
                    Expanded(
                      child: i + 1 < list.length
                          ? _row(list[i + 1], EdgeInsets.zero)
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              )
            else
              _row(list[i]),
        gap(12),
        if (childcare) const FirstDay(),
        if (need == 'scan')
          const Note(
            'Finding out or telling the sex of a baby before birth is a crime in India. No centre on Bridgr offers it.',
            icon: Ph.scales,
          ),
      ],
    );
  }

  static const _sorts = {
    'soonest': 'Soonest',
    'price': 'Lowest price',
    'rating': 'Best rated',
  };

  void _order(BuildContext context) => sheet(
    context,
    title: 'Who comes first?',
    body: (ctx, _) => Column(
      children: [
        for (final e in _sorts.entries)
          Item(
            title: e.value,
            trail: sort == e.key ? Icon(Ph.check, color: ctx.c.action) : null,
            onTap: () {
              setState(() => sort = e.key);
              Navigator.pop(ctx);
            },
          ),
      ],
    ),
  );

  Widget _row(Provider p, [EdgeInsets? margin]) => ProviderRow(
    p,
    plan: widget.plan,
    about: about,
    need: need,
    margin: margin ?? const EdgeInsets.symmetric(horizontal: 12),
    away: city == null
        ? !Store.inPlace(p, city, state)
        : Store.farness(p, city, state) > 1,
  );

  String get _where =>
      city ?? (state == null || state == '' ? 'All of India' : 'All of $state');

  void _city(BuildContext context) {
    final f = context.act.family;
    sheet(
      context,
      title: 'Where should we look?',
      body: (ctx, _) => Column(
        children: [
          for (final (c, st) in <(String?, String?)>{
            if (city != null) (city, state),
            if (f.city != '') (f.city, f.state),
            if (nearestCity(f.city, f.state) case final Place x)
              (x.city, x.state),
            if (state case final String x when x != '') (null, x),
            if (f.state != '') (null, f.state),
            (null, null),
          })
            Item(
              title: c ?? (st == null ? 'All of India' : 'All of $st'),
              sub: c != null && c == nearestCity(f.city, f.state)?.city
                  ? 'The big city nearest to you'
                  : null,
              trail: city == c && state == st
                  ? Icon(Ph.check, color: ctx.c.action)
                  : null,
              onTap: () {
                setState(() => (city = c, state = st));
                Navigator.pop(ctx);
              },
            ),
          Item(
            title: 'Another city or town',
            go: true,
            onTap: () async {
              Navigator.pop(ctx);
              final p = await pickCity(context);
              if (p != null && mounted) {
                setState(() => (city = p.city, state = p.state));
              }
            },
          ),
        ],
      ),
    );
  }
}

class ProviderPage extends StatelessWidget {
  const ProviderPage(this.id, {super.key, this.plan, this.about, this.need});
  final String id;
  final String? plan, about, need;

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final p = s.provider(id);
    if (p == null || !p.isLive) return const Missing(home: '/f/care');
    final n = needOf(p.specialty),
        r = s.rating(id),
        revs = s.reviewsOf(id).toList();
    final next = p.kind == ProviderKind.clinic ? null : s.nextSlot(p);
    final saved = s.family.saved.contains(id);
    final team = s.providers
        .where((x) => x.clinicId == id && x.isLive)
        .toList();
    final shut = cannotBook(s, p);
    String book([String? service]) => linkTo('/f/book/$id', {
      'service': service,
      'plan': plan,
      'about': about,
      'need': need,
    });
    return Screen(
      home: '/f/care',
      tone: n.tone,
      title: p.name,
      lead: [
        roleOf(p),
        if (p.qualification.isNotEmpty) p.qualification,
      ].join('\n'),
      art: Builder(
        builder: (context) {
          final c = context.c;
          return ProviderFace.look(p) != null
              ? Person(ProviderFace.look(p)!, width: 138)
              : Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Container(
                    width: 104,
                    height: 104,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.surface,
                      shape: BoxShape.circle,
                    ),
                    child: p.kind == ProviderKind.person
                        ? Text(
                            ArchPortrait.initials(p.name),
                            textScaler: TextScaler.noScaling,
                            style: T.display.copyWith(color: c.ink),
                          )
                        : Icon(n.icon, size: 52, color: c.ink),
                  ),
                );
        },
      ),
      top: Padding(
        padding: const EdgeInsets.fromLTRB(gutter, 0, 150, 20),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Tag(p.sample ? 'Sample listing' : 'Checked by Bridgr'),
        ),
      ),
      actions: [
        IconAct(
          round: true,
          saved ? PhFill.heart : Ph.heart,
          saved ? 'Remove from saved' : 'Save',
          () => context.act.change(
            () => saved ? s.family.saved.remove(id) : s.family.saved.add(id),
          ),
        ),
        IconAct(
          Ph.warning,
          'Report or block',
          () => apartSheet(context, s.familyId, id),
          round: true,
        ),
      ],
      bottom: p.services.isEmpty
          ? null
          : Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Next free', style: T.small.copyWith(color: c.soft)),
                      Text(
                        next == null ? 'Fully booked' : When.both(next, s.now),
                        style: T.strong.copyWith(color: c.ink),
                      ),
                    ],
                  ),
                ),
                gap(12),
                Btn(
                  tr('Book'),
                  next == null || shut != null
                      ? null
                      : () => context.push(book()),
                  wide: false,
                ),
              ],
            ),
      children: [
        if (shut != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Note(shut, icon: Ph.info),
          ),
        Figures([
          if (r != null)
            Figure(
              r.toStringAsFixed(1),
              'from ${count(revs.length, 'review')}',
            ),
          if (p.years > 0)
            Figure('${p.years}', p.years == 1 ? 'year' : 'years'),
          // An account knows only its own visits, not everyone's.
          if (s.earned(id).isNotEmpty)
            Figure(
              '${s.earned(id).length}',
              s.live ? 'visits with you' : 'visits here',
            ),
        ]),
        gap(8),
        Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(p.about, style: T.body.copyWith(color: c.ink)),
              gap(8),
              FactRow(
                Ph.mapPin,
                [
                  p.place,
                  p.area,
                  p.city,
                ].where((x) => x.isNotEmpty).toSet().join(', '),
              ),
              FactRow(Ph.translate, p.languages.join(', ')),
              FactRow(
                Ph.sealCheck,
                p.sample
                    ? 'Registration: sample only'
                    : minds(p)
                    ? 'Certificate ${p.registration}'
                    : 'Registration ${p.registration}',
              ),
            ],
          ),
        ),
        if (minds(p)) ...[
          Section(
            'What Bridgr checked',
            children: [
              Tile(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (p.sample)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'This is a made-up person. For a real one, the team sees all of these first.',
                          style: T.small.copyWith(color: c.soft),
                        ),
                      ),
                    for (final (_, x) in childcarePapers)
                      FactRow(Ph.sealCheck, x),
                    if (p.checkedOn != null)
                      FactRow(
                        Ph.calendarCheck,
                        'Seen by the team on ${When.full(p.checkedOn!)}',
                      ),
                  ],
                ),
              ),
            ],
          ),
          gap(8),
          const FirstDay(),
        ],
        if (team.isNotEmpty)
          Section(
            'Who works here',
            children: [
              for (final x in team)
                ProviderRow(x, plan: plan, about: about, need: need),
            ],
          ),
        if (p.services.isNotEmpty)
          Section(
            p.kind == ProviderKind.lab ? 'Tests' : 'What you can book',
            children: [
              Rows([
                for (final x in p.services)
                  Item(
                    title: x.name,
                    sub:
                        '${x.mode.label}, ${lasts(x.minutes)}${x.note.isEmpty ? '' : '. ${x.note}'}',
                    trail: Text(
                      money(x.price),
                      style: T.strong.copyWith(color: c.ink),
                    ),
                    go: shut == null,
                    onTap: shut == null ? () => context.push(book(x.id)) : null,
                  ),
              ]),
            ],
          ),
        gap(16),
        Pad(
          child: Row(
            children: [
              Expanded(
                child: Btn(
                  'Message',
                  () => context.push('/f/chat/$id'),
                  icon: Ph.chatCircle,
                  second: true,
                ),
              ),
              if (!minds(p)) ...[
                gap(8),
                Expanded(
                  child: Btn(
                    s.canSee(id, s.member.id) ? 'Sharing on' : 'Share records',
                    () => shareSheet(context, p),
                    icon: Ph.folderOpen,
                    second: true,
                  ),
                ),
              ],
            ],
          ),
        ),
        Section(
          'What parents say',
          children: [
            if (revs.isEmpty)
              Pad(
                child: Text(
                  'No reviews yet. Only families who completed a visit can write one.',
                  style: T.body.copyWith(color: c.soft),
                ),
              )
            else
              Rows([
                for (final x in revs.take(6))
                  ReviewRow(
                    x,
                    onReport: () => reportSheet(
                      context,
                      about: 'v:${x.id}',
                      name: 'Review of ${p.name}',
                      title: 'Report this review',
                    ),
                  ),
              ]),
          ],
        ),
      ],
    );
  }
}

class ReviewRow extends StatelessWidget {
  const ReviewRow(this.r, {super.key, this.trail, this.onReport});
  final VoidCallback? onReport;
  final Review r;
  final Widget? trail;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pad(
      top: 16,
      bottom: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Stars(r.stars.toDouble()),
                    Text(
                      '${r.author}, ${When.date(r.at)}',
                      style: T.small.copyWith(color: c.soft),
                    ),
                  ],
                ),
              ),
              if (onReport != null)
                IconButton(
                  onPressed: onReport,
                  tooltip: 'Report this review',
                  icon: Icon(Ph.warning, size: 17, color: c.faint),
                ),
            ],
          ),
          if (r.text.isNotEmpty) ...[
            gap(4),
            Text(r.text, style: T.body.copyWith(color: c.ink)),
          ],
          if (r.reply.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.only(left: 12),
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: c.plain.mark, width: 3)),
              ),
              child: Text(
                'Reply: ${r.reply}',
                style: T.small.copyWith(color: c.soft),
              ),
            ),
          ?trail,
        ],
      ),
    );
  }
}

Future<void> shareSheet(BuildContext context, Provider p) {
  final s = context.act;
  return sheet(
    context,
    title: 'Share records with ${p.name}',
    body: (ctx, set) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'They will see the summary, records, growth and vaccines of the person you choose. You can stop at any time.',
            style: T.body.copyWith(color: ctx.c.soft),
          ),
          gap(12),
          for (final m in s.family.members)
            Builder(
              builder: (_) {
                final g = s.grants
                    .where(
                      (g) =>
                          g.providerId == p.id &&
                          g.memberId == m.id &&
                          !g.until.isBefore(day(s.now)),
                    )
                    .firstOrNull;
                return SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: g != null,
                  onChanged: (v) =>
                      set(() => v ? s.share(m.id, p.id, 30) : s.unshare(g!)),
                  title: Text(
                    m.name,
                    style: T.strong.copyWith(color: ctx.c.ink),
                  ),
                  subtitle: Text(
                    g == null ? 'Not shared' : 'Until ${When.full(g.until)}',
                    style: T.small.copyWith(color: ctx.c.soft),
                  ),
                );
              },
            ),
        ],
      );
    },
  );
}

/// Used by tests and by the booking page.
bool homeVisit(Provider p, Iterable<Service> chosen) =>
    chosen.any((x) => x.mode == Mode.home);

extension StoreCare on Store {
  List<Booking> get myBookings =>
      bookings.where((b) => b.familyId == familyId).toList()
        ..sort((a, b) => b.start.compareTo(a.start));
}

/// Checked papers are a start. The family’s own eyes come next.
class FirstDay extends StatelessWidget {
  const FirstDay({super.key});
  @override
  Widget build(BuildContext context) => const Note(
    'Start with a trial visit and stay at home for it. See the original papers yourself. Tell them about allergies, naps and who may collect your child, and leave your number by the door. No medicine unless you have written down the name, amount and time.',
    icon: Ph.listChecks,
  );
}
