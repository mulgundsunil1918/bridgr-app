import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image/image.dart' as img;

import '../design/kit.dart';
import 'photo.dart';

/// Profile photos are square and this many points on a side.
const portraitSide = 480;

/// Decoded once, so the same face is not unpacked for every small circle.
final _seen = <String, Uint8List>{};
Uint8List photoBytes(String text) {
  if (_seen.length > 40) _seen.clear();
  return _seen['${text.length}.${text.hashCode}'] ??= base64Decode(text);
}

class SquarePhoto extends StatelessWidget {
  const SquarePhoto(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.expand(
      child: Image.memory(
        photoBytes(text),
        fit: BoxFit.cover,
        gaplessPlayback: true,
      ),
    ),
  );
}

class RoundPhoto extends StatelessWidget {
  const RoundPhoto(this.text, {super.key, required this.size});
  final String text;
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: ClipOval(child: SquarePhoto(text)),
  );
}

/// Add, change or remove a photo inside a form. [onPick] gets empty text when
/// the photo is taken away.
class PhotoField extends StatelessWidget {
  const PhotoField(
    this.photo,
    this.onPick, {
    super.key,
    this.tone = ToneName.plain,
  });
  final String photo;
  final ValueChanged<String> onPick;
  final ToneName tone;

  @override
  Widget build(BuildContext context) {
    final t = context.c.tone(tone);
    Future<void> pick() async {
      final x = await pickPortrait(context);
      if (x != null && context.mounted) onPick(x);
    }

    return Labelled(
      'Photo',
      Row(
        children: [
          ExcludeSemantics(
            child: InkResponse(
              onTap: pick,
              child: photo == ''
                  ? Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: t.bold,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Ph.camera, size: 26, color: t.deep),
                    )
                  : RoundPhoto(photo, size: 64),
            ),
          ),
          gap(12),
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Pick(
                  photo == '' ? 'Add a photo' : 'Change the photo',
                  false,
                  pick,
                ),
                if (photo != '') Pick('Remove', false, () => onPick('')),
              ],
            ),
          ),
        ],
      ),
      help: photo == '' ? 'If you like. A drawing is shown until then.' : null,
    );
  }
}

/// Takes or chooses a photo, then lets the family place the face in the
/// circle. Null when they stopped on the way.
Future<String?> pickPortrait(BuildContext context) async {
  final x = await pickPhoto(context, side: 1200);
  if (x == null || !context.mounted) return null;
  return showDialog<String>(
    context: context,
    builder: (_) => PlacePhoto(base64Decode(x)),
  );
}

/// Move and zoom until the face sits in the circle.
class PlacePhoto extends StatefulWidget {
  const PlacePhoto(this.bytes, {super.key});
  final Uint8List bytes;
  @override
  State<PlacePhoto> createState() => _PlacePhotoState();
}

class _PlacePhotoState extends State<PlacePhoto> {
  static const _side = 264.0;
  final _shot = GlobalKey();
  final _at = TransformationController();
  Size? _size;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _measure();
  }

  @override
  void dispose() {
    _at.dispose();
    super.dispose();
  }

  Future<void> _measure() async {
    try {
      final codec = await ui.instantiateImageCodec(widget.bytes);
      final f = await codec.getNextFrame();
      final w = f.image.width.toDouble(), h = f.image.height.toDouble();
      f.image.dispose();
      codec.dispose();
      if (!mounted) return;
      // The short side fills the frame; the long side can be moved.
      final k = _side / (w < h ? w : h);
      setState(() {
        _size = Size(w * k, h * k);
        // Start in the middle, and a little high, where faces are.
        _at.value = Matrix4.translationValues(
          (_side - w * k) / 2,
          (_side - h * k) * .35,
          0,
        );
      });
    } catch (_) {
      if (!mounted) return;
      say(context, 'The photo could not be opened. Try another one.');
      Navigator.pop(context);
    }
  }

  void _zoom(double by) {
    final now = _at.value.getMaxScaleOnAxis();
    final k = (now * by).clamp(1.0, 5.0) / now;
    final z = _size!;
    // Around the middle of the frame, never past the edge of the picture.
    final t = _at.value.getTranslation();
    const mid = _side / 2;
    final next = now * k;
    double hold(double v, double full) => v.clamp(_side - full * next, 0.0);
    _at.value = Matrix4.identity()
      ..translateByDouble(
        hold(mid + (t.x - mid) * k, z.width),
        hold(mid + (t.y - mid) * k, z.height),
        0,
        1,
      )
      ..scaleByDouble(next, next, 1, 1);
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      final box =
          _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final x = await box.toImage(pixelRatio: portraitSide / _side);
      final raw = await x.toByteData();
      final text = portraitText(raw!, x.width, x.height);
      x.dispose();
      if (mounted) Navigator.pop(context, text);
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      say(context, 'The photo could not be saved. Try another one.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c, z = _size;
    return Dialog(
      backgroundColor: c.surface,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 344),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Place the face in the circle',
                style: T.head.copyWith(color: c.ink),
              ),
              gap(4),
              Text(
                'Move the photo, or make it larger.',
                style: T.small.copyWith(color: c.soft),
              ),
              gap(16),
              SizedBox.square(
                dimension: _side,
                child: z == null
                    ? const Center(child: CircularProgressIndicator())
                    : Stack(
                        children: [
                          RepaintBoundary(
                            key: _shot,
                            child: ColoredBox(
                              color: c.plain.bold,
                              child: InteractiveViewer(
                                transformationController: _at,
                                constrained: false,
                                minScale: 1,
                                maxScale: 5,
                                child: Image.memory(
                                  widget.bytes,
                                  width: z.width,
                                  height: z.height,
                                  fit: BoxFit.fill,
                                  semanticLabel: 'The photo you chose',
                                ),
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: IgnorePointer(
                              child: CustomPaint(painter: _Ring(c.surface)),
                            ),
                          ),
                        ],
                      ),
              ),
              gap(8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconAct(
                    Ph.minus,
                    'Smaller',
                    z == null ? null : () => _zoom(1 / 1.25),
                  ),
                  gap(16),
                  IconAct(
                    Ph.plus,
                    'Larger',
                    z == null ? null : () => _zoom(1.25),
                  ),
                ],
              ),
              gap(8),
              Btn('Use this photo', z == null || _busy ? null : _save),
              gap(8),
              Btn('Cancel', () => Navigator.pop(context), second: true),
            ],
          ),
        ),
      ),
    );
  }
}

/// The picked square as small JPEG text.
String portraitText(ByteData raw, int w, int h) {
  final x = img.Image.fromBytes(
    width: w,
    height: h,
    bytes: raw.buffer,
    numChannels: 4,
  );
  return base64Encode(img.encodeJpg(x, quality: 82));
}

/// Veils what falls outside the circle.
class _Ring extends CustomPainter {
  _Ring(this.veil);
  final Color veil;
  @override
  void paint(Canvas canvas, Size z) {
    final all = Offset.zero & z;
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(all)
        ..addOval(all.deflate(2)),
      Paint()..color = veil.withValues(alpha: .72),
    );
    canvas.drawOval(
      all.deflate(2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = veil,
    );
  }

  @override
  bool shouldRepaint(_Ring o) => o.veil != veil;
}
