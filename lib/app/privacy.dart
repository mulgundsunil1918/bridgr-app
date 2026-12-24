import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../design/kit.dart';
import '../domain/privacy.dart';
import 'copy.dart';
import 'scope.dart';

/// The whole policy as text, without a page around it.
class PrivacyText extends StatelessWidget {
  const PrivacyText({super.key});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    Widget point(String x) => Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('•  ', style: T.body.copyWith(color: c.faint)),
          Expanded(
            child: Text(x, style: T.body.copyWith(color: c.soft)),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final p in privacyParts) ...[
          gap(18),
          Semantics(
            header: true,
            child: Text(p.title, style: T.strong.copyWith(color: c.ink)),
          ),
          if (p.lead.isNotEmpty) ...[
            gap(3),
            Text(p.lead, style: T.body.copyWith(color: c.soft)),
          ],
          for (final x in p.points) point(x),
        ],
        gap(18),
        Text(privacyDraft, style: T.small.copyWith(color: c.faint)),
      ],
    );
  }
}

/// The policy above an “I agree” tick: closed at first, opens in place.
class PrivacyFold extends StatefulWidget {
  const PrivacyFold({super.key});
  @override
  State<PrivacyFold> createState() => _PrivacyFoldState();
}

class _PrivacyFoldState extends State<PrivacyFold> {
  bool open = false;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: c.line, width: 1.4),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: open,
            child: InkWell(
              onTap: () => setState(() => open = !open),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Row(
                  children: [
                    Icon(Ph.lock, size: 20, color: c.soft),
                    gap(10),
                    Expanded(
                      child: Text(
                        'Read the privacy policy',
                        style: T.strong.copyWith(color: c.ink),
                      ),
                    ),
                    AnimatedRotation(
                      turns: open ? .5 : 0,
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 180),
                      child: Icon(Ph.caretDown, size: 20, color: c.soft),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (open)
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 0, 15, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const PrivacyText(),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Quiet(
                      'Open it as a page',
                      () => context.push('/privacy'),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Screen(
      home: '/',
      width: 640,
      tone: ToneName.plain,
      doodles: const [Dood.heart],
      title: 'Privacy',
      children: [
        Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('In short', style: T.head.copyWith(color: c.ink)),
              for (final x in privacyShort)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Ph.check, size: 20, color: c.action),
                      gap(10),
                      Expanded(
                        child: Text(x, style: T.body.copyWith(color: c.ink)),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const Pad(child: PrivacyText()),
      ],
    );
  }
}

/// Everything kept about this family, as text to paste anywhere.
Future<void> copyMyData(BuildContext context) => sheet(
  context,
  title: 'Get a copy of my data',
  body: (ctx, _) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'Everyone in your family, with records, measurements, bookings, messages, lists and who you share with. Photos are listed, not included.',
        style: T.body.copyWith(color: ctx.c.ink),
      ),
      gap(10),
      const Note(
        'It has private health details. Paste it only where you trust.',
      ),
      gap(16),
      Btn('Copy it all', () async {
        await Clipboard.setData(ClipboardData(text: dataCopy(ctx.act)));
        if (!ctx.mounted) return;
        Navigator.pop(ctx);
        say(context, 'Copied. Paste it into a note or an email to yourself.');
      }, icon: Ph.copy),
    ],
  ),
);
