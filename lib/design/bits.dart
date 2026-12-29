import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'kit.dart';

/// Cards of different heights, packed into as many columns as fit.
class Bento extends StatelessWidget {
  const Bento(this.children, {super.key, this.min = 150, this.gapSize = 8});
  final List<Widget> children;
  final double min, gapSize;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: LayoutBuilder(
      builder: (_, box) {
        final k = MediaQuery.textScalerOf(context).scale(16) / 16;
        final n = (box.maxWidth / (min * math.max(1, k * .82))).floor().clamp(
          1,
          // Two cells fill the width between them.
          math.max<int>(1, math.min<int>(4, children.length)),
        );
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < n; i++) ...[
              if (i > 0) gap(gapSize),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var j = i; j < children.length; j += n) ...[
                      if (j >= n) gap(gapSize),
                      children[j],
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    ),
  );
}

/// One living fact: what it is, how it stands, and a picture of it.
class Cell extends StatelessWidget {
  const Cell(
    this.title, {
    super.key,
    this.value,
    this.sub,
    this.tone,
    this.doodle,
    this.child,
    this.onTap,
    this.icon,
    this.tall = false,
  });
  final String title;
  final String? value, sub;

  /// Fills the card. Left out, the card is white.
  final ToneName? tone;
  final Dood? doodle;
  final Widget? child;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool tall;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Tile(
      margin: EdgeInsets.zero,
      pad: 12,
      color: tone == null ? null : c.tone(tone!).bold,
      doodle: doodle,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: tall ? 122 : 74,
          minWidth: double.infinity,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: c.ink),
                  gap(8),
                ],
                Expanded(
                  child: Text(
                    title,
                    style: T.label.copyWith(fontSize: 14.5, color: c.ink),
                  ),
                ),
              ],
            ),
            if (value != null) ...[
              gap(8),
              Text(
                value!,
                style: T.title.copyWith(
                  fontSize: 21,
                  height: 1.1,
                  color: c.ink,
                ),
              ),
            ],
            if (sub != null) ...[
              gap(4),
              Text(
                sub!,
                style: T.small.copyWith(
                  height: 1.3,
                  color: tone == null ? c.soft : c.ink,
                ),
              ),
            ],
            if (child != null) ...[gap(8), child!],
          ],
        ),
      ),
    );
  }
}

/// One big button: a picture, a word or two, and how things stand.
class Choice {
  const Choice(
    this.icon,
    this.label,
    this.onTap, {
    this.sub,
    this.tone = ToneName.plain,
    this.badge = 0,
  });
  final IconData icon;
  final String label;
  final String? sub;
  final ToneName tone;
  final VoidCallback onTap;
  final int badge;
}

