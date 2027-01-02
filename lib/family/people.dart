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
import 'keeps.dart';
import 'more.dart';
import 'profiles.dart';
import 'shared.dart';
import 'today.dart';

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
    final s = context.store, f = s.family, today = dayKey(s.now);
    void to(String x) => context.push(x);
    final orders = s.orders.where((o) => o.familyId == f.id).length;
    final daily = s.reminders.where((r) => r.familyId == f.id);
    final done = daily.where((r) => r.taken.contains(today)).length;
    final jobs = keepsOf(s, KeepKind.task).where((x) => !x.done).length;
    final women = f.members.where((m) => !m.isChild).toList(),
        kids = f.members.where((m) => m.isChild).toList();
    return Screen(
      back: false,
      tone: ToneName.plain,
      title: tr('Family'),
      lead: 'Everyone has a plan, records and reminders of their own.',
      doodles: const [Dood.heart, Dood.star],
      seam: OneCard([
        Choice(
          Ph.bellRinging,
          tr('Reminders'),
          () => to('/f/reminders'),
          sub: daily.isEmpty
              ? 'Tablets, visits, vaccines'
              : '$done of ${daily.length} done today',
        ),
        Choice(
          Ph.heart,
          'Helping hands',
          () => to('/f/helpers'),
          sub: jobs == 0
              ? 'Small jobs to share out'
              : '${count(jobs, 'job')} open',
        ),
        Choice(
          Ph.package,
          tr('Orders'),
          () => to('/f/orders'),
          sub: orders == 0 ? 'Nothing ordered yet' : count(orders, 'order'),
        ),
      ]),
      children: [
        gap(4),
        Cols([
          for (final (i, (title, group)) in [
            (
              women.length > 1
                  ? 'Women'
                  // Never "mother" over somebody still hoping to be one.
                  : kids.isNotEmpty ||
                        women.any((m) => m.isPregnant || m.birthDate != null)
                  ? 'Mother'
                  : 'Women’s health',
              women,
            ),
            (kids.length == 1 ? 'Child' : 'Children', kids),
          ].where((x) => x.$2.isNotEmpty).indexed)
            Section(
              title,
              top: i == 0 ? 12 : 18,
              children: [
                Rows([
                  for (final m in group) _Someone(m, above: _before(group, m)),
                ], indent: 83),
              ],
            ),
          gap(12),
          Rows([
            Item(
              lead: const SizedBox(
                width: 64 * .86,
                child: Center(child: Glyph(Ph.plus, size: 48)),
              ),
              title: 'Add someone',
              sub: 'A child, twins, a pregnancy or a woman',
              go: true,
              onTap: () => _add(context),
            ),
          ]),
          Side(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (s.live)
                  Adults(top: context.isWide ? 12 : 18)
                else
                  _Helpers(top: context.isWide ? 12 : 18),
                gap(16),
                Rows([
                  Item(
                    lead: const Glyph(Ph.gear),
                    title: tr('Settings'),
                    sub: 'Text size, colours, language, privacy',
                    go: true,
                    onTap: () => to('/f/settings'),
                  ),
                  Item(
                    lead: const Glyph(Ph.question),
                    title: 'Ask Bridgr',
                    sub: 'Questions about the app or a booking',
                    go: true,
                    onTap: () => to('/f/support'),
                  ),
                ], indent: 64),
              ],
            ),
          ),
        ]),
      ],
    );
  }

  static Member? _before(List<Member> group, Member m) {
    final i = group.indexOf(m);
    return i < 1 ? null : group[i - 1];
  }

  void _add(BuildContext context) => sheet(
    context,
    title: 'Add someone',
    body: (ctx, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (icon, tone, title, sub, who) in const [
          (Ph.baby, ToneName.child, 'A child', 'Any age up to 18', 'child'),
          (
            Ph.usersThree,
            ToneName.child,
            'Twins, triplets or more',
            'A profile for each, in one step',
            'twins',
          ),
          (
            Ph.babyCarriage,
            ToneName.mother,
            'A pregnancy',
            'With one baby or more',
            'pregnancy',
          ),
          (
            Ph.flower,
            ToneName.cycle,
            'A woman',
            'Periods and women’s health',
            'woman',
          ),
        ])
          Item(
            lead: Glyph(icon, tone: tone, size: 42),
            title: title,
            sub: sub,
            go: true,
            onTap: () {
              Navigator.pop(ctx);
              context.push('/f/add?who=$who');
            },
          ),
      ],
    ),
  );
}

