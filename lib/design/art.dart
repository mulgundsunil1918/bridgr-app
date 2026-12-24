import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import 'tokens.dart';

/// Every picture in Bridgr is drawn here with one pen: quick lines gone over
/// twice, and loose shading. A picture has a single ink, which is a shade of
/// the page it stands on, never colours of its own.

// ---- Small drawing helpers -------------------------------------------------

Paint _fill(Color c) => Paint()..color = c;
Paint _pen(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;
Rect _oval(double x, double y, double rx, double ry) =>
    Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2);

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

/// A shape written as M, L, C, Q and Z with their numbers, like in an SVG.
Path _d(String s) {
  final q = Path();
  final w = s.trim().split(RegExp(r'[\s,]+'));
  var i = 0, op = 'M';
  double n() => double.parse(w[i++]);
  while (i < w.length) {
    if ('MLCQZ'.contains(w[i])) op = w[i++];
    switch (op) {
      case 'M':
        q.moveTo(n(), n());
        op = 'L';
      case 'L':
        q.lineTo(n(), n());
      case 'C':
        q.cubicTo(n(), n(), n(), n(), n(), n());
      case 'Q':
        q.quadraticBezierTo(n(), n(), n(), n());
      default:
        q.close();
    }
  }
  return q;
}

/// One pen on one page.
class _Sketch {
  _Sketch(this.c, this.ink, double width)
    : p = _pen(ink, (.85 + width * .011).clamp(1.1, 2.7) * 100 / width),
      fine = width >= 60;
  final Canvas c;
  final Color ink;
  final Paint p;

  /// Small pictures get one pass of the pen and no small shading.
  final bool fine;

  void line(Path q, {double k = 1, bool twice = true}) => _byHand(
    c,
    q,
    k == 1 ? p : _pen(ink, p.strokeWidth * k),
    twice: twice && fine,
    stray: .55,
  );
  void d(String s, {double k = 1, bool twice = false}) =>
      line(_d(s), k: k, twice: twice);
  void shade(Path q, [double gap = 9]) =>
      _scribble(c, q, p, gap: fine ? gap : gap * 1.7);
  void dot(double x, double y, double r) =>
      c.drawCircle(Offset(x, y), r, _fill(ink));

  /// Draws [f] everywhere except inside [hole].
  void around(Path hole, VoidCallback f) {
    c.save();
    c.clipPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(const Rect.fromLTRB(-60, -60, 180, 200)),
        hole,
      ),
    );
    f();
    c.restore();
  }
}

// ---- People ----------------------------------------------------------------

enum Hair { bun, long, short, bob, curls, side, tuft, cap, scarf }

@immutable
class Look {
  const Look({
    this.hair = Hair.long,
    this.grey = false,
    this.coat = false,
    this.glasses = false,
    this.beard = false,
    this.age = 30,
    this.baby = false,
  });
  final int age;
  final Hair hair;
  final bool grey, coat, glasses, beard, baby;

  /// A stable choice for a sample person, so a face never changes.
  static int pick(String id, int n) =>
      id.codeUnits.fold(7, (a, c) => (a * 31 + c) & 0xffff) % n;

  @override
  bool operator ==(Object other) =>
      other is Look &&
      other.hair == hair &&
      other.grey == grey &&
      other.coat == coat &&
      other.glasses == glasses &&
      other.beard == beard &&
      other.age == age &&
      other.baby == baby;
  @override
  int get hashCode => Object.hash(hair, grey, coat, glasses, beard, age, baby);
}

/// Head and shoulders in pen, standing on the bottom edge.
class Person extends StatelessWidget {
  const Person(this.look, {super.key, this.width = 120, this.ink});
  final Look look;
  final double width;

  /// Left out, it is the ink of the page.
  final Color? ink;
  @override
  Widget build(BuildContext context) {
    final col = ink ?? context.c.ink;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(width, width * 1.16),
        painter: _Art((c) => _person(_Sketch(c, col, width), look), (
          look,
          col,
          width,
        ), tall: 116),
      ),
    );
  }
}

