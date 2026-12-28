import 'dart:convert';

import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

import '../design/kit.dart';

/// The largest photo that still fits in one saved document, as text.
const photoLimit = 900000;

/// Most pages in one scan. They are kept under each other as one picture.
const scanPages = 4;

/// The document scanner belongs to the phone: Google’s on Android, Apple’s on
/// an iPhone. A web page has neither.
bool get canScan =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// Finds the edges of a paper, straightens it and cleans it up, on the phone
/// itself. Null when nothing was scanned.
Future<String?> scanPaper(BuildContext context) async {
  try {
    final r = await CunningDocumentScanner.scanDocuments(noOfPages: scanPages);
    final paths = r?.images ?? const <String>[];
    if (paths.isEmpty) return null;
    final pages = [for (final p in paths) await XFile(p).readAsBytes()];
    final x = await compute(joinPages, pages);
    // The scanner’s own copies are not needed any more.
    await CunningDocumentScanner.cleanCache();
    if (x != null) {
      if (r!.discardedPages > 0 && context.mounted) {
        say(context, 'Only the first $scanPages pages were kept.');
      }
      return x;
    }
    if (context.mounted) {
      say(context, 'That scan is too large. Try fewer pages.');
    }
  } on CunningDocumentScannerException catch (e) {
    if (context.mounted) {
      say(
        context,
        e.code == 'permission_denied'
            ? 'Bridgr may not use the camera. Allow it in your phone’s settings.'
            : 'The scanner could not open. Take a photo instead.',
      );
    }
  } catch (_) {
    if (context.mounted) {
      say(context, 'The scanner could not open. Take a photo instead.');
    }
  }
  return null;
}

/// Puts the pages under each other and makes them small enough to keep, as
/// text. Null when even the smallest is too large.
String? joinPages(List<Uint8List> pages) {
  final all = [
    for (final p in pages)
      if (img.decodeImage(p) case final x?) img.bakeOrientation(x),
  ];
  if (all.isEmpty) return null;
  for (final (wide, quality) in const [
    (1200, 72),
    (1050, 64),
    (900, 58),
    (760, 50),
  ]) {
    final fit = [
      for (final x in all)
        x.width > wide
            ? img.copyResize(
                x,
                width: wide,
                interpolation: img.Interpolation.average,
              )
            : x,
    ];
    final w = fit.map((x) => x.width).reduce((a, b) => a > b ? a : b);
    const line = 12;
    final tall = fit.fold(0, (h, x) => h + x.height) + line * (fit.length - 1);
    final out = img.Image(width: w, height: tall)
      ..clear(img.ColorRgb8(214, 220, 232));
    var y = 0;
    for (final x in fit) {
      img.compositeImage(out, x, dstX: (w - x.width) ~/ 2, dstY: y);
      y += x.height + line;
    }
    final text = base64Encode(img.encodeJpg(out, quality: quality));
    if (text.length <= photoLimit) return text;
  }
  return null;
}

/// Takes or chooses a photo and makes it small enough to keep. Null when
/// nothing was chosen or it did not work, which is said on screen.
///
/// [paper] offers the document scanner first, for reports and certificates.
Future<String?> pickPhoto(
  BuildContext context, {
  double side = 1300,
  bool paper = false,
}) async {
  // A source, or true for the scanner.
  final from = await showModalBottomSheet<Object>(
    context: context,
    backgroundColor: context.c.surface,
    useRootNavigator: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (paper && canScan)
              Item(
                lead: const Glyph(Ph.fileText, size: 44),
                title: 'Scan a document',
                sub: 'Finds the edges and straightens the page',
                onTap: () => Navigator.pop(ctx, true),
              ),
            Item(
              lead: const Glyph(Ph.camera, size: 44),
              title: 'Take a photo',
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            Item(
              lead: const Glyph(Ph.folderOpen, size: 44),
              title: 'Choose one from this phone',
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    ),
  );
  if (from == null || !context.mounted) return null;
  if (from is! ImageSource) return scanPaper(context);
  try {
    final f = await ImagePicker().pickImage(
      source: from,
      maxWidth: side,
      maxHeight: side,
      imageQuality: 60,
    );
    if (f == null) return null;
    final x = base64Encode(await f.readAsBytes());
    if (x.length <= photoLimit) return x;
    if (context.mounted) {
      say(context, 'That photo is too large. Try a closer crop.');
    }
  } catch (_) {
    if (context.mounted) {
      say(context, 'The photo could not be opened. Try another one.');
    }
  }
  return null;
}
