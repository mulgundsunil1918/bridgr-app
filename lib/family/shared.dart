import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/content.dart';
import '../domain/lessons.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import '../domain/vaccines.dart';
import 'also.dart';
import 'faces.dart';
import 'learn.dart';

export 'faces.dart';

IconData planIcon(PlanKind k) => switch (k) {
  PlanKind.visit => Ph.stethoscope,
  PlanKind.scan => Ph.waveform,
  PlanKind.test => Ph.testTube,
  PlanKind.vaccine => Ph.syringe,
  PlanKind.check => Ph.clipboardText,
  PlanKind.prepare => Ph.suitcaseSimple,
};

IconData recordIcon(RecordType t) => switch (t) {
  RecordType.scan => Ph.waveform,
  RecordType.lab => Ph.testTube,
  RecordType.prescription => Ph.pill,
  RecordType.visit => Ph.stethoscope,
  RecordType.vaccine => Ph.syringe,
  RecordType.other => Ph.fileText,
  RecordType.hospital => Ph.hospital,
};

(String, ToneName) bookingTag(BookingStatus s) => switch (s) {
  BookingStatus.requested => ('Waiting for reply', ToneName.plain),
  BookingStatus.confirmed => ('Confirmed', ToneName.care),
  BookingStatus.started => ('In progress', ToneName.care),
  BookingStatus.completed => ('Completed', ToneName.plain),
  BookingStatus.cancelled => ('Cancelled', ToneName.plain),
  BookingStatus.declined => ('Not available', ToneName.plain),
  BookingStatus.missed => ('Missed', ToneName.plain),
};

(String, ToneName) orderTag(OrderStatus s) => switch (s) {
  OrderStatus.placed => ('Placed', ToneName.plain),
  OrderStatus.packed => ('Packed', ToneName.plain),
  OrderStatus.shipped => ('On the way', ToneName.plain),
  OrderStatus.delivered => ('Delivered', ToneName.plain),
  OrderStatus.cancelled => ('Cancelled', ToneName.plain),
};

String window(PlanItem i, DateTime now) {
  final n = daysBetween(now, i.to);
  if (i.doneOn != null) return 'Done on ${When.full(i.doneOn!)}';
  if (i.skippedOn != null) return 'Skipped. It can still be done.';
  if (daysBetween(i.from, i.to) == 0) return When.near(i.from, now);
  final w = '${When.date(i.from)} to ${When.nearIn(i.to, now)}';
  return switch (i.stateAt(now)) {
    PlanState.overdue =>
      i.kind == PlanKind.vaccine
          ? 'Was due by ${When.full(i.to)}. It can still be given.'
          : 'Was due by ${When.nearIn(i.to, now)}',
    PlanState.now =>
      n == 0 ? 'Last day today' : 'Best before ${When.nearIn(i.to, now)}',
    _ => w,
  };
}

/// Everything about one step in the plan, and the two things to do with it.
Future<void> openPlanItem(BuildContext context, Member m, PlanItem i) {
  final also = <String>{};
  return _planSheet(context, m, i, also);
}

/// The others of the same birth for whom this step is still open.
List<Member> _openToo(Store s, Member m, PlanItem i) => [
  for (final x in s.bornWith(m))
    if (s.planFor(x).any((p) => p.id == i.id && p.isOpen)) x,
];