void _person(_Sketch s, Look l) {
  final kid = l.age < 13;
  final hy = kid ? 58.0 : 50.0;
  const hx = 50.0;
  final rx = kid ? 27.0 : 22.0, ry = kid ? 27.0 : 26.0;
  final face = Path()..addOval(_oval(hx, hy, rx, ry));
  Path cut(Path a, Path b) => Path.combine(PathOperation.difference, a, b);
  Path both(Path a, Path b) => Path.combine(PathOperation.intersect, a, b);
  Path join(Path a, Path b) => Path.combine(PathOperation.union, a, b);

  final sw = kid ? 28.0 : 41.0, st = kid ? 88.0 : 85.0;
  final body = Path()
    ..moveTo(50 - sw, 122)
    ..cubicTo(50 - sw + 1, st + 9, 50 - sw * .62, st + 2, 50 - 9, st - 2)
    ..quadraticBezierTo(50, st + 9, 50 + 9, st - 2)
    ..cubicTo(50 + sw * .62, st + 2, 50 + sw - 1, st + 9, 50 + sw, 122)
    ..close();
  final neck = Path()..addRect(Rect.fromLTRB(41, hy + ry - 12, 59, st + 2));

  // Hair behind the head.
  Path? back = switch (l.hair) {
    Hair.long => _d(
      'M ${hx - rx - 5} $hy '
      'C ${hx - rx - 8} ${hy - 44} ${hx + rx + 8} ${hy - 44} ${hx + rx + 5} $hy '
      'C ${hx + rx + 7} 72 ${hx + rx + 9} 86 ${hx + rx + 5} 96 '
      'L ${hx - rx - 5} 96 '
      'C ${hx - rx - 9} 86 ${hx - rx - 7} 72 ${hx - rx - 5} $hy Z',
    ),
    Hair.bob =>
      Path()..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(hx - rx - 6, hy - 30, rx * 2 + 12, 58),
          const Radius.circular(26),
        ),
      ),
    Hair.bun => Path()..addOval(_oval(hx + 2, hy - ry - 9, 10.5, 10)),
    Hair.scarf => _d(
      'M ${hx - 32} 102 C ${hx - 38} 10 ${hx + 38} 10 ${hx + 32} 102 Z',
    ),
    _ => null,
  };
  if (l.hair == Hair.curls) {
    back = Path();
    for (final (x, y) in [
      (-24.0, -12.0),
      (-16.0, -23.0),
      (0.0, -28.0),
      (16.0, -23.0),
      (24.0, -12.0),
    ]) {
      back = join(
        back!,
        Path()..addOval(_oval(hx + x * rx / 22, hy + y, 10.5, 10.5)),
      );
    }
  }
  // Hair over the forehead.
  final top = Path()..addOval(_oval(hx, hy, rx + 1, ry + 1.4));
  final fringe = switch (l.hair) {
    Hair.scarf || Hair.tuft => null,
    Hair.side || Hair.short || Hair.cap => both(
      top,
      _d(
        'M ${hx - rx - 3} ${hy - 4} '
        'Q ${hx - rx + 2} ${hy - 15} ${hx - 8} ${hy - 15} '
        'Q ${hx + 10} ${hy - 13} ${hx + rx - 2} ${hy - 17} '
        'Q ${hx + rx} ${hy - 10} ${hx + rx + 3} ${hy - 3} '
        'L ${hx + rx + 3} ${hy - ry - 4} L ${hx - rx - 3} ${hy - ry - 4} Z',
      ),
    ),
    _ => both(
      top,
      _d(
        'M ${hx - rx - 3} ${hy + 2} '
        'Q ${hx - rx + 5} ${hy - 14} ${hx - 4} ${hy - 19} '
        'Q ${hx + rx - 4} ${hy - 13} ${hx + rx + 3} ${hy + 2} '
        'L ${hx + rx + 3} ${hy - ry - 4} L ${hx - rx - 3} ${hy - ry - 4} Z',
      ),
    ),
  };
  final bundle = Path()
    ..addPath(
      join(
        Path()..addOval(_oval(-4, 6, 27, 13)),
        Path()..addOval(_oval(17, 0, 11, 11)),
      ),
      Offset.zero,
      matrix4:
          (Matrix4.identity()
                ..translateByDouble(58, 101, 0, 1)
                ..rotateZ(-.28))
              .storage,
    );
  final hold = l.baby ? bundle : Path();

  s.around(hold, () {
    if (l.hair == Hair.scarf) {
      final hood = cut(
        back!,
        Path()..addOval(_oval(hx, hy + 3, rx - 1.5, ry - 4)),
      );
      s.shade(hood, 10);
      s.around(body, () => s.line(back!));
      s.line(
        Path()..addOval(_oval(hx, hy + 3, rx - 1.5, ry - 4)),
        twice: false,
      );
    } else {
      // The shape of the hair, shaded darkest of all.
      final hair = [
        if (back != null) cut(cut(cut(back, face), neck), body),
        ?fringe,
      ];
      for (final h in hair) {
        s.shade(h, l.grey ? 12 : 5.5);
        s.line(h, twice: false);
      }
      final all = hair.fold(Path(), join);
      s.around(all, () => s.line(face));
      if (back == null || l.hair == Hair.bun) {
        for (final x in [-1.0, 1.0]) {
          s.around(
            face,
            () => s.line(
              Path()..addOval(_oval(hx + x * rx, hy + 4, 4.4, 5)),
              twice: false,
              k: .8,
            ),
          );
        }
      }
    }
    if (l.hair == Hair.tuft) {
      s.d(
        'M ${hx - 9} ${hy - ry + 3} C ${hx - 8} ${hy - ry - 9} ${hx + 6} '
        '${hy - ry - 11} ${hx + 5} ${hy - ry - 3} C ${hx + 4} ${hy - ry + 2} '
        '${hx - 2} ${hy - ry - 1} ${hx + 2} ${hy - ry - 5}',
      );
    }
    // Neck and shoulders.
    s.around(face, () {
      s.d('M 42 ${hy + ry - 8} L 41.5 ${st - 2}', k: .85);
      s.d('M 58 ${hy + ry - 8} L 58.5 ${st - 2}', k: .85);
    });
    s.line(body);
    if (l.coat) {
      s.d('M 38 ${st + 1} L 49 113');
      s.d('M 62 ${st + 1} L 51 113');
      s.shade(_d('M 42 ${st + 1} Q 50 ${st + 9} 58 ${st + 1} L 50 110 Z'), 7);
      s.d('M 33 ${st + 3} C 29 104 35 111 41 108', k: 1.1);
      s.dot(42.5, 107.5, 2.8);
    } else {
      s.shade(
        cut(body, Path()..addRect(const Rect.fromLTRB(0, 0, 100, 91))),
        16,
      );
    }
    if (l.beard) {
      final b = both(
        face,
        _d(
          'M ${hx - rx} ${hy + 4} Q ${hx - 13} ${hy + 9} ${hx - 10} ${hy + 8.5} '
          'Q $hx ${hy + 5} ${hx + 10} ${hy + 8.5} '
          'Q ${hx + 13} ${hy + 9} ${hx + rx} ${hy + 4} '
          'L ${hx + rx} ${hy + 30} L ${hx - rx} ${hy + 30} Z',
        ),
      );
      s.shade(cut(b, Path()..addOval(_oval(hx, hy + 13, 8, 4.5))), 5.5);
    }
  });

  // Features.
  final ex = kid ? 10.5 : 8.6, ey = hy + (kid ? 3 : 1);
  for (final d in [-1, 1]) {
    s.dot(hx + d * ex, ey, kid ? 2.7 : 2.2);
    if (!kid && s.fine) {
      s.d(
        'M ${hx + d * ex - 4} ${ey - 6} Q ${hx + d * ex} ${ey - 9} '
        '${hx + d * ex + 4} ${ey - 6}',
        k: .8,
      );
    }
  }
  final my = ey + (kid ? 9.5 : 12.5);
  s.d('M ${hx - 5.5} $my Q $hx ${my + 5.5} ${hx + 6} ${my - .6}');
  if (l.glasses) {
    s.line(Path()..addOval(_oval(hx - ex, ey, 6.6, 6.6)), twice: false, k: .9);
    s.line(Path()..addOval(_oval(hx + ex, ey, 6.6, 6.6)), twice: false, k: .9);
    s.d('M ${hx - 2} ${ey - .6} L ${hx + 2} ${ey - .6}', k: .9);
  }

  // A swaddled baby in arms.
  if (l.baby) {
    s.shade(bundle, 14);
    s.line(bundle);
    s.c.save();
    s.c.translate(58, 101);
    s.c.rotate(-.28);
    s.line(Path()..addOval(_oval(18, 1.2, 7.6, 7.6)), twice: false, k: .8);
    s.dot(15.6, 1, 1.1);
    s.dot(20.8, 1, 1.1);
    s.c.restore();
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
  const Womb(this.week, {super.key, this.size = 200, this.count = 1});
  final int week;
  final double size;

  /// Twins and triplets are drawn together.
  final int count;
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
  Widget build(BuildContext context) {
    final ink = context.c.ink;
    return GestureDetector(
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
              painter: _Art(
                (c) => _womb(
                  _Sketch(c, ink, widget.size),
                  widget.week,
                  k,
                  widget.count,
                ),
                (widget.week, k, ink, widget.count),
              ),
            );
          },
        ),
      ),
    );
  }
}