/// Boxes of one size, as many beside each other as fit, each row as tall as
/// its tallest.
class Even extends StatelessWidget {
  const Even(this.children, {super.key, this.least = 160, this.most = 5});
  final List<Widget> children;
  final double least;
  final int most;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: LayoutBuilder(
      builder: (_, box) {
        final k = MediaQuery.textScalerOf(context).scale(16) / 16;
        final n = (box.maxWidth / (least * math.max(1, k * .82))).floor().clamp(
          1,
          most,
        );
        return Column(
          children: [
            for (var i = 0; i < children.length; i += n) ...[
              if (i > 0) gap(8),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var j = i; j < i + n; j++) ...[
                      if (j > i) gap(8),
                      Expanded(
                        child: j < children.length
                            ? children[j]
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    ),
  );
}

/// Big buttons of one size, two beside each other on a phone.
class Choices extends StatelessWidget {
  const Choices(this.list, {super.key, this.most = 4});
  final List<Choice> list;

  /// The most beside each other, however wide the screen.
  final int most;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: LayoutBuilder(
      builder: (_, box) {
        final k = MediaQuery.textScalerOf(context).scale(16) / 16;
        final fit = (box.maxWidth / (152 * math.max(1, k * .85))).floor();
        // Never one button alone on the last line of a wide screen.
        final free = fit >= 4 && list.length % 4 != 1
            ? 4
            : (context.isWide && fit >= 3 && list.length % 3 == 1
                  ? 2
                  : fit.clamp(1, 3));
        final n = math.min(free, most);
        return Column(
          children: [
            for (var i = 0; i < list.length; i += n) ...[
              if (i > 0) gap(8),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var j = i; j < math.min(i + n, list.length); j++) ...[
                      if (j > i) gap(8),
                      Expanded(child: _Choice(list[j])),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    ),
  );
}

class _Choice extends StatelessWidget {
  const _Choice(this.x);
  final Choice x;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Tile(
      margin: EdgeInsets.zero,
      pad: 12,
      color: x.tone == ToneName.alert ? c.tone(x.tone).bold : null,
      onTap: x.onTap,
      child: _ChoiceFace(x),
    );
  }
}

/// A [Choice] without a card of its own, for a card that holds several.
class ChoiceCell extends StatelessWidget {
  const ChoiceCell(this.x, {super.key, this.tall = false});
  final Choice x;

  /// The picture above the word, for three beside each other on a phone.
  final bool tall;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Material(
      color: x.tone == ToneName.alert
          ? context.c.tone(x.tone).bold
          : Colors.transparent,
      child: InkWell(
        onTap: x.onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: tall
              ? Column(
                  children: [
                    _Spot(x),
                    gap(8),
                    Text(
                      x.label,
                      textAlign: TextAlign.center,
                      style: T.label.copyWith(
                        fontSize: 14,
                        color: context.c.ink,
                      ),
                    ),
                  ],
                )
              : _ChoiceFace(x),
        ),
      ),
    ),
  );
}

/// The things most needed on a page, in one card of cells: all in a row on a
/// desktop, two by two on a phone, or three in a row when there are three.
class OneCard extends StatelessWidget {
  const OneCard(this.list, {super.key});
  final List<Choice> list;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final k = MediaQuery.textScalerOf(context).scale(16) / 16;
    return LayoutBuilder(
      builder: (_, box) {
        final wide = box.maxWidth >= 720;
        final tall =
            !wide && list.length == 3 && k <= 1.2 && box.maxWidth >= 290;
        final n = wide
            ? (list.length > 4 && box.maxWidth < 960 ? 3 : list.length)
            : tall
            ? 3
            : (box.maxWidth / (k > 1.2 ? k : 1) < 300 ? 1 : 2);
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(R.md),
            boxShadow: lift(c),
          ),
          child: Material(
            color: c.surface,
            borderRadius: BorderRadius.circular(R.md),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < list.length; i += n) ...[
                  if (i > 0) Divider(height: 1, thickness: 1, color: c.line),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (j, x) in list.skip(i).take(n).indexed) ...[
                          if (j > 0)
                            VerticalDivider(
                              width: 1,
                              thickness: 1,
                              color: c.line,
                            ),
                          Expanded(child: ChoiceCell(x, tall: tall)),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The picture of a choice, with the number that waits behind it.
class _Spot extends StatelessWidget {
  const _Spot(this.x);
  final Choice x;
  @override
  Widget build(BuildContext context) => Badge(
    isLabelVisible: x.badge > 0,
    backgroundColor: context.c.action,
    textColor: context.c.onAction,
    label: Text('${x.badge}', textScaler: TextScaler.noScaling),
    child: Glyph(x.icon, tone: x.tone, size: 42),
  );
}

class _ChoiceFace extends StatelessWidget {
  const _ChoiceFace(this.x);
  final Choice x;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(
      children: [
        _Spot(x),
        gap(12),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                x.label,
                style: T.strong.copyWith(height: 1.15, color: c.ink),
              ),
              if (x.sub != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    x.sub!,
                    style: T.small.copyWith(
                      height: 1.2,
                      color: x.tone == ToneName.alert ? c.ink : c.soft,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Cards side by side, to be swiped. All are as tall as the tallest.
class Deck extends StatelessWidget {
  const Deck(this.children, {super.key, this.width = 284});
  final List<Widget> children;
  final double width;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) {
      final one = children.length == 1;
      final w = one ? box.maxWidth - 24 : math.min(width, box.maxWidth - 56);
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, x) in children.indexed) ...[
                if (i > 0) gap(8),
                SizedBox(width: w, child: x),
              ],
            ],
          ),
        ),
      );
    },
  );
}

/// A round button with a word under it.
class Bubble extends StatelessWidget {
  const Bubble(
    this.label,
    this.icon,
    this.tone,
    this.onTap, {
    super.key,
    this.size = 62,
    this.width = 84,
    this.doodle,
  });
  final String label;
  final IconData icon;
  final ToneName tone;
  final VoidCallback onTap;
  final double size, width;

  /// Drawn in place of the icon.
  final Dood? doodle;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(R.md),
        child: SizedBox(
          width: width,
          child: Column(
            children: [
              gap(4),
              Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.tone(tone).bold,
                  shape: BoxShape.circle,
                ),
                child: doodle != null
                    ? Doodle(
                        doodle!,
                        size: size * .56,
                        color: c.ink.withValues(alpha: .7),
                      )
                    : Icon(icon, size: size * .46, color: c.ink),
              ),
              gap(8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: T.small.copyWith(
                  fontSize: 14,
                  height: 1.2,
                  fontWeight: FontWeight.w400,
                  color: c.ink,
                ),
              ),
              gap(8),
            ],
          ),
        ),
      ),
    );
  }
}

