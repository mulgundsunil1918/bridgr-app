import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import 'tokens.dart';

/// Every picture in Bridgr is drawn here, from a few round shapes, so people,
/// babies and products look like they live in the same place.

// ---- Small drawing helpers -------------------------------------------------

Paint _fill(Color c) => Paint()..color = c;
Paint _pen(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;
RRect _rr(double l, double t, double w, double h, double r) =>
    RRect.fromRectAndRadius(Rect.fromLTWH(l, t, w, h), Radius.circular(r));
Rect _oval(double x, double y, double rx, double ry) =>
    Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2);
Color _dark(Color c, [double by = .14]) => Color.lerp(c, Colors.black, by)!;
Color _light(Color c, [double by = .3]) => Color.lerp(c, Colors.white, by)!;

/// Paints in a 100-wide box, whatever size it is shown at.
class _Art extends CustomPainter {
  _Art(this.draw, this.key, {this.tall = 100});
  final void Function(Canvas) draw;
  final Object key;
  final double tall;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / tall);
    draw(canvas);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Art o) => o.key != key;
}

const _ink = Color(0xFF17254A);
const _white = Color(0xFFFFFFFF);
const _rose = Color(0xFFFF9E86);
const _sun = Color(0xFFFFCB5C);
const _sky = Color(0xFF93C2FF);
const _mint = Color(0xFF5ED3BE);
const _deepMint = Color(0xFF1E9C8B);
const _deepRose = Color(0xFFE76A52);
const _deepSky = Color(0xFF4A86D8);

// ---- People ----------------------------------------------------------------

enum Hair { bun, long, short, bob, curls, side, tuft, cap, scarf }

@immutable
class Look {
  const Look({
    this.skin = 1,
    this.hair = Hair.long,
    this.grey = false,
    this.top = _mint,
    this.coat = false,
    this.glasses = false,
    this.beard = false,
    this.age = 30,
    this.baby = false,
  });
  final int skin, age;
  final Hair hair;
  final bool grey, coat, glasses, beard, baby;
  final Color top;

  static const skins = [
    Color(0xFFF0BE96),
    Color(0xFFDDA07A),
    Color(0xFFC58860),
    Color(0xFF9F6644),
  ];

  /// A stable choice for a sample person, so a face never changes.
  static int pick(String id, int n) =>
      id.codeUnits.fold(7, (a, c) => (a * 31 + c) & 0xffff) % n;

  @override
  bool operator ==(Object other) =>
      other is Look &&
      other.skin == skin &&
      other.hair == hair &&
      other.grey == grey &&
      other.top == top &&
      other.coat == coat &&
      other.glasses == glasses &&
      other.beard == beard &&
      other.age == age &&
      other.baby == baby;
  @override
  int get hashCode =>
      Object.hash(skin, hair, grey, top, coat, glasses, beard, age, baby);
}

/// Head and shoulders, standing on the bottom edge.
class Person extends StatelessWidget {
  const Person(this.look, {super.key, this.width = 120});
  final Look look;
  final double width;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size(width, width * 1.16),
      painter: _Art((c) => paintPerson(c, look), look, tall: 116),
    ),
  );
}

