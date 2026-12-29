import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/account.dart';
import '../app/portrait.dart';
import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
import '../domain/cycle.dart';
import '../domain/models.dart';
import '../domain/pregnancy.dart';
import '../domain/store.dart';
import 'babies.dart';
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
      top: Builder(
        builder: (context) {
          final c = context.c;
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(gutter, 0, gutter, 24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final m in f.members)
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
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
                              child: m.photo == ''
                                  ? Person(lookOf(m, s.now), width: 102)
                                  : SquarePhoto(m.photo),
                            ),
                            gap(8),
                            Text(
                              m.name,
                              style: T.strong.copyWith(color: c.ink),
                            ),
                            Text(
                              about(m, s),
                              style: T.small.copyWith(
                                height: 1.25,
                                color: c.ink,
                              ),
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
                            color: c.surface,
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
          );
        },
      ),
      children: [
        gap(12),
        Cols([
          Rows([
            Item(
              lead: const Glyph(Ph.usersThree),
              title: 'Manage profiles',
              sub:
                  '${count(f.members.length, 'profile')}. Add, change, move or remove',
              go: true,
              onTap: () => to('/f/profiles'),
            ),
            Item(
              lead: const Glyph(Ph.bellRinging),
              title: tr('Reminders'),
              sub: 'Tablets, visits, vaccines and periods',
              go: true,
              onTap: () => to('/f/reminders'),
            ),
            Item(
              lead: const Glyph(Ph.heart),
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
            const Side(Adults())
          else
            Side(
              Section(
                'People who help',
                top: context.isWide ? 0 : 20,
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
            ),
          gap(16),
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
        ]),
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
          gap(8),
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
  late int? early = m?.pretermWeeks;
  late int earlyDays = m?.pretermDays ?? 0;
  late int? bornAt = m?.bornAt;
  late int babies = m?.babies ?? 1;
  late String photo = m?.photo ?? '';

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
      art: photo == ''
          ? Person(lookOf(m, s.now), width: 118)
          : Padding(
              padding: const EdgeInsets.only(bottom: 12, right: 8),
              child: RoundPhoto(photo, size: 104),
            ),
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
                    ..blood = blood
                    ..pretermWeeks = early
                    ..pretermDays = earlyDays
                    ..bornAt = bornAt
                    ..babies = babies
                    ..photo = photo;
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
              PhotoField(
                photo,
                (x) => setState(() => photo = x),
                tone: toneOf(m, s.now),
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
              if (m.isChild)
                BirthTime(bornAt, (x) => setState(() => bornAt = x)),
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
              if (m.isPregnant)
                HowMany(babies, (n) => setState(() => babies = n)),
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
              if (m.isChild)
                EarlyField(
                  early,
                  earlyDays,
                  (w, d) => setState(() => (early = w, earlyDays = d)),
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
                s.family.members.length > 1
                    ? () => removeMember(context, m)
                    : null,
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

/// Takes a person out of the family, with everything kept about them.
Future<void> removeMember(BuildContext context, Member m) async {
  final s = context.act;
  if (!await confirm(
        context,
        title: 'Remove ${m.name}?',
        text:
            'Their plan, records and measurements are deleted. This cannot be undone.',
        yes: 'Remove',
        danger: true,
      ) ||
      !context.mounted) {
    return;
  }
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
    if (s.memberId == m.id) s.memberId = s.family.members.first.id;
  });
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
        gap(16),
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
  String photo = '';
  late final babies = Babies()..count = widget.who == 'twins' ? 2 : 1;
  late String who = widget.who == 'twins' ? 'child' : widget.who;
  bool get child => who == 'child';
  bool get woman => who == 'woman';
  DateTime? due;
  DateTime? get date => child ? babies.date : due;
  set date(DateTime? d) => child ? babies.date = d : due = d;
  int expecting = 1;
  int? early;
  int earlyDays = 0;

  /// Whose pregnancy it is. Empty for somebody new.
  late String? hers = context.act.family.members
      .where((m) => !m.isChild && !m.isPregnant)
      .firstOrNull
      ?.id;

  @override
  void dispose() {
    name.dispose();
    babies.dispose();
    super.dispose();
  }

  void _save() {
    final s = context.act;
    s.change(() {
      final list = s.family.members;
      if (child) {
        final kids = babies.asChildren(
          () => s.newId('m'),
          early: early,
          earlyDays: earlyDays,
        );
        list.addAll(kids);
        s.memberId = kids.first.id;
        return;
      }
      final known = woman || hers == null ? null : s.family.member(hers!);
      if (known != null) {
        s.startPregnancy(known, date!, expecting);
        return;
      }
      final m = Member(
        id: s.newId('m'),
        name: name.text.trim(),
        role: MemberRole.mother,
        edd: woman ? null : date,
        babies: woman ? 1 : expecting,
        photo: photo,
      );
      list.insert(list.where((x) => !x.isChild).length, m);
      s.memberId = m.id;
    });
    context.go('/f/today');
    if (woman) context.push('/f/period');
  }

  @override
  Widget build(BuildContext context) {
    final s = context.act, today = day(s.now);
    final women = s.family.members
        .where((m) => !m.isChild && !m.isPregnant)
        .toList();
    final fresh = woman || (!child && hers == null);
    final ok =
        (woman || date != null) &&
        (child ? babies.named : (!fresh || name.text.trim().isNotEmpty));
    return Screen(
      home: '/f/profiles',
      width: 560,
      tone: child
          ? ToneName.child
          : woman
          ? ToneName.cycle
          : ToneName.mother,
      doodles: const [Dood.heart, Dood.star, Dood.spark],
      title: 'Add to your family',
      bottom: Btn(tr('Save'), ok ? _save : null),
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
                    for (final (k, w) in const [
                      ('child', 'A child, or twins'),
                      ('pregnancy', 'A pregnancy'),
                      ('woman', 'A woman'),
                    ])
                      Pick(
                        w,
                        who == k,
                        () => setState(() => (who = k, date = null)),
                      ),
                  ],
                ),
              ),
              if (who == 'pregnancy' && women.isNotEmpty)
                Labelled(
                  'Whose pregnancy?',
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final m in women)
                        Pick(
                          m.name,
                          hers == m.id,
                          () => setState(() => hers = m.id),
                        ),
                      Pick(
                        'Someone new',
                        hers == null,
                        () => setState(() => hers = null),
                      ),
                    ],
                  ),
                ),
              if (fresh) ...[
                Labelled(
                  'Name',
                  Input(name, label: 'Name', onChanged: (_) => setState(() {})),
                ),
                PhotoField(
                  photo,
                  (x) => setState(() => photo = x),
                  tone: woman ? ToneName.cycle : ToneName.mother,
                ),
              ],
              if (!woman && !(child && babies.count > 1))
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
              if (who == 'pregnancy')
                HowMany(expecting, (n) => setState(() => expecting = n)),
              if (child) ...[
                HowMany(
                  babies.count,
                  (n) => setState(() => babies.count = n),
                  label: 'Born together?',
                  help: 'Each child gets a profile of their own.',
                ),
                BabiesFields(
                  babies,
                  () => setState(() {}),
                  first: DateTime(today.year - 18, today.month, today.day),
                  last: today,
                ),
                if (date != null && daysBetween(date!, today) < 731)
                  EarlyField(
                    early,
                    earlyDays,
                    (w, d) => setState(() => (early = w, earlyDays = d)),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