void _womb(_Sketch s, int week, double k, int count) {
  final c = s.c;
  c.drawCircle(const Offset(50, 50), 47, _fill(s.ink.withValues(alpha: .08)));
  s.line(Path()..addOval(_oval(50, 50, 47, 47)));
  final grown = .42 + .58 * ((week.clamp(6, 40) - 6) / 34);
  // One in the middle, or two or three sharing the room.
  final places = switch (count) {
    1 => const [(50.0, 50.0, .86, .06)],
    2 => const [(33.0, 42.0, .5, .1), (67.0, 60.0, .5, 3.3)],
    _ => const [
      (34.0, 34.0, .4, .1),
      (68.0, 42.0, .4, 1.7),
      (45.0, 70.0, .4, 3.4),
    ],
  };
  for (final (x, y, z, turn) in places) {
    c.save();
    c.translate(x, y);
    c.rotate(turn + k * .09);
    c.scale(grown * z);
    c.translate(-50, -50);
    final q = _Sketch(c, s.ink, 100)
      ..p.strokeWidth = s.p.strokeWidth / (grown * z);
    _curled(q, k);
    c.restore();
  }
}

void _curled(_Sketch s, double k) {
  final head = Path()..addOval(_oval(35, 35, 24.5, 24));
  final back = _d(
    'M 44 26 C 72 14 98 40 92 68 C 88 88 66 94 55 84 C 46 74 48 62 41 54 Z',
  );
  // The cord.
  s.around(
    back,
    () => s.d('M 52 72 C 26 72 12 84 26 95 C 38 103 46 96 58 101', k: .8),
  );
  s.line(head);
  s.around(head, () => s.line(back));
  // Tucked leg and foot, then the arm with a thumb near the mouth.
  s.d(
    'M 80 74 Q 62 62 ${51 - k * 4} 69 Q ${48 - k * 6} 76 ${57 - k * 8} 88 '
    'L ${46 - k * 10} 91',
  );
  s.d('M 64 46 Q 58 63 36 55');
  // Shading down the back.
  s.shade(_d('M 74 28 C 98 40 96 72 78 86 C 88 66 86 44 74 28 Z'), 8);
  // A curl of hair, an ear, a closed eye and a smile.
  s.d('M 37 12 C 35 3 47 1 47 7 C 47 11 41 10 42 7', k: .8);
  s.d('M 46 33 C 52 31 52 42 46 41', k: .8);
  s.d('M 20 37 Q 24 41 29 37', k: .9);
  s.d('M 17 46 Q 21 50 25 47', k: .9);
}

