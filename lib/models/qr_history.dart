import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../widgets/decorated_qr_code.dart';

class QrHistory {
  final int? id;
  final String title;
  final String inputType;
  final String content;

  final Color qrColor;
  final Color backgroundColor;
  final Uint8List? logoImage;

  final QrFrameStyle frameStyle;
  final Color frameColor;

  final String labelText;
  final QrTextPosition textPosition;
  final double textSize;
  final QrFontStyle fontStyle;

  final DateTime createdAt;
  final DateTime updatedAt;

  const QrHistory({
    this.id,
    required this.title,
    required this.inputType,
    required this.content,
    required this.qrColor,
    required this.backgroundColor,
    this.logoImage,
    required this.frameStyle,
    required this.frameColor,
    required this.labelText,
    required this.textPosition,
    required this.textSize,
    required this.fontStyle,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'input_type': inputType,
      'content': content,
      'qr_color': qrColor.toARGB32(),
      'background_color': backgroundColor.toARGB32(),
      'logo_image': logoImage,
      'frame_style': frameStyle.name,
      'frame_color': frameColor.toARGB32,
      'label_text': labelText,
      'text_position': textPosition.name,
      'text_size': textSize,
      'font_style': fontStyle.name,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    }; //保存用の変換メソッド
  }

  factory QrHistory.fromMap(Map<String, dynamic> map) {
    return QrHistory(
      id: map['id'] as int?,
      title: map['title'] as String,
      inputType: map['input_type'] as String,
      content: map['content'] as String,

      qrColor: Color(map['qr_color'] as int),
      backgroundColor: Color(map['background_color'] as int),

      logoImage: map['logo_image'] as Uint8List?,

      frameStyle: QrFrameStyle.values.byName(map['frame_style'] as String),
      frameColor: Color(map['frame_color'] as int),

      labelText: map['label_text'] as String,

      textPosition: QrTextPosition.values.byName(
        map['text_position'] as String,
      ),

      textSize: (map['text_size'] as num).toDouble(),

      fontStyle: QrFontStyle.values.byName(map['font_style'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  } //取得したデータをQrHistoryオブジェクトに変換。factoryはdartのコンストラクター
}