Future<void> _planSheet(
  BuildContext context,
  Member m,
  PlanItem i,
  Set<String> also,
) => sheet(
  context,
  title: i.title,
  body: (ctx, set) {
    final s = ctx.act, c = ctx.c;
    final state = i.stateAt(s.now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(i.why, style: T.body.copyWith(color: c.ink)),
        gap(16),
        _Fact(Ph.calendarBlank, window(i, s.now)),
        _Fact(Ph.user, 'For ${m.name}'),
        _Fact(Ph.bookOpen, 'Based on: ${i.source}'),
        if (i.kind == PlanKind.vaccine && state == PlanState.overdue)
          _Fact(
            Ph.info,
            'Your paediatrician will plan the catch-up. Nothing has to start again from the beginning.',
          ),
        if (vaccinesIn(i, government: s.family.governmentSchedule)
            case final inside when inside.isNotEmpty) ...[
          Text(
            'What is in it? Tap to read about each',
            style: T.small.copyWith(color: c.soft),
          ),
          gap(8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final v in inside)
                Pick(v.name, false, () {
                  Navigator.pop(ctx);
                  context.push('/f/vaccine/${v.id}');
                }),
            ],
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Quiet('See brands and prices', () {
              Navigator.pop(ctx);
              context.push('/f/prices?m=${m.id}');
            }),
          ),
          gap(8),
        ],
        if (i.id == 'c.6m' || i.id.endsWith('.food')) ...[
          Btn('Open the meal planner', () {
            Navigator.pop(ctx);
            context.push('/f/meals/${m.id}');
          }, icon: Ph.bowlFood),
          gap(8),
        ],
        if (lesson(lessonForPlan(i) ?? '') case final l?)
          Align(
            alignment: Alignment.centerLeft,
            child: Quiet('Read: ${l.title}', () {
              Navigator.pop(ctx);
              context.push('/f/learn/${l.id}');
            }),
          ),
        gap(16),
        if (state != PlanState.done && i.need != null) ...[
          Btn(tr('Book'), () {
            Navigator.pop(ctx);
            context.push('/f/find?need=${i.need}&plan=${i.id}');
          }),
          gap(8),
        ],
        if (state == PlanState.skipped) ...[
          Btn('Put it back in the plan', () {
            s.setSkipped(m, i.id, false);
            Navigator.pop(ctx);
          }, second: true),
          gap(8),
        ],
        if (state != PlanState.done && state != PlanState.skipped)
          AlsoFor(_openToo(s, m, i), also, () => set(() {})),
        if (state == PlanState.done)
          Btn('Undo', () {
            s.setDone(m, i.id, null);
            Navigator.pop(ctx);
          }, second: true)
        else
          Btn(tr('Mark as done'), () async {
            final born = m.dob ?? addDays(s.now, -300);
            final first = born.isAfter(day(s.now)) ? day(s.now) : born;
            final d = await showDatePicker(
              context: ctx,
              helpText: 'When was it done?',
              initialDate: day(s.now),
              firstDate: first,
              lastDate: day(s.now),
            );
            if (d == null || !ctx.mounted) return;
            final who = [
              m,
              ..._openToo(s, m, i).where((x) => also.contains(x.id)),
            ];
            for (final x in who) {
              // A twin may be a day younger than the date picked.
              final own = x.dob != null && d.isBefore(x.dob!) ? x.dob! : d;
              s.setDone(x, i.id, own);
            }
            Navigator.pop(ctx);
            say(
              context,
              who.length > 1
                  ? '${i.title}: done for ${who.map((x) => x.name).join(' and ')}'
                  : '${i.title}: done',
              undo: 'Undo',
              onUndo: () {
                for (final x in who) {
                  s.setDone(x, i.id, null);
                }
              },
            );
          }, second: true),
        if (state != PlanState.done && state != PlanState.skipped)
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Quiet('Skip this', () {
                Navigator.pop(ctx);
                skipPlanItem(context, m, i);
              }),
            ),
          ),
      ],
    );
  },
);

/// Leaving a step out is the family's choice, made after reading the risk.
Future<void> skipPlanItem(BuildContext context, Member m, PlanItem i) {
  var sure = false;
  final also = <String>{};
  return sheet(
    context,
    title: 'Skip ${i.title.toLowerCase()}?',
    body: (ctx, set) {
      final c = ctx.c, s = ctx.act;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Note(CarePlan.risk(i), tone: ToneName.alert, icon: Ph.warning),
          gap(12),
          Text(
            'Talk to your doctor first if you can. If it was already done somewhere else, go back and tap Mark as done.',
            style: T.body.copyWith(color: c.ink),
          ),
          gap(8),
          CheckboxListTile(
            value: sure,
            onChanged: (v) => set(() => sure = v!),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            activeColor: c.action,
            checkColor: c.onAction,
            title: Text(
              'I understand the risk',
              style: T.strong.copyWith(color: c.ink),
            ),
          ),
          gap(8),
          AlsoFor(_openToo(s, m, i), also, () => set(() {})),
          Btn(
            'Skip this',
            !sure
                ? null
                : () {
                    final who = [
                      m,
                      ..._openToo(s, m, i).where((x) => also.contains(x.id)),
                    ];
                    for (final x in who) {
                      s.setSkipped(x, i.id, true);
                    }
                    Navigator.pop(ctx);
                    say(
                      context,
                      '${i.title}: skipped',
                      undo: 'Undo',
                      onUndo: () {
                        for (final x in who) {
                          s.setSkipped(x, i.id, false);
                        }
                      },
                    );
                  },
          ),
          gap(8),
          Btn('Go back', () {
            Navigator.pop(ctx);
            openPlanItem(context, m, i);
          }, second: true),
        ],
      );
    },
  );
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.text);
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => FactRow(icon, text);
}

class FactRow extends StatelessWidget {
  const FactRow(this.icon, this.text, {super.key});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: context.c.faint),
        gap(8),
        Expanded(
          child: Text(text, style: T.small.copyWith(color: context.c.soft)),
        ),
      ],
    ),
  );
}

