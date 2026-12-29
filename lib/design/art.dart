import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'tokens.dart';

/// Every picture in Bridgr is drawn here in one way: soft flat shapes, no
/// outlines, and only shades of the page's own colour with skin, hair and one
/// warm yellow. One small picture on a page is enough.

// ---- Small drawing helpers -------------------------------------------------

const _navy = Color(0xFF2B3357);
const _brown = Color(0xFF4A3A3D);
const _grey = Color(0xFFB4BACB);
const _white = Color(0xFFFFFFFF);
const _cream = Color(0xFFFFF3DC);
const _sun = Color(0xFFF7DA92);
const _amber = Color(0xFFF2C66B);
const _lips = Color(0xFF7A3B32);
const _skins = [Color(0xFFDBA57F), Color(0xFFCB9069), Color(0xFFBB7F5C)];

Paint _fill(Color c) => Paint()..color = c;
Paint _pen(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;
Rect _oval(double x, double y, double rx, double ry) =>
    Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2);
Color _darker(Color c, [double by = .14]) => Color.lerp(c, _navy, by)!;

/// Three shades of one colour family, the same by day and by night.
@immutable
class _Shades {
  const _Shades(this.light, this.mid, this.deep, this.warm, this.pale);
  final Color light, mid, deep, warm, pale;

  static _Shades of(ToneName n) {
    final t = Palette.day.tone(n);
    return _Shades(
      Color.lerp(t.solid, _white, .68)!,
      Color.lerp(t.solid, _white, .5)!,
      Color.lerp(t.solid, _white, .14)!,
      _amber,
      _white,
    );
  }

  /// All in one ink, for a cover or a page that has its own colour.
  static _Shades ink(Color c) => _Shades(
    c.withValues(alpha: c.a * .4),
    c.withValues(alpha: c.a * .62),
    c.withValues(alpha: c.a * .9),
    c.withValues(alpha: c.a * .5),
    c.withValues(alpha: c.a * .16),
  );

  @override
  bool operator ==(Object other) =>
      other is _Shades && other.light == light && other.deep == deep;
  @override
  int get hashCode => Object.hash(light, deep);
}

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

  /// Follows from the rest, so a face keeps its skin and hair.
  int get _kind => hair.index + (glasses ? 1 : 0) + (beard ? 2 : 0);
  Color get skin => _skins[age < 13 ? 0 : _kind % _skins.length];

  /// A little lighter on a dark page, where navy would be lost.
  Color hairOn({required bool dark}) => grey
      ? _grey
      : _kind % 4 == 3
      ? (dark ? const Color(0xFF8A6E6E) : _brown)
      : (dark ? const Color(0xFF6572A6) : _navy);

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

/// Head and shoulders in flat colour, standing on the bottom edge.
class Person extends StatelessWidget {
  const Person(this.look, {super.key, this.width = 120, this.tone});
  final Look look;
  final double width;

  /// The colour of the clothes. Left out, it is that of the page.
  final ToneName? tone;
  @override
  Widget build(BuildContext context) {
    final z = _Shades.of(tone ?? Wearing.of(context));
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(width, width * 1.16),
        painter: _Art(
          (c) => _person(c, look, z, fine: width >= 60, dark: dark),
          (look, z, width),
          tall: 116,
        ),
      ),
    );
  }
}

