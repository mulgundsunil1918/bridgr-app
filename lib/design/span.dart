import 'dart:typed_data';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'art.dart';
import 'tokens.dart';

/// Bridgr's one recurring picture: a span between two banks. The solid part is
/// the distance already crossed; the marker is today.
class SpanPainter extends CustomPainter {
  SpanPainter({
    required this.progress,
    required this.mark,
    required this.rest,
    required this.hub,
    this.stroke = 20,
    this.notches = const [],
    this.notch,
  });

  final double progress, stroke;
  final Color mark, rest, hub;
  final Color? notch;

  /// Fractions along the span where something is planned.
  final List<double> notches;

  static double heightFor(double width) => width * .5;

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.min(size.width / 2, size.height) - stroke / 2 - 4;
    final centre = Offset(size.width / 2, size.height);
    final rect = Rect.fromCircle(center: centre, radius: r);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;
    canvas.drawArc(rect, math.pi, math.pi, false, base..color = rest);
    final p = progress.clamp(0.0, 1.0);
    canvas.drawArc(rect, math.pi, math.pi * p, false, base..color = mark);

    Offset at(double f, double radius) => Offset(
      centre.dx + radius * math.cos(math.pi + math.pi * f),
      centre.dy + radius * math.sin(math.pi + math.pi * f),
    );
    final tick = Paint()
      ..color = notch ?? hub
      ..strokeWidth = 2.5;
    for (final n in notches) {
      if (n <= 0 || n >= 1 || (n - p).abs() < .03) continue;
      canvas.drawLine(at(n, r - stroke / 2), at(n, r + stroke / 2), tick);
    }
    final here = at(p.clamp(.025, .975), r);
    canvas.drawCircle(here, stroke * .78, Paint()..color = hub);
    canvas.drawCircle(here, stroke * .78 - 5, Paint()..color = mark);
  }

  @override
  bool shouldRepaint(SpanPainter o) =>
      o.progress != progress ||
      o.mark != mark ||
      o.rest != rest ||
      o.hub != hub;
}

/// The span with its content sitting in the opening, the way a sign hangs
/// under a bridge.
class SpanHero extends StatelessWidget {
  const SpanHero({
    super.key,
    required this.progress,
    required this.tone,
    required this.child,
    this.notches = const [],
    this.semanticLabel,
    this.maxWidth = 380,
  });

  final double progress, maxWidth;
  final Tone tone;
  final Widget child;
  final List<double> notches;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: semanticLabel,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: LayoutBuilder(
            builder: (_, box) => Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Positioned.fill(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: still ? progress : 0, end: progress),
                    duration: Duration(milliseconds: still ? 0 : 900),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, _) => CustomPaint(
                      painter: SpanPainter(
                        progress: v,
                        mark: tone.mark,
                        rest: tone.mark.withValues(alpha: .24),
                        hub: tone.tint,
                        notches: notches,
                      ),
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: box.maxWidth,
                    minHeight: SpanPainter.heightFor(box.maxWidth) + 8,
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      box.maxWidth * .17,
                      box.maxWidth * .17,
                      box.maxWidth * .17,
                      4,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [child],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Five spans in a row: the whole journey, pregnancy to adolescence.
class Viaduct extends StatelessWidget {
  const Viaduct({
    super.key,
    required this.current,
    required this.progress,
    required this.tones,
    this.height = 54,
    this.piers,
  });

  final int current;
  final double progress, height;
  final List<Color> tones;
  final Color? piers;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _ViaductPainter(
          current,
          progress,
          tones,
          piers ?? context.c.line,
        ),
      ),
    ),
  );
}

class _ViaductPainter extends CustomPainter {
  _ViaductPainter(this.current, this.progress, this.tones, this.rest);
  final int current;
  final double progress;
  final List<Color> tones;
  final Color rest;

  @override
  void paint(Canvas canvas, Size size) {
    final n = tones.length;
    final w = size.width / n;
    final sw = math.min(9.0, size.height * .16);
    for (var i = 0; i < n; i++) {
      final rx = w / 2 - sw / 2;
      final rect = Rect.fromLTRB(
        i * w + w / 2 - rx,
        sw / 2,
        i * w + w / 2 + rx,
        size.height * 2 - sw / 2,
      );
      final p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = sw;
      canvas.save();
      canvas.clipRect(Offset.zero & size);
      canvas.drawArc(rect, math.pi, math.pi, false, p..color = rest);
      final f = i < current ? 1.0 : (i == current ? progress : 0.0);
      if (f > 0) {
        canvas.drawArc(rect, math.pi, math.pi * f, false, p..color = tones[i]);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ViaductPainter o) =>
      o.current != current || o.progress != progress || o.rest != rest;
}

/// The mark: a bridge deck over one arch, drawn rather than shipped as an
/// image so it stays sharp and follows the theme.
class BridgrMark extends StatelessWidget {
  const BridgrMark({super.key, this.size = 30, this.color, this.accent});
  final double size;
  final Color? color, accent;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(size, size * .78),
    painter: _MarkPainter(
      color ?? context.c.mother.deep,
      accent ?? context.c.child.deep,
    ),
  );
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.a, this.b);
  final Color a, b;
  @override
  void paint(Canvas canvas, Size s) {
    final sw = s.width * .17;
    final r = s.width / 2 - sw / 2;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(s.width / 2, s.height), radius: r),
      math.pi,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = sw
        ..color = a,
    );
    canvas.drawCircle(
      Offset(s.width / 2, s.height - sw * .82),
      sw * .82,
      Paint()..color = b,
    );
  }

  @override
  bool shouldRepaint(_MarkPainter o) => o.a != a || o.b != b;
}

class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 26, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      BridgrMark(size: size * 1.15, color: color, accent: color),
      SizedBox(width: size * .36),
      Text(
        'Bridgr',
        style: T.title.copyWith(
          fontSize: size,
          height: 1.1,
          color: color ?? context.c.ink,
        ),
      ),
    ],
  );
}

/// People stand in archways. Used for providers and family members.
class ArchPortrait extends StatelessWidget {
  const ArchPortrait({
    super.key,
    required this.name,
    required this.tone,
    this.cloth,
    this.size = 52,
    this.icon,
    this.look,
    this.photo,
  });
  final Look? look;

  /// Shown in place of the drawing.
  final Uint8List? photo;
  final String name;
  final Tone tone;

  /// The colour of the clothes.
  final ToneName? cloth;
  final double size;
  final IconData? icon;

  static String initials(String name) {
    final parts = name
        .replaceAll(RegExp(r'^(Dr|Ms|Mr|Mrs)\.?\s+'), '')
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    return (parts.first[0] + (parts.length > 1 ? parts.last[0] : ''))
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Arch(
      color: tone.bold,
      width: size * .86,
      height: size,
      child: photo != null
          ? Image.memory(
              photo!,
              width: size * .86,
              height: size,
              fit: BoxFit.cover,
              gaplessPlayback: true,
            )
          : look != null
          ? Person(look!, width: size * .8, tone: cloth)
          : Align(
              alignment: const Alignment(0, .3),
              child: icon != null
                  ? Icon(icon, size: size * .44, color: tone.deep)
                  : Text(
                      initials(name),
                      textScaler: TextScaler.noScaling,
                      style: T.strong.copyWith(
                        fontSize: size * .33,
                        color: tone.deep,
                      ),
                    ),
            ),
    ),
  );
}