/// One person: who they are, how they are related to the page now open, and
/// what comes next for them.
class _Someone extends StatelessWidget {
  const _Someone(this.m, {this.above});
  final Member m;

  /// Who stands before them in the list.
  final Member? above;
  @override
  Widget build(BuildContext context) {
    final s = context.store, born = s.bornWith(m).length;
    return Item(
      lead: MemberFace(m, s.now, size: 64),
      title: m.name,
      sub: [
        FamilyPage.about(m, s),
        if (m.babies > 1) 'expecting ${together(m.babies)}',
        if (born > 0) 'one of ${born + 1} born together',
      ].where((x) => x.isNotEmpty).join(', '),
      note: s.grieving(m) ? null : comingUp(s, m),
      noteLines: 2,
      trail: s.member.id == m.id ? const Tag('Shown now') : null,
      go: true,
      onTap: () => _open(context),
    );
  }

  void _open(BuildContext context) {
    final s = context.act, only = s.family.members.length < 2;
    void to(BuildContext ctx, String at) {
      Navigator.pop(ctx);
      s.change(() => s.memberId = m.id);
      context.push(at);
    }

    sheet(
      context,
      title: m.name,
      body: (ctx, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Btn('Show ${m.name} now', () {
            Navigator.pop(ctx);
            s.change(() => s.memberId = m.id);
            context.go('/f/today');
          }),
          gap(8),
          Item(
            lead: const Glyph(Ph.pencil),
            title: 'Change details',
            sub: 'Name, dates, blood group, allergies',
            go: true,
            onTap: () {
              Navigator.pop(ctx);
              context.push('/f/member/${m.id}');
            },
          ),
          Item(
            lead: const Glyph(Ph.camera),
            title: m.photo == '' ? 'Add a photo' : 'Change the photo',
            go: true,
            onTap: () {
              Navigator.pop(ctx);
              photoSheet(context, m);
            },
          ),
          Item(
            lead: const Glyph(Ph.bellRinging),
            title: tr('Reminders'),
            sub: 'Choose what ${m.name} is reminded about',
            go: true,
            onTap: () => to(ctx, '/f/reminders/${m.id}'),
          ),
          Item(
            lead: const Glyph(Ph.folderOpen),
            title: tr('Records'),
            sub: 'Reports, prescriptions and visits',
            go: true,
            onTap: () => to(ctx, '/f/records'),
          ),
          Item(
            lead: const Glyph(Ph.identificationCard),
            title: 'One-page summary',
            sub: 'To show any doctor',
            go: true,
            onTap: () => to(ctx, '/f/summary/${m.id}'),
          ),
          if (above case final Member x)
            Item(
              lead: const Glyph(Ph.arrowUp),
              title: 'Move above ${x.name}',
              onTap: () {
                Navigator.pop(ctx);
                s.change(() {
                  final list = s.family.members;
                  final a = list.indexWhere((y) => y.id == m.id),
                      b = list.indexWhere((y) => y.id == x.id);
                  if (a > b && b >= 0) list.insert(b, list.removeAt(a));
                });
              },
            ),
          gap(8),
          Btn(
            'Remove ${m.name}',
            only
                ? null
                : () {
                    Navigator.pop(ctx);
                    removeMember(context, m);
                  },
            second: true,
            danger: true,
          ),
          if (only)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'The last profile cannot be removed. To begin again, use Start fresh in Settings.',
                style: T.small.copyWith(color: ctx.c.soft),
              ),
            ),
        ],
      ),
    );
  }
}

/// Partner, grandparents and others, with what each may do.
class _Helpers extends StatelessWidget {
  const _Helpers({required this.top});
  final double top;
  @override
  Widget build(BuildContext context) {
    final list = context.store.family.caregivers;
    return Section(
      'People who help',
      top: top,
      action: list.isEmpty ? null : 'Add',
      onAction: () => helperSheet(context),
      children: [
        Rows([
          if (list.isEmpty)
            Item(
              lead: const Glyph(Ph.plus),
              title: 'Add a partner or grandparent',
              sub: 'So providers know who may call or book',
              go: true,
              onTap: () => helperSheet(context),
            ),
          for (final g in list)
            Item(
              lead: ArchPortrait(
                name: g.name,
                tone: context.c.tone(ToneName.plain),
                size: 48,
              ),
              title: g.name,
              sub:
                  '${g.relation}, ${g.canBook ? 'can book and cancel' : 'can view only'}',
              go: true,
              onTap: () => helperSheet(context, g),
            ),
        ], indent: 76),
      ],
    );
  }
}

