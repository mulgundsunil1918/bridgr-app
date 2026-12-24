import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../design/kit.dart';

/// Prints one page, or saves it as a PDF. The page is drawn by the app itself
/// and printed as a picture, so Kannada and Hindi names come out right.
Future<void> printPage(
  BuildContext context,
  String name,
  List<Widget> children,
) async {
  final key = GlobalKey();
  final layer = Overlay.of(context, rootOverlay: true);
  final entry = OverlayEntry(
    builder: (_) => Positioned(
      left: -4000,
      top: 0,
      child: ExcludeSemantics(
        child: RepaintBoundary(key: key, child: SheetOfPaper(children)),
      ),
    ),
  );
  layer.insert(entry);
  try {
    await WidgetsBinding.instance.endOfFrame;
    await WidgetsBinding.instance.endOfFrame;
    final box =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await box.toImage(pixelRatio: 2);
    // Raw pixels, so nothing has to be unpacked again on a slow phone.
    final raw = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final wide = image.width, tall = image.height;
    image.dispose();
    final doc = pw.Document(title: name);
    final picture = pw.RawImage(
      bytes: raw!.buffer.asUint8List(),
      width: wide,
      height: tall,
    );
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Align(
          alignment: pw.Alignment.topCenter,
          child: pw.Image(picture, fit: pw.BoxFit.scaleDown),
        ),
      ),
    );
    await Printing.layoutPdf(name: name, onLayout: (_) => doc.save());
  } catch (e) {
    debugPrint('Printing failed: $e');
    if (context.mounted) {
      say(context, 'Printing did not open. Copy it as text instead.');
    }
  } finally {
    entry.remove();
  }
}

/// White paper with dark ink, whatever colours the app is wearing.
class SheetOfPaper extends StatelessWidget {
  const SheetOfPaper(this.children, {super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => MediaQuery(
    data: const MediaQueryData(size: Size(794, 1123)),
    child: Theme(
      data: buildTheme(Palette.day, Brightness.light),
      child: Material(
        color: Colors.white,
        child: Container(
          width: 794,
          constraints: const BoxConstraints(minHeight: 1123),
          padding: const EdgeInsets.all(56),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    ),
  );
}

/// A heading and its lines, for paper.
class PaperPart extends StatelessWidget {
  const PaperPart(this.title, this.lines, {super.key});
  final String title;
  final List<(String, String)> lines;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: T.head.copyWith(color: Palette.day.ink)),
        const Divider(height: 14, thickness: 1.2),
        for (final (a, b) in lines)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (a.isNotEmpty)
                  SizedBox(
                    width: 220,
                    child: Text(
                      a,
                      style: T.small.copyWith(color: Palette.day.soft),
                    ),
                  ),
                Expanded(
                  child: Text(
                    b,
                    style: T.small.copyWith(
                      color: Palette.day.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class PaperHead extends StatelessWidget {
  const PaperHead(this.title, this.sub, {super.key});
  final String title, sub;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Wordmark(),
      gap(18),
      Text(title, style: T.title.copyWith(color: Palette.day.ink)),
      Text(sub, style: T.body.copyWith(color: Palette.day.soft)),
    ],
  );
}
