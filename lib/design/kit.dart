import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'art.dart';
import 'icons.dart';
import 'tokens.dart';

export 'art.dart';
export 'bits.dart';
export 'icons.dart';
export 'span.dart';
export 'tokens.dart';

/// Horizontal page margin.
const gutter = 16.0;

/// Space between things, always a multiple of four. Larger gaps are drawn in,
/// so more fits on a phone.
SizedBox gap(double v) {
  final d = v <= 8 ? v : (v * .78 / 4).round() * 4.0;
  return SizedBox(height: d, width: d);
}

/// A page: a coloured top that carries the title and a few doodles, the
/// content on quiet ground, and an optional action bar within thumb reach.
class Screen extends StatelessWidget {
  const Screen({
    super.key,
    this.title,
    this.lead,
    this.actions = const [],
    this.children = const [],
    this.bottom,
    this.width = 720,
    this.back = true,
    this.home = '/',
    this.header,
    this.controller,
    this.who,
    this.fill,
    this.tone = ToneName.plain,
    this.doodles = const [],
    this.art,
    this.top,
    this.seam,
  });

  final String? title, lead;
  final List<Widget> actions, children;
  final Widget? bottom, header;
  final double width;
  final bool back;

  /// Beside the back button in place of a title: the face and name of a chat.
  final Widget? who;

  /// Takes the room under the header and scrolls by itself, in place of
  /// [children].
  final Widget? fill;

  /// The colour this page belongs to.
  final ToneName tone;
  final List<Dood> doodles;

  /// A picture standing at the right of the title.
  final Widget? art;

  /// Sits under the title, still on the colour.
  final Widget? top;

  /// Stands half on the colour and half on the page, so the two belong
  /// together.
  final Widget? seam;

