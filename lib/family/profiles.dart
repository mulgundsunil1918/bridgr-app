import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/portrait.dart';
import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/models.dart';
import 'babies.dart';
import 'people.dart';
import 'shared.dart';

/// Everyone in the family in one place: open, change, move or remove.
class ProfilesPage extends StatelessWidget {
  const ProfilesPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store, c = context.c, all = s.family.members;
    final women = all.where((m) => !m.isChild).toList(),
        kids = all.where((m) => m.isChild).toList();
    void move(Member m, Member before) => context.act.change(() {
      final list = context.act.family.members;
      final a = list.indexOf(m), b = list.indexOf(before);
      if (a < 0 || b < 0) return;
      list
        ..removeAt(a)
        ..insert(b, m);
    });

    Widget row(List<Member> group, int i) {
      final m = group[i], on = s.member.id == m.id;
      final born = s.bornWith(m).length;
      return Item(
        lead: MemberFace(m, s.now, size: 54),
        title: m.name,
        sub: [
          FamilyPage.about(m, s),
          if (m.babies > 1) 'expecting ${together(m.babies)}',
          if (born > 0) 'one of ${born + 1} born together',
          if (on) 'shown now',
        ].where((x) => x.isNotEmpty).join(', '),
        trail: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (i > 0)
              IconAct(
                Ph.arrowUp,
                'Move ${m.name} up',
                () => move(m, group[i - 1]),
              ),
            Icon(Ph.caretRight, size: 18, color: c.faint),
          ],
        ),
        onTap: () => _choose(context, m),
      );
    }

    return Screen(
      home: '/f/family',
      width: 620,
      title: 'Profiles',
      lead: 'Everyone has a plan, records and reminders of their own.',
      doodles: const [Dood.feet, Dood.heart],
      children: [
        if (women.isNotEmpty)
          Section(
            women.length == 1 ? 'Mother' : 'Women',
            top: 0,
            children: [
              Rows([for (var i = 0; i < women.length; i++) row(women, i)]),
            ],
          ),
        if (kids.isNotEmpty)
          Section(
            'Children',
            children: [
              Rows([for (var i = 0; i < kids.length; i++) row(kids, i)]),
            ],
          ),
        Section(
          'Add a profile',
          children: [
            Rows([
              for (final (icon, tone, title, sub, to) in [
                (
                  Ph.baby,
                  ToneName.child,
                  'A child',
                  'Any age up to 18',
                  'child',
                ),
                (
                  Ph.usersThree,
                  ToneName.child,
                  'Twins, triplets or more',
                  'A profile for each, in one step',
                  'twins',
                ),
                (
                  Ph.heart,
                  ToneName.mother,
                  'A pregnancy',
                  'With one baby or more',
                  'pregnancy',
                ),
                (
                  Ph.drop,
                  ToneName.cycle,
                  'A woman',
                  'Periods and women’s health',
                  'woman',
                ),
              ])
                Item(
                  lead: Glyph(icon, tone: tone),
                  title: title,
                  sub: sub,
                  go: true,
                  onTap: () => context.push('/f/add?who=$to'),
                ),
            ]),
          ],
        ),
      ],
    );
  }

  static void _choose(BuildContext context, Member m) => sheet(
    context,
    title: m.name,
    body: (ctx, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Btn('Show ${m.name} now', () {
          Navigator.pop(ctx);
          context.act.change(() => context.act.memberId = m.id);
          context.go('/f/today');
        }),
        gap(8),
        Btn(
          m.photo == '' ? 'Add a photo' : 'Change the photo',
          () {
            Navigator.pop(ctx);
            photoSheet(context, m);
          },
          second: true,
          icon: Ph.camera,
        ),
        gap(8),
        Btn('Change details', () {
          Navigator.pop(ctx);
          context.push('/f/member/${m.id}');
        }, second: true),
        gap(8),
        Btn(
          'Remove ${m.name}',
          context.act.family.members.length < 2
              ? null
              : () {
                  Navigator.pop(ctx);
                  removeMember(context, m);
                },
          second: true,
          danger: true,
        ),
        if (context.act.family.members.length < 2)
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

/// Choose, move or remove the profile photo of somebody already here.
Future<void> photoSheet(BuildContext context, Member m) async {
  void keep(String x) {
    final was = m.photo;
    context.act.change(() => context.act.family.member(m.id)?.photo = x);
    say(
      context,
      x == '' ? 'Photo removed' : 'Photo saved',
      undo: 'Undo',
      onUndo: () => context.act.change(
        () => context.act.family.member(m.id)?.photo = was,
      ),
    );
  }

  if (m.photo == '') {
    final x = await pickPortrait(context);
    if (x != null && context.mounted) keep(x);
    return;
  }
  await sheet(
    context,
    title: '${m.name}’s photo',
    body: (ctx, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: RoundPhoto(m.photo, size: 160)),
        gap(16),
        Btn('Choose another photo', () async {
          Navigator.pop(ctx);
          final x = await pickPortrait(context);
          if (x != null && context.mounted) keep(x);
        }, icon: Ph.camera),
        gap(8),
        Btn(
          'Remove the photo',
          () {
            Navigator.pop(ctx);
            keep('');
          },
          second: true,
          danger: true,
        ),
      ],
    ),
  );
}

/// Everyone in the family with their photo, opened from Settings.
void photosSheet(BuildContext context) => sheet(
  context,
  title: 'Profile photos',
  body: (ctx, _) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final m in context.act.family.members)
        Item(
          lead: MemberFace(m, context.act.now, size: 54),
          title: m.name,
          sub: m.photo == '' ? 'Add a photo' : 'Change or remove',
          go: true,
          onTap: () {
            Navigator.pop(ctx);
            photoSheet(context, m);
          },
        ),
    ],
  ),
);