void _person(
  Canvas c,
  Look l,
  _Shades z, {
  required bool fine,
  required bool dark,
}) {
  final kid = l.age < 13;
  final hy = kid ? 58.0 : 50.0;
  const hx = 50.0;
  final rx = kid ? 27.0 : 21.0, ry = kid ? 27.0 : 25.5;
  final skin = l.skin, tint = l.hairOn(dark: dark), hair = _fill(tint);
  final sw = kid ? 28.0 : 41.0, st = kid ? 88.0 : 85.0;
  Path both(Path a, Path b) => Path.combine(PathOperation.intersect, a, b);

  // Hair behind the head.
  switch (l.hair) {
    case Hair.long:
      c.drawPath(
        _d(
          'M ${hx - rx - 5} $hy '
          'C ${hx - rx - 8} ${hy - 42} ${hx + rx + 8} ${hy - 42} ${hx + rx + 5} $hy '
          'C ${hx + rx + 7} 72 ${hx + rx + 9} 86 ${hx + rx + 5} 98 '
          'L ${hx - rx - 5} 98 '
          'C ${hx - rx - 9} 86 ${hx - rx - 7} 72 ${hx - rx - 5} $hy Z',
        ),
        hair,
      );
    case Hair.bob:
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(hx - rx - 6, hy - 31, rx * 2 + 12, 58),
          const Radius.circular(26),
        ),
        hair,
      );
    case Hair.bun:
      c.drawOval(_oval(hx, hy - ry - 9, 10.5, 10), hair);
    case Hair.curls:
      for (final (x, y) in const [
        (-25.0, 4.0),
        (-24.0, -11.0),
        (-15.0, -22.0),
        (0.0, -27.0),
        (15.0, -22.0),
        (24.0, -11.0),
        (25.0, 4.0),
      ]) {
        c.drawCircle(Offset(hx + x * rx / 22, hy + y), 10.5, hair);
      }
    default:
  }

  // Neck, then the clothes.
  c.drawRRect(
    RRect.fromLTRBR(41.5, hy + ry - 12, 58.5, st + 9, const Radius.circular(8)),
    _fill(_darker(skin)),
  );
  final body = Path()
    ..moveTo(50 - sw, 122)
    ..cubicTo(50 - sw + 1, st + 9, 50 - sw * .62, st + 2, 50 - 10, st - 1)
    ..quadraticBezierTo(50, st + 13, 50 + 10, st - 1)
    ..cubicTo(50 + sw * .62, st + 2, 50 + sw - 1, st + 9, 50 + sw, 122)
    ..close();
  c.drawPath(body, _fill(l.coat ? _white : z.mid));
  if (l.coat) {
    c.drawPath(
      _d('M 39 ${st - 1} Q 50 ${st + 13} 61 ${st - 1} L 50 113 Z'),
      _fill(z.mid),
    );
    // A stethoscope.
    final tube = _pen(_navy, 2);
    c
      ..drawPath(_d('M 34.5 ${st + 1} C 32 103 35 109 41 109'), tube)
      ..drawPath(_d('M 65.5 ${st + 1} C 68 98 68 101 66.5 105'), tube)
      ..drawCircle(const Offset(66, 108), 2.8, _pen(_navy, 2));
  }

  if (l.hair == Hair.scarf) {
    // A scarf in the colour of the page, round the face and on the shoulders.
    c
      ..drawPath(
        _d(
          'M ${hx - 31} 102 C ${hx - 36} 8 ${hx + 36} 8 ${hx + 31} 102 '
          'Q 50 112 ${hx - 31} 102 Z',
        ),
        _fill(z.deep),
      )
      ..drawOval(_oval(hx, hy + 3, rx - 2, ry - 4), _fill(skin));
  } else {
    if (l.hair != Hair.long && l.hair != Hair.bob) {
      for (final x in [-1.0, 1.0]) {
        c.drawOval(_oval(hx + x * rx, hy + 4, 4.2, 5), _fill(skin));
      }
    }
    c.drawOval(_oval(hx, hy, rx, ry), _fill(skin));
    // Hair over the forehead.
    final top = Path()..addOval(_oval(hx, hy, rx + 1.6, ry + 2));
    final edge =
        'L ${hx + rx + 4} ${hy - ry - 5} L ${hx - rx - 4} ${hy - ry - 5} Z';
    switch (l.hair) {
      case Hair.tuft:
        c.drawPath(
          _d(
            'M ${hx - 9} ${hy - ry + 5} C ${hx - 6} ${hy - ry - 3} ${hx + 9} '
            '${hy - ry - 4} ${hx + 9} ${hy - ry + 4} C ${hx + 9} ${hy - ry + 10} '
            '${hx + 1} ${hy - ry + 10} ${hx + 2} ${hy - ry + 4}',
          ),
          _pen(tint, 3.4),
        );
      case Hair.side || Hair.short || Hair.cap:
        c.drawPath(
          both(
            top,
            _d(
              'M ${hx - rx - 4} $hy L ${hx - rx + 2} $hy '
              'Q ${hx - rx + 3} ${hy - 11} ${hx - rx + 6} ${hy - 13} '
              'Q $hx ${hy - 9} ${hx + rx - 6} ${hy - 13} '
              'Q ${hx + rx - 3} ${hy - 11} ${hx + rx - 2} $hy '
              'L ${hx + rx + 4} $hy $edge',
            ),
          ),
          hair,
        );
      default:
        c.drawPath(
          both(
            top,
            _d(
              'M ${hx - rx - 4} ${hy + 6} '
              'Q ${hx - rx + 5} ${hy - 13} ${hx - 3} ${hy - 18} '
              'Q ${hx + rx - 5} ${hy - 12} ${hx + rx + 4} ${hy + 6} $edge',
            ),
          ),
          hair,
        );
    }
  }
  if (l.beard) {
    c.drawPath(
      both(
        Path()..addOval(_oval(hx, hy, rx + .4, ry + 1)),
        _d(
          'M ${hx - rx - 2} ${hy + 6} Q ${hx - 13} ${hy + 9} ${hx - 9} ${hy + 9.5} '
          'Q $hx ${hy + 5.5} ${hx + 9} ${hy + 9.5} '
          'Q ${hx + 13} ${hy + 9} ${hx + rx + 2} ${hy + 6} '
          'L ${hx + rx + 2} ${hy + 40} L ${hx - rx - 2} ${hy + 40} Z',
        ),
      ),
      hair,
    );
  }

  // Features.
  final ex = kid ? 10.0 : 8.4, ey = hy + (kid ? 3 : 1);
  for (final d in [-1, 1]) {
    c.drawCircle(
      Offset(hx + d * ex, ey),
      fine ? (kid ? 2.3 : 1.9) : (kid ? 3 : 2.6),
      _fill(_navy),
    );
  }
  final my = ey + (kid ? 9 : 12.0);
  c.drawPath(
    _d('M ${hx - 6} $my Q $hx ${my + 6} ${hx + 6} $my'),
    _pen(l.beard ? skin : _lips, fine ? 1.9 : 2.8),
  );
  if (l.glasses) {
    final wire = _pen(_navy, 1.7);
    c
      ..drawCircle(Offset(hx - ex, ey), 6.4, wire)
      ..drawCircle(Offset(hx + ex, ey), 6.4, wire)
      ..drawLine(Offset(hx - 2, ey), Offset(hx + 2, ey), wire);
  }

  // A swaddled baby in arms.
  if (l.baby) {
    c
      ..save()
      ..translate(58, 101)
      ..rotate(-.28)
      ..drawOval(_oval(-4, 6, 27, 13), _fill(_cream))
      ..drawCircle(const Offset(17, 0), 11.5, _fill(_cream))
      ..drawCircle(const Offset(18, 1), 8, _fill(_skins[0]));
    _asleep(c, 18, 1, .62);
    c.restore();
  }
}