/// A newborn, wrapped and asleep. Twins and triplets lie side by side.
class Swaddle extends StatelessWidget {
  const Swaddle({super.key, this.size = 200, this.count = 1});
  final double size;
  final int count;
  @override
  Widget build(BuildContext context) {
    final ink = context.c.ink;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _Art((c) {
          final s = _Sketch(c, ink, size);
          s.line(
            _d(
              'M 88 10 C 72 8 68 26 82 32 C 88 34 94 30 95 27 C 84 28 80 18 88 10 Z',
            ),
          );
          s.dot(62, 10, 1.4);
          s.dot(95, 44, 1.2);
          s.dot(12, 20, 1.4);
          final n = count.clamp(1, 3);
          for (var i = 0; i < n; i++) {
            c.save();
            c.translate(
              n == 1 ? 50 : 26 + i * (48 / (n - 1)),
              n == 1 ? 58 : 60,
            );
            c.rotate(n == 1 ? -.5 : -.12 + i * .12);
            final z = const [1.0, .72, .54][n - 1];
            c.scale(z);
            _swaddle(_Sketch(c, ink, 100)..p.strokeWidth = s.p.strokeWidth / z);
            c.restore();
          }
        }, (ink, size, count)),
      ),
    );
  }
}

void _swaddle(_Sketch s) {
  final hood = Path()..addOval(_oval(0, -14, 24, 24));
  final face = Path()..addOval(_oval(0, -12, 17.5, 18));
  final wrap = _d(
    'M -24 0 C -30 18 -18 48 0 50 C 18 48 30 18 24 0 Q 0 16 -24 0 Z',
  );
  s.shade(Path.combine(PathOperation.difference, hood, face), 6);
  s.around(wrap, () {
    s.line(hood);
    s.line(face, twice: false);
  });
  s.line(wrap);
  s.d('M 24 2 C 22 20 8 30 -14 40', twice: true);
  s.shade(_d('M 22 14 C 20 34 10 46 0 48 L -10 40 C 8 32 18 24 22 14 Z'), 8);
  for (final d in [-1.0, 1.0]) {
    s.d('M ${d * 7 - 3.4} -12 Q ${d * 7} -8.6 ${d * 7 + 3.4} -12');
  }
  s.d('M -3 -4.5 Q 0 -1.8 3.4 -5');
}