void paintPerson(Canvas c, Look l) {
  final skin = Look.skins[l.skin.clamp(0, 3)];
  final shade = _dark(skin, .12);
  final hair = l.grey ? const Color(0xFFB9BECB) : const Color(0xFF2B2338);
  final kid = l.age < 13;
  final hx = 50.0, hy = kid ? 58.0 : 50.0;
  final rx = kid ? 27.0 : 22.0, ry = kid ? 27.0 : 26.0;

  // Hair behind the head.
  switch (l.hair) {
    case Hair.long:
      c.drawPath(
        Path()
          ..moveTo(hx - rx - 5, hy)
          ..cubicTo(hx - rx - 8, hy - 44, hx + rx + 8, hy - 44, hx + rx + 5, hy)
          ..cubicTo(hx + rx + 7, 72, hx + rx + 9, 86, hx + rx + 5, 96)
          ..lineTo(hx - rx - 5, 96)
          ..cubicTo(hx - rx - 9, 86, hx - rx - 7, 72, hx - rx - 5, hy)
          ..close(),
        _fill(hair),
      );
    case Hair.bob:
      c.drawRRect(_rr(hx - rx - 6, hy - 30, rx * 2 + 12, 60, 28), _fill(hair));
    case Hair.bun:
      c.drawCircle(Offset(hx + 2, hy - ry - 8), 11, _fill(hair));
    case Hair.curls:
      for (final (x, y) in [
        (-24.0, -14.0),
        (-15.0, -25.0),
        (0.0, -30.0),
        (15.0, -25.0),
        (24.0, -14.0),
        (-27.0, 0.0),
        (27.0, 0.0),
      ]) {
        c.drawCircle(Offset(hx + x * rx / 22, hy + y), 10.5, _fill(hair));
      }
    case Hair.scarf:
      c.drawPath(
        Path()
          ..moveTo(hx - 30, 100)
          ..cubicTo(hx - 38, 10, hx + 38, 10, hx + 30, 100)
          ..close(),
        _fill(l.top),
      );
    default:
  }

  // Shoulders.
  final sw = kid ? 28.0 : 41.0, st = kid ? 88.0 : 85.0;
  final body = Path()
    ..moveTo(50 - sw, 117)
    ..cubicTo(50 - sw + 1, st + 9, 50 - sw * .62, st + 2, 50 - 9, st - 2)
    ..lineTo(50 + 9, st - 2)
    ..cubicTo(50 + sw * .62, st + 2, 50 + sw - 1, st + 9, 50 + sw, 117)
    ..close();
  c.drawPath(body, _fill(l.coat ? _white : l.top));
  // Neck and neckline.
  c.drawPath(
    Path()
      ..moveTo(50 - 9, hy + ry - 12)
      ..lineTo(50 - 9, st)
      ..quadraticBezierTo(50, st + 11, 50 + 9, st)
      ..lineTo(50 + 9, hy + ry - 12)
      ..close(),
    _fill(shade),
  );
  if (l.coat) {
    c.save();
    c.clipPath(body);
    c.drawPath(
      Path()
        ..moveTo(39, st - 4)
        ..lineTo(50, 112)
        ..lineTo(61, st - 4)
        ..quadraticBezierTo(50, st + 13, 39, st - 4)
        ..close(),
      _fill(l.top),
    );
    final lapel = _pen(const Color(0xFFCBD5E6), 1.8);
    c.drawPath(
      Path()
        ..moveTo(38, st - 2)
        ..lineTo(50, 113)
        ..lineTo(62, st - 2),
      lapel,
    );
    c.drawPath(
      Path()
        ..moveTo(33, st + 2)
        ..cubicTo(30, 104, 36, 110, 41, 108),
      _pen(_ink, 2),
    );
    c.drawCircle(const Offset(42, 108), 2.6, _fill(_ink));
    c.restore();
  }

  // Ears and face.
  if (l.hair != Hair.scarf) {
    c.drawCircle(Offset(hx - rx, hy + 3), 4.6, _fill(shade));
    c.drawCircle(Offset(hx + rx, hy + 3), 4.6, _fill(shade));
  }
  final face = Path()..addOval(_oval(hx, hy, rx, ry));
  c.drawPath(face, _fill(skin));

  if (l.beard) {
    c.save();
    c.clipPath(face);
    c.drawPath(
      Path()
        ..moveTo(hx - rx, hy + 4)
        ..quadraticBezierTo(hx - 13, hy + 9, hx - 10, hy + 8.5)
        ..quadraticBezierTo(hx, hy + 5, hx + 10, hy + 8.5)
        ..quadraticBezierTo(hx + 13, hy + 9, hx + rx, hy + 4)
        ..lineTo(hx + rx, hy + 30)
        ..lineTo(hx - rx, hy + 30)
        ..close(),
      _fill(hair),
    );
    c.restore();
  }

  // Hair over the forehead.
  c.save();
  c.clipPath(
    Path()..addOval(
      _oval(hx, hy, rx + (l.hair == Hair.short ? 1.2 : .6), ry + 1.2),
    ),
  );
  final fringe = switch (l.hair) {
    Hair.scarf => null,
    Hair.tuft => null,
    Hair.side || Hair.short || Hair.cap =>
      Path()
        ..moveTo(hx - rx - 3, hy - 4)
        ..quadraticBezierTo(hx - rx + 2, hy - 15, hx - 8, hy - 15)
        ..quadraticBezierTo(hx + 10, hy - 13, hx + rx - 2, hy - 17)
        ..quadraticBezierTo(hx + rx, hy - 10, hx + rx + 3, hy - 3)
        ..lineTo(hx + rx + 3, hy - ry - 4)
        ..lineTo(hx - rx - 3, hy - ry - 4)
        ..close(),
    _ =>
      Path()
        ..moveTo(hx - rx - 3, hy + 2)
        ..quadraticBezierTo(hx - rx + 5, hy - 14, hx - 4, hy - 19)
        ..quadraticBezierTo(hx + rx - 4, hy - 13, hx + rx + 3, hy + 2)
        ..lineTo(hx + rx + 3, hy - ry - 4)
        ..lineTo(hx - rx - 3, hy - ry - 4)
        ..close(),
  };
  if (fringe != null) c.drawPath(fringe, _fill(hair));
  c.restore();
  if (l.hair == Hair.tuft) {
    c.drawPath(
      Path()
        ..moveTo(hx - 13, hy - ry + 5)
        ..quadraticBezierTo(hx - 10, hy - ry - 11, hx + 3, hy - ry - 8)
        ..quadraticBezierTo(hx + 1, hy - ry - 4, hx + 4, hy - ry - 3)
        ..quadraticBezierTo(hx + 12, hy - ry - 7, hx + 15, hy - ry + 6)
        ..quadraticBezierTo(hx, hy - ry + 1, hx - 13, hy - ry + 5)
        ..close(),
      _fill(hair),
    );
  }
  if (l.hair == Hair.scarf) {
    c.drawPath(
      Path()
        ..addOval(_oval(hx, hy, rx + 5, ry + 5))
        ..addOval(_oval(hx, hy + 3, rx - 1.5, ry - 4))
        ..fillType = PathFillType.evenOdd,
      _fill(_dark(l.top, .08)),
    );
  }

  // Features.
  final ex = kid ? 10.5 : 8.6, ey = hy + (kid ? 3 : 1);
  for (final d in [-1, 1]) {
    c.drawCircle(Offset(hx + d * ex, ey), kid ? 3 : 2.3, _fill(_ink));
    if (kid) c.drawCircle(Offset(hx + d * ex + .9, ey - 1), .95, _fill(_white));
    if (!kid)
      c.drawArc(
        _oval(hx + d * ex, ey - 4.5, 4.4, 2.6),
        math.pi * 1.15,
        math.pi * .7,
        false,
        _pen(hair, 1.6),
      );
    c.drawCircle(
      Offset(hx + d * (ex + 5), ey + 8.5),
      kid ? 4.4 : 3.6,
      _fill(_deepRose.withValues(alpha: .28)),
    );
  }
  c.drawArc(
    _oval(hx, ey + (kid ? 8 : 10.5), 5.6, 4.6),
    math.pi * .12,
    math.pi * .76,
    false,
    _pen(l.beard ? _white : _dark(_deepRose, .35), 2),
  );
  if (l.glasses) {
    final g = _pen(_ink, 1.7);
    c.drawCircle(Offset(hx - ex, ey), 6.4, g);
    c.drawCircle(Offset(hx + ex, ey), 6.4, g);
    c.drawLine(Offset(hx - 2.4, ey - .6), Offset(hx + 2.4, ey - .6), g);
  }

  // A swaddled baby in arms.
  if (l.baby) {
    c.save();
    c.translate(60, 101);
    c.rotate(-.28);
    c.drawOval(_oval(-4, 6, 27, 13), _fill(_sun));
    c.drawCircle(const Offset(17, 0), 10.5, _fill(_light(_sun, .45)));
    c.drawCircle(const Offset(18, 1.5), 7.8, _fill(_light(skin, .12)));
    final lid = _pen(_ink, 1.2);
    c.drawArc(_oval(15.4, 1, 1.7, 1.4), 0, math.pi, false, lid);
    c.drawArc(_oval(21, 1, 1.7, 1.4), 0, math.pi, false, lid);
    c.restore();
  }
}

/// A portrait standing in an arch: the bridge, as a frame for people.
class Arch extends StatelessWidget {
  const Arch({
    super.key,
    required this.color,
    required this.child,
    this.width = 52,
    this.height,
    this.flat = 14,
  });
  final Color color;
  final Widget child;
  final double width, flat;
  final double? height;
  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height ?? width * 1.16,
    clipBehavior: Clip.antiAlias,
    alignment: Alignment.bottomCenter,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(width / 2),
        bottom: Radius.circular(math.min(flat, width * .24)),
      ),
    ),
    child: child,
  );
}

// ---- The baby, week by week -------------------------------------------------

/// Curled up in the womb. Grows with the week; tap for a small kick.
class Womb extends StatefulWidget {
  const Womb(this.week, {super.key, this.size = 200, required this.tone});
  final int week;
  final double size;
  final Tone tone;
  @override
  State<Womb> createState() => _WombState();
}

class _WombState extends State<Womb> with SingleTickerProviderStateMixin {
  late final _kick = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  @override
  void dispose() {
    _kick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    excludeFromSemantics: true,
    onTap: MediaQuery.disableAnimationsOf(context)
        ? null
        : () => _kick.forward(from: 0),
    child: ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _kick,
        builder: (_, _) {
          final k = math.sin(_kick.value * math.pi * 3) * (1 - _kick.value);
          return CustomPaint(
            size: Size.square(widget.size),
            painter: _Art((c) => _womb(c, widget.week, k, widget.tone), (
              widget.week,
              k,
              widget.tone.bold,
            )),
          );
        },
      ),
    ),
  );
}

