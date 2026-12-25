import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/place.dart';
import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/content.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import 'guard.dart';
import 'shared.dart';

/// Starts from who a parent would like to see, in the words they would use.
class CarePage extends StatelessWidget {
  const CarePage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final m = s.member;
    final booked = {
      for (final b in s.bookings)
        if (b.memberId == m.id && b.status.isOpen) b.planItem,
    };
    final open = s.bookings
        .where((b) => b.familyId == s.familyId && b.status.isOpen)
        .length;
    final due = CarePlan.due(
      s.planFor(m),
      s.now,
    ).where((i) => i.need != null && !booked.contains(i.id)).firstOrNull;
    final team = {
      for (final b in s.bookings)
        if (b.familyId == s.familyId && b.status == BookingStatus.completed)
          b.providerId,
      ...s.family.saved,
    }.map(s.provider).nonNulls.where((p) => p.isLive).toList();
    final soon = s
        .search(city: s.family.city, state: s.family.state)
        .where((p) => p.kind == ProviderKind.person && s.nextSlot(p) != null)
        .take(8)
        .toList();
    return Screen(
      back: false,
      width: 960,
      tone: ToneName.care,
      title: 'Who would you like to see?',
      doodles: const [Dood.heart],
      top: Builder(
        builder: (context) {
          final c = context.c;
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Material(
              color: c.surface,
              shape: const StadiumBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => context.push('/f/find'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 15,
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
          );
        },
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: LayoutBuilder(
            builder: (_, box) {
              final k = MediaQuery.textScalerOf(context).scale(16) / 16;
              final doctors = [
                for (final (label, sub, need, tone, look) in _doctors)
                  _Doctor(label, sub, need, tone, look),
              ];
              if (k > 1.35) {
                return Column(
                  children: [
                    for (final d in doctors)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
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
                      if (i > 0) gap(9),
                      Expanded(child: d),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
        if (due != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Tile(
              onTap: () => openPlanItem(context, m, due),
              pad: 14,
              child: Row(
                children: [
                  Glyph(planIcon(due.kind), tone: stageTone(due.stage)),
                  gap(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(due.title, style: T.strong.copyWith(color: c.ink)),
                        Text(
                          'Due for ${m.name}',
                          style: T.small.copyWith(color: c.soft),
                        ),
                      ],
                    ),
                  ),
                  gap(8),
                  Btn(
                    tr('Book'),
                    () =>
                        context.push('/f/find?need=${due.need}&plan=${due.id}'),
                    small: true,
                  ),
                ],
              ),
            ),
          ),
        gap(10),
        Tile(
          onTap: () => context.push('/f/find?need=childcare'),
          child: Row(
            children: [
              const Glyph(Ph.smiley, tone: ToneName.child, size: 44),
              gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Book a nanny or manny',
                      style: T.strong.copyWith(color: c.ink),
                    ),
                    Text(
                      'Identity, police and training papers checked',
                      style: T.small.copyWith(color: c.soft),
                    ),
                  ],
                ),
              ),
              Icon(Ph.caretRight, size: 18, color: c.faint),
            ],
          ),
        ),
        gap(12),
        Rows([
          Item(
            lead: const Glyph(Ph.calendarCheck, tone: ToneName.care),
            title: tr('Bookings'),
            sub: open == 0
                ? 'Nothing booked'
                : count(open, 'visit coming up', 'visits coming up'),
            go: true,
            onTap: () => context.push('/f/bookings'),
          ),
          Item(
            lead: const Glyph(Ph.chatCircle, tone: ToneName.care),
            title: tr('Messages'),
            sub: s.unread == 0 ? 'Talk to your care team' : '${s.unread} new',
            go: true,
            onTap: () => context.push('/f/messages'),
          ),
          Item(
            lead: const Glyph(Ph.bag, tone: ToneName.plain),
            title: tr('Shop'),
            sub: 'Only what each stage needs',
            go: true,
            onTap: () => context.push('/f/shop'),
          ),
        ], indent: 78),
        Section(
          'Help, tests and more',
          top: 20,
          children: [
            Tile(
              pad: 10,
              child: LayoutBuilder(
                builder: (_, box) {
                  final k = MediaQuery.textScalerOf(context).scale(16) / 16;
                  final n = (box.maxWidth / (78 * k)).floor().clamp(2, 6);
                  final w = box.maxWidth / n;
                  return Wrap(
                    runSpacing: 6,
                    children: [
                      for (final x in needs)
                        if (!const {
                          'obgyn',
                          'paediatrician',
                          'shop',
                          'nanny',
                          'manny',
                        }.contains(x.id))
                          Bubble(
                            x.say,
                            x.icon,
                            x.tone,
                            () => context.push('/f/find?need=${x.id}'),
                            size: 56,
                            width: w,
                          ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
        if (soon.isNotEmpty)
          Section(
            'Free soonest',
            top: 20,
            children: [
              Deck([for (final p in soon) _Soon(p)], width: 158),
            ],
          ),
        if (team.isNotEmpty)
          Section(
            'Your care team',
            top: 20,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final p in team)
                      Semantics(
                        button: true,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => context.push('/f/provider/${p.id}'),
                          child: SizedBox(
                            width: 104,
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: Column(
                                children: [
                                  ProviderFace(p, size: 76),
                                  gap(6),
                                  Text(
                                    p.name,
                                    textAlign: TextAlign.center,
                                    style: T.small.copyWith(
                                      fontSize: 12,
                                      height: 1.2,
                                      fontWeight: FontWeight.w500,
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
    final c = context.c;
    return Semantics(
      button: true,
      child: Material(
        color: c.tone(tone).bold,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/f/find?need=$need'),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(9, 14, 9, 12),
                child: Column(
                  children: [
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: T.strong.copyWith(
                        fontSize: 14.5,
                        height: 1.15,
                        color: c.ink,
                      ),
                    ),
                    gap(4),
                    Text(
                      sub,
                      textAlign: TextAlign.center,
                      style: T.small.copyWith(
                        fontSize: 12,
                        height: 1.2,
                        color: c.ink,
                      ),
                    ),
                  ],
                ),
              ),
              Person(look, width: 96, ink: c.tone(tone).deep),
            ],
          ),
        ),
      ),
    );
  }
}

class _Soon extends StatelessWidget {
  const _Soon(this.p);
  final Provider p;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    return Tile(
      margin: EdgeInsets.zero,
      pad: 12,
      onTap: () => context.push('/f/provider/${p.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: ProviderFace(p, size: 96)),
          gap(10),
          Text(p.name, style: T.strong.copyWith(fontSize: 13.5, color: c.ink)),
          Text(roleOf(p), style: T.small.copyWith(fontSize: 12, color: c.soft)),
          const Spacer(),
          gap(8),
          Tag(When.both(s.nextSlot(p)!, s.now), tone: ToneName.care),
        ],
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
    final plan = widget.plan == null
        ? null
        : s.planFor(s.member).where((i) => i.id == widget.plan).firstOrNull;
    return Screen(
      home: '/f/care',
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
          padding: const EdgeInsets.fromLTRB(gutter, 10, 12, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  count(list.length, 'result'),
                  style: T.small.copyWith(color: c.soft),
                ),
              ),
              Quiet(
                switch (sort) {
                  'price' => 'Lowest price',
                  'rating' => 'Best rated',
                  _ => 'Soonest',
                },
                () => setState(
                  () => sort = switch (sort) {
                    'soonest' => 'price',
                    'price' => 'rating',
                    _ => 'soonest',
                  },
                ),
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
          for (final p in list)
            ProviderRow(
              p,
              plan: widget.plan,
              about: about,
              away: !Store.inPlace(p, city, state),
            ),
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
            if (state case final String x when x != '') (null, x),
            if (f.state != '') (null, f.state),
            (null, null),
          })
            Item(
              title: c ?? (st == null ? 'All of India' : 'All of $st'),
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
  const ProviderPage(this.id, {super.key, this.plan, this.about});
  final String id;
  final String? plan, about;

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
                  padding: const EdgeInsets.only(bottom: 18),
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
        gap(10),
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
                        padding: const EdgeInsets.only(bottom: 6),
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
          gap(10),
          const FirstDay(),
        ],
        if (team.isNotEmpty)
          Section(
            'Who works here',
            children: [
              for (final x in team) ProviderRow(x, plan: plan, about: about),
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
                gap(10),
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
      top: 14,
      bottom: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 10,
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
                  visualDensity: VisualDensity.compact,
                  icon: Icon(Ph.warning, size: 17, color: c.faint),
                ),
            ],
          ),
          if (r.text.isNotEmpty) ...[
            gap(5),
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
