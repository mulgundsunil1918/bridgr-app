import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/content.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import 'shared.dart';

/// Starts from the need, not from a directory of specialties.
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
    final due = CarePlan.due(
      s.planFor(m),
      s.now,
    ).where((i) => i.need != null && !booked.contains(i.id)).take(2).toList();
    final team = {
      for (final b in s.bookings)
        if (b.familyId == s.familyId && b.status == BookingStatus.completed)
          b.providerId,
      ...s.family.saved,
    }.map(s.provider).nonNulls.where((p) => p.isLive).toList();
    return Screen(
      back: false,
      width: 960,
      title: tr('Care'),
      children: [
        Pad(
          bottom: 20,
          child: Material(
            color: c.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: c.faint, width: 1.4),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => context.push('/f/find'),
              child: Padding(
                padding: const EdgeInsets.all(16),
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
        if (due.isNotEmpty) ...[
          Pad(
            child: Text(
              'Due for ${m.name}',
              style: T.label.copyWith(color: c.soft),
            ),
          ),
          Rows([
            for (final i in due)
              Item(
                lead: Glyph(planIcon(i.kind), tone: stageTone(i.stage)),
                title: i.title,
                sub: window(i, s.now),
                trail: Btn(
                  tr('Book'),
                  () => context.push('/f/find?need=${i.need}&plan=${i.id}'),
                  small: true,
                ),
                onTap: () => openPlanItem(context, m, i),
              ),
          ], indent: 78),
        ],
        for (final g in ['Doctors', 'Support', 'Tests & services'])
          Section(
            tr(g),
            top: 26,
            children: [
              Pad(
                child: LayoutBuilder(
                  builder: (_, box) {
                    final n = box.maxWidth > 760 ? 4 : 2;
                    final w = (box.maxWidth - 12 * (n - 1)) / n;
                    final list = needs.where((x) => x.group == g).toList();
                    return Column(
                      children: [
                        for (var i = 0; i < list.length; i += n)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (final (j, x)
                                      in list.skip(i).take(n).indexed) ...[
                                    if (j > 0) gap(12),
                                    SizedBox(width: w, child: _Need(x)),
                                  ],
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        if (team.isNotEmpty)
          Section(
            'Your care team',
            children: [
              Rows([for (final p in team) ProviderRow(p)], indent: 88),
            ],
          ),
        Section(
          'Clinics with a team',
          children: [
            Rows([
              for (final p in s.providers.where(
                (p) => p.kind == ProviderKind.clinic && p.isLive,
              ))
                ProviderRow(p),
            ], indent: 88),
          ],
        ),
      ],
    );
  }
}

class _Need extends StatelessWidget {
  const _Need(this.n);
  final Need n;
  @override
  Widget build(BuildContext context) {
    final c = context.c, t = c.tone(n.tone);
    return Material(
      color: t.tint,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/f/find?need=${n.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(n.icon, size: 28, color: t.deep),
              gap(12),
              Text(
                n.label,
                style: T.strong.copyWith(fontSize: 16, color: c.ink),
              ),
              gap(2),
              Text(n.plain, style: T.small.copyWith(color: c.soft)),
            ],
          ),
        ),
      ),
    );
  }
}

class FindPage extends StatefulWidget {
  const FindPage({super.key, this.need, this.text = '', this.plan});
  final String? need, plan;
  final String text;
  @override
  State<FindPage> createState() => _FindPageState();
}

class _FindPageState extends State<FindPage> {
  late final q = TextEditingController(text: widget.text);
  late String? need = widget.need;
  late String? city = context.act.family.city;
  Mode? mode;
  String sort = 'soonest';
  bool saved = false;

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
      mode: mode,
      sort: sort,
      savedOnly: saved,
    );
    final plan = widget.plan == null
        ? null
        : s.planFor(s.member).where((i) => i.id == widget.plan).firstOrNull;
    return Screen(
      home: '/f/care',
      title: need == null ? 'Find care' : needOf(need!).label,
      lead: plan == null
          ? null
          : 'For ${s.member.name}: ${plan.title.toLowerCase()}. ${window(plan, s.now)}.',
      children: [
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
          Pick(
            city ?? 'All cities',
            city != null,
            () => _city(context),
            icon: Ph.mapPin,
          ),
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
            city == null
                ? 'Try a different word or remove a filter.'
                : 'Bridgr is still growing in $city. Try all cities, or a video call.',
            action: 'Clear filters',
            onAction: () => setState(() {
              city = null;
              mode = null;
              saved = false;
              q.clear();
            }),
          )
        else
          Rows([
            for (final p in list) ProviderRow(p, plan: widget.plan, city: city),
          ], indent: 88),
        gap(12),
        if (need == 'scan')
          const Note(
            'Finding out or telling the sex of a baby before birth is a crime in India. No centre on Bridgr offers it.',
            icon: Ph.scales,
          ),
      ],
    );
  }

  void _city(BuildContext context) => sheet(
    context,
    title: 'City',
    body: (ctx, _) => Column(
      children: [
        for (final x in [null, ...cities])
          Item(
            title: x ?? 'All cities',
            trail: city == x ? Icon(Ph.check, color: ctx.c.action) : null,
            onTap: () {
              setState(() => city = x);
              Navigator.pop(ctx);
            },
          ),
      ],
    ),
  );
}

class ProviderPage extends StatelessWidget {
  const ProviderPage(this.id, {super.key, this.plan});
  final String id;
  final String? plan;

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
    final tail = plan == null ? '' : '&plan=$plan';
    return Screen(
      home: '/f/care',
      actions: [
        IconAct(
          saved ? PhFill.heart : Ph.heart,
          saved ? 'Remove from saved' : 'Save',
          () => context.act.change(
            () => saved ? s.family.saved.remove(id) : s.family.saved.add(id),
          ),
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
                  next == null ? null : () => context.push('/f/book/$id?$tail'),
                  wide: false,
                ),
              ],
            ),
      children: [
        Pad(
          bottom: 18,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ArchPortrait(
                name: p.name,
                tone: c.tone(n.tone),
                size: 108,
                icon: p.kind == ProviderKind.person ? null : n.icon,
              ),
              gap(18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        p.name,
                        style: T.title.copyWith(fontSize: 26, color: c.ink),
                      ),
                    ),
                    gap(3),
                    Text(n.label, style: T.body.copyWith(color: c.soft)),
                    Text(
                      p.qualification,
                      style: T.small.copyWith(color: c.soft),
                    ),
                    gap(8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (p.sample)
                          const Tag('Sample listing', tone: ToneName.amber)
                        else
                          const Tag('Checked by Bridgr', tone: ToneName.teal),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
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
        Pad(
          top: 10,
          child: Text(p.about, style: T.body.copyWith(color: c.ink)),
        ),
        Pad(
          top: 10,
          child: Column(
            children: [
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
                    : 'Registration ${p.registration}',
              ),
            ],
          ),
        ),
        if (team.isNotEmpty)
          Section(
            'Who works here',
            children: [
              Rows([
                for (final x in team) ProviderRow(x, plan: plan),
              ], indent: 88),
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
                        '${x.mode.label}, ${x.minutes >= 120 ? '${x.minutes ~/ 60} hours' : '${x.minutes} min'}${x.note.isEmpty ? '' : '. ${x.note}'}',
                    trail: Text(
                      money(x.price),
                      style: T.strong.copyWith(color: c.ink),
                    ),
                    go: true,
                    onTap: () =>
                        context.push('/f/book/$id?service=${x.id}$tail'),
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
              Rows([for (final x in revs.take(6)) ReviewRow(x)]),
          ],
        ),
      ],
    );
  }
}

class ReviewRow extends StatelessWidget {
  const ReviewRow(this.r, {super.key, this.trail});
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
          Wrap(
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
          if (r.text.isNotEmpty) ...[
            gap(5),
            Text(r.text, style: T.body.copyWith(color: c.ink)),
          ],
          if (r.reply.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.only(left: 12),
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: c.teal, width: 3)),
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