void _womb(Canvas c, int week, double k, Tone t) {
  c.drawCircle(
    const Offset(50, 50),
    50,
    _fill(Color.lerp(t.bold, _white, .22)!),
  );
  c.drawCircle(
    const Offset(50, 50),
    42,
    _fill(Color.lerp(t.bold, _white, .46)!),
  );
  final s = .42 + .58 * ((week.clamp(6, 40) - 6) / 34);
  c.save();
  c.translate(50, 50);
  c.rotate(.06 + k * .09);
  c.scale(s * .86);
  c.translate(-50, -50);
  const skin = Color(0xFFF0B892), limb = Color(0xFFE3A27A);
  // The cord.
  c.drawPath(
    Path()
      ..moveTo(50, 66)
      ..cubicTo(26, 72, 12, 84, 26, 95)
      ..cubicTo(38, 103, 46, 96, 58, 101),
    _pen(_deepRose.withValues(alpha: .6), 3.6),
  );
  // Back, then head.
  c.drawPath(
    Path()
      ..moveTo(44, 26)
      ..cubicTo(72, 14, 98, 40, 92, 68)
      ..cubicTo(88, 88, 66, 94, 55, 84)
      ..cubicTo(46, 74, 48, 62, 41, 54)
      ..close(),
    _fill(skin),
  );
  // Tucked leg: thigh, shin, foot.
  c.drawPath(
    Path()
      ..moveTo(76, 76)
      ..quadraticBezierTo(60, 64, 49 - k * 4, 71)
      ..quadraticBezierTo(48 - k * 6, 80, 58 - k * 8, 88),
    _pen(limb, 11),
  );
  c.drawLine(Offset(58 - k * 8, 90), Offset(50 - k * 10, 92), _pen(limb, 8));
  c.drawCircle(const Offset(35, 35), 24.5, _fill(skin));
  // One curl of hair.
  c.drawPath(
    Path()
      ..moveTo(38, 11)
      ..cubicTo(36, 3, 47, 1, 47, 7)
      ..cubicTo(47, 11, 41, 10, 42, 7),
    _pen(const Color(0xFF2B2338), 2.2),
  );
  // Arm, thumb near the mouth.
  c.drawPath(
    Path()
      ..moveTo(62, 48)
      ..quadraticBezierTo(56, 62, 34, 55),
    _pen(limb, 8.5),
  );
  // Ear, closed eye, smile, cheek.
  c.drawArc(
    _oval(47, 37, 3.6, 4.6),
    -math.pi * .55,
    math.pi * 1.2,
    false,
    _pen(_dark(limb, .14), 2),
  );
  c.drawArc(
    _oval(24, 37, 4.4, 3),
    math.pi * .05,
    math.pi * .9,
    false,
    _pen(_ink, 2.3),
  );
  c.drawArc(
    _oval(21, 46, 3.4, 2.6),
    math.pi * .1,
    math.pi * .7,
    false,
    _pen(_dark(_deepRose, .35), 2),
  );
  c.drawCircle(
    const Offset(32, 45),
    4.6,
    _fill(_deepRose.withValues(alpha: .32)),
  );
  c.restore();
}

/// A newborn, wrapped and asleep.
class Swaddle extends StatelessWidget {
  const Swaddle({super.key, this.size = 200, this.wrap = _white});
  final double size;
  final Color wrap;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _Art((c) => _swaddle(c, wrap), wrap),
    ),
  );
}

void _swaddle(Canvas c, Color wrap) {
  // Moon and stars.
  c.drawPath(
    Path.combine(
      PathOperation.difference,
      Path()..addOval(_oval(82, 18, 12, 12)),
      Path()..addOval(_oval(88, 14, 11, 11)),
    ),
    _fill(_white),
  );
  for (final (x, y, r) in [
    (62.0, 10.0, 1.6),
    (94.0, 40.0, 1.3),
    (12.0, 20.0, 1.6),
  ])
    c.drawCircle(Offset(x, y), r, _fill(_white));
  final soft = _dark(wrap, .07);
  c.save();
  c.translate(50, 58);
  c.rotate(-.5);
  c.drawPath(
    Path()
      ..moveTo(-20, -8)
      ..cubicTo(-30, 18, -18, 48, 0, 50)
      ..cubicTo(18, 48, 30, 18, 20, -8)
      ..close(),
    _fill(wrap),
  );
  c.drawCircle(const Offset(0, -14), 24, _fill(soft));
  c.drawCircle(const Offset(0, -12), 18.5, _fill(Look.skins[1]));
  // Wrap folded across.
  c.drawPath(
    Path()
      ..moveTo(-24, 2)
      ..quadraticBezierTo(-2, 14, 25, 3)
      ..cubicTo(24, 20, 10, 30, -14, 40)
      ..cubicTo(-24, 28, -26, 14, -24, 2)
      ..close(),
    _fill(_light(wrap, .5)),
  );
  c.drawPath(
    Path()
      ..moveTo(25, 3)
      ..cubicTo(24, 20, 10, 30, -14, 40),
    _pen(_dark(wrap, .12), 1.6),
  );
  for (final d in [-1.0, 1.0]) {
    c.drawArc(
      _oval(d * 7, -12, 3.2, 2.4),
      math.pi * .08,
      math.pi * .84,
      false,
      _pen(_ink, 1.8),
    );
    c.drawCircle(
      Offset(d * 11, -6.5),
      3.4,
      _fill(_deepRose.withValues(alpha: .3)),
    );
  }
  c.drawArc(
    _oval(0, -5.5, 3, 2.2),
    math.pi * .15,
    math.pi * .7,
    false,
    _pen(_dark(_deepRose, .35), 1.6),
  );
  c.restore();
}

// ---- Scenery ----------------------------------------------------------------

/// Arches fading into the distance: the ground behind a hero.
class ArchField extends StatelessWidget {
  const ArchField({super.key, required this.tone, this.at = .74});
  final Tone tone;

  /// Where the arches are centred, from left to right.
  final double at;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.infinite,
      painter: _ArchFieldPainter(tone.bold, at),
    ),
  );
}

class _ArchFieldPainter extends CustomPainter {
  _ArchFieldPainter(this.base, this.at);
  final Color base;
  final double at;
  @override
  void paint(Canvas c, Size s) {
    c.clipRect(Offset.zero & s);
    final x = s.width * at;
    for (final (r, a) in [(1.12, .10), (.86, .14), (.6, .2)]) {
      final w = s.height * r;
      c.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(x - w / 2, s.height - w * .92, w, w * 1.2),
          topLeft: Radius.circular(w / 2),
          topRight: Radius.circular(w / 2),
        ),
        _fill(_white.withValues(alpha: a)),
      );
    }
  }

  @override
  bool shouldRepaint(_ArchFieldPainter o) => o.base != base || o.at != at;
}