// ---- Scenery ----------------------------------------------------------------

/// The bridge itself, with a family crossing it, from the women's bank to the
/// child's. Used on the first screen.
class BridgeScene extends StatelessWidget {
  const BridgeScene({super.key});
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.infinite,
      painter: _BridgePainter(context.c.woman.solid, context.c.child.solid),
    ),
  );
}

class _BridgePainter extends CustomPainter {
  _BridgePainter(this.sky, this.water);
  final Color sky, water;
  @override
  void paint(Canvas c, Size z) {
    c.clipRect(Offset.zero & z);
    final w = z.width, h = z.height;
    c.drawRect(Offset.zero & z, _fill(sky));
    final shore = Path()..moveTo(0, h);
    for (var i = 0; i <= 40; i++) {
      final x = i / 40;
      shore.lineTo(x * w, h * (.72 + .018 * math.sin(x * math.pi * 3 + .5)));
    }
    c.drawPath(
      shore
        ..lineTo(w, h)
        ..close(),
      _fill(water),
    );
    const ink = Color(0xFFFFFFFF);
    // A box as tall as 100, so the drawing keeps its shape on any screen.
    final u = h / 100, wide = w / u;
    c.save();
    c.scale(u);
    final s = _Sketch(c, ink, 100)
      ..p.strokeWidth = (h * .0075).clamp(1.9, 3.6) / u;
    final sun = wide * .74;
    s.shade(Path()..addOval(_oval(sun, 36, 11, 11)), 6);
    s.line(Path()..addOval(_oval(sun, 36, 11, 11)));
    for (var i = 0; i < 9; i++) {
      final a = math.pi + i * math.pi / 8;
      s.d(
        'M ${sun + 15 * math.cos(a)} ${36 + 15 * math.sin(a)} '
        'L ${sun + 21 * math.cos(a)} ${36 + 21 * math.sin(a)}',
        k: .8,
      );
    }
    // Far hills.
    s.d(
      'M -4 52 C ${wide * .12} 36 ${wide * .24} 38 ${wide * .36} 52 '
      'C ${wide * .44} 44 ${wide * .52} 44 ${wide * .6} 53',
      k: .7,
    );
    // Deck and arches.
    const deck = 60.0, foot = 86.0;
    s.d('M -4 $deck L ${wide + 4} ${deck - .6}', twice: true, k: 1.2);
    s.d('M -4 ${deck + 4} L ${wide + 4} ${deck + 3.6}');
    final n = math.max(3, (wide / 44).round()), span = wide / n;
    for (var i = -1; i <= n; i++) {
      final a = i * span + span * .62, b = a + span * .76;
      final m = (a + b) / 2;
      s.d('M $a $foot C $a ${deck + 5} $b ${deck + 5} $b $foot', twice: true);
      s.shade(
        _d(
          'M ${b + 1} $foot C $b ${deck + 14} ${m + span * .3} ${deck + 6} '
          '${b + span * .12} ${deck + 5} L ${b + span * .22} $foot Z',
        ),
        6,
      );
    }
    // Water.
    for (var i = 0; i < 8; i++) {
      final x = wide * ((i * .37 + .05) % 1), y = 89.0 + (i % 3) * 3.6;
      s.d(
        'M $x $y Q ${x + 3} ${y - 1.6} ${x + 6} $y Q ${x + 9} ${y + 1.6} ${x + 12} $y',
        k: .7,
      );
    }
    // The family, walking across.
    c.translate(wide * .3, deck);
    c.scale(.44);
    final f = _Sketch(c, ink, 100)..p.strokeWidth = s.p.strokeWidth / .44;
    _mother(f, -24);
    _child(f, 0);
    _father(f, 24);
    c.restore();
  }

