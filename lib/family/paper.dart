import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../design/kit.dart';

/// Draws pages of A4 inside the app and puts them in a PDF as pictures, so
/// Kannada and Hindi names come out right.
Future<pw.Document> _draw(
  BuildContext context,
  String name,
  List<SheetOfPaper> pages,
) async {
  final layer = Overlay.of(context, rootOverlay: true);
  final doc = pw.Document(title: name);
  for (final page in pages) {
    final key = GlobalKey();
    final entry = OverlayEntry(
      builder: (_) => Positioned(
        left: -4000,
        top: 0,
        child: ExcludeSemantics(
          child: RepaintBoundary(key: key, child: page),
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
    } finally {
      entry.remove();
    }
  }
  return doc;
}

/// Prints one page, or saves it as a PDF from the print window.
Future<void> printPage(
  BuildContext context,
  String name,
  List<Widget> children,
) async {
  try {
    final doc = await _draw(context, name, [SheetOfPaper(children)]);
    await Printing.layoutPdf(name: name, onLayout: (_) => doc.save());
  } catch (e) {
    debugPrint('Printing failed: $e');
    if (context.mounted) {
      say(context, 'Printing did not open. Copy it as text instead.');
    }
  }
}

/// Makes one A4 PDF file: a download on the web, the share window on a phone.
Future<void> savePages(
  BuildContext context,
  String name,
  List<List<Widget>> pages,
) => saveSheets(context, name, [for (final x in pages) SheetOfPaper(x)]);

/// The same for pages that have a look of their own, or the print window.
Future<void> saveSheets(
  BuildContext context,
  String name,
  List<SheetOfPaper> pages, {
  bool print = false,
  String? photo,
}) async {
  say(context, 'Making the PDF');
  try {
    final doc = await _draw(context, name, pages);
    if (photo != null) {
      for (final x in await compute(paperPages, base64Decode(photo))) {
        doc.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.all(24),
            build: (_) => pw.Center(
              child: pw.Image(pw.MemoryImage(x), fit: pw.BoxFit.contain),
            ),
          ),
        );
      }
    }
    final bytes = await doc.save();
    await (print
        ? Printing.layoutPdf(name: name, onLayout: (_) => bytes)
        : Printing.sharePdf(bytes: bytes, filename: '$name.pdf'));
  } catch (e) {
    debugPrint('PDF failed: $e');
    if (context.mounted) say(context, 'The PDF could not be made. Try again.');
  }
}

/// A photo of one paper stays as it is. Several pages kept under each other are
/// cut back into sheets, each repeating a little of the one before, so that no
/// line is lost at a cut.
List<Uint8List> paperPages(Uint8List photo) {
  final x = img.decodeImage(photo);
  if (x == null) return const [];
  final sheet = (x.width * 1.42).round();
  if (x.height <= sheet * 1.25) return [photo];
  final step = (sheet * .94).round();
  return [
    for (var y = 0; y < x.height - (sheet - step); y += step)
      img.encodeJpg(
        img.copyCrop(
          x,
          x: 0,
          y: y,
          width: x.width,
          height: math.min(sheet, x.height - y),
        ),
        quality: 80,
      ),
  ];
}

/// White paper with dark ink, whatever colours the app is wearing.
class SheetOfPaper extends StatelessWidget {
  const SheetOfPaper(
    this.children, {
    super.key,
    this.color = Colors.white,
    this.pad = 56,
  });
  final List<Widget> children;
  final Color color;
  final double pad;
  @override
  Widget build(BuildContext context) => MediaQuery(
    data: const MediaQueryData(size: Size(794, 1123)),
    child: Theme(
      data: buildTheme(Palette.day, Brightness.light),
      child: Material(
        color: color,
        child: Container(
          width: 794,
          constraints: const BoxConstraints(minHeight: 1123),
          padding: EdgeInsets.all(pad),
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
      gap(16),
      Text(title, style: T.title.copyWith(color: Palette.day.ink)),
      Text(sub, style: T.body.copyWith(color: Palette.day.soft)),
    ],
  );
}
