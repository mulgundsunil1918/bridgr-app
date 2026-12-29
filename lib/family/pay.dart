import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr/qr.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app/scope.dart';
import '../design/kit.dart';
import '../domain/models.dart';

/// name@bank, as printed under every UPI code.
final upiShape = RegExp(r'^[A-Za-z0-9._-]{2,64}@[A-Za-z][A-Za-z0-9]{1,30}$');

/// The link every UPI app understands. The family sees and approves the
/// payment in their own app; Bridgr never touches it.
Uri upiLink(Provider p, Booking b) => Uri.parse(
  'upi://pay?${[('pa', p.upi), ('pn', p.name), ('am', b.total.toStringAsFixed(2)), ('cu', 'INR'), ('tn', 'Bridgr ${b.id}')].map((e) => '${e.$1}=${Uri.encodeComponent(e.$2).replaceAll('%40', '@')}').join('&')}',
);

/// Pay one provider for one visit, straight into their account.
Future<void> paySheet(BuildContext context, Booking b) {
  final s = context.act, p = s.provider(b.providerId)!;
  final link = s.live ? upiLink(p, b).toString() : 'Bridgr sample. Not real.';
  final phone =
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  return sheet(
    context,
    title: 'Pay ${money(b.total)} to ${p.name}',
    body: (ctx, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: QrPicture(link, sample: !s.live)),
        gap(12),
        Text(
          s.live
              ? 'Scan with any UPI app. The money goes straight to ${p.name}, not to Bridgr.'
              : 'This is a sample code. Nothing can be paid with it.',
          textAlign: TextAlign.center,
          style: T.body.copyWith(color: ctx.c.soft),
        ),
        if (s.live) ...[
          gap(8),
          Text(
            p.upi,
            textAlign: TextAlign.center,
            style: T.strong.copyWith(color: ctx.c.ink),
          ),
          gap(12),
          if (phone) ...[
            Btn('Open my UPI app', () async {
              var ok = false;
              try {
                ok = await launchUrl(
                  Uri.parse(link),
                  mode: LaunchMode.externalApplication,
                );
              } catch (_) {}
              if (!ok && context.mounted) {
                say(context, 'No UPI app opened. Copy the UPI ID instead.');
              }
            }, icon: Ph.wallet),
            gap(8),
          ],
          Btn(
            'Copy the UPI ID',
            () async {
              await Clipboard.setData(ClipboardData(text: p.upi));
              if (context.mounted) say(context, 'Copied');
            },
            second: true,
            icon: Ph.copy,
          ),
          gap(8),
          Text(
            'If your app refuses the code, pay to the UPI ID and type the amount yourself. Check the name before you pay.',
            style: T.small.copyWith(color: ctx.c.faint),
          ),
        ],
        gap(16),
        Btn(s.live ? 'I have paid' : 'Pretend I have paid', () {
          Navigator.pop(ctx);
          s.sayPaid(b);
          say(context, 'Thank you. ${p.name} will check and confirm.');
        }),
      ],
    ),
  );
}

/// Always black on white, or cameras cannot read it.
class QrPicture extends StatelessWidget {
  const QrPicture(this.data, {super.key, this.size = 208, this.sample = false});
  final String data;
  final double size;
  final bool sample;
  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: sample ? 'Sample payment code' : 'Payment code to scan',
    child: ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(R.md),
          border: Border.all(color: context.c.line),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(size: Size.infinite, painter: _Qr(data)),
            if (sample)
              Transform.rotate(
                angle: -.3,
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: Text(
                    'SAMPLE',
                    textScaler: TextScaler.noScaling,
                    style: T.head.copyWith(color: Palette.day.ink),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _Qr extends CustomPainter {
  _Qr(this.data)
    : image = QrImage(
        QrCode.fromData(data: data, errorCorrectLevel: QrErrorCorrectLevel.M),
      );
  final String data;
  final QrImage image;
  @override
  void paint(Canvas canvas, Size size) {
    final n = image.moduleCount, d = size.width / n;
    final ink = Paint()
      ..color = Colors.black
      ..isAntiAlias = false;
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (image.isDark(y, x)) {
          canvas.drawRect(Rect.fromLTWH(x * d, y * d, d + .4, d + .4), ink);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_Qr old) => old.data != data;
}

/// Where the money stands, in a family's words. Null when there is nothing to
/// add to the amount itself.
String? moneyLine(Booking b, String name) => switch (b) {
  _ when b.owed && !b.refunded =>
    '$name owes you ${money(b.refund)} back. They pay it to you directly.',
  _ when b.told && !b.paid =>
    'You said you paid. Waiting for $name to confirm it arrived.',
  _ => null,
};