  static void _mother(_Sketch s, double x) {
    s.c.save();
    s.c.translate(x, 0);
    final gown = _d(
      'M -7 -52 C -12 -30 -14 -14 -15 0 L 15 0 C 15 -14 17 -24 14 -34 '
      'C 13 -42 9 -46 7 -52 Z',
    );
    s.shade(gown, 9);
    s.line(gown);
    final head = Path()..addOval(_oval(0, -64, 10, 11));
    s.line(head);
    s.shade(
      _d(
        'M -11 -62 C -13 -80 8 -80 9 -70 C 2 -72 -4 -70 -6 -62 C -7 -54 -12 -46 -16 -44 Z',
      ),
      4,
    );
    s.d('M -8 -48 C -2 -40 4 -38 12 -36');
    s.c.restore();
  }

  static void _father(_Sketch s, double x) {
    s.c.save();
    s.c.translate(x, 0);
    s.line(_d('M -9 -54 Q 0 -60 9 -54 L 9 -26 L -9 -26 Z'));
    s.d('M -4 -26 L -7 0 L -11 0');
    s.d('M 4 -26 L 8 0 L 13 0');
    s.d('M -8 -50 L -17 -32');
    s.d('M 8 -50 L 14 -32');
    s.line(Path()..addOval(_oval(0, -67, 10, 11)));
    s.shade(
      _d('M -10 -68 C -12 -82 12 -82 10 -68 C 4 -74 -4 -74 -10 -68 Z'),
      4,
    );
    s.c.restore();
  }

  static void _child(_Sketch s, double x) {
    s.c.save();
    s.c.translate(x, 0);
    s.line(_d('M -5 -28 Q 0 -31 5 -28 L 7 -12 L -7 -12 Z'));
    s.d('M -3 -12 L -4 0 L -7 0');
    s.d('M 3 -12 L 4 0 L 7 0');
    s.d('M -5 -27 L -11 -33');
    s.d('M 5 -27 L 9 -33');
    s.line(Path()..addOval(_oval(0, -38, 8, 8.4)));
    s.d('M -2 -46 C -3 -52 4 -52 3 -47');
    s.c.restore();
  }