/// A line that only shows which way things are going.
class Spark extends StatelessWidget {
  const Spark(this.values, {super.key, this.tone = ToneName.plain, this.low});
  final List<double> values;

  /// A second line, such as the lower blood pressure number.
  final List<double>? low;
  final ToneName tone;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: const Size(double.infinity, 46),
      painter: _Spark(
        [values, ?low],
        context.c.tone(tone).mark,
        context.c.surface,
      ),
    ),
  );
}

class _Spark extends CustomPainter {
  _Spark(this.sets, this.color, this.back);
  final List<List<double>> sets;
  final Color color, back;
  @override
  void paint(Canvas canvas, Size size) {
    final all = sets.expand((x) => x);
    if (all.isEmpty) return;
    final lo = all.reduce(math.min), hi = all.reduce(math.max);
    double y(double v) => hi == lo
        ? size.height / 2
        : 7 + (size.height - 14) * (1 - (v - lo) / (hi - lo));
    for (final set in sets) {
      double x(int i) => set.length == 1
          ? size.width - 8
          : 6 + (size.width - 14) * i / (set.length - 1);
      final p = Path()..moveTo(x(0), y(set[0]));
      for (var i = 1; i < set.length; i++) {
        final mid = (x(i - 1) + x(i)) / 2;
        p.cubicTo(mid, y(set[i - 1]), mid, y(set[i]), x(i), y(set[i]));
      }
      canvas.drawPath(
        p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round
          ..color = color,
      );
      final end = Offset(x(set.length - 1), y(set.last));
      canvas.drawCircle(end, 7, Paint()..color = back);
      canvas.drawCircle(end, 5, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_Spark o) => true;
}

/// Part of a whole, drawn as a ring with something in the middle.
class Ring extends StatelessWidget {
  const Ring(
    this.part, {
    super.key,
    this.size = 84,
    this.pen = 11,
    this.tone = ToneName.care,
    this.child,
  });
  final double part, size, pen;
  final ToneName tone;
  final Widget? child;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(
      painter: _Ring(
        part.clamp(0, 1),
        context.c.tone(tone).mark,
        context.c.tone(tone).tint,
        pen,
      ),
      child: Center(child: child),
    ),
  );
}

class _Ring extends CustomPainter {
  _Ring(this.part, this.on, this.off, this.pen);
  final double part, pen;
  final Color on, off;
  @override
  void paint(Canvas canvas, Size size) {
    final r = (Offset.zero & size).deflate(pen / 2);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = pen;
    canvas.drawArc(r, 0, math.pi * 2, false, p..color = off);
    if (part > 0) {
      canvas.drawArc(r, -math.pi / 2, math.pi * 2 * part, false, p..color = on);
    }
  }

  @override
  bool shouldRepaint(_Ring o) => o.part != part || o.on != on;
}

/// A thin line above the page while there is no connection. It moves the page
/// down a little and never covers or stops anything.
class OfflineBar extends StatelessWidget {
  const OfflineBar(this.on, {super.key, required this.child});
  final bool on;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (!on) return child;
    final c = context.c;
    return ColoredBox(
      color: c.ground,
      child: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Semantics(
              liveRegion: true,
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: c.band,
                  borderRadius: BorderRadius.circular(R.md),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Ph.check, size: 16, color: c.ink),
                    gap(4),
                    Flexible(
                      child: Text(
                        'Offline. Saved on this phone',
                        style: T.label.copyWith(
                          color: c.ink,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

/// The shape of a page before it has loaded, so nothing jumps when it does.
class Bones extends StatelessWidget {
  const Bones({super.key});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    Widget bar(double wide, double tall, {double round = 8}) => Container(
      width: wide,
      height: tall,
      decoration: BoxDecoration(
        color: c.line,
        borderRadius: BorderRadius.circular(round),
      ),
    );
    return ExcludeSemantics(
      child: Column(
        children: [
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: c.band,
              borderRadius: BorderRadius.circular(R.md),
            ),
          ),
          for (var i = 0; i < 3; i++)
            Tile(
              margin: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  bar(48, 48, round: 24),
                  gap(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [bar(140, 16), gap(8), bar(200, 12)],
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