  /// Where "back" goes when this page was opened from a link.
  final String home;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final tone = Hue.over(context, this.tone);
    wearTone(context, tone);
    final c = context.c, head_ = headOf(context, tone);
    final side = MediaQuery.sizeOf(context).width;
    final safe = MediaQuery.paddingOf(context);
    // A main page other than the first has its way back beside the title.
    // On a desktop every page does, so the button never changes its place.
    final beside = context.isWide && title != null;
    final up = back ? (beside ? home : null) : _upFrom(context);
    // Without a back button the actions sit beside the title.
    final bar = !beside && (back || (actions.isNotEmpty && title == null));
    return Wearing(
      tone,
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, box) {
            // On a desktop the page stands beside the menu on one quiet ground. Every main page has the same edges.
            final wide = context.isWide;
            final open = wide && InFrame.of(context);
            final room = !wide || !InFrame.of(context)
                ? width
                : math.max(width, back ? 760.0 : deskWidth);
            final pad = ((box.maxWidth - room) / 2).clamp(0.0, side);
            final card = open && art != null;
            final edge = card ? 8.0 : pad;
            // The picture stands clear of buttons beside the title.
            final shift = bar ? 0.0 : actions.length * 52.0;
            // Words never run under the buttons.
            final clear = art == null
                ? math.max(60.0, shift + 16)
                : 118 + shift;
            Widget inset(Widget w) => Padding(
              padding: EdgeInsets.symmetric(horizontal: pad),
              child: w,
            );
            final head = <Widget>[
              if (title != null || header != null || top != null)
                Container(
                  clipBehavior: Clip.antiAlias,
                  margin: card
                      ? EdgeInsets.fromLTRB(pad + 12, 0, pad + 12, 4)
                      : null,
                  padding: card
                      ? const EdgeInsets.only(top: 12)
                      : (wide ? const EdgeInsets.only(bottom: 8) : null),
                  decoration: card
                      ? BoxDecoration(
                          color: c.tone(tone).tint,
                          borderRadius: R.all,
                        )
                      : BoxDecoration(color: head_),
                  child: OnColour(
                    tone,
                    child: Stack(
                      children: [
                        if (doodles.isNotEmpty &&
                            art == null &&
                            (bar || actions.isEmpty))
                          Positioned(
                            top: bar ? 2 : 14,
                            right: edge + 20,
                            child: Doodle(doodles.first, size: open ? 56 : 44),
                          ),
                        if (art != null)
                          Positioned(
                            right: edge + 14 + shift,
                            bottom: 0,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight: card ? 124 : 96,
                              ),
                              child: FittedBox(
                                alignment: Alignment.bottomRight,
                                child: art,
                              ),
                            ),
                          ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: edge),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: art == null ? 0 : (card ? 128 : 100),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ?header,
                                if (title != null)
                                  Padding(
                                    padding: EdgeInsets.fromLTRB(
                                      gutter,
                                      bar ? (wide ? 8 : 0) : 16,
                                      clear,
                                      lead == null ? 16 : 2,
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (up != null) ...[
                                          IconAct(
                                            Ph.arrowLeft,
                                            'Back',
                                            () => context.canPop()
                                                ? context.pop()
                                                : context.go(up),
                                            round: true,
                                          ),
                                          gap(8),
                                        ],
                                        Flexible(
                                          child: Padding(
                                            padding: EdgeInsets.only(
                                              top: up == null ? 0 : 8,
                                            ),
                                            child: Semantics(
                                              header: true,
                                              child: Text(
                                                title!,
                                                style: open
                                                    ? T.display.copyWith(
                                                        fontSize: 32,
                                                        height: 1.12,
                                                        color: c.ink,
                                                      )
                                                    : T.title.copyWith(
                                                        color: c.ink,
                                                      ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                if (lead != null)
                                  Padding(
                                    // Under the title, not the button.
                                    padding: EdgeInsets.fromLTRB(
                                      gutter + (up == null ? 0 : 56),
                                      0,
                                      clear,
                                      16,
                                    ),
                                    child: Text(
                                      lead!,
                                      style: (open ? T.body : T.small).copyWith(
                                        color: c.soft,
                                      ),
                                    ),
                                  ),
                                if (top != null)
                                  Padding(
                                    padding: EdgeInsets.only(
                                      left: card && up != null ? 56 : 0,
                                    ),
                                    child: top,
                                  ),
                              ],
                            ),
                          ),
                        ),
                        if (!bar && actions.isNotEmpty)
                          Positioned(
                            top: 12,
                            right: edge + 12,
                            child: Row(
                              children: [
                                for (final (i, a) in actions.indexed) ...[
                                  if (i > 0) gap(8),
                                  a,
                                ],
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              seam == null ? SheetEdge(tone) : Seam(tone, seam!),
            ];
            return Stack(
              children: [
                // Behind the seam between the bar and the title.
                if (!wide)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: safe.top + (bar ? 53 : 1),
                    child: ColoredBox(color: head_),
                  ),
                Column(
                  children: [
                    Container(
                      color: head_,
                      padding: EdgeInsets.only(
                        top: safe.top + (wide ? (bar ? 12 : 16) : 0),
                      ),
                      child: OnColour(
                        tone,
                        child: inset(
                          bar
                              ? Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    8,
                                    4,
                                    8,
                                    0,
                                  ),
                                  child: Row(
                                    children: [
                                      if (back)
                                        IconAct(
                                          Ph.arrowLeft,
                                          'Back',
                                          () => context.canPop()
                                              ? context.pop()
                                              : context.go(home),
                                          round: true,
                                        ),
                                      if (who != null)
                                        Expanded(child: who!)
                                      else
                                        const Spacer(),
                                      for (final (i, a) in actions.indexed) ...[
                                        if (i > 0) gap(8),
                                        a,
                                      ],
                                    ],
                                  ),
                                )
                              : const SizedBox(width: double.infinity),
                        ),
                      ),
                    ),
                    Expanded(
                      child: fill == null
                          ? ListView(
                              controller: controller,
                              padding: EdgeInsets.only(
                                bottom: 40 + (bottom == null ? safe.bottom : 0),
                              ),
                              children: [
                                ...head,
                                for (final w in children) inset(w),
                              ],
                            )
                          : CustomScrollView(
                              physics: const ClampingScrollPhysics(),
                              slivers: [
                                for (final w in head)
                                  SliverToBoxAdapter(child: w),
                                SliverFillRemaining(child: inset(fill!)),
                              ],
                            ),
                    ),
                    if (bottom != null)
                      Container(
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: wide
                              ? null
                              : const BorderRadius.vertical(
                                  top: Radius.circular(R.md),
                                ),
                          boxShadow: lift(c),
                        ),
                        child: SafeArea(
                          top: false,
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              gutter + pad,
                              8,
                              gutter + pad,
                              8,
                            ),
                            child: bottom,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The colour of the person in view. Pages that belong to nobody in particular,
/// such as Learn, Records and Settings, wear it too, so the colour does not
/// jump while moving about.
class Hue extends InheritedWidget {
  const Hue(this.tone, {super.key, required super.child});
  final ToneName tone;
  static ToneName over(BuildContext context, ToneName own) =>
      own == ToneName.plain || own == ToneName.care
      ? context.dependOnInheritedWidgetOfExactType<Hue>()?.tone ?? own
      : own;
  @override
  bool updateShouldNotify(Hue old) => old.tone != tone;
}

/// Where "back" leads from a main page: the first page of that side. The first
/// page itself, and pages outside the app proper, have none.
String? _upFrom(BuildContext context) {
  final at = GoRouter.maybeOf(context) == null
      ? ''
      : GoRouterState.of(context).uri.path;
  final first = switch (at.split('/').elementAtOrNull(1)) {
    'f' => '/f/today',
    'p' => '/p/today',
    'o' => '/o/overview',
    _ => null,
  };
  return first == at ? null : first;
}

/// How wide the main pages are on a desktop.
const deskWidth = 1080.0;

/// The colour of the page in view, so that the desktop menu can wear it too.
final frameTone = ValueNotifier<ToneName?>(null);

/// Tells the menu what colour this page is, unless another page covers it.
void wearTone(BuildContext context, ToneName tone) {
  if (!InFrame.of(context) || !(ModalRoute.isCurrentOf(context) ?? true)) {
    return;
  }
  if (frameTone.value == tone) return;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (context.mounted && (ModalRoute.isCurrentOf(context) ?? true)) {
      frameTone.value = tone;
    }
  });
}

/// The ground a title stands on: a soft shade of the page's colour on a phone,
/// and the page itself beside the desktop menu.
Color headOf(BuildContext context, ToneName tone) =>
    context.isWide && InFrame.of(context)
    ? context.base.ground
    : context.base.tone(tone).tint;

/// Where the coloured frame ends and the page begins: a sheet with round
/// corners, one against the desktop menu and two on a phone.
class SheetEdge extends StatelessWidget {
  const SheetEdge(this.tone, {super.key, this.height = 24});
  final ToneName tone;

  /// Null fills the room there is.
  final double? height;
  static const _round = Radius.circular(R.md);
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    // Beside the menu there is no edge to round off.
    height: height != null && context.isWide && InFrame.of(context)
        ? 4
        : height,
    color: headOf(context, tone),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.c.ground,
        borderRadius: InFrame.of(context)
            ? const BorderRadius.only(topLeft: _round)
            : const BorderRadius.vertical(top: _round),
      ),
    ),
  );
}

/// Joins the coloured top of a page to the sheet under it, with [child] across
/// the line between them.
class Seam extends StatelessWidget {
  const Seam(this.tone, this.child, {super.key});
  final ToneName tone;
  final Widget child;
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ColoredBox(
                color: headOf(context, tone),
                child: const SizedBox.expand(),
              ),
            ),
            Expanded(child: SheetEdge(tone, height: null)),
          ],
        ),
      ),
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: deskWidth),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: child,
          ),
        ),
      ),
    ],
  );
}