/// The bridge itself, with a family crossing it. Used on the first screen.
class BridgeScene extends StatelessWidget {
  const BridgeScene({super.key, required this.night});
  final bool night;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.infinite, painter: _BridgePainter(night)),
  );
}

class _BridgePainter extends CustomPainter {
  _BridgePainter(this.night);
  final bool night;
  @override
  void paint(Canvas c, Size s) {
    c.clipRect(Offset.zero & s);
    final w = s.width, h = s.height;
    Color t(Color x) => night ? Color.lerp(x, const Color(0xFF0E1B2E), .5)! : x;
    // Sun, low over the water.
    final r = math.min(h * .27, w * .2);
    c.drawCircle(
      Offset(w * .72, h * .34),
      r * 1.5,
      _fill(t(_white).withValues(alpha: .18)),
    );
    c.drawCircle(Offset(w * .72, h * .34), r, _fill(t(_sun)));
    // Far hills.
    void hill(double y, double a, double b, Color col) {
      final p = Path()..moveTo(0, h);
      for (var i = 0; i <= 40; i++) {
        final x = i / 40;
        p.lineTo(
          x * w,
          h *
              (y +
                  a * math.sin(x * math.pi * 2 + b) +
                  a * .4 * math.sin(x * math.pi * 5 + b * 2)),
        );
      }
      c.drawPath(
        p
          ..lineTo(w, h)
          ..close(),
        _fill(t(col)),
      );
    }

    hill(.52, .05, .4, const Color(0xFFF08A74));
    hill(.63, .045, 2.1, const Color(0xFF2FA796));
    // Water.
    c.drawRect(
      Rect.fromLTRB(0, h * .8, w, h),
      _fill(t(const Color(0xFF6FA9F0))),
    );
    for (var i = 0; i < 7; i++) {
      final x = w * ((i * .37 + .08) % 1), y = h * (.86 + (i % 3) * .045);
      c.drawLine(
        Offset(x, y),
        Offset(x + w * .09, y),
        _pen(_white.withValues(alpha: .45), 3),
      );
    }
    // The bridge: deck and arches.
    final deck = h * .60, thick = h * .05, foot = h * .84;
    final n = w > 700 ? 6 : 3;
    final span = w / n;
    final wall = Path()..addRect(Rect.fromLTRB(0, deck, w, foot));
    var holes = Path();
    for (var i = -1; i <= n; i++) {
      final cx = (i + .5) * span + span * .5, aw = span * .78;
      holes.addRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(
            cx - aw / 2,
            deck + thick * 1.35,
            cx + aw / 2,
            foot + 40,
          ),
          topLeft: Radius.elliptical(aw / 2, (foot - deck) * .85),
          topRight: Radius.elliptical(aw / 2, (foot - deck) * .85),
        ),
      );
    }
    c.drawPath(
      Path.combine(PathOperation.difference, wall, holes),
      _fill(t(const Color(0xFF24356B))),
    );
    c.drawRect(
      Rect.fromLTRB(0, deck - thick * .25, w, deck + thick * .35),
      _fill(t(const Color(0xFF17254A))),
    );
    // The family, walking across.
    final u = math.min(h * .0042, w * .0031);
    c.save();
    c.translate(w * .3, deck - thick * .25);
    c.scale(u);
    _walker(c, -22, 1, _deepRose, Look.skins[1], long: true, bump: true);
    _walker(c, 18, 1.06, const Color(0xFFF7F9FF), Look.skins[2]);
    _walker(c, -2, .55, _sun, Look.skins[1], child: true);
    c.restore();
  }

  void _walker(
    Canvas c,
    double x,
    double k,
    Color top,
    Color skin, {
    bool long = false,
    bool bump = false,
    bool child = false,
  }) {
    c.save();
    c.translate(x, 0);
    c.scale(k);
    const legs = Color(0xFF17254A);
    if (long) {
      c.drawPath(
        Path()
          ..moveTo(-8, -52)
          ..cubicTo(-12, -30, -14, -14, -15, 0)
          ..lineTo(15, 0)
          ..cubicTo(14, -14, 12, -30, 8, -52)
          ..close(),
        _fill(top),
      );
      if (bump) c.drawOval(_oval(6.5, -34, 9, 10), _fill(top));
      c.drawLine(const Offset(-7, -49), const Offset(9, -35), _pen(skin, 5));
      c.drawPath(
        Path()
          ..moveTo(-9, -66)
          ..cubicTo(-15, -58, -12, -50, -13, -40)
          ..lineTo(-4, -44)
          ..close(),
        _fill(const Color(0xFF2B2338)),
      );
    } else {
      c.drawLine(const Offset(-3, -28), const Offset(-6, -2), _pen(legs, 7));
      c.drawLine(const Offset(3, -28), const Offset(8, -2), _pen(legs, 7));
      c.drawRRect(_rr(-10, -56, 20, 32, 9), _fill(top));
      c.drawLine(const Offset(-8, -50), const Offset(-15, -30), _pen(skin, 5));
      if (child)
        c.drawLine(const Offset(8, -50), const Offset(17, -58), _pen(skin, 5));
    }
    c.drawCircle(
      Offset(child ? 0 : 0, child ? -69 : -64),
      child ? 15 : 10.5,
      _fill(skin),
    );
    final hy = child ? -69.0 : -64.0, hr = child ? 15.0 : 10.5;
    c.save();
    c.clipRect(Rect.fromLTRB(-20, hy - 22, 20, hy - 1));
    c.drawCircle(Offset(-1, hy - .6), hr + .8, _fill(const Color(0xFF2B2338)));
    c.restore();
    c.restore();
  }

  @override
  bool shouldRepaint(_BridgePainter o) => o.night != night;
}

// ---- Doodles ----------------------------------------------------------------

/// Little pen drawings for the margins. They say nothing a reader needs, so
/// screen readers skip them.
enum Dood {
  star,
  heart,
  squiggle,
  loop,
  spark,
  feet,
  flower,
  cloud,
  leaf,
  rattle,
  boat,
  plane,
  kite,
  sun,
  drops,
  spiral,
  duck,
  blocks,
  balloon,
  butterfly,
  moon,
}

class Doodle extends StatelessWidget {
  const Doodle(
    this.kind, {
    super.key,
    this.size = 28,
    this.color,
    this.turn = 0,
    this.pen = 3.4,
  });
  final Dood kind;
  final double size, turn, pen;

  /// Left out, it is the same quiet ink on every page.
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final ink = color ?? context.c.ink.withValues(alpha: .58);
    // A pen keeps its width however big the drawing is.
    final w = pen * math.sqrt(40 / size.clamp(20, 90));
    return ExcludeSemantics(
      child: Transform.rotate(
        angle: turn,
        child: CustomPaint(
          size: Size.square(size),
          painter: _Art((c) => _doodle(c, kind, ink, w), (kind, ink, w)),
        ),
      ),
    );
  }
}