/// Two closed eyes and a smile.
void _asleep(Canvas c, double x, double y, double k) {
  final eye = _pen(_navy, 1.7 * k), lip = _pen(_lips, 1.7 * k);
  for (final d in [-1, 1]) {
    c.drawPath(
      _d(
        'M ${x + (d * 6.5 - 3) * k} $y Q ${x + d * 6.5 * k} ${y + 3 * k} '
        '${x + (d * 6.5 + 3) * k} $y',
      ),
      eye,
    );
  }
  c.drawPath(
    _d(
      'M ${x - 2.6 * k} ${y + 7 * k} Q $x ${y + 9.6 * k} '
      '${x + 2.6 * k} ${y + 7 * k}',
    ),
    lip,
  );
}

/// The frame a portrait stands in, with the same corners as every card.
class Arch extends StatelessWidget {
  const Arch({
    super.key,
    required this.color,
    required this.child,
    this.width = 52,
    this.height,
  });
  final Color color;
  final Widget child;
  final double width;
  final double? height;
  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height ?? width * 1.16,
    clipBehavior: Clip.antiAlias,
    alignment: Alignment.bottomCenter,
    decoration: BoxDecoration(color: color, borderRadius: R.all),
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
            painter: _Art((c) => _womb(c, widget.week, k, widget.count), (
              widget.week,
              k,
              widget.count,
            )),
          );
        },
      ),
    ),
  );
}

void _womb(Canvas c, int week, double k, int count) {
  final z = _Shades.of(ToneName.mother);
  c
    ..drawCircle(const Offset(50, 50), 48, _fill(z.light))
    ..drawCircle(
      const Offset(50, 50),
      41,
      _fill(Color.lerp(z.light, _white, .58)!),
    );
  final grown = .42 + .58 * ((week.clamp(6, 40) - 6) / 34);
  // One in the middle, or two or three sharing the room.
  final places = switch (count) {
    1 => const [(50.0, 50.0, .74, .06)],
    2 => const [(34.0, 42.0, .44, .1), (66.0, 60.0, .44, 3.3)],
    _ => const [
      (36.0, 34.0, .35, .1),
      (67.0, 42.0, .35, 1.7),
      (45.0, 69.0, .35, 3.4),
    ],
  };
  for (final (x, y, s, turn) in places) {
    c
      ..save()
      ..translate(x, y)
      ..rotate(turn + k * .09)
      ..scale(grown * s)
      ..translate(-50, -50);
    _curled(c, k);
    c.restore();
  }
}

