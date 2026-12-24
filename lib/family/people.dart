import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/account.dart';
import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/cycle.dart';
import '../domain/models.dart';
import '../domain/pregnancy.dart';
import '../domain/store.dart';
import 'shared.dart';

class FamilyPage extends StatelessWidget {
  const FamilyPage({super.key});

  static String about(Member m, Store s) => m.isPregnant
      ? '${Pregnancy.weeksAt(m.edd!, s.now)} weeks pregnant'
      : (m.isChild && m.dob != null
            ? ageInWords(m.dob!, s.now)
            : (m.birthDate != null
                  ? 'Gave birth ${When.date(m.birthDate!)}'
                  : (cyclic(m, s.now) ? 'Following her cycle' : '')));

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, f = s.family;
    final orders = s.orders.where((o) => o.familyId == f.id).length;
    void to(String x) => context.push(x);
    return Screen(
      back: false,
      tone: ToneName.plain,
      title: tr('Family'),
      doodles: const [Dood.heart, Dood.star],
      top: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(gutter, 0, gutter, 24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final m in f.members)
              Padding(
                padding: const EdgeInsets.only(right: 14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => to('/f/member/${m.id}'),
                  child: SizedBox(
                    width: 112,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Arch(
                          color: c.surface,
                          width: 112,
                          height: 128,
                          flat: 22,
                          child: Person(lookOf(m, s.now), width: 102),
                        ),
                        gap(8),
                        Text(m.name, style: T.strong.copyWith(color: c.ink)),
                        Text(
                          about(m, s),
                          style: T.small.copyWith(height: 1.25, color: c.ink),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Semantics(
              button: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => to('/f/add'),
                child: SizedBox(
                  width: 112,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Arch(
                        color: c.surface.withValues(alpha: .45),
                        width: 112,
                        height: 128,
                        flat: 22,
                        child: Center(
                          child: Icon(Ph.plus, size: 34, color: c.ink),
                        ),
                      ),
                      gap(8),
                      Text(
                        'Add someone',
                        style: T.strong.copyWith(color: c.ink),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      children: [
        gap(12),
        Rows([
          Item(
            lead: const Glyph(Ph.bellRinging),
            title: tr('Reminders'),
            sub: 'Tablets, visits, vaccines and periods',
            go: true,
            onTap: () => to('/f/reminders'),
          ),
          Item(
            lead: const Glyph(Ph.usersThree),
            title: 'Helping hands',
            sub: 'Small jobs to share out',
            go: true,
            onTap: () => to('/f/helpers'),
          ),
          Item(
            lead: const Glyph(Ph.package),
            title: tr('Orders'),
            sub: orders == 0 ? 'Nothing ordered yet' : count(orders, 'order'),
            go: true,
            onTap: () => to('/f/orders'),
          ),
        ], indent: 78),
        if (s.live)
          const Adults()
        else
          Section(
            'People who help',
            action: 'Add',
            onAction: () => _invite(context),
            children: [
              if (f.caregivers.isEmpty)
                Pad(
                  child: Text(
                    'Add a partner or grandparent, so providers know who may call or book.',
                    style: T.body.copyWith(color: c.soft),
                  ),
                ),
              Rows([
                for (final g in f.caregivers)
                  Item(
                    lead: ArchPortrait(
                      name: g.name,
                      tone: c.tone(ToneName.plain),
                      size: 48,
                    ),
                    title: g.name,
                    sub:
                        '${g.relation}, ${g.canBook ? 'can book and cancel' : 'can view only'}',
                    trail: IconAct(Ph.trash, 'Remove ${g.name}', () {
                      s.change(() => f.caregivers.remove(g));
                      say(
                        context,
                        'Removed',
                        undo: 'Undo',
                        onUndo: () => s.change(() => f.caregivers.add(g)),
                      );
                    }),
                  ),
              ], indent: 76),
            ],
          ),
        gap(14),
        Rows([
          Item(
            lead: const Glyph(Ph.gear, tone: ToneName.plain),
            title: tr('Settings'),
            sub: 'Text size, colours, language, privacy',
            go: true,
            onTap: () => to('/f/settings'),
          ),
          Item(
            lead: const Glyph(Ph.question, tone: ToneName.plain),
            title: 'Ask Bridgr',
            sub: 'Questions about the app or a booking',
            go: true,
            onTap: () => to('/f/support'),
          ),
        ], indent: 78),
      ],
    );
  }

  void _invite(BuildContext context) {
    final n = TextEditingController(), p = TextEditingController();
    var rel = 'Partner', book = true;
    String? err;
    final s = context.act;
    sheet(
      context,
      title: 'Add someone who helps',
      body: (ctx, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Labelled('Name', Input(n, label: 'Name', error: err)),
          Labelled(
            'Relation',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in [
                  'Partner',
                  'Grandparent',
                  'Sister or brother',
                  'Other',
                ])
                  Pick(r, rel == r, () => set(() => rel = r)),
              ],
            ),
          ),
          Labelled(
            'Phone',
            Input(p, label: 'Phone', prefix: '+91 ', type: TextInputType.phone),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: book,
            onChanged: (v) => set(() => book = v),
            title: Text(
              'Can book and cancel visits',
              style: T.body.copyWith(color: ctx.c.ink),
            ),
          ),
          gap(10),
          Btn(tr('Save'), () {
            if (n.text.trim().isEmpty) {
              set(() => err = 'Enter a name');
              return;
            }
            s.change(
              () => s.family.caregivers.add(
                Caregiver(n.text.trim(), rel, p.text.trim(), book),
              ),
            );
            Navigator.pop(ctx);
          }),
        ],
      ),
    );
  }
}

class MemberPage extends StatefulWidget {
  const MemberPage(this.id, {super.key});
  final String id;
  @override
  State<MemberPage> createState() => _MemberPageState();
}

class _MemberPageState extends State<MemberPage> {
  /// Looked up each time, because news from another phone replaces it.
  Member? get m => context.act.family.member(widget.id);
  late final name = TextEditingController(text: m?.name),
      allergies = TextEditingController(text: m?.allergies),
      conditions = TextEditingController(text: m?.conditions);
  late DateTime? dob = m?.dob, edd = m?.edd;
  late Sex sex = m?.sex ?? Sex.unset;
  late String blood = m?.blood ?? '';

  @override
  void dispose() {
    name.dispose();
    allergies.dispose();
    conditions.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.act, m = this.m, today = day(s.now);
    if (m == null) return const Missing(home: '/f/family');
    return Screen(
      home: '/f/family',
      width: 560,
      tone: toneOf(m, s.now),
      art: Person(lookOf(m, s.now), width: 118),
      title: '${m.name}’s details',
      bottom: Btn(
        tr('Save'),
        name.text.trim().isEmpty
            ? null
            : () {
                s.change(() {
                  m
                    ..name = name.text.trim()
                    ..allergies = allergies.text.trim()
                    ..conditions = conditions.text.trim()
                    ..dob = dob
                    ..edd = edd
                    ..sex = sex
                    ..blood = blood;
                });
                say(context, 'Saved');
                context.canPop() ? context.pop() : context.go('/f/family');
              },
      ),
      children: [
        Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Labelled(
                'Name',
                Input(name, label: 'Name', onChanged: (_) => setState(() {})),
              ),
              Labelled(
                'Date of birth',
                DateField(
                  dob,
                  (d) => setState(() => dob = d),
                  first: DateTime(m.isChild ? today.year - 18 : 1960),
                  last: today,
                  show: When.full,
                ),
              ),
              if (m.isPregnant)
                Labelled(
                  'Due date',
                  DateField(
                    edd,
                    (d) => setState(() => edd = d),
                    first: addDays(today, -21),
                    last: addDays(today, 280),
                    show: When.full,
                  ),
                  help: 'Change this if your early scan gave a different date.',
                ),
              if (m.isChild)
                Labelled(
                  'Girl or boy',
                  Wrap(
                    spacing: 8,
                    children: [
                      Pick(
                        'Girl',
                        sex == Sex.girl,
                        () => setState(() => sex = Sex.girl),
                      ),
                      Pick(
                        'Boy',
                        sex == Sex.boy,
                        () => setState(() => sex = Sex.boy),
                      ),
                    ],
                  ),
                  help: 'Growth charts are different for girls and boys.',
                ),
              Labelled(
                'Blood group',
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final b in [
                      'A+',
                      'A-',
                      'B+',
                      'B-',
                      'AB+',
                      'AB-',
                      'O+',
                      'O-',
                    ])
                      Pick(
                        b,
                        blood == b,
                        () => setState(() => blood = blood == b ? '' : b),
                      ),
                  ],
                ),
              ),
              Labelled(
                'Allergies',
                Input(
                  allergies,
                  label: 'Allergies',
                  hint: 'Medicines, food, anything else',
                ),
              ),
              Labelled(
                'Health conditions',
                Input(conditions, label: 'Health conditions', lines: 2),
              ),
              gap(4),
              Btn(
                'Remove ${m.name}',
                () async {
                  if (!await confirm(
                        context,
                        title: 'Remove ${m.name}?',
                        text:
                            'Their plan, records and measurements are deleted. This cannot be undone.',
                        yes: 'Remove',
                        danger: true,
                      ) ||
                      !context.mounted)
                    return;
                  context.go('/f/family');
                  s.change(() {
                    s.family.members.remove(m);
                    s.records.removeWhere((r) => r.memberId == m.id);
                    s.measures.removeWhere((r) => r.memberId == m.id);
                    s.keeps.removeWhere((r) => r.memberId == m.id);
                    s.diary.removeWhere((r) => r.memberId == m.id);
                    s.reminders.removeWhere((r) => r.memberId == m.id);
                    s.grants.removeWhere((r) => r.memberId == m.id);
                    s.reached.removeWhere((r) => r.startsWith('${m.id}/'));
                    if (s.memberId == m.id)
                      s.memberId = s.family.members.first.id;
                  });
                }.when(s.family.members.length > 1),
                second: true,
                danger: true,
              ),
              if (m.isPregnant)
                Quiet('This pregnancy has ended', () => lossSheet(context, m)),
              if (s.bookings.any((b) => b.memberId == m.id && b.status.isOpen))
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Open bookings for ${m.name} stay in place. Cancel them first if you no longer need them.',
                    style: T.small.copyWith(color: context.c.faint),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

extension on VoidCallback {
  VoidCallback? when(bool ok) => ok ? this : null;
}

/// Few words, one question, and nothing that has to be explained.
Future<void> lossSheet(BuildContext context, Member m) {
  final s = context.act;
  var at = day(s.now);
  return sheet(
    context,
    title: 'We are so sorry',
    body: (ctx, set) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Bridgr will stop the pregnancy plan, its reminders and every page about the baby. Your records and anything you wrote stay.',
          style: T.body.copyWith(color: ctx.c.ink),
        ),
        gap(14),
        Labelled(
          'When',
          DateField(
            at,
            (d) => set(() => at = d),
            first: addDays(day(s.now), -300),
            last: day(s.now),
            show: When.full,
          ),
          help: 'About is fine.',
        ),
        Btn('Stop the pregnancy plan', () {
          Navigator.pop(ctx);
          final due = m.edd;
          s.endPregnancy(m, at);
          context.go('/f/today');
          say(
            context,
            'Everything about the pregnancy has stopped.',
            undo: 'Undo',
            onUndo: () => s.change(() {
              s.family.member(m.id)?.edd = due;
              s.measures.removeWhere(
                (x) => x.memberId == m.id && x.kind == 'loss',
              );
            }),
          );
        }),
        gap(8),
        Btn('My baby was born', () {
          Navigator.pop(ctx);
          context.push('/f/arrived');
        }, second: true),
      ],
    ),
  );
}