/// A few doodles at fixed places: x and y run from 0 to 1.
class Doodles extends StatelessWidget {
  const Doodles(this.items, {super.key, this.color, this.size = 26});
  final List<(Dood, double, double)> items;
  final Color? color;
  final double size;
  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Stack(
      children: [
        for (final (i, (k, x, y)) in items.indexed)
          Align(
            alignment: Alignment(x * 2 - 1, y * 2 - 1),
            child: Doodle(
              k,
              size: size * (1 + (i % 3) * .16),
              color: color,
              turn: ((i * 7) % 5 - 2) * .11,
            ),
          ),
      ],
    ),
  );
}

/// Draws a line the way a hurried hand does: pressing and lifting, wandering,
/// going over it a second time, and running past where it began.
void _byHand(Canvas c, Path path, Paint p, {bool twice = true}) {
  final ink = _fill(p.color);
  for (final (n, m) in path.computeMetrics().indexed) {
    _stroke(c, m, ink, p.strokeWidth, n * 1.7, 0, m.isClosed ? 1.09 : 1.0);
    if (twice && m.length > 34) {
      _stroke(c, m, ink, p.strokeWidth * .62, n * 1.7 + 2.6, .1, .93, 1.9);
    }
  }
}

/// One pass of the pen, as a ribbon that is thick where the hand presses.
void _stroke(
  Canvas c,
  PathMetric m,
  Paint ink,
  double w,
  double seed,
  double from,
  double to, [
  double stray = 1,
]) {
  final a = m.length * from, b = m.length * to;
  final n = math.max(4, ((b - a) / 3.2).round());
  final left = <Offset>[], right = <Offset>[];
  for (var i = 0; i <= n; i++) {
    final k = i / n, d = a + (b - a) * k;
    final over = d > m.length;
    final t = m.getTangentForOffset(
      over && m.isClosed ? d - m.length : math.min(d, m.length),
    );
    if (t == null) continue;
    final side = Offset(-t.vector.dy, t.vector.dx);
    final sway =
        (math.sin(d * .11 + seed) * 1.0 +
            math.sin(d * .29 + seed * 2.3) * .45 +
            (m.isClosed ? 3.0 * k : 0)) *
        stray;
    final press =
        w *
        (.68 + .32 * math.sin(d * .075 + seed * 1.4)) *
        (.35 + .65 * math.min(1, math.min(k, 1 - k) * 7));
    final at = t.position + side * sway;
    left.add(at + side * (press * .62));
    right.add(at - side * (press * .62));
  }
  if (left.length < 3) return;
  final q = Path()..moveTo(left.first.dx, left.first.dy);
  void run(List<Offset> v) {
    for (var i = 1; i < v.length - 1; i++) {
      final mid = (v[i] + v[i + 1]) / 2;
      q.quadraticBezierTo(v[i].dx, v[i].dy, mid.dx, mid.dy);
    }
    q.lineTo(v.last.dx, v.last.dy);
  }

  run(left);
  final back = right.reversed.toList();
  q.lineTo(back.first.dx, back.first.dy);
  run(back);
  q.close();
  c.drawPath(q, ink);
}

/// Loose back-and-forth shading inside a shape, never quite to its edges.
void _scribble(Canvas c, Path shape, Paint p, {double gap = 11}) {
  final r = shape.getBounds().deflate(3);
  final q = Path();
  var up = true, first = true;
  // Slanted, like a right hand moving across.
  for (var x = r.left - r.height * .35; x < r.right; x += gap / 2) {
    final wob = math.sin(x * .9) * 3.4;
    final y = up ? r.top + 3 + wob : r.bottom - 3 + wob;
    final dx = up ? r.height * .35 : 0.0;
    first ? q.moveTo(x + dx, y) : q.lineTo(x + dx, y);
    first = false;
    up = !up;
  }
  c.save();
  c.clipPath(shape);
  c.drawPath(
    q,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = p.strokeWidth * .5
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = p.color.withValues(alpha: p.color.a * .7),
  );
  c.restore();
}

/// A quick pen line under a word.
class Underline extends StatelessWidget {
  const Underline({super.key, this.width = 84});
  final double width;
  @override
  Widget build(BuildContext context) {
    final ink = context.c.ink.withValues(alpha: .5);
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: 9,
        child: CustomPaint(painter: _Line(ink)),
      ),
    );
  }
}

class _Line extends CustomPainter {
  _Line(this.ink);
  final Color ink;
  @override
  void paint(Canvas c, Size s) {
    final w = s.width;
    final q = Path()
      ..moveTo(1, 4)
      ..cubicTo(w * .3, 0, w * .7, 1, w - 2, 3)
      ..cubicTo(w * .7, 4, w * .4, 5, w * .16, 8)
      ..cubicTo(w * .4, 6, w * .6, 6, w * .78, 7);
    for (final m in q.computeMetrics()) {
      _stroke(c, m, _fill(ink), 2.1, .8, 0, 1, .35);
    }
  }

  @override
  bool shouldRepaint(_Line old) => old.ink != ink;
}