  @override
  bool shouldRepaint(_BridgePainter o) => o.sky != sky || o.water != water;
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
void _byHand(
  Canvas c,
  Path path,
  Paint p, {
  bool twice = true,
  double stray = 1,
}) {
  final ink = _fill(p.color);
  for (final (n, m) in path.computeMetrics().indexed) {
    _stroke(
      c,
      m,
      ink,
      p.strokeWidth,
      n * 1.7,
      0,
      m.isClosed ? 1.09 : 1.0,
      stray,
    );
    if (twice && m.length > 34) {
      _stroke(
        c,
        m,
        ink,
        p.strokeWidth * .62,
        n * 1.7 + 2.6,
        .1,
        .93,
        1.9 * stray,
      );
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
  Widget build(BuildContext context) {
    final ink = context.c.ink;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _Art((c) => _product(_Sketch(c, ink, size), icon), (
          icon,
          ink,
          size,
        )),
      ),
    );
  }
}

/// Each picture is a few outlines, and a part or two that is shaded.
void _product(_Sketch s, String k) {
  void o(String x) => s.line(_d(x));
  void f(String x, [double gap = 8]) => s.shade(_d(x), gap);
  void ring(double x, double y, double rx, [double? ry]) =>
      s.line(Path()..addOval(_oval(x, y, rx, ry ?? rx)), twice: false);
  switch (k) {
    case 'gift':
      o('M 20 46 L 80 45 L 78 88 L 22 88 Z');
      o('M 14 33 L 86 32 L 86 46 L 14 47 Z');
      f('M 43 33 L 57 33 L 57 88 L 43 88 Z', 6);
      s.d('M 44 47 L 44 88 M 56 47 L 56 88');
      o(
        'M 50 32 C 26 30 30 8 42 14 C 48 18 50 26 50 32 C 50 26 52 18 58 14 C 70 8 74 30 50 32',
      );
    case 'bag':
      o('M 14 40 C 14 36 86 36 86 40 L 84 88 L 16 88 Z');
      o('M 34 38 C 34 14 66 14 66 38');
      f('M 14 40 L 86 40 L 85 52 L 15 52 Z');
      s.d('M 15 52 L 85 53');
      o('M 30 64 L 70 63 L 70 88 L 30 88 Z');
    case 'towel':
      for (final y in [70.0, 53.0, 36.0, 19.0]) {
        o(
          'M 18 $y Q 12 ${y + 8} 18 ${y + 16} L 82 ${y + 15} Q 88 ${y + 8} 82 $y Z',
        );
      }
      f('M 18 53 L 82 53 L 82 68 L 18 69 Z');
      f('M 18 19 L 82 19 L 82 34 L 18 35 Z');
    case 'shirt':
      o(
        'M 36 18 Q 50 30 64 18 L 90 32 L 82 50 L 70 45 L 72 86 L 28 86 L 30 45 L 18 50 L 10 32 Z',
      );
      f('M 34 60 L 66 60 L 68 84 L 32 84 Z', 10);
      s.d('M 50 27 L 50 56');
      s.dot(50, 38, 1.8);
      s.dot(50, 48, 1.8);
    case 'onesie':
      o(
        'M 36 18 Q 50 30 64 18 L 90 32 L 82 50 L 70 45 L 72 74 Q 62 76 58 88 L 42 88 Q 38 76 28 74 L 30 45 L 18 50 L 10 32 Z',
      );
      o('M 50 66 C 34 56 40 42 50 50 C 60 42 66 56 50 66 Z');
      f('M 50 66 C 34 56 40 42 50 50 C 60 42 66 56 50 66 Z', 6);
    case 'dress':
      o(
        'M 38 14 Q 50 26 62 14 L 80 24 L 74 42 L 65 38 C 66 54 76 74 80 88 L 20 88 C 24 74 34 54 35 38 L 26 42 L 20 24 Z',
      );
      s.d('M 36 43 L 65 42');
      f(
        'M 34 48 L 66 48 C 68 62 76 76 78 86 L 22 86 C 24 76 32 62 34 48 Z',
        12,
      );
    case 'belt':
      o('M 10 44 Q 50 26 90 44 L 88 66 Q 50 86 12 66 Z');
      f('M 12 46 Q 26 38 38 37 L 38 73 Q 24 72 13 65 Z');
      s.line(
        Path()
          ..addRRect(RRect.fromLTRBR(40, 35, 60, 77, const Radius.circular(6))),
      );
      s.d('M 45 48 L 55 48 M 45 58 L 55 58');
    case 'drop':
      ring(35, 40, 21);
      ring(35, 40, 14);
      ring(63, 60, 23);
      s.shade(Path()..addOval(_oval(63, 60, 16, 16)));
      ring(63, 60, 16);
    case 'moon':
      o(
        'M 78 14 C 26 0 2 44 18 72 C 32 94 64 92 82 78 C 88 68 78 60 68 66 C 50 76 36 64 38 50 C 40 34 56 32 70 36 C 84 38 88 20 78 14 Z',
      );
      f('M 30 30 C 10 50 18 84 48 86 C 30 76 24 50 30 30 Z');
    case 'bath':
      o('M 50 12 C 80 14 78 44 86 86 L 14 86 C 22 44 20 14 50 12 Z');
      o('M 27 46 Q 50 56 73 46');
      f('M 28 44 C 30 20 40 13 50 13 C 62 13 71 22 72 44 Q 50 54 28 44 Z', 10);
      ring(29, 17, 7);
      ring(71, 17, 7);
      s.d('M 19 76 L 82 75');
    case 'thermometer':
      s.c.save();
      s.c.translate(50, 50);
      s.c.rotate(.7);
      o('M -6 -46 Q 0 -50 6 -46 L 6 -24 L -6 -24 Z');
      f('M -6 -46 L 6 -46 L 6 -24 L -6 -24 Z', 5);
      s.line(
        Path()..addRRect(
          RRect.fromLTRBR(-14, -24, 14, 38, const Radius.circular(12)),
        ),
      );
      o('M -8 -15 L 8 -15 L 8 8 L -8 8 Z');
      ring(0, 23, 5.5);
      s.d('M -4 -8 L 4 -8 M -4 0 L 2 0');
      s.c.restore();
    case 'bowl':
      o('M 14 49 C 16 92 84 92 86 49');
      ring(50, 48, 36, 9);
      f('M 20 62 C 26 84 60 88 74 74 C 56 80 34 76 20 62 Z');
      s.d('M 62 46 L 86 14 C 92 8 96 16 88 20', twice: true);
      s.d('M 34 48 Q 42 44 50 48');
    case 'tooth':
      for (final a in [-.32, .32]) {
        s.c.save();
        s.c.translate(50 + a * 42, 52);
        s.c.rotate(a);
        s.line(
          Path()..addRRect(
            RRect.fromLTRBR(-6, -8, 6, 42, const Radius.circular(5)),
          ),
        );
        s.d('M -3 -8 L -3 -22 M 3 -8 L 3 -22');
        o('M -8 -42 L 8 -42 L 8 -22 L -8 -22 Z');
        f('M -8 -42 L 8 -42 L 8 -28 L -8 -28 Z', 5);
        s.c.restore();
      }
    case 'book':
      o('M 50 28 C 36 16 20 18 10 22 L 10 78 C 22 74 38 74 50 84 Z');
      o('M 50 28 C 64 16 80 18 90 22 L 90 78 C 78 74 62 74 50 84 Z');
      ring(30, 44, 9);
      s.shade(Path()..addOval(_oval(30, 44, 9, 9)), 6);
      s.d('M 18 62 L 41 64 M 60 40 L 80 36 M 60 50 L 80 46 M 60 60 L 76 57');
    case 'puzzle':
      s.d('M 48 18 L 48 26 M 52 18 L 52 26');
      for (final (i, (y, w)) in const [
        (72.0, 38.0),
        (57.0, 32.0),
        (42.0, 26.0),
        (27.0, 19.0),
      ].indexed) {
        final r = Path()
          ..addRRect(
            RRect.fromLTRBR(
              50 - w,
              y,
              50 + w,
              y + 14,
              const Radius.circular(7),
            ),
          );
        if (i.isEven) s.shade(r);
        s.line(r);
      }
      ring(50, 13, 7);
    case 'leaf':
      for (final y in [18.0, 40.0]) {
        o(
          'M 12 $y Q 50 ${y + 9} 88 $y L 84 ${y + 18} Q 66 ${y + 22} 62 ${y + 44} Q 50 ${y + 50} 38 ${y + 44} Q 34 ${y + 22} 16 ${y + 18} Z',
        );
      }
      f('M 38 64 L 62 64 L 60 86 Q 50 90 40 86 Z');
    case 'couch':
      o('M 20 48 C 16 24 84 24 80 48');
      o(
        'M 10 50 Q 18 44 24 52 L 24 62 L 76 62 L 76 52 Q 84 44 90 50 L 88 82 L 12 82 Z',
      );
      f('M 24 62 L 76 62 L 76 80 L 24 80 Z', 11);
      o('M 34 38 L 56 36 L 58 60 L 36 61 Z');
    default:
      o('M 18 34 L 50 20 L 82 34 L 82 76 L 50 90 L 18 76 Z');
      s.d('M 18 34 L 50 48 L 82 34 M 50 48 L 50 90', twice: true);
      f('M 50 48 L 82 34 L 82 76 L 50 90 Z', 9);
  }
}