/// Whether [Cols] has room for its second column on a page beside the menu.
/// What a phone keeps in a bar at the foot then stands in that column.
bool twoCols(BuildContext context) => MediaQuery.sizeOf(context).width >= 1120;

/// Goes to the second column of [Cols] on a desktop.
class Side extends StatelessWidget {
  const Side(this.child, {super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => child;
}

/// One list on a phone, in the order given. On a desktop anything marked
/// [Side] moves to a narrower column beside the rest.
class Cols extends StatelessWidget {
  const Cols(this.children, {super.key, this.flex = 5});
  final List<Widget> children;

  /// The share of the first column, out of nine.
  final int flex;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) {
      Widget list(Iterable<Widget> x) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [...x],
      );
      final side = children.whereType<Side>();
      if (box.maxWidth < 860 || side.isEmpty) return list(children);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: flex, child: list(children.where((x) => x is! Side))),
          Expanded(flex: 9 - flex, child: list(side)),
        ],
      );
    },
  );
}

/// The one shadow in the app, for things that float above the page.
List<BoxShadow> lift(Palette c) => [
  BoxShadow(
    color: Palette.day.ink.withValues(alpha: .06),
    blurRadius: 12,
    offset: const Offset(0, 2),
  ),
];

class Pad extends StatelessWidget {
  const Pad({super.key, required this.child, this.top = 0, this.bottom = 0});
  final Widget child;
  final double top, bottom;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(gutter, top, gutter, bottom),
    child: child,
  );
}