void _doodle(Canvas c, Dood k, Color col, double w) {
  final p = _pen(col, w);
  void line(List<double> v, [bool close = false, bool shade = false]) {
    final q = Path()..moveTo(v[0], v[1]);
    for (var i = 2; i < v.length; i += 2) {
      q.lineTo(v[i], v[i + 1]);
    }
    if (close) q.close();
    if (shade) _scribble(c, q, p);
    _byHand(c, q, p);
  }

  void curve(List<double> v, [bool shade = false]) {
    final q = Path()..moveTo(v[0], v[1]);
    for (var i = 2; i + 5 < v.length; i += 6) {
      q.cubicTo(v[i], v[i + 1], v[i + 2], v[i + 3], v[i + 4], v[i + 5]);
    }
    if (shade) _scribble(c, q, p);
    _byHand(c, q, p);
  }

  switch (k) {
    case Dood.star:
      line(
        [
          50, 10, 61, 38, 91, 40, 68, 59, 77, 89, 50, 72, 24, 90, 32, 59, 9, 41,
          38, 38, //
        ],
        true,
        true,
      );
    case Dood.heart:
      curve([
        50, 86, 8, 56, 8, 18, 32, 18, 44, 18, 50, 30, 50, 36, //
        51, 28, 58, 16, 70, 18, 94, 22, 92, 58, 50, 86,
      ], true);
    case Dood.squiggle:
      curve([
        6, 56, 14, 30, 24, 30, 30, 50, 36, 70, 46, 70, 52, 50, //
        58, 30, 68, 30, 74, 50, 78, 66, 88, 66, 94, 48,
      ]);
    case Dood.loop:
      curve([
        6, 66, 26, 76, 50, 60, 50, 38, 50, 20, 28, 22, 32, 42, //
        36, 66, 74, 66, 94, 34,
      ]);
    case Dood.spark:
      for (var i = 0; i < 6; i++) {
        final a = i * math.pi / 3 + .3;
        _byHand(
          c,
          Path()..addPolygon([
            Offset(50 + 20 * math.cos(a), 50 + 20 * math.sin(a)),
            Offset(50 + 40 * math.cos(a), 50 + 40 * math.sin(a)),
          ], false),
          p,
        );
      }
    case Dood.feet:
      for (final (x, y, r) in [(30.0, 58.0, -.18), (70.0, 42.0, .18)]) {
        c.save();
        c.translate(x, y);
        c.rotate(r);
        final sole = Path()
          ..moveTo(-11, -8)
          ..cubicTo(-14, -20, 14, -20, 12, -6)
          ..cubicTo(10, 6, 10, 26, 0, 27)
          ..cubicTo(-12, 27, -6, 8, -11, -8)
          ..close();
        _scribble(c, sole, p, gap: 9);
        _byHand(c, sole, p, twice: false);
        for (var i = 0; i < 5; i++) {
          c.drawOval(
            Rect.fromCenter(
              center: Offset(-13 + i * 6.8, -26 - math.sin(i * .75) * 4.5),
              width: 6.4 - i * .5,
              height: 7.6 - i * .6,
            ),
            _fill(col),
          );
        }
        c.restore();
      }
    case Dood.flower:
      for (var i = 0; i < 6; i++) {
        final a = i * math.pi / 3;
        _byHand(
          c,
          Path()..addOval(
            Rect.fromCircle(
              center: Offset(50 + 25 * math.cos(a), 50 + 25 * math.sin(a)),
              radius: 14,
            ),
          ),
          p,
          twice: false,
        );
      }
      _scribble(
        c,
        Path()
          ..addOval(Rect.fromCircle(center: const Offset(50, 50), radius: 11)),
        p,
        gap: 6,
      );
    case Dood.cloud:
      curve([
        22, 74, 0, 74, 2, 46, 24, 48, 24, 22, 60, 18, 64, 42, //
        92, 36, 98, 74, 74, 74, 60, 74, 40, 74, 22, 74,
      ], true);
    case Dood.leaf:
      curve([
        16, 84, 10, 40, 40, 12, 86, 14, 90, 58, 58, 88, 16, 84, //
      ]);
      curve([16, 84, 34, 62, 48, 48, 66, 34]);
      line([38, 62, 38, 44]);
      line([42, 58, 60, 58]);
    case Dood.rattle:
      _byHand(
        c,
        Path()
          ..addOval(Rect.fromCircle(center: const Offset(38, 34), radius: 22)),
        p,
      );
      curve([20, 28, 30, 38, 46, 38, 57, 28]);
      line([54, 50, 74, 74]);
      _byHand(
        c,
        Path()
          ..addOval(Rect.fromCircle(center: const Offset(81, 81), radius: 9)),
        p,
      );
    case Dood.boat:
      line([10, 58, 90, 58, 74, 84, 26, 84], true, true);
      line([50, 58, 50, 14, 80, 50, 50, 50]);
      line([42, 50, 42, 26, 22, 50, 42, 50]);
    case Dood.plane:
      line([8, 46, 92, 12, 62, 84, 44, 58], true);
      line([92, 12, 44, 58, 42, 82, 52, 68]);
    case Dood.kite:
      line([58, 6, 86, 36, 48, 68, 34, 24], true, true);
      line([58, 6, 48, 68]);
      line([34, 24, 86, 36]);
      curve([48, 68, 40, 76, 52, 84, 40, 88, 28, 92, 28, 80, 14, 94]);
    case Dood.moon:
      curve([
        62, 12, 20, 14, 8, 56, 36, 78, 58, 94, 82, 84, 90, 64, //
        62, 76, 38, 48, 62, 12,
      ], true);
    case Dood.sun:
      _byHand(
        c,
        Path()
          ..addOval(Rect.fromCircle(center: const Offset(50, 50), radius: 18)),
        p,
      );
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4 + .15;
        _byHand(
          c,
          Path()..addPolygon([
            Offset(50 + 30 * math.cos(a), 50 + 30 * math.sin(a)),
            Offset(50 + 43 * math.cos(a), 50 + 43 * math.sin(a)),
          ], false),
          p,
        );
      }
    case Dood.drops:
      for (final (x, y, r) in [
        (30.0, 34.0, 1.0),
        (68.0, 30.0, .8),
        (52.0, 68.0, 1.15),
      ]) {
        final q = Path()
          ..moveTo(x, y - 20 * r)
          ..cubicTo(
            x + 18 * r,
            y + 4 * r,
            x + 10 * r,
            y + 16 * r,
            x,
            y + 16 * r,
          )
          ..cubicTo(
            x - 10 * r,
            y + 16 * r,
            x - 18 * r,
            y + 4 * r,
            x,
            y - 20 * r,
          )
          ..close();
        if (r > 1) _scribble(c, q, p);
        _byHand(c, q, p, twice: false);
      }
    case Dood.spiral:
      final q = Path()..moveTo(50, 50);
      for (var i = 1; i < 60; i++) {
        final a = i * .28, r = i * .68;
        q.lineTo(50 + r * math.cos(a), 50 + r * math.sin(a));
      }
      _byHand(c, q, p);
    case Dood.duck:
      curve([
        20, 52, 24, 86, 78, 90, 86, 50, 74, 60, 60, 58, 54, 48, //
        66, 38, 58, 12, 40, 14, 22, 16, 20, 34, 28, 42, 24, 46, 20, 46, 20, 52,
      ]);
      line([22, 28, 8, 34, 24, 37]);
      c.drawCircle(const Offset(40, 28), 4, _fill(col));
      curve([44, 64, 52, 74, 62, 72, 66, 64]);
    case Dood.blocks:
      line([12, 52, 46, 50, 48, 86, 14, 87], true);
      line([54, 50, 88, 53, 86, 88, 53, 86], true);
      line([32, 14, 66, 12, 68, 46, 34, 47], true, true);
      _byHand(
        c,
        Path()
          ..addOval(Rect.fromCircle(center: const Offset(50, 30), radius: 6)),
        p,
      );
      line([24, 76, 30, 60, 37, 76]);
      line([64, 70, 77, 70]);
    case Dood.balloon:
      _scribble(c, Path()..addOval(_oval(52, 36, 24, 28)), p);
      _byHand(c, Path()..addOval(_oval(52, 36, 24, 28)), p);
      line([48, 70, 56, 70, 52, 63], true);
      curve([52, 70, 62, 80, 42, 86, 52, 98]);
      curve([60, 20, 66, 24, 68, 30, 68, 36]);
    case Dood.butterfly:
      curve([
        50, 46, 34, 10, 6, 14, 12, 38, 16, 52, 34, 54, 50, 50, //
        28, 56, 22, 82, 34, 84, 46, 84, 50, 66, 50, 50,
      ]);
      curve([
        50, 46, 66, 10, 94, 14, 88, 38, 84, 52, 66, 54, 50, 50, //
        72, 56, 78, 82, 66, 84, 54, 84, 50, 66, 50, 50,
      ]);
      line([50, 42, 44, 28]);
      line([50, 42, 56, 28]);
  }
}

// ---- Things in the shop ------------------------------------------------------

