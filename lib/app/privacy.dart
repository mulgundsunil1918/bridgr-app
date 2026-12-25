import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../design/kit.dart';
import '../domain/privacy.dart';
import '../domain/terms.dart';
import 'copy.dart';
import 'scope.dart';

/// The privacy policy and the terms of use look the same.
enum Policy {
  privacy('Privacy', 'Read the privacy policy', '/privacy'),
  terms('Terms of use', 'Read the terms of use', '/terms');

  const Policy(this.title, this.read, this.route);
  final String title, read, route;
  List<PrivacyPart> get parts =>
      this == Policy.privacy ? privacyParts : termsParts;
  List<String> get short => this == Policy.privacy ? privacyShort : termsShort;
  String get draft => this == Policy.privacy ? privacyDraft : termsDraft;
}

/// The whole policy as text, without a page around it.
class PolicyText extends StatelessWidget {
  const PolicyText(this.p, {super.key});
  final Policy p;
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
        for (final p in this.p.parts) ...[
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
        Text(p.draft, style: T.small.copyWith(color: c.faint)),
      ],
    );
  }
}

/// Both policies above an “I agree” tick.
class PolicyFolds extends StatelessWidget {
  const PolicyFolds({super.key});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _PolicyFold(Policy.terms),
      gap(8),
      const _PolicyFold(Policy.privacy),
    ],
  );
}

/// Closed at first, opens in place.
class _PolicyFold extends StatefulWidget {
  const _PolicyFold(this.p);
  final Policy p;
  @override
  State<_PolicyFold> createState() => _PolicyFoldState();
}

class _PolicyFoldState extends State<_PolicyFold> {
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
                    Icon(
                      widget.p == Policy.privacy ? Ph.lock : Ph.fileText,
                      size: 20,
                      color: c.soft,
                    ),
                    gap(10),
                    Expanded(
                      child: Text(
                        widget.p.read,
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
                  PolicyText(widget.p),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Quiet(
                      'Open it as a page',
                      () => context.push(widget.p.route),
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

class PolicyPage extends StatelessWidget {
  const PolicyPage(this.p, {super.key});
  final Policy p;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Screen(
      home: '/',
      width: 640,
      tone: ToneName.plain,
      doodles: const [Dood.heart],
      title: p.title,
      children: [
        Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('In short', style: T.head.copyWith(color: c.ink)),
              for (final x in p.short)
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
        Pad(child: PolicyText(p)),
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
