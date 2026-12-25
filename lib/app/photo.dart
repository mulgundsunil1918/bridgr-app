import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../design/kit.dart';

/// The largest photo that still fits in one saved document, as text.
const photoLimit = 900000;

/// Takes or chooses a photo and makes it small enough to keep. Null when
/// nothing was chosen or it did not work, which is said on screen.
Future<String?> pickPhoto(BuildContext context, {double side = 1300}) async {
  final from = await showModalBottomSheet<ImageSource>(
    context: context,
    backgroundColor: context.c.surface,
    useRootNavigator: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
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