class ProductArt extends StatelessWidget {
  const ProductArt(this.icon, {super.key, this.size = 110});
  final String icon;
  final double size;

  /// Pictures a seller can choose from.
  static const all = [
    'package', 'gift', 'bag', 'towel', 'shirt', 'dress', 'belt', 'onesie', //
    'drop', 'moon', 'bath', 'thermometer', 'bowl', 'tooth', 'book', 'couch', //
    'leaf', 'puzzle',
  ];
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _Art((c) => _product(c, icon), icon),
    ),
  );
}

void _shadow(Canvas c, [double w = 34]) =>
    c.drawOval(_oval(50, 90, w, 4.5), _fill(_ink.withValues(alpha: .1)));

void _product(Canvas c, String k) {
  switch (k) {
    case 'gift':
      _shadow(c);
      c.drawRRect(_rr(20, 44, 60, 44, 7), _fill(_white));
      c.drawRRect(_rr(16, 34, 68, 16, 6), _fill(_mint));
      c.drawRect(const Rect.fromLTWH(44, 34, 12, 54), _fill(_deepRose));
      final p = _pen(_deepRose, 6);
      c.drawPath(
        Path()
          ..moveTo(50, 34)
          ..cubicTo(26, 30, 30, 10, 42, 16)
          ..cubicTo(48, 19, 50, 28, 50, 34)
          ..cubicTo(50, 28, 52, 19, 58, 16)
          ..cubicTo(70, 10, 74, 30, 50, 34),
        p,
      );
    case 'bag':
      _shadow(c, 38);
      c.drawPath(
        Path()
          ..moveTo(34, 42)
          ..cubicTo(34, 14, 66, 14, 66, 42),
        _pen(_ink, 5),
      );
      c.drawRRect(_rr(14, 38, 72, 50, 13), _fill(_deepRose));
      c.drawRRect(_rr(14, 38, 72, 16, 8), _fill(_dark(_deepRose, .12)));
      c.drawRRect(_rr(28, 60, 44, 28, 9), _fill(_rose));
      c.drawCircle(const Offset(50, 54), 4, _fill(_sun));
      c.drawCircle(const Offset(43, 74), 2.6, _fill(_white));
      c.drawCircle(const Offset(57, 74), 2.6, _fill(_white));
      c.drawArc(
        _oval(50, 77, 6, 5),
        .3,
        math.pi - .6,
        false,
        _pen(_white, 2.4),
      );
    case 'towel':
      _shadow(c, 38);
      for (final (y, col) in [
        (70.0, _sky),
        (54.0, _white),
        (38.0, _rose),
        (22.0, _white),
      ]) {
        c.drawRRect(_rr(16, y, 68, 18, 8), _fill(col));
        c.drawLine(
          Offset(24, y + 9),
          Offset(60, y + 9),
          _pen(_ink.withValues(alpha: .13), 2),
        );
        c.drawCircle(Offset(78, y + 9), 4, _fill(_ink.withValues(alpha: .08)));
      }
    case 'shirt':
    case 'onesie':
      final one = k == 'onesie';
      final p = Path()
        ..moveTo(36, 18)
        ..quadraticBezierTo(50, 30, 64, 18)
        ..lineTo(90, 32)
        ..lineTo(82, 50)
        ..lineTo(70, 45);
      if (one) {
        p
          ..lineTo(72, 74)
          ..quadraticBezierTo(62, 76, 58, 88)
          ..lineTo(42, 88)
          ..quadraticBezierTo(38, 76, 28, 74);
      } else {
        p
          ..lineTo(72, 86)
          ..lineTo(28, 86);
      }
      p
        ..lineTo(30, 45)
        ..lineTo(18, 50)
        ..lineTo(10, 32)
        ..close();
      c.drawPath(p, _fill(_white));
      c.drawPath(p, _pen(_white, 5));
      for (final (x, y) in [
        (40.0, 44.0),
        (60.0, 44.0),
        (50.0, 56.0),
        (40.0, 68.0),
        (60.0, 68.0),
      ])
        c.drawCircle(Offset(x, y), 3, _fill(_deepRose));
      c.drawPath(
        Path()
          ..moveTo(36, 18)
          ..quadraticBezierTo(50, 32, 64, 18),
        _pen(_mint, 4.5),
      );
    case 'dress':
      final p = Path()
        ..moveTo(38, 14)
        ..quadraticBezierTo(50, 26, 62, 14)
        ..lineTo(80, 24)
        ..lineTo(74, 42)
        ..lineTo(65, 38)
        ..cubicTo(66, 54, 76, 74, 80, 88)
        ..lineTo(20, 88)
        ..cubicTo(24, 74, 34, 54, 35, 38)
        ..lineTo(26, 42)
        ..lineTo(20, 24)
        ..close();
      c.drawPath(p, _fill(_deepSky));
      c.drawPath(p, _pen(_deepSky, 4));
      c.drawLine(const Offset(37, 42), const Offset(63, 42), _pen(_white, 3));
      for (final (x, y) in [
        (42.0, 56.0),
        (58.0, 56.0),
        (34.0, 72.0),
        (50.0, 70.0),
        (66.0, 72.0),
      ])
        c.drawCircle(Offset(x, y), 2.6, _fill(_white));
    case 'belt':
      _shadow(c, 40);
      c.drawPath(
        Path()
          ..moveTo(10, 44)
          ..quadraticBezierTo(50, 26, 90, 44)
          ..lineTo(88, 66)
          ..quadraticBezierTo(50, 86, 12, 66)
          ..close(),
        _fill(_rose),
      );
      c.drawPath(
        Path()
          ..moveTo(12, 55)
          ..quadraticBezierTo(50, 70, 88, 55),
        _pen(_white.withValues(alpha: .7), 3),
      );
      c.drawRRect(_rr(40, 36, 20, 40, 7), _fill(_white));
      c.drawLine(
        const Offset(46, 48),
        const Offset(54, 48),
        _pen(_deepRose, 3),
      );
      c.drawLine(
        const Offset(46, 57),
        const Offset(54, 57),
        _pen(_deepRose, 3),
      );
    case 'drop':
      for (final (x, y, col) in [
        (36.0, 40.0, _white),
        (64.0, 48.0, _light(_rose, .6)),
        (46.0, 68.0, _white),
      ]) {
        c.drawCircle(Offset(x, y), 23, _fill(_ink.withValues(alpha: .06)));
        c.drawCircle(Offset(x, y - 1.5), 22, _fill(col));
        c.drawCircle(
          Offset(x, y - 1.5),
          16,
          _pen(_deepRose.withValues(alpha: .45), 1.8),
        );
      }
    case 'moon':
      _shadow(c, 38);
      c.drawPath(
        Path()
          ..moveTo(74, 26)
          ..cubicTo(30, 8, 8, 44, 24, 68)
          ..cubicTo(36, 86, 62, 84, 76, 72),
        _pen(_white, 23),
      );
      c.drawPath(
        Path()
          ..moveTo(70, 24)
          ..cubicTo(34, 12, 14, 42, 28, 65)
          ..cubicTo(38, 80, 60, 79, 72, 70),
        _pen(_sky, 3),
      );
    case 'bath':
      _shadow(c, 34);
      c.drawPath(
        Path()
          ..moveTo(50, 12)
          ..cubicTo(80, 14, 78, 44, 86, 86)
          ..lineTo(14, 86)
          ..cubicTo(22, 44, 20, 14, 50, 12)
          ..close(),
        _fill(_white),
      );
      c.drawPath(
        Path()
          ..moveTo(50, 12)
          ..cubicTo(74, 14, 72, 34, 74, 46)
          ..quadraticBezierTo(50, 56, 26, 46)
          ..cubicTo(28, 34, 26, 14, 50, 12)
          ..close(),
        _fill(_mint),
      );
      c.drawCircle(const Offset(31, 16), 7, _fill(_mint));
      c.drawCircle(const Offset(69, 16), 7, _fill(_mint));
      c.drawCircle(const Offset(43, 34), 2.6, _fill(_ink));
      c.drawCircle(const Offset(57, 34), 2.6, _fill(_ink));
      c.drawArc(_oval(50, 38, 5, 4), .3, math.pi - .6, false, _pen(_ink, 2.2));
      c.drawLine(const Offset(20, 76), const Offset(80, 76), _pen(_sky, 4));
    case 'thermometer':
      c.save();
      c.translate(50, 50);
      c.rotate(.7);
      c.drawRRect(_rr(-7, -46, 14, 26, 6), _fill(_ink));
      c.drawRRect(_rr(-14, -24, 28, 62, 13), _fill(_white));
      c.drawRRect(_rr(-9, -16, 18, 26, 5), _fill(_mint));
      c.drawCircle(const Offset(0, 24), 6, _fill(_deepRose));
      c.drawLine(const Offset(-4, -8), const Offset(4, -8), _pen(_ink, 2.4));
      c.drawLine(const Offset(-4, -1), const Offset(2, -1), _pen(_ink, 2.4));
      c.restore();
    case 'bowl':
      _shadow(c);
      c.drawLine(
        const Offset(66, 46),
        const Offset(88, 14),
        _pen(const Color(0xFFB8C3D6), 6),
      );
      c.drawOval(_oval(50, 48, 36, 10), _fill(const Color(0xFFB8C3D6)));
      c.drawOval(_oval(50, 48, 31, 7), _fill(_sun));
      c.drawPath(
        Path()
          ..moveTo(14, 49)
          ..cubicTo(16, 92, 84, 92, 86, 49)
          ..quadraticBezierTo(50, 66, 14, 49)
          ..close(),
        _fill(const Color(0xFFDDE4F0)),
      );
      c.drawPath(
        Path()
          ..moveTo(24, 66)
          ..quadraticBezierTo(30, 80, 42, 82),
        _pen(_white, 4),
      );
    case 'tooth':
      for (final (a, col) in [(-.32, _deepSky), (.32, _deepRose)]) {
        c.save();
        c.translate(50 + a * 42, 52);
        c.rotate(a);
        c.drawRRect(_rr(-6, -8, 12, 50, 6), _fill(col));
        c.drawRRect(_rr(-4, -28, 8, 24, 4), _fill(col));
        c.drawRRect(_rr(-8, -42, 16, 20, 5), _fill(_white));
        c.drawLine(const Offset(-8, -31), const Offset(8, -31), _pen(_mint, 4));
        c.restore();
      }
    case 'book':
      _shadow(c, 38);
      c.drawPath(
        Path()
          ..moveTo(50, 28)
          ..cubicTo(36, 16, 20, 18, 10, 22)
          ..lineTo(10, 78)
          ..cubicTo(22, 74, 38, 74, 50, 84)
          ..close(),
        _fill(_white),
      );
      c.drawPath(
        Path()
          ..moveTo(50, 28)
          ..cubicTo(64, 16, 80, 18, 90, 22)
          ..lineTo(90, 78)
          ..cubicTo(78, 74, 62, 74, 50, 84)
          ..close(),
        _fill(_light(_sun, .55)),
      );
      c.drawCircle(const Offset(30, 44), 10, _fill(_deepRose));
      c.drawPath(
        Path()
          ..moveTo(62, 62)
          ..lineTo(72, 38)
          ..lineTo(82, 62)
          ..close(),
        _fill(_deepMint),
      );
      final l = _pen(_ink.withValues(alpha: .3), 2.4);
      c.drawLine(const Offset(20, 62), const Offset(40, 64), l);
      c.drawLine(const Offset(50, 28), const Offset(50, 84), l);
    case 'puzzle':
      _shadow(c, 38);
      c.drawRRect(_rr(46, 14, 8, 72, 4), _fill(const Color(0xFFD9A066)));
      for (final (y, w, col) in [
        (72.0, 38.0, _deepSky),
        (57.0, 32.0, _deepMint),
        (42.0, 26.0, _sun),
        (27.0, 19.0, _deepRose),
      ]) {
        c.drawRRect(_rr(50 - w, y, w * 2, 15, 7.5), _fill(col));
        c.drawLine(
          Offset(50 - w + 8, y + 5),
          Offset(50 - w + 18, y + 5),
          _pen(_white.withValues(alpha: .6), 2.6),
        );
      }
      c.drawCircle(const Offset(50, 17), 9, _fill(_white));
    case 'leaf':
      _shadow(c, 36);
      for (final (y, col) in [(22.0, _deepMint), (40.0, _white)]) {
        c.drawPath(
          Path()
            ..moveTo(12, y)
            ..quadraticBezierTo(50, y + 9, 88, y)
            ..lineTo(84, y + 18)
            ..quadraticBezierTo(66, y + 22, 62, y + 44)
            ..quadraticBezierTo(50, y + 50, 38, y + 44)
            ..quadraticBezierTo(34, y + 22, 16, y + 18)
            ..close(),
          _fill(col),
        );
      }
      c.drawCircle(const Offset(20, 49), 3, _fill(_mint));
      c.drawCircle(const Offset(80, 49), 3, _fill(_mint));
      for (final x in [40.0, 50.0, 60.0])
        c.drawCircle(Offset(x, 62), 2.6, _fill(_mint));
    case 'couch':
      _shadow(c, 40);
      c.drawRRect(_rr(18, 26, 64, 44, 14), _fill(_deepSky));
      c.drawRRect(_rr(10, 46, 80, 34, 12), _fill(_sky));
      c.drawRRect(_rr(30, 40, 26, 24, 7), _fill(_sun));
    default:
      _shadow(c, 34);
      c.drawRRect(_rr(18, 24, 64, 64, 12), _fill(_white));
      c.drawRRect(_rr(18, 24, 64, 22, 10), _fill(_deepRose));
      c.drawPath(
        Path()
          ..moveTo(50, 78)
          ..cubicTo(28, 64, 36, 50, 50, 59)
          ..cubicTo(64, 50, 72, 64, 50, 78)
          ..close(),
        _fill(_rose),
      );
  }
}
