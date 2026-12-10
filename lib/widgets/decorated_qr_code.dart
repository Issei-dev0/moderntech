import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class DecoratedQrCode extends StatelessWidget {
  final String data;
  final Color foreground;
  final Color background;
  final double size;
  final Uint8List? logo;

  const DecoratedQrCode({
    super.key,
    required this.data,
    required this.foreground,
    required this.background,
    required this.size,
    this.logo,
  });

  @override
  Widget build(BuildContext context) {
    return QrImageView(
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
    );
  }
}