void _curled(Canvas c, double k) {
  final skin = _skins[0], shade = _darker(skin, .1);
  c
    // The cord, the back, then the leg and arm in front.
    ..drawPath(
      _d('M 52 74 C 26 72 12 84 26 95 C 38 103 46 96 58 101'),
      _pen(const Color(0xFFE3B9A2), 4),
    )
    ..drawPath(
      _d(
        'M 44 26 C 72 14 98 40 92 68 C 88 88 66 94 55 84 C 46 74 48 62 41 54 Z',
      ),
      _fill(skin),
    )
    ..drawPath(
      _d(
        'M 78 74 Q 62 64 ${54 - k * 4} 70 Q ${50 - k * 6} 76 ${57 - k * 8} 88 '
        'L ${47 - k * 10} 91',
      ),
      _pen(shade, 11),
    )
    ..drawCircle(const Offset(35, 35), 25, _fill(skin))
    ..drawPath(_d('M 64 47 Q 56 63 38 58'), _pen(shade, 9))
    ..drawPath(
      _d('M 34 13 C 35 4 47 3 46 10 C 45 15 38 14 40 9'),
      _pen(_navy, 3),
    )
    ..drawPath(_d('M 47 32 C 53 31 53 42 47 41'), _pen(shade, 3));
  _asleep(c, 25, 36, 1.15);
}

/// A newborn, wrapped and asleep under a small moon. Twins and triplets lie
/// side by side.
class Swaddle extends StatelessWidget {
  const Swaddle({super.key, this.size = 200, this.count = 1});
  final double size;
  final int count;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _Art((c) {
        final z = _Shades.of(ToneName.child);
        _moon(c, 80, 20, 12, _sun);
        for (final (x, y, r) in const [
          (56.0, 11.0, 1.5),
          (96.0, 38.0, 1.4),
          (40.0, 22.0, 1.1),
        ]) {
          c.drawCircle(Offset(x, y), r, _fill(_amber));
        }
        // Something soft to lie on.
        c.drawPath(
          _d('M 0 100 C 0 88 5 83 16 83 L 84 83 C 95 83 100 88 100 100 Z'),
          _fill(_white),
        );
        final n = count.clamp(1, 3);
        if (n == 1) {
          c.drawPath(
            _d(
              'M 30 41 C 56 36 84 42 94 60 C 99 72 94 85 78 86 C 60 88 44 87 30 84 Z',
            ),
            _fill(z.mid),
          );
          c.drawPath(
            _d('M 26 41 C 36 39 46 39 51 41 C 60 54 60 72 57 87 L 26 85 Z'),
            _fill(z.light),
          );
          _hood(c, 26, 63, 23, z.light);
          return;
        }
        final s = n == 2 ? .82 : .58;
        for (var i = 0; i < n; i++) {
          final x = n == 2 ? 27.0 + i * 46 : 19.0 + i * 31;
          c
            ..save()
            ..translate(x, 62)
            ..scale(s)
            ..drawPath(
              _d('M -23 -10 C -28 14 -18 34 0 36 C 18 34 28 14 23 -10 Z'),
              _fill(i.isEven ? z.mid : z.deep.withValues(alpha: .7)),
            )
            ..restore();
          c
            ..save()
            ..translate(x, 62)
            ..scale(s);
          _hood(c, 0, -14, 22, z.light);
          c.restore();
        }
      }, (size, count)),
    ),
  );
}

/// A wrapped head, asleep.
void _hood(Canvas c, double x, double y, double r, Color cloth) {
  c
    ..drawCircle(Offset(x, y), r, _fill(cloth))
    ..drawCircle(Offset(x, y + 1), r * .8, _fill(_skins[0]));
  for (final d in [-1, 1]) {
    c.drawCircle(
      Offset(x + d * r * .52, y + r * .28),
      r * .13,
      _fill(const Color(0xFFD98C74).withValues(alpha: .5)),
    );
  }
  c.drawPath(
    _d(
      'M ${x - r * .3} ${y - r * .62} C ${x - r * .1} ${y - r * .86} '
      '${x + r * .3} ${y - r * .8} ${x + r * .24} ${y - r * .52} '
      'C ${x + r * .18} ${y - r * .34} ${x - r * .06} ${y - r * .42} '
      '${x + r * .04} ${y - r * .56}',
    ),
    _pen(_navy, r * .1),
  );
  _asleep(c, x, y + r * .08, r / 20);
}

