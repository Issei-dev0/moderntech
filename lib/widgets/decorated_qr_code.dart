import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

enum QrFrameStyle { none, simple, rounded, bubble }

enum QrTextPosition { top, bottom }

enum QrFontStyle { gothic, serif, rounded, bold }

class DecoratedQrCode extends StatelessWidget {
  final String data;
  final Color foreground;
  final Color background;
  final double size;
  final Uint8List? logo;
  final QrFrameStyle frameStyle;
  final Color frameColor;
  final String labelText;
  final QrTextPosition textPosition;
  final double textSize;
  final QrFontStyle fontStyle;

  const DecoratedQrCode({
    super.key,
    required this.data,
    required this.foreground,
    required this.background,
    required this.size,
    this.logo,
    this.frameStyle = QrFrameStyle.none,
    this.frameColor = Colors.black,
    this.labelText = '',
    this.textPosition = QrTextPosition.bottom,
    this.textSize = 18.0,
    this.fontStyle = QrFontStyle.gothic,
  });

  Widget buildQrImage() {
    return SizedBox(
      width: size,
      height: size,
      child: QrImageView(
        data: data,
        version: QrVersions.auto,
        size: size,
        backgroundColor: background,

        errorCorrectionLevel: QrErrorCorrectLevel.H,

        eyeStyle: QrEyeStyle(eyeShape: QrEyeShape.square, color: foreground),

        dataModuleStyle: QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: foreground,
        ),

        embeddedImage: logo == null ? null : MemoryImage(logo!),

        embeddedImageStyle: QrEmbeddedImageStyle(
          size: Size(size * 0.2, size * 0.2),
        ),
      ),
    );
  }

  TextStyle buildLabelStyle() {
    final baseStyle = TextStyle(fontSize: textSize, color: foreground);

    switch (fontStyle) {
      case QrFontStyle.gothic:
        return GoogleFonts.notoSansJp(textStyle: baseStyle);

      case QrFontStyle.serif:
        return GoogleFonts.notoSerifJp(textStyle: baseStyle);

      case QrFontStyle.rounded:
        return GoogleFonts.mPlusRounded1c(textStyle: baseStyle);

      case QrFontStyle.bold:
        return GoogleFonts.delaGothicOne(textStyle: baseStyle);
    }
  }

  Widget buildQrContent() {
    final qr = buildQrImage();

    if (labelText.trim().isEmpty) {
      return qr;
    }

    final label = SizedBox(
      width: size,
      child: Text(
        labelText,
        textAlign: TextAlign.center,
        style: buildLabelStyle(),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (textPosition == QrTextPosition.top) ...[
          label,
          const SizedBox(height: 12),
        ],

        qr,

        if (textPosition == QrTextPosition.bottom) ...[
          const SizedBox(height: 12),
          label,
        ],
      ],
    );
  }

  Widget buildFramedQrCode() {
    final qr = buildQrContent();

    switch (frameStyle) {
      case QrFrameStyle.none:
        return qr;

      case QrFrameStyle.simple:
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: background,
            border: Border.all(color: frameColor, width: 3),
          ),
          child: qr,
        );

      case QrFrameStyle.rounded:
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: frameColor, width: 4),
          ),
          child: qr,
        );

      case QrFrameStyle.bubble:
        return CustomPaint(
          painter: BubbleFramePainter(
            borderColor: frameColor,
            backgroundColor: background,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
            child: Center(widthFactor: 1.0, heightFactor: 1.0, child: qr),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return buildFramedQrCode();
  }
}

class BubbleFramePainter extends CustomPainter {
  final Color borderColor;
  final Color backgroundColor;

  BubbleFramePainter({
    required this.borderColor,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const radius = 20.0;
    const tailHeight = 24.0;
    const inset = 2.0;

    final w = size.width - inset;
    final h = size.height - tailHeight - inset;

    final path = Path()
      ..moveTo(radius, inset)
      ..lineTo(w - radius, inset)
      ..quadraticBezierTo(w, inset, w, radius)
      ..lineTo(w, h - radius)
      ..quadraticBezierTo(w, h, w - radius, h)
      ..lineTo(w * 0.6, h)
      ..lineTo(w * 0.4, size.height - inset)
      ..lineTo(w * 0.4, h)
      ..lineTo(radius, h)
      ..quadraticBezierTo(inset, h, inset, h - radius)
      ..lineTo(inset, radius)
      ..quadraticBezierTo(inset, inset, radius, inset)
      ..close();

    final fillPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.fill;

    canvas.drawPath(path, fillPaint);

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant BubbleFramePainter oldDelegate) {
    return oldDelegate.borderColor != borderColor ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}