class AddMemberPage extends StatefulWidget {
  const AddMemberPage({super.key, this.who = 'child'});

  /// child, pregnancy or woman.
  final String who;
  @override
  State<AddMemberPage> createState() => _AddMemberPageState();
}

class _AddMemberPageState extends State<AddMemberPage> {
  final name = TextEditingController();
  late String who = widget.who;
  bool get child => who == 'child';
  bool get woman => who == 'woman';
  DateTime? date;
  Sex sex = Sex.unset;

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.act, today = day(s.now);
    final mother = s.family.mother;
    final ok =
        (woman || date != null) &&
        (name.text.trim().isNotEmpty || (!child && mother != null));
    return Screen(
      home: '/f/family',
      width: 560,
      tone: ToneName.plain,
      doodles: const [Dood.heart, Dood.star, Dood.spark],
      title: 'Add to your family',
      bottom: Btn(
        tr('Save'),
        ok
            ? () {
                s.change(() {
                  if (child) {
                    final m = Member(
                      id: s.newId('m'),
                      name: name.text.trim(),
                      role: MemberRole.child,
                      dob: date,
                      sex: sex,
                    );
                    s.family.members.add(m);
                    s.memberId = m.id;
                  } else if (mother != null) {
                    if (!woman) s.startPregnancy(mother, date!);
                    s.memberId = mother.id;
                  } else {
                    final m = Member(
                      id: s.newId('m'),
                      name: name.text.trim(),
                      role: MemberRole.mother,
                      edd: woman ? null : date,
                    );
                    s.family.members.insert(0, m);
                    s.memberId = m.id;
                  }
                });
                context.go('/f/today');
                if (woman) context.push('/f/period');
              }
            : null,
      ),
      children: [
        Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Labelled(
                'Who?',
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (k, w) in [
                      ('child', 'A child'),
                      ('pregnancy', 'A pregnancy'),
                      if (mother == null) ('woman', 'Myself, a woman'),
                    ])
                      Pick(
                        w,
                        who == k,
                        k == 'pregnancy' && mother?.isPregnant == true
                            ? null
                            : () => setState(() => (who = k, date = null)),
                      ),
                  ],
                ),
              ),
              if (child || mother == null)
                Labelled(
                  'Name',
                  Input(name, label: 'Name', onChanged: (_) => setState(() {})),
                ),
              if (child)
                Labelled(
                  'Girl or boy',
                  Wrap(
                    spacing: 8,
                    children: [
                      Pick(
                        'Girl',
                        sex == Sex.girl,
                        () => setState(() => sex = Sex.girl),
                      ),
                      Pick(
                        'Boy',
                        sex == Sex.boy,
                        () => setState(() => sex = Sex.boy),
                      ),
                    ],
                  ),
                ),
              if (!woman)
                Labelled(
                  child ? 'Date of birth' : 'Due date',
                  DateField(
                    date,
                    (d) => setState(() => date = d),
                    key: ValueKey(child),
                    first: child
                        ? DateTime(today.year - 18, today.month, today.day)
                        : today,
                    last: child ? today : addDays(today, 280),
                    show: When.full,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