void _moon(Canvas c, double x, double y, double r, Color col) => c.drawPath(
  Path.combine(
    PathOperation.difference,
    Path()..addOval(_oval(x, y, r, r)),
    Path()..addOval(_oval(x + r * .52, y - r * .3, r * .86, r * .86)),
  ),
  _fill(col),
);

// ---- Scenery ----------------------------------------------------------------

/// A family under one arch, for the start page.
class FamilyScene extends StatelessWidget {
  const FamilyScene({super.key});
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.infinite,
      painter: _FamilyPainter(
        context.c.plain.tint,
        Theme.of(context).brightness == Brightness.dark,
      ),
    ),
  );
}

class _FamilyPainter extends CustomPainter {
  _FamilyPainter(this.arch, this.dark);
  final Color arch;
  final bool dark;

  @override
  void paint(Canvas c, Size z) {
    // Drawn in a box 200 wide and 110 tall, standing on the lower edge.
    final u = math.min(z.width / 200, z.height / 110);
    c
      ..save()
      ..translate(z.width / 2, z.height)
      ..scale(u);
    c
      ..drawPath(
        Path()
          ..addArc(
            Rect.fromCircle(center: Offset.zero, radius: 98),
            math.pi,
            math.pi,
          )
          ..close(),
        _fill(arch),
      )
      ..clipRect(const Rect.fromLTRB(-100, -112, 100, 0));
    void one(Look l, double x, double w, ToneName tone) {
      c
        ..save()
        ..translate(x - w / 2, -w * 1.16)
        ..scale(w / 100);
      _person(c, l, _Shades.of(tone), fine: w * u >= 60, dark: dark);
      c.restore();
    }

    one(const Look(hair: Hair.side), 25, 74, ToneName.child);
    one(const Look(hair: Hair.bun), -25, 72, ToneName.mother);
    one(const Look(hair: Hair.tuft, age: 3), 1, 46, ToneName.cycle);
    c.restore();
  }

  @override
  bool shouldRepaint(_FamilyPainter o) => o.arch != arch;
}

// ---- Doodles ----------------------------------------------------------------

/// Little flat drawings for a quiet corner. They say nothing a reader needs,
/// so screen readers skip them.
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
    this.tone,
  });
  final Dood kind;
  final double size, turn;

  /// All in one ink. Left out, it wears shades of [tone].
  final Color? color;

  /// Left out, it is the colour of the page.
  final ToneName? tone;
  @override
  Widget build(BuildContext context) {
    final z = color == null
        ? _Shades.of(tone ?? Wearing.of(context))
        : _Shades.ink(color!);
    return ExcludeSemantics(
      child: Transform.rotate(
        angle: turn,
        child: CustomPaint(
          size: Size.square(size),
          painter: _Art((c) => _doodle(c, kind, z), (kind, z)),
        ),
      ),
    );
  }
}