class Rule extends StatelessWidget {
  const Rule({super.key, this.indent = gutter});
  final double indent;
  @override
  Widget build(BuildContext context) => Divider(
    height: 1,
    thickness: 1,
    indent: indent,
    endIndent: gutter,
    color: context.c.line,
  );
}

class Section extends StatelessWidget {
  const Section(
    this.title, {
    super.key,
    this.action,
    this.onAction,
    required this.children,
    this.top = 18,
  });
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final List<Widget> children;
  final double top;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        // The action is taller than the words, so it takes up the space around
        // them. Headings with and without one then stand level.
        padding: EdgeInsets.fromLTRB(
          gutter,
          action == null ? top : math.max(0, top - 12),
          gutter - 8,
          action == null ? 12 : 0,
        ),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 24),
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    style: T.head.copyWith(color: context.c.ink),
                  ),
                ),
              ),
            ),
            if (action != null) Quiet(action!, onAction),
          ],
        ),
      ),
      ...children,
    ],
  );
}

/// Things of one kind, together on one card.
class Rows extends StatelessWidget {
  const Rows(this.children, {super.key, this.indent = gutter});
  final List<Widget> children;
  final double indent;
  @override
  Widget build(BuildContext context) => children.isEmpty
      ? const SizedBox.shrink()
      : Tile(
          pad: 0,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, w) in children.indexed) ...[
                  if (i > 0)
                    Rule(indent: indent > 40 ? indent - 15 : indent - 4),
                  w,
                ],
              ],
            ),
          ),
        );
}

/// A heading that opens to show what is under it.
class Fold extends StatefulWidget {
  const Fold(
    this.title, {
    super.key,
    required this.child,
    this.count,
    this.open = false,
  });
  final String title;
  final int? count;
  final bool open;
  final Widget child;
  @override
  State<Fold> createState() => _FoldState();
}

class _FoldState extends State<Fold> {
  late bool open = widget.open;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: open,
          child: InkWell(
            onTap: () => setState(() => open = !open),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: T.strong.copyWith(color: c.ink),
                    ),
                  ),
                  if (widget.count != null)
                    Text(
                      '${widget.count}',
                      style: T.label.copyWith(color: c.faint),
                    ),
                  const SizedBox(width: 10),
                  RotatedBox(
                    quarterTurns: open ? 2 : 0,
                    child: Icon(Ph.caretDown, size: 18, color: c.soft),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (open) widget.child,
        const Rule(),
      ],
    );
  }
}

/// One line that opens to show the things it names. Keeps a page short: what
/// is not needed every day waits in here.
class More extends StatefulWidget {
  const More(
    this.title,
    this.sub, {
    super.key,
    required this.icon,
    required this.child,
    this.tone = ToneName.plain,
    this.roomy = false,
  });

  /// Starts open on a desktop, where there is room for what is inside.
  final bool roomy;
  final String title, sub;
  final IconData icon;
  final ToneName tone;
  final Widget child;
  @override
  State<More> createState() => _MoreState();
}

class _MoreState extends State<More> {
  bool? _open;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final open = _open ?? (widget.roomy && context.isWide);
    return Tile(
      pad: 0,
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: open,
            child: Item(
              lead: Glyph(widget.icon, tone: widget.tone, size: 42),
              title: widget.title,
              sub: widget.sub,
              trail: RotatedBox(
                quarterTurns: open ? 2 : 0,
                child: Icon(Ph.caretDown, size: 18, color: c.soft),
              ),
              onTap: () => setState(() => _open = !open),
            ),
          ),
          if (open) ...[const Rule(indent: gutter - 4), widget.child],
        ],
      ),
    );
  }
}

