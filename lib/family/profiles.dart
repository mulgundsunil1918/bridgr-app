import 'package:flutter/material.dart';

import '../app/portrait.dart';
import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/models.dart';
import 'shared.dart';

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