void _doodle(Canvas c, Dood k, _Shades z) {
  void shape(String s, Color col) => c.drawPath(_d(s), _fill(col));
  void dot(double x, double y, double r, Color col) =>
      c.drawCircle(Offset(x, y), r, _fill(col));
  void star(double x, double y, double r, Color col) => c.drawPath(
    Path()..addPolygon([
      for (var i = 0; i < 10; i++)
        Offset(
          x + r * (i.isEven ? 1 : .5) * math.sin(i * math.pi / 5),
          y - r * (i.isEven ? 1 : .5) * math.cos(i * math.pi / 5),
        ),
    ], true),
    _fill(col)
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.fill,
  );
  switch (k) {
    case Dood.star || Dood.spark || Dood.squiggle || Dood.loop || Dood.spiral:
      star(44, 54, 34, z.warm);
      dot(84, 26, 6, z.light);
      dot(80, 82, 4, z.mid);
    case Dood.heart:
      shape(
        'M 50 88 C 6 58 8 18 32 18 C 42 18 48 25 50 33 C 52 25 58 18 68 18 '
        'C 92 18 94 58 50 88 Z',
        z.mid,
      );
      shape('M 24 44 C 22 32 28 27 35 27 C 30 32 28 38 28 45 Z', z.light);
    case Dood.feet:
      for (final (x, y, r) in [(30.0, 58.0, -.18), (70.0, 44.0, .18)]) {
        c
          ..save()
          ..translate(x, y)
          ..rotate(r);
        shape(
          'M -11 -8 C -14 -20 14 -20 12 -6 C 10 6 10 26 0 27 '
          'C -12 27 -6 8 -11 -8 Z',
          z.mid,
        );
        for (var i = 0; i < 5; i++) {
          dot(-13 + i * 6.8, -24 - math.sin(i * .75) * 5, 3.4 - i * .25, z.mid);
        }
        c.restore();
      }
    case Dood.flower:
      c.drawPath(_d('M 50 50 L 50 96'), _pen(z.deep, 4));
      shape('M 50 88 C 52 74 66 70 74 72 C 72 84 62 90 50 88 Z', z.deep);
      for (var i = 0; i < 5; i++) {
        final a = i * math.pi * 2 / 5 - math.pi / 2;
        dot(50 + 17 * math.cos(a), 36 + 17 * math.sin(a), 13, z.light);
      }
      dot(50, 36, 9.5, z.warm);
    case Dood.cloud:
      dot(72, 34, 15, z.warm);
      shape(
        'M 22 76 C 2 76 4 50 24 50 C 26 28 58 26 62 46 C 86 42 92 76 72 76 Z',
        z.light,
      );
    case Dood.leaf:
      c.drawPath(_d('M 50 94 C 50 70 50 52 50 34'), _pen(z.deep, 4));
      shape('M 50 40 C 34 30 36 14 50 6 C 64 14 66 30 50 40 Z', z.mid);
      shape('M 48 64 C 28 64 18 52 16 38 C 34 38 46 48 48 64 Z', z.light);
      shape('M 52 78 C 72 78 82 66 84 52 C 66 52 54 62 52 78 Z', z.mid);
    case Dood.rattle:
      c.drawPath(_d('M 48 48 L 76 78'), _pen(z.deep, 8));
      dot(80, 82, 9, z.light);
      dot(36, 34, 25, z.mid);
      c.drawPath(_d('M 14 40 Q 36 52 58 28'), _pen(z.warm, 7));
    case Dood.boat:
      shape('M 53 10 L 84 52 L 53 52 Z', z.light);
      shape('M 46 24 L 46 52 L 22 52 Z', z.warm);
      shape(
        'M 10 60 L 90 60 C 86 78 78 86 68 86 L 32 86 C 22 86 14 78 10 60 Z',
        z.mid,
      );
    case Dood.plane:
      shape('M 8 46 L 92 12 L 44 60 Z', z.light);
      shape('M 92 12 L 62 86 L 44 60 Z', z.mid);
      shape('M 44 60 L 92 12 L 50 70 L 42 82 Z', z.deep);
    case Dood.kite:
      c.drawPath(
        _d('M 48 68 C 40 78 54 84 40 90 C 30 94 26 86 16 96'),
        _pen(z.warm, 3.4),
      );
      shape('M 58 6 L 86 36 L 48 68 L 34 24 Z', z.mid);
      shape('M 58 6 L 86 36 L 55 33 Z', z.light);
      shape('M 34 24 L 55 33 L 48 68 Z', z.light);
    case Dood.moon:
      _moon(c, 46, 52, 36, z.warm);
      dot(82, 24, 5, z.light);
      dot(90, 62, 3.6, z.mid);
    case Dood.sun:
      dot(50, 50, 40, z.warm.withValues(alpha: z.warm.a * .35));
      dot(50, 50, 26, z.warm);
    case Dood.drops:
      for (final (x, y, r, col) in [
        (32.0, 36.0, 1.1, z.light),
        (72.0, 30.0, .8, z.mid),
        (58.0, 70.0, 1.3, z.mid),
      ]) {
        shape(
          'M $x ${y - 20 * r} C ${x + 18 * r} ${y + 4 * r} ${x + 10 * r} '
          '${y + 16 * r} $x ${y + 16 * r} C ${x - 10 * r} ${y + 16 * r} '
          '${x - 18 * r} ${y + 4 * r} $x ${y - 20 * r} Z',
          col,
        );
      }
    case Dood.duck:
      shape(
        'M 8 34 L 26 27 L 26 40 Z',
        const Color(0xFFE59B5B).withValues(alpha: z.warm.a),
      );
      shape(
        'M 18 54 C 20 90 80 92 90 50 C 78 60 64 60 56 50 L 28 48 Z',
        z.warm,
      );
      dot(42, 32, 20, z.warm);
      dot(37, 28, 3.4, z.deep);
      shape('M 44 64 C 50 78 68 76 70 62 C 62 66 52 66 44 64 Z', z.pale);
    case Dood.blocks:
      for (final (x, y, col) in [
        (12.0, 52.0, z.mid),
        (52.0, 52.0, z.light),
        (32.0, 13.0, z.warm),
      ]) {
        c.drawRRect(
          RRect.fromLTRBR(x, y, x + 36, y + 36, const Radius.circular(5)),
          _fill(col),
        );
      }
      dot(50, 31, 7, z.pale);
      dot(30, 70, 7, z.pale);
      dot(70, 70, 7, z.pale);
    case Dood.balloon:
      c
        ..drawPath(_d('M 64 62 C 60 78 52 80 52 98'), _pen(z.deep, 2.4))
        ..drawPath(_d('M 34 72 C 40 84 50 86 52 98'), _pen(z.deep, 2.4))
        ..drawOval(_oval(66, 34, 22, 27), _fill(z.mid))
        ..drawOval(_oval(32, 50, 17, 21), _fill(z.warm));
    case Dood.butterfly:
      shape('M 50 48 C 34 8 4 14 12 40 C 16 54 34 54 50 50 Z', z.mid);
      shape('M 50 48 C 66 8 96 14 88 40 C 84 54 66 54 50 50 Z', z.mid);
      shape('M 50 50 C 28 54 22 82 34 84 C 46 84 50 66 50 50 Z', z.light);
      shape('M 50 50 C 72 54 78 82 66 84 C 54 84 50 66 50 50 Z', z.light);
      c.drawPath(_d('M 50 40 L 50 70'), _pen(z.deep, 5));
  }
}