/// A white card. Everything that is not a picture or a colour sits on one.
class Tile extends StatelessWidget {
  const Tile({
    super.key,
    required this.child,
    this.onTap,
    this.pad = 14,
    this.color,
    this.margin = const EdgeInsets.symmetric(horizontal: 12),
    this.doodle,
    this.label,
  });
  final Widget child;
  final VoidCallback? onTap;
  final double pad;
  final Color? color;
  final EdgeInsets margin;

  /// One small drawing in the corner.
  final Dood? doodle;
  final String? label;
  @override
  Widget build(BuildContext context) => Padding(
    padding: margin,
    child: Semantics(
      button: onTap != null,
      label: label,
      excludeSemantics: label != null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: R.all,
          boxShadow: color == null ? lift(context.c) : null,
        ),
        child: Material(
          color: color ?? context.c.surface,
          borderRadius: BorderRadius.circular(R.md),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                if (doodle != null)
                  Positioned(
                    right: 12,
                    bottom: 10,
                    child: Doodle(doodle!, size: 40),
                  ),
                // Words keep clear of the drawing in the corner.
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    pad,
                    pad,
                    pad + (doodle == null ? 0 : 40),
                    pad,
                  ),
                  child: child,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class Item extends StatelessWidget {
  const Item({
    super.key,
    required this.title,
    this.sub,
    this.note,
    this.lead,
    this.trail,
    this.onTap,
    this.go = false,
    this.strike = false,
    this.noteLines,
    this.flag,
  });
  final String title;

  /// A small amber label over the title, for what is overdue.
  final String? flag;
  final String? sub, note;

  /// Cuts a long note after this many lines.
  final int? noteLines;
  final Widget? lead, trail;
  final VoidCallback? onTap;

  /// Shows the arrow that says "this opens something".
  final bool go, strike;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            if (lead != null) ...[lead!, gap(12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (flag != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: c.lateTint,
                        borderRadius: BorderRadius.circular(R.sm),
                      ),
                      child: Text(
                        flag!,
                        style: T.label.copyWith(color: c.late),
                      ),
                    ),
                  Text(
                    title,
                    style: T.strong.copyWith(
                      color: strike ? c.faint : c.ink,
                      decoration: strike ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (sub != null && sub!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(sub!, style: T.small.copyWith(color: c.soft)),
                    ),
                  if (note != null && note!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        note!,
                        maxLines: noteLines,
                        overflow: noteLines == null
                            ? null
                            : TextOverflow.ellipsis,
                        style: T.small.copyWith(color: c.faint),
                      ),
                    ),
                ],
              ),
            ),
            if (trail != null) ...[gap(12), trail!],
            if (go) ...[gap(8), Icon(Ph.caretRight, size: 18, color: c.faint)],
          ],
        ),
      ),
    );
  }
}

/// Icon on a soft square of its colour.
class Glyph extends StatelessWidget {
  const Glyph(
    this.icon, {
    super.key,
    this.tone = ToneName.plain,
    this.size = 36,
  });
  final IconData icon;
  final ToneName tone;
  final double size;
  @override
  Widget build(BuildContext context) {
    final t = context.c.tone(Wearing.or(context, tone));
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: t.tint, borderRadius: R.all),
      child: Icon(icon, size: size * .54, color: t.deep),
    );
  }
}

class Btn extends StatelessWidget {
  const Btn(
    this.label,
    this.onTap, {
    super.key,
    this.icon,
    this.second = false,
    this.danger = false,
    this.small = false,
    this.wide = true,
  });
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool second, danger, small, wide;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final off = onTap == null;
    final fill = second ? c.band : (danger ? c.danger : c.ink);
    final ink = second
        ? (danger ? c.danger : c.ink)
        : (danger ? c.surface : c.onAction);
    final b = TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        backgroundColor: off ? c.band : fill,
        disabledBackgroundColor: c.band,
        foregroundColor: ink,
        disabledForegroundColor: c.faint,
        minimumSize: Size(small ? 0 : 64, small ? 40 : 46),
        tapTargetSize: MaterialTapTargetSize.padded,
        padding: EdgeInsets.symmetric(horizontal: small ? 16 : 20, vertical: 8),
        shape: R.shape,
        textStyle: small ? T.label : T.strong,
      ),
      child: Row(
        mainAxisSize: wide && !small ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon, size: 18), gap(8)],
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ],
      ),
    );
    return b;
  }
}

