import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/account.dart';
import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/care_plan.dart';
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
                  : ''));

  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, f = s.family;
    final open = s.bookings
        .where((b) => b.familyId == f.id && b.status.isOpen)
        .length;
    final orders = s.orders.where((o) => o.familyId == f.id).length;
    return Screen(
      back: false,
      title: tr('Family'),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: gutter),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final m in f.members)
                Padding(
                  padding: const EdgeInsets.only(right: 20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => context.push('/f/member/${m.id}'),
                    child: SizedBox(
                      width: 104,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ArchPortrait(
                            name: m.name,
                            tone: c.tone(stageTone(CarePlan.stageOf(m, s.now))),
                            size: 104,
                          ),
                          gap(8),
                          Text(m.name, style: T.strong.copyWith(color: c.ink)),
                          Text(
                            about(m, s),
                            style: T.small.copyWith(color: c.soft),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => context.push('/f/add'),
                child: SizedBox(
                  width: 104,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ArchPortrait(
                        name: '',
                        tone: c.tone(ToneName.plain),
                        size: 104,
                        icon: Ph.plus,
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
            ],
          ),
        ),
        gap(20),
        Rows([
          Item(
            lead: const Glyph(Ph.folderOpen, tone: ToneName.blue),
            title: tr('Records'),
            sub: 'Scans, reports, prescriptions and visit notes',
            go: true,
            onTap: () => context.push('/f/records'),
          ),
          Item(
            lead: const Glyph(Ph.calendarCheck),
            title: tr('Bookings'),
            sub: open == 0
                ? 'Nothing booked'
                : '${count(open, 'visit')} coming up',
            go: true,
            onTap: () => context.push('/f/bookings'),
          ),
          Item(
            lead: const Glyph(Ph.chatCircle),
            title: tr('Messages'),
            sub: s.unread == 0 ? 'Talk to your care team' : '${s.unread} new',
            go: true,
            onTap: () => context.push('/f/messages'),
          ),
          Item(
            lead: const Glyph(Ph.bellRinging, tone: ToneName.amber),
            title: tr('Reminders'),
            sub: 'Tablets, drops and daily things',
            go: true,
            onTap: () => context.push('/f/reminders'),
          ),
          Item(
            lead: const Glyph(Ph.package, tone: ToneName.coral),
            title: tr('Orders'),
            sub: orders == 0 ? 'Nothing ordered yet' : count(orders, 'order'),
            go: true,
            onTap: () => context.push('/f/orders'),
          ),
          Item(
            lead: const Glyph(Ph.bookOpen, tone: ToneName.amber),
            title: tr('Learn'),
            sub: 'Short answers, with sources',
            go: true,
            onTap: () => context.push('/f/learn'),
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
        gap(20),
        const Rule(),
        Item(
          title: tr('Settings'),
          sub: 'Language, night colours, privacy',
          go: true,
          onTap: () => context.push('/f/settings'),
        ),
        const Rule(),
        Item(
          title: 'Ask Bridgr',
          sub: 'Questions about the app or a booking',
          go: true,
          onTap: () => context.push('/f/support'),
        ),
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
        Pad(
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

class AddMemberPage extends StatefulWidget {
  const AddMemberPage({super.key});
  @override
  State<AddMemberPage> createState() => _AddMemberPageState();
}

class _AddMemberPageState extends State<AddMemberPage> {
  final name = TextEditingController();
  bool child = true;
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
        date != null &&
        (name.text.trim().isNotEmpty || (!child && mother != null));
    return Screen(
      home: '/f/family',
      width: 560,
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
                    mother.edd = date;
                    mother.done.removeWhere((k, _) => k.startsWith('p.'));
                    s.memberId = mother.id;
                  } else {
                    final m = Member(
                      id: s.newId('m'),
                      name: name.text.trim(),
                      role: MemberRole.mother,
                      edd: date,
                    );
                    s.family.members.insert(0, m);
                    s.memberId = m.id;
                  }
                });
                context.go('/f/today');
              }
            : null,
      ),
      children: [
        Pad(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Labelled(
                'Who?',
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Pick(
                      'A child',
                      child,
                      () => setState(() => (child = true, date = null)),
                    ),
                    Pick(
                      'A pregnancy',
                      !child,
                      mother?.isPregnant == true
                          ? null
                          : () => setState(() => (child = false, date = null)),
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