// ---- Things in the shop ------------------------------------------------------

class ProductArt extends StatelessWidget {
  const ProductArt(this.icon, {super.key, this.size = 110, this.tone});
  final String icon;
  final double size;
  final ToneName? tone;

  /// Pictures a seller can choose from.
  static const all = [
    'package', 'gift', 'bag', 'towel', 'shirt', 'dress', 'belt', 'onesie', //
    'drop', 'moon', 'bath', 'thermometer', 'bowl', 'tooth', 'book', 'couch', //
    'leaf', 'puzzle',
  ];
  @override
  Widget build(BuildContext context) {
    final z = _Shades.of(tone ?? Wearing.of(context));
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _Art((c) => _product(c, icon, z), (icon, z)),
      ),
    );
  }
}

/// Each picture is a few flat shapes.
void _product(Canvas c, String k, _Shades z) {
  void o(String x, Color col) => c.drawPath(_d(x), _fill(col));
  void line(String x, [Color? col, double w = 3]) =>
      c.drawPath(_d(x), _pen(col ?? z.deep, w));
  void ring(double x, double y, double rx, Color col, [double? ry]) =>
      c.drawOval(_oval(x, y, rx, ry ?? rx), _fill(col));
  void box(double l, double t, double r, double b, Color col, [double q = 4]) =>
      c.drawRRect(RRect.fromLTRBR(l, t, r, b, Radius.circular(q)), _fill(col));
  switch (k) {
    case 'gift':
      box(20, 42, 80, 88, z.light);
      box(14, 30, 86, 46, z.mid);
      box(44, 30, 56, 88, z.warm, 0);
      line(
        'M 50 30 C 26 30 30 8 42 14 C 48 18 50 26 50 30 C 50 26 52 18 58 14 C 70 8 74 30 50 30',
        z.warm,
        4.5,
      );
    case 'bag':
      line('M 34 42 C 34 14 66 14 66 42', z.deep, 5);
      box(14, 38, 86, 88, z.mid, 7);
      box(28, 60, 72, 88, z.light);
      ring(50, 60, 3.4, z.warm);
    case 'towel':
      for (final (i, y) in [70.0, 53.0, 36.0, 19.0].indexed) {
        box(14, y, 86, y + 15, i.isEven ? z.mid : z.light, 7);
      }
    case 'shirt' || 'onesie':
      o(
        k == 'shirt'
            ? 'M 36 18 Q 50 30 64 18 L 90 32 L 82 50 L 70 45 L 72 86 L 28 86 L 30 45 L 18 50 L 10 32 Z'
            : 'M 36 18 Q 50 30 64 18 L 90 32 L 82 50 L 70 45 L 72 74 Q 62 76 58 88 L 42 88 Q 38 76 28 74 L 30 45 L 18 50 L 10 32 Z',
        z.light,
      );
      line('M 37 19 Q 50 31 63 19', z.mid, 4);
      if (k == 'shirt') {
        for (final y in [40.0, 52.0, 64.0]) {
          ring(50, y, 2.6, z.deep);
        }
      } else {
        o('M 50 66 C 34 56 40 42 50 50 C 60 42 66 56 50 66 Z', z.warm);
      }
    case 'dress':
      o(
        'M 38 14 Q 50 26 62 14 L 80 24 L 74 42 L 65 38 C 66 54 76 74 80 88 L 20 88 C 24 74 34 54 35 38 L 26 42 L 20 24 Z',
        z.mid,
      );
      o('M 35 40 L 65 40 L 66 49 L 34 49 Z', z.warm);
    case 'belt':
      o('M 10 44 Q 50 26 90 44 L 88 66 Q 50 86 12 66 Z', z.mid);
      box(38, 34, 62, 77, z.light, 6);
      line('M 45 48 L 55 48 M 45 58 L 55 58');
    case 'drop':
      ring(35, 40, 22, z.light);
      ring(35, 40, 13, z.pale);
      ring(63, 60, 24, z.mid);
      ring(63, 60, 14, z.pale);
    case 'moon':
      o(
        'M 78 14 C 26 0 2 44 18 72 C 32 94 64 92 82 78 C 88 68 78 60 68 66 C 50 76 36 64 38 50 C 40 34 56 32 70 36 C 84 38 88 20 78 14 Z',
        z.mid,
      );
      line('M 28 66 C 38 80 58 82 72 74', z.light, 4);
    case 'bath':
      ring(29, 18, 8, z.mid);
      ring(71, 18, 8, z.mid);
      o('M 50 12 C 80 14 78 44 86 88 L 14 88 C 22 44 20 14 50 12 Z', z.light);
      line('M 27 46 Q 50 56 73 46', z.mid, 5);
      o('M 16 76 L 84 76 L 86 88 L 14 88 Z', z.mid);
    case 'thermometer':
      c
        ..save()
        ..translate(50, 50)
        ..rotate(.7);
      box(-6, -46, 6, -16, z.warm, 5);
      box(-14, -24, 14, 38, z.light, 12);
      box(-8, -15, 8, 8, z.pale);
      line('M -4 -8 L 4 -8 M -4 0 L 2 0');
      ring(0, 23, 5.5, z.mid);
      c.restore();
    case 'bowl':
      line('M 60 48 L 86 16', z.deep, 5);
      ring(87, 15, 6, z.deep, 7);
      ring(50, 48, 36, z.warm, 9);
      o('M 14 48 C 16 92 84 92 86 48 Q 50 62 14 48 Z', z.mid);
    case 'tooth':
      for (final (a, col) in [(-.32, z.mid), (.32, z.warm)]) {
        c
          ..save()
          ..translate(50 + a * 42, 52)
          ..rotate(a);
        box(-3, -26, 3, -4, col, 0);
        box(-6, -8, 6, 42, col, 5);
        box(-8, -42, 8, -22, z.light, 3);
        c.restore();
      }
    case 'book':
      o('M 50 28 C 36 16 20 18 10 22 L 10 78 C 22 74 38 74 50 84 Z', z.light);
      o('M 50 28 C 64 16 80 18 90 22 L 90 78 C 78 74 62 74 50 84 Z', z.mid);
      ring(30, 46, 9, z.warm);
      line('M 60 42 L 80 38 M 60 52 L 80 48 M 60 62 L 76 59', z.pale);
    case 'puzzle':
      for (final (i, (y, w)) in const [
        (72.0, 38.0),
        (57.0, 32.0),
        (42.0, 26.0),
        (27.0, 19.0),
      ].indexed) {
        box(50 - w, y, 50 + w, y + 14, [z.deep, z.mid, z.light, z.mid][i], 7);
      }
      ring(50, 17, 9, z.warm);
    case 'leaf':
      for (final (y, col) in [(18.0, z.light), (40.0, z.mid)]) {
        o(
          'M 12 $y Q 50 ${y + 9} 88 $y L 84 ${y + 18} Q 66 ${y + 22} 62 ${y + 44} Q 50 ${y + 50} 38 ${y + 44} Q 34 ${y + 22} 16 ${y + 18} Z',
          col,
        );
      }
    case 'couch':
      box(18, 26, 82, 70, z.light, 14);
      o(
        'M 10 50 Q 18 44 24 52 L 24 62 L 76 62 L 76 52 Q 84 44 90 50 L 88 82 L 12 82 Z',
        z.mid,
      );
      box(36, 38, 60, 60, z.warm);
    default:
      o('M 18 34 L 50 48 L 50 90 L 18 76 Z', z.mid);
      o('M 82 34 L 50 48 L 50 90 L 82 76 Z', z.deep);
      o('M 18 34 L 50 20 L 82 34 L 50 48 Z', z.light);
      o('M 32 28 L 64 42 L 64 52 L 68 50 L 68 40 L 36 26 Z', z.warm);
  }
}