class Quiet extends StatelessWidget {
  const Quiet(this.label, this.onTap, {super.key, this.danger = false});
  final String label;
  final VoidCallback? onTap;
  final bool danger;
  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: TextButton.styleFrom(
      foregroundColor: danger
          ? context.c.danger
          : context.c.tone(Wearing.of(context)).deep,
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      textStyle: T.label,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(R.sm)),
    ),
    child: Text(label),
  );
}

class IconAct extends StatelessWidget {
  const IconAct(
    this.icon,
    this.label,
    this.onTap, {
    super.key,
    this.badge = 0,
    this.round = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final int badge;

  /// On a small white square.
  final bool round;
  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: badge > 0 ? '$label, $badge new' : label,
    onPressed: onTap,
    constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
    style: round
        ? IconButton.styleFrom(
            backgroundColor: context.c.surface,
            minimumSize: const Size(38, 38),
            maximumSize: const Size(38, 38),
            padding: EdgeInsets.zero,
            tapTargetSize: MaterialTapTargetSize.padded,
            shape: RoundedRectangleBorder(
              borderRadius: R.all,
              side: BorderSide(color: context.c.line),
            ),
          )
        : null,
    icon: Badge(
      isLabelVisible: badge > 0,
      backgroundColor: context.c.action,
      textColor: context.c.onAction,
      label: Text('$badge', textScaler: TextScaler.noScaling),
      child: Icon(icon, size: round ? 19 : 22, color: context.c.ink),
    ),
  );
}

class Pick extends StatelessWidget {
  const Pick(
    this.label,
    this.on,
    this.onTap, {
    super.key,
    this.icon,
    this.drop = false,
  });

  /// Opens a list of choices, so it ends with a small arrow.
  final bool drop;
  final String label;
  final bool on;
  final VoidCallback? onTap;
  final IconData? icon;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      button: true,
      selected: on,
      child: Material(
        color: on ? c.ink : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(R.md),
          side: BorderSide(color: on ? c.ink : c.line, width: 1.2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: on ? c.onAction : c.soft),
                    gap(8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      style: T.label.copyWith(
                        fontSize: 14,
                        color: on
                            ? c.onAction
                            : (onTap == null ? c.faint : c.ink),
                      ),
                    ),
                  ),
                  if (drop) ...[
                    gap(8),
                    Icon(
                      Ph.caretDown,
                      size: 14,
                      color: on ? c.onAction : c.soft,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One-line, swipeable set of choices.
class PickRow extends StatelessWidget {
  const PickRow(this.children, {super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => context.isWide
      // A mouse cannot swipe, so every choice has to be in sight.
      ? Pad(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Wrap(spacing: 8, runSpacing: 8, children: children),
          ),
        )
      : SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: gutter),
          child: Row(
            children: [
              for (final (i, w) in children.indexed) ...[if (i > 0) gap(8), w],
            ],
          ),
        );
}

class Tag extends StatelessWidget {
  const Tag(this.label, {super.key, this.tone = ToneName.plain}) : late = false;

  /// Amber, for something whose day has passed. Red stays for danger.
  const Tag.late(this.label, {super.key}) : tone = ToneName.plain, late = true;
  final String label;
  final ToneName tone;
  final bool late;
  @override
  Widget build(BuildContext context) {
    final t = context.c.tone(tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: late ? context.c.lateTint : t.tint,
        borderRadius: BorderRadius.circular(R.md),
      ),
      child: Text(
        label,
        style: T.label.copyWith(color: late ? context.c.late : t.deep),
      ),
    );
  }
}

/// Tinted panel for the one thing on a page that must not be missed.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.tone = ToneName.plain,
    this.pad = 14,
    this.onTap,
  });
  final Widget child;
  final ToneName tone;
  final double pad;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Material(
      color: context.c.tone(tone).tint,
      borderRadius: BorderRadius.circular(R.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: EdgeInsets.all(pad), child: child),
      ),
    ),
  );
}