/// Adds somebody who helps, or changes, calls or removes [was].
void helperSheet(BuildContext context, [Caregiver? was]) {
  final n = TextEditingController(text: was?.name),
      p = TextEditingController(text: was?.phone);
  const usual = ['Partner', 'Grandparent', 'Sister or brother', 'Other'];
  var rel = was?.relation ?? 'Partner', book = was?.canBook ?? true;
  String? err;
  final s = context.act;
  sheet(
    context,
    title: was?.name ?? 'Add someone who helps',
    body: (ctx, set) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (was != null && was.phone != '') ...[
          Btn(
            'Call ${was.name}',
            () => dial(
              ctx,
              was.phone.startsWith('+') ? was.phone : '+91${was.phone}',
            ),
            icon: Ph.phone,
            second: true,
          ),
          gap(16),
        ],
        Labelled('Name', Input(n, label: 'Name', error: err)),
        Labelled(
          'Relation',
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final r in {...usual, if (was != null) was.relation})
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
          final now = Caregiver(n.text.trim(), rel, p.text.trim(), book);
          s.change(() {
            final list = s.family.caregivers;
            final i = was == null ? -1 : list.indexOf(was);
            i < 0 ? list.add(now) : list[i] = now;
          });
          Navigator.pop(ctx);
        }),
        if (was != null) ...[
          gap(8),
          Btn(
            'Remove ${was.name}',
            () {
              Navigator.pop(ctx);
              final i = s.family.caregivers.indexOf(was);
              if (i < 0) return;
              s.change(() => s.family.caregivers.removeAt(i));
              say(
                context,
                '${was.name} removed',
                undo: 'Undo',
                onUndo: () => s.change(() {
                  final list = s.family.caregivers;
                  list.insert(i.clamp(0, list.length), was);
                }),
              );
            },
            second: true,
            danger: true,
          ),
        ],
      ],
    ),
  );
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
      width: deskWidth,
      tone: toneOf(m, s.now),
      art: photo == ''
          ? Person(lookOf(m, s.now), width: 118)
          : Padding(
              padding: const EdgeInsets.only(bottom: 12, right: 8),
              child: RoundPhoto(photo, size: 104),
            ),
      title: '${m.name}’s details',
      bottom: _Save(
        Btn(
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
      ),
      children: [
        gap(8),
        Cols([
          Section(
            'About',
            top: 0,
            children: [
              Tile(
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
                        help:
                            'Change this if your early scan gave a different date.',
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
                  ],
                ),
              ),
            ],
          ),
          Side(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Section(
                  'Health',
                  top: context.isWide ? 0 : 8,
                  children: [
                    Tile(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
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
                                    () => setState(
                                      () => blood = blood == b ? '' : b,
                                    ),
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
                            Input(
                              conditions,
                              label: 'Health conditions',
                              lines: 2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Pad(
                  top: 8,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Btn(
                        'Remove ${m.name}',
                        s.family.members.length > 1
                            ? () => removeMember(context, m)
                            : null,
                        second: true,
                        danger: true,
                      ),
                      if (m.isPregnant)
                        Quiet(
                          'This pregnancy has ended',
                          () => lossSheet(context, m),
                        ),
                      if (s.bookings.any(
                        (b) => b.memberId == m.id && b.status.isOpen,
                      ))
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
            ),
          ),
        ]),
      ],
    );
  }
}

/// The save button of a wide form, no wider than one column of it.
class _Save extends StatelessWidget {
  const _Save(this.child);
  final Widget child;
  @override
  Widget build(BuildContext context) => !context.isWide
      ? child
      : Align(
          alignment: Alignment.centerRight,
          heightFactor: 1,
          child: SizedBox(width: 360, child: child),
        );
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
      home: '/f/family',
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