class BookingRow extends StatelessWidget {
  const BookingRow(this.b, {super.key});
  final Booking b;
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final p = s.provider(b.providerId)!;
    final (label, tone) = bookingTag(b.status);
    final usual =
        b.status == BookingStatus.confirmed ||
        b.status == BookingStatus.completed;
    return Item(
      lead: DateBlock(
        b.start,
        tone: b.status.isOpen ? ToneName.care : ToneName.plain,
      ),
      title: b.what,
      sub: '${When.time(b.start)}, ${p.name}',
      note:
          'For ${s.family.member(b.memberId)?.name ?? ''}, ${b.visitNote.isEmpty ? b.mode.label.toLowerCase() : 'notes inside'}',
      // Only what is out of the ordinary is worth a word.
      trail: usual ? null : Tag(label, tone: tone),
      go: usual,
      onTap: () => context.push('/f/booking/${b.id}'),
    );
  }
}

class DateBlock extends StatelessWidget {
  const DateBlock(
    this.d, {
    super.key,
    this.tone = ToneName.care,
    this.year = true,
  });
  final DateTime d;

  /// Off where the list already stands under a heading with the year.
  final bool year;
  final ToneName tone;
  @override
  Widget build(BuildContext context) {
    final t = context.c.tone(tone);
    return Semantics(
      label: When.full(d),
      child: ExcludeSemantics(
        child: Container(
          width: 50,
          padding: const EdgeInsets.fromLTRB(2, 8, 2, 8),
          decoration: BoxDecoration(
            color: t.bold,
            borderRadius: BorderRadius.circular(R.md),
          ),
          child: Column(
            children: [
              Text(
                '${d.day}',
                textScaler: TextScaler.noScaling,
                style: T.head.copyWith(height: 1.05, color: context.c.ink),
              ),
              Text(
                When.date(d).split(' ').last,
                textScaler: TextScaler.noScaling,
                style: T.label.copyWith(
                  fontSize: T.least,
                  color: context.c.ink,
                ),
              ),
              // Far from today, a day and a month could be any year.
              if (year && daysBetween(context.act.now, d).abs() > 300)
                Text(
                  '${d.year}',
                  textScaler: TextScaler.noScaling,
                  style: T.label.copyWith(
                    fontSize: T.least,
                    color: context.c.ink,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One provider, one card, with the next free time where a thumb expects it.
class ProviderRow extends StatelessWidget {
  const ProviderRow(
    this.p, {
    super.key,
    this.plan,
    this.about,
    this.need,
    this.away = false,
    this.margin = const EdgeInsets.symmetric(horizontal: 12),
  });
  final Provider p;

  /// What the family is looking for, so the price is for that.
  final String? need;
  final EdgeInsets margin;

  final String? plan, about;

  /// Outside the place being searched, so listed for video only.
  final bool away;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final r = s.rating(p.id);
    final next = p.kind == ProviderKind.clinic ? null : s.nextSlot(p);
    final price = Store.priceFor(p, need);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Tile(
        pad: 16,
        margin: margin,
        onTap: () => context.push(
          linkTo('/f/provider/${p.id}', {
            'plan': plan,
            'about': about,
            'need': need,
          }),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProviderFace(p, size: 92),
            gap(16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          p.name,
                          style: T.strong.copyWith(color: c.ink),
                        ),
                      ),
                      if (r != null) ...[gap(8), StarTag(r)],
                    ],
                  ),
                  Text(
                    '${roleOf(p)}${p.years > 0 ? ', ${count(p.years, 'year').replaceAll(' ', '\u00a0')}${minds(p) ? ' of work' : ''}' : ''}',
                    style: T.small.copyWith(color: c.soft),
                  ),
                  Text(
                    away ? 'By video, from ${p.city}' : '${p.area}, ${p.city}',
                    style: T.small.copyWith(color: c.soft),
                  ),
                  gap(8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (next != null)
                        Tag(When.both(next, s.now), tone: ToneName.care),
                      if (price > 0)
                        Text(
                          'from ${money(price)}',
                          style: T.label.copyWith(color: c.ink),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StarTag extends StatelessWidget {
  const StarTag(this.value, {super.key});
  final double value;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: context.c.band,
      borderRadius: BorderRadius.circular(R.md),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(PhFill.star, size: 14, color: context.c.ink),
        gap(4),
        Text(
          value.toStringAsFixed(1),
          style: T.label.copyWith(color: context.c.ink),
        ),
      ],
    ),
  );
}

/// A path with only the parts that are set.
String linkTo(String path, Map<String, String?> q) {
  final x = {
    for (final e in q.entries)
      e.key: ?((e.value ?? '').isEmpty ? null : e.value),
  };
  return x.isEmpty ? path : Uri(path: path, queryParameters: x).toString();
}

class ProductTile extends StatelessWidget {
  const ProductTile(this.p, {super.key});
  final Product p;

  static ToneName tone(Product p) => switch (p.shelf) {
    Shelf.mother => ToneName.mother,
    Shelf.newborn => ToneName.child,
    Shelf.child => ToneName.child,
    Shelf.bundle => ToneName.plain,
  };

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, t = c.tone(tone(p));
    final q = s.inCart(p.id);
    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(R.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/f/product/${p.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 124,
              margin: const EdgeInsets.all(8),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: t.bold,
                borderRadius: BorderRadius.circular(R.md),
              ),
              child: ProductArt(p.icon, size: 100),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 12, 0),
              child: Text(
                p.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: T.small.copyWith(height: 1.25, color: c.ink),
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 4, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.stock > 0 ? money(p.price) : 'Out of stock',
                          style: T.strong.copyWith(
                            color: p.stock > 0 ? c.ink : c.soft,
                          ),
                        ),
                        if (q > 0)
                          Text(
                            '$q in cart',
                            style: T.small.copyWith(color: c.soft),
                          ),
                      ],
                    ),
                  ),
                  if (p.stock > 0)
                    IconAct(
                      Ph.plus,
                      'Add ${p.name} to the cart',
                      q >= p.stock
                          ? null
                          : () {
                              final a = context.act;
                              a.setQty(p.id, q + 1);
                              say(
                                context,
                                '${p.name} added',
                                undo: 'Undo',
                                onUndo: () => a.setQty(p.id, q),
                              );
                            },
                    )
                  else
                    gap(48),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A product, small, on the colour of its shelf.
class ProductDot extends StatelessWidget {
  const ProductDot(this.p, {super.key, this.size = 54});
  final Product? p;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: context.c
          .tone(p == null ? ToneName.plain : ProductTile.tone(p!))
          .bold,
      borderRadius: BorderRadius.circular(R.md),
    ),
    child: ProductArt(p?.icon ?? 'gift', size: size * .8),
  );
}

class ProductGrid extends StatelessWidget {
  const ProductGrid(this.items, {super.key});
  final List<Product> items;
  @override
  Widget build(BuildContext context) =>
      Even([for (final p in items) ProductTile(p)]);
}

/// Choose who this is about. Faces, not a menu, because there are few.
class WhoRow extends StatelessWidget {
  const WhoRow({super.key, this.only, this.add = false});
  final bool Function(Member)? only;

  /// Ends with a way to add someone.
  final bool add;
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c;
    final list = s.family.inOrder.where(only ?? (_) => true).toList();
    // The desktop menu already shows everyone.
    if ((list.length < 2 && !add) || InFrame.of(context)) {
      return const SizedBox.shrink();
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        children: [
          for (final m in list)
            Builder(
              builder: (_) {
                final on = s.member.id == m.id;
                return Semantics(
                  button: true,
                  selected: on,
                  label: m.name,
                  excludeSemantics: true,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Material(
                      color: on ? c.action : c.surface,
                      shape: R.shape,
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => context.act.change(
                          () => context.act.memberId = m.id,
                        ),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(4, 4, on ? 16 : 12, 4),
                          child: Row(
                            children: [
                              ClipOval(
                                child: Container(
                                  width: 38,
                                  height: 38,
                                  color: c.tone(toneOf(m, s.now)).bold,
                                  child: MemberDot(
                                    m,
                                    s.now,
                                    size: 38,
                                    twins: s.bornWith(m),
                                  ),
                                ),
                              ),
                              gap(8),
                              Text(
                                m.name,
                                style: T.strong.copyWith(
                                  color: on ? c.onAction : c.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          if (add)
            IconAct(
              Ph.plus,
              'Add someone',
              () => context.push('/f/add'),
              round: true,
            ),
        ],
      ),
    );
  }
}

class Missing extends StatelessWidget {
  const Missing({super.key, this.home = '/'});
  final String home;
  @override
  Widget build(BuildContext context) => Screen(
    home: home,
    children: const [Blank('Not found', 'This may have been removed.')],
  );
}

List<PlanItem> openPlan(Store s, Member m) =>
    s.planFor(m).where((i) => i.isOpen).toList();

/// The colour of what a lesson is about.
ToneName stageHue(String stage) => switch (stage) {
  'women' || 'fertility' => ToneName.cycle,
  'pregnancy' || 'birth' => ToneName.mother,
  _ => ToneName.child,
};

/// Says something was saved, with a way to take it back.
void kept(
  BuildContext context,
  Store s,
  VoidCallback back, [
  String text = 'Saved',
]) => say(context, text, undo: 'Undo', onUndo: () => s.change(back));