class Note extends StatelessWidget {
  const Note(this.text, {super.key, this.tone = ToneName.plain, this.icon});
  final String text;
  final ToneName tone;
  final IconData? icon;
  @override
  Widget build(BuildContext context) {
    final t = context.c.tone(tone);
    return Panel(
      tone: tone,
      pad: 12,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? Ph.info, size: 20, color: t.deep),
          gap(8),
          Expanded(
            child: Text(text, style: T.small.copyWith(color: context.c.ink)),
          ),
        ],
      ),
    );
  }
}

class Blank extends StatelessWidget {
  const Blank(
    this.title,
    this.text, {
    super.key,
    this.action,
    this.onAction,
    this.doodle = Dood.boat,
  });
  final String title, text;
  final String? action;
  final VoidCallback? onAction;
  final Dood doodle;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(28, 16, 28, 16),
    child: Column(
      children: [
        Container(
          width: 80,
          height: 80,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: context.c.tone(Wearing.of(context)).tint,
            borderRadius: R.all,
          ),
          child: Doodle(doodle, size: 52),
        ),
        gap(16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: T.head.copyWith(color: context.c.ink),
        ),
        gap(4),
        Text(
          text,
          textAlign: TextAlign.center,
          style: T.body.copyWith(color: context.c.soft),
        ),
        if (action != null) ...[gap(16), Btn(action!, onAction, small: true)],
      ],
    ),
  );
}

class Labelled extends StatelessWidget {
  const Labelled(this.label, this.child, {super.key, this.help});
  final String label;
  final String? help;
  final Widget child;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: T.label.copyWith(fontSize: 15, color: context.c.ink),
        ),
        if (help != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(help!, style: T.small.copyWith(color: context.c.faint)),
          ),
        gap(8),
        child,
      ],
    ),
  );
}

class Input extends StatelessWidget {
  const Input(
    this.ctrl, {
    super.key,
    this.hint,
    this.lines = 1,
    this.type,
    this.error,
    this.onChanged,
    this.prefix,
    this.suffix,
    this.max,
    this.label,
    this.onDone,
    this.focus = false,
    this.hidden = false,
    this.autofill,
    this.node,
    this.grow = false,
  });
  final TextEditingController ctrl;
  final String? hint, error, prefix, suffix, label;
  final int lines;
  final int? max;
  final TextInputType? type;
  final ValueChanged<String>? onChanged, onDone;
  final bool focus, hidden;
  final FocusNode? node;

  /// One line that grows with a longer text. Enter still finishes.
  final bool grow;
  final List<String>? autofill;
  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: TextField(
      controller: ctrl,
      focusNode: node,
      autofocus: focus,
      obscureText: hidden,
      autocorrect: !hidden && type != TextInputType.emailAddress,
      enableSuggestions: !hidden,
      autofillHints: autofill,
      minLines: lines,
      maxLines: grow ? 5 : (lines == 1 ? 1 : lines + 3),
      textInputAction: grow ? TextInputAction.send : null,
      maxLength: max,
      keyboardType: grow ? TextInputType.text : type,
      onChanged: onChanged,
      onSubmitted: onDone,
      style: T.body.copyWith(color: context.c.ink),
      decoration: InputDecoration(
        hintText: hint,
        errorText: error,
        prefixText: prefix,
        suffixText: suffix,
        counterText: '',
      ),
    ),
  );
}

