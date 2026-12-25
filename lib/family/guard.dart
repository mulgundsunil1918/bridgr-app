import 'package:flutter/material.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/desk.dart';
import '../domain/models.dart';
import '../domain/store.dart';
import '../domain/team.dart';

/// Why this family cannot book right now, or null when they can.
String? cannotBook(Store s, [Provider? p]) =>
    _held(s, s.config.bookings, 'New bookings are paused for now.') ??
    (p == null ? null : _apart(s, p));

/// The same for things from the shop.
String? cannotOrder(Store s) =>
    _held(s, s.config.shop, 'The shop is paused for now.');

String? _held(Store s, bool open, String shut) {
  if (s.stopped(s.familyId) case final x?) {
    return 'Your account is on hold. ${x.why} You can write to Ask Bridgr.';
  }
  return open ? null : (s.config.note.isEmpty ? shut : s.config.note);
}

String? _apart(Store s, Provider p) =>
    s.blockedBy(s.familyId, p.id, family: true)
    ? 'You blocked ${p.name}. Unblock them to book or write.'
    : (s.blockedBy(s.familyId, p.id, family: false)
          ? '${p.name} is not taking bookings or messages from you.'
          : null);

/// Something Bridgr tells everyone, until it is closed or runs out.
class NoticeCard extends StatelessWidget {
  const NoticeCard({super.key});
  @override
  Widget build(BuildContext context) {
    final n = context.store.noticeNow, c = context.c;
    if (n == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Tile(
        color: c.plain.tint,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Ph.info, size: 22, color: c.ink),
            gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(n.title, style: T.strong.copyWith(color: c.ink)),
                  gap(2),
                  Text(n.text, style: T.small.copyWith(color: c.ink)),
                ],
              ),
            ),
            IconAct(
              Ph.x,
              'Close this message',
              () => context.act.change(() => context.act.closed.add(n.id)),
            ),
          ],
        ),
      ),
    );
  }
}

const _whys = {
  'p': [
    'Details or qualification look false',
    'Rude or unsafe behaviour',
    'Offered to tell a baby’s sex',
    'Asked for money outside what was agreed',
    'Something else',
  ],
  'f': [
    'Rude or threatening',
    'Asked for something illegal',
    'Bookings they never keep',
    'Something else',
  ],
  'v': [
    'False or not a real visit',
    'Rude or hateful',
    'Shows private details',
    'Something else',
  ],
  'x': [
    'Should not be sold here',
    'Unsafe or fake',
    'Not as described',
    'Something else',
  ],
  'b': [
    'The provider did not come',
    'I was charged too much',
    'I was charged twice',
    'The visit was not as described',
    'Something else',
  ],
};

/// Tells the Bridgr team that something is wrong. [about] is as in [Report].
void reportSheet(
  BuildContext context, {
  required String about,
  required String name,
  String? title,
  Area area = Area.safety,
}) {
  final text = TextEditingController();
  final list = _whys[about[0]]!;
  String? why;
  sheet(
    context,
    title: title ?? 'Report $name',
    body: (ctx, set) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Labelled(
          'What is wrong?',
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final x in list) Pick(x, why == x, () => set(() => why = x)),
            ],
          ),
        ),
        Labelled(
          'What happened',
          Input(
            text,
            label: 'What happened',
            lines: 3,
            max: 600,
            onChanged: (_) => set(() {}),
          ),
          help: area == Area.money
              ? 'The Bridgr team reads this and asks the provider. Leave out health details.'
              : 'Only the Bridgr team reads this. Leave out health details.',
        ),
        Btn(
          'Send',
          why == null ||
                  (why == 'Something else' && text.text.trim().length < 5)
              ? null
              : () {
                  context.act.tellUs(
                    about: about,
                    aboutName: name,
                    why: why!,
                    text: text.text,
                    area: area,
                  );
                  Navigator.pop(ctx);
                  say(context, 'Sent. We will tell you what we decide.');
                },
        ),
      ],
    ),
  );
}

/// Report or block, from a chat or a profile.
void apartSheet(BuildContext context, String f, String p) {
  final s = context.act, fam = s.role == Role.family;
  final name =
      (fam ? s.provider(p)?.name : s.familyBy(f)?.name) ?? 'this person';
  final on = s.blockedBy(f, p, family: fam);
  sheet(
    context,
    title: name,
    body: (ctx, _) => Column(
      children: [
        Item(
          lead: const Glyph(Ph.warning, size: 44),
          title: 'Report $name',
          sub: 'The Bridgr team looks at it. They are not told who wrote',
          go: true,
          onTap: () {
            Navigator.pop(ctx);
            reportSheet(context, about: fam ? 'p:$p' : 'f:$f', name: name);
          },
        ),
        Item(
          lead: const Glyph(Ph.userMinus, size: 44),
          title: on ? 'Unblock $name' : 'Block $name',
          sub: on
              ? 'You can write to each other again'
              : (fam
                    ? 'No messages or new bookings between you. Your records stay'
                    : 'No messages between you. Visits already booked stay'),
          go: true,
          onTap: () {
            Navigator.pop(ctx);
            s.setBlock(f, p, !on, family: fam);
            say(
              context,
              on ? 'Unblocked' : 'Blocked. You can undo this in Settings.',
            );
          },
        ),
      ],
    ),
  );
}