class DateField extends StatelessWidget {
  const DateField(
    this.value,
    this.onPick, {
    super.key,
    required this.first,
    required this.last,
    this.hint = 'Choose a date',
    required this.show,
  });
  final DateTime? value;
  final ValueChanged<DateTime> onPick;
  final DateTime first, last;
  final String hint;
  final String Function(DateTime) show;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(R.md),
        side: BorderSide(color: c.line, width: 1.4),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          var init = value ?? DateTime.now();
          if (init.isBefore(first)) init = first;
          if (init.isAfter(last)) init = last;
          final d = await showDatePicker(
            context: context,
            initialDate: init,
            firstDate: first,
            lastDate: last,
          );
          if (d != null) onPick(d);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Ph.calendarBlank, size: 20, color: c.soft),
              gap(8),
              Expanded(
                child: Text(
                  value == null ? hint : show(value!),
                  style: T.body.copyWith(
                    color: value == null ? c.faint : c.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A figure with its meaning under it.
class Figure extends StatelessWidget {
  const Figure(this.value, this.label, {super.key, this.tone});
  final String value, label;
  final ToneName? tone;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: T.title.copyWith(
              color: tone == null ? c.ink : c.tone(tone!).deep,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        Text(label, style: T.small.copyWith(color: c.soft)),
      ],
    );
  }
}

/// Figures side by side with rules between, like a ledger.
class Figures extends StatelessWidget {
  const Figures(this.items, {super.key});
  final List<Figure> items;
  @override
  Widget build(BuildContext context) =>
      Tile(pad: 0, child: LayoutBuilder(builder: _build));

  Widget _build(BuildContext context, BoxConstraints box) {
    final per = box.maxWidth < 420 && items.length > 3 ? 2 : items.length;
    return Column(
      children: [
        for (var i = 0; i < items.length; i += per)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = i; j < i + per; j++) ...[
                    if (j > i) VerticalDivider(width: 1, color: context.c.line),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          left: j == i || per < 4 || box.maxWidth > 420
                              ? gutter
                              : 12,
                          right: j == i + per - 1 ? gutter : 8,
                        ),
                        child: j < items.length ? items[j] : null,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class Stars extends StatelessWidget {
  const Stars(this.value, {super.key, this.size = 16, this.onPick});
  final double value;
  final double size;
  final ValueChanged<int>? onPick;
  @override
  Widget build(BuildContext context) => Semantics(
    label: '${value.toStringAsFixed(1)} out of 5',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          if (onPick == null)
            Icon(
              value >= i - .25 ? PhFill.star : Ph.star,
              size: size,
              color: context.c.ink,
            )
          else
            IconButton(
              tooltip: '$i out of 5',
              onPressed: () => onPick!(i),
              icon: Icon(
                value >= i ? PhFill.star : Ph.star,
                size: size,
                color: context.c.ink,
              ),
            ),
      ],
    ),
  );
}

Future<X?> sheet<X>(
  BuildContext context, {
  required String title,
  required Widget Function(BuildContext, StateSetter) body,
}) => showModalBottomSheet<X>(
  // From the navigator, so that a sheet opened out of a coloured header is not
  // drawn in the header's white-on-colour.
  context: Navigator.of(context, rootNavigator: true).context,
  isScrollControlled: true,
  useSafeArea: true,
  useRootNavigator: true,
  builder: (context) => StatefulBuilder(
    builder: (context, set) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(gutter, 8, gutter, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: context.c.line,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: T.head.copyWith(color: context.c.ink),
                  ),
                ),
                IconAct(Ph.x, 'Close', () => Navigator.pop(context)),
              ],
            ),
            gap(8),
            body(context, set),
          ],
        ),
      ),
    ),
  ),
);

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String text,
  required String yes,
  String no = 'Go back',
  bool danger = false,
}) async =>
    await sheet<bool>(
      context,
      title: title,
      body: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(text, style: T.body.copyWith(color: context.c.soft)),
          gap(20),
          Btn(yes, () => Navigator.pop(context, true), danger: danger),
          gap(8),
          Btn(no, () => Navigator.pop(context, false), second: true),
        ],
      ),
    ) ??
    false;

void say(
  BuildContext context,
  String text, {
  String? undo,
  VoidCallback? onUndo,
}) {
  // A small tap in the hand, for someone not looking at the screen.
  unawaited(HapticFeedback.lightImpact());
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        width: MediaQuery.sizeOf(context).width < 460
            ? MediaQuery.sizeOf(context).width - 32
            : 420,
        content: Text(text),
        duration: Duration(seconds: undo == null ? 4 : 5),
        // Flutter keeps a message with a button open for good unless told
        // otherwise. Only someone using a screen reader needs that.
        persist: undo != null && MediaQuery.accessibleNavigationOf(context),
        action: undo == null
            ? null
            : SnackBarAction(label: undo, onPressed: onUndo ?? () {}),
      ),
    );
}

/// Two columns when there is room, one when there is not.
class Columns extends StatelessWidget {
  const Columns({
    super.key,
    required this.left,
    required this.right,
    this.at = 820,
  });
  final List<Widget> left, right;
  final double at;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) => box.maxWidth < at
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [...left, ...right],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 11,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: left,
                ),
              ),
              gap(24),
              Expanded(
                flex: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: right,
                ),
              ),
            ],
          ),
  );
}
