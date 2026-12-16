import 'package:flutter/material.dart';

import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:file_saver/file_saver.dart';

import '../widgets/decorated_qr_code.dart';

import 'package:google_fonts/google_fonts.dart';

import '../models/qr_history.dart';
import '../repositories/qr_history_repository.dart';

class CreateScreen extends StatefulWidget {
  const CreateScreen({super.key});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  String inputType = 'URL';

  final TextEditingController controller = //入力欄の内容を管理するクラス
      TextEditingController(); //コントローラーのインスタンス

  Color frameColor = Colors.black;
  Color qrColor = Colors.black;
  Color backgroundColor = Colors.white;

  Uint8List? logoImage;
  final ImagePicker imagePicker = ImagePicker();
  final GlobalKey qrKey = GlobalKey();

  QrFrameStyle frameStyle = QrFrameStyle.none;

  String labelText = '';
  QrTextPosition textPosition = QrTextPosition.bottom;

  double textSize = 18.0;
  QrFontStyle fontStyle = QrFontStyle.gothic;

  final QrHistoryRepository repository = QrHistoryRepository();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  } //画面のstateが破棄されたらコントローラーが使用していたリソースの開放

  @override
  Widget build(BuildContext context) {
    final errorMessage = validateInput();
    return Center(
      child: SingleChildScrollView(
        //スクロールを可能にする
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'QRコード作成',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              //ここにQRコード作成用のフォームを追加する

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    //利用可能な余白を埋める
                    child: Card(
                      color: Colors.white,
                      child: Container(
                        height: 520,
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.stretch, //子Widgetを横幅いっぱいに広げる
                          children: [
                            const Text(
                              '入力内容',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 20),

                            SegmentedButton<String>(
                              segments: const [
                                ButtonSegment(value: 'URL', label: Text('URL')),
                                ButtonSegment(
                                  value: 'Text',
                                  label: Text('テキスト'),
                                ),
                              ],
                              selected: {inputType},
                              onSelectionChanged: (value) {
                                setState(() {
                                  //状態を更新するためにsetStateを呼び出す
                                  inputType = value.first;
                                });
                              },
                            ),

                            const SizedBox(height: 20),

                            TextField(
                              controller: controller,

                              onChanged: (value) {
                                setState(() {});
                              }, //入力に対するリアルタイム生成

                              maxLines: 5,
                              decoration: InputDecoration(
                                border: const OutlineInputBorder(),
                                hintText: inputType == 'URL'
                                    ? 'https://example.com'
                                    : 'テキストを入力してください',

                                errorText: controller.text.isEmpty
                                    ? null
                                    : errorMessage,
                              ),
                            ),
                            const SizedBox(height: 20),

                            OutlinedButton.icon(
                              onPressed: showCustomizeDialog,
                              icon: const Icon(Icons.palette_outlined),
                              label: const Text('カスタマイズ'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 24), //カード間の余白

                  Expanded(
                    child: Card(
                      color: Colors.white,
                      child: Container(
                        height: 520,
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'プレビュー',
                              textAlign: TextAlign.center, //テキストの位置を中央にする
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            SizedBox(height: 24),

                            Expanded(
                              child: Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: RepaintBoundary(
                                    key: qrKey,
                                    child: buildQrCode(
                                      qrColor,
                                      backgroundColor,
                                      220,
                                      logoImage,
                                      frameStyle,
                                      frameColor,
                                      labelText,
                                      textPosition,
                                      textSize,
                                      fontStyle,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            SizedBox(height: 12),

                            Text(
                              '横幅1024px (高さ自動調整)',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),

                            const SizedBox(height: 24),

                            FilledButton.icon(
                              onPressed: errorMessage == null
                                  ? downloadQrCode
                                  : null,
                              icon: const Icon(Icons.download),
                              label: const Text('PNGダウンロード'),
                            ),

                            const SizedBox(height: 12),

                            OutlinedButton.icon(
                              onPressed: errorMessage == null
                                  ? showSaveHistoryDialog
                                  : null,
                              icon: const Icon(Icons.save_outlined),
                              label: const Text('履歴に保存'),
                            ),

                            const SizedBox(height: 12),

                            OutlinedButton.icon(
                              onPressed: () {},
                              icon: const Icon(Icons.share_outlined),
                              label: const Text('共有'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> showSaveHistoryDialog() async {
    if (validateInput() != null) {
      return;
    }

    String historyTitle = '';

    final title = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('履歴に保存'),

              content: SizedBox(
                width: 400,
                child: TextField(
                  autofocus: true,
                  maxLength: 50,

                  decoration: const InputDecoration(
                    labelText: '履歴名',
                    hintText: '履歴名を入力してください',
                    border: OutlineInputBorder(),
                  ),

                  onChanged: (value) {
                    setDialogState(() {
                      historyTitle = value;
                    });
                  },
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('キャンセル'),
                ),

                FilledButton(
                  onPressed: historyTitle.trim().isEmpty
                      ? null
                      : () {
                          Navigator.pop(dialogContext, historyTitle.trim());
                        },
                  child: const Text('保存'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> saveHistory(String title) async {
    if (validateInput() != null) {
      return;
    }

    try {
      final now = DateTime.now();

      final history = QrHistory(
        title: title,
        inputType: inputType,

        content: inputType == 'URL' ? controller.text.trim() : controller.text,

        qrColor: qrColor,
        backgroundColor: backgroundColor,
        logoImage: logoImage,

        frameStyle: frameStyle,
        frameColor: frameColor,

        labelText: labelText,
        textPosition: textPosition,
        textSize: textSize,
        fontStyle: fontStyle,

        createdAt: now,
        updatedAt: now,
      );

      final id = await repository.insert(history);

      debugPrint('履歴保存成功: ID=$id');

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('履歴に保存しました')));
    } catch (e, stackTrace) {
      debugPrint('履歴保存エラー: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('履歴の保存に失敗しました')));
    }
  }

  void showCustomizeDialog() {
    Color tempQrColor = qrColor;
    Color tempBackgroundColor = backgroundColor;
    Color tempFrameColor = frameColor;
    Uint8List? tempLogoImage = logoImage;

    QrFrameStyle tempFrameStyle = frameStyle;

    String tempLabelText = labelText;
    QrTextPosition tempTextPosition = textPosition;

    double tempTextSize = textSize;
    QrFontStyle tempFontStyle = fontStyle;

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('カスタマイズ'),

              content: SizedBox(
                width: 800,
                height: 500,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 左側：カスタマイズ
                    Expanded(
                      child: Scrollbar(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.only(right: 16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              buildSectionTitle(Icons.qr_code_2, 'QRコード'),
                              const SizedBox(height: 20),

                              const Text('QRコードの色'),
                              const SizedBox(height: 12),

                              Wrap(
                                runSpacing: 12,
                                children: [
                                  for (final color in [
                                    Colors.black,
                                    Colors.white,
                                    Colors.blueAccent,
                                    Colors.redAccent,
                                    Colors.lightGreen,
                                    Colors.brown,
                                    Colors.purpleAccent,
                                    Colors.amber,
                                  ])
                                    buildColorCircle(color, tempQrColor, () {
                                      setDialogState(() {
                                        tempQrColor = color;
                                      });
                                    }),
                                ],
                              ),

                              const SizedBox(height: 24),
                              const Text('背景色'),
                              const SizedBox(height: 12),

                              Wrap(
                                runSpacing: 12,
                                children: [
                                  for (final color in [
                                    Colors.black,
                                    Colors.white,
                                    Colors.grey,
                                    Colors.lightBlue.shade100,
                                    Colors.redAccent.shade100,
                                    Colors.lightGreen.shade100,
                                    Colors.brown.shade100,
                                    Colors.purpleAccent.shade100,
                                    Colors.amber.shade100,
                                  ])
                                    buildColorCircle(
                                      color,
                                      tempBackgroundColor,
                                      () {
                                        setDialogState(() {
                                          tempBackgroundColor = color;
                                        });
                                      },
                                    ),
                                ],
                              ),

                              const SizedBox(height: 24),
                              const Divider(),
                              const SizedBox(height: 12),

                              buildSectionTitle(Icons.image_outlined, 'ロゴ画像'),
                              const SizedBox(height: 12),

                              OutlinedButton.icon(
                                onPressed: () async {
                                  //asyncは非同期処理を行う
                                  final XFile? image = await imagePicker
                                      .pickImage(
                                        source: ImageSource.gallery,
                                        maxWidth: 512,
                                        maxHeight: 512,
                                      );

                                  if (image == null) {
                                    return;
                                  }

                                  final bytes = await image.readAsBytes();

                                  if (!dialogContext.mounted) {
                                    return;
                                  }

                                  setDialogState(() {
                                    tempLogoImage = bytes;
                                  });
                                },
                                icon: const Icon(Icons.image_outlined),
                                label: const Text('画像を選択'),
                              ),

                              if (tempLogoImage != null)
                                TextButton.icon(
                                  onPressed: () {
                                    setDialogState(() {
                                      tempLogoImage = null;
                                    });
                                  },
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                  ),
                                  label: const Text(
                                    'ロゴ画像を削除',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),

                              const SizedBox(height: 24),
                              const Divider(),
                              const SizedBox(height: 12),

                              buildSectionTitle(Icons.crop_square, '外枠'),
                              const SizedBox(height: 16),
                              const Text('デザイン'),
                              const SizedBox(height: 12),

                              DropdownButton<QrFrameStyle>(
                                value: tempFrameStyle,
                                isExpanded: true,

                                items: const [
                                  DropdownMenuItem(
                                    value: QrFrameStyle.none,
                                    child: Text('なし'),
                                  ),
                                  DropdownMenuItem(
                                    value: QrFrameStyle.simple,
                                    child: Text('シンプル'),
                                  ),
                                  DropdownMenuItem(
                                    value: QrFrameStyle.rounded,
                                    child: Text('角丸'),
                                  ),
                                  DropdownMenuItem(
                                    value: QrFrameStyle.bubble,
                                    child: Text('吹き出し'),
                                  ),
                                ],

                                onChanged: (value) {
                                  if (value != null) {
                                    setDialogState(() {
                                      tempFrameStyle = value;
                                    });
                                  }
                                },
                              ),

                              if (tempFrameStyle != QrFrameStyle.none) ...[
                                const SizedBox(height: 16),
                                const Text('外枠の色'),
                                const SizedBox(height: 12),

                                Wrap(
                                  spacing: 8,
                                  runSpacing: 12,
                                  children: [
                                    for (final color in [
                                      Colors.black,
                                      Colors.white,
                                      Colors.blueAccent,
                                      Colors.redAccent,
                                      Colors.lightGreen,
                                      Colors.brown,
                                      Colors.purpleAccent,
                                      Colors.amber,
                                    ])
                                      buildColorCircle(
                                        color,
                                        tempFrameColor,
                                        () {
                                          setDialogState(() {
                                            tempFrameColor = color;
                                          });
                                        },
                                      ),
                                  ],
                                ),
                              ],

                              const SizedBox(height: 24),
                              const Divider(),
                              const SizedBox(height: 12),

                              buildSectionTitle(Icons.text_fields, '装飾テキスト'),
                              const SizedBox(height: 12),

                              TextFormField(
                                initialValue: tempLabelText,
                                maxLength: 40,
                                decoration: const InputDecoration(
                                  hintText: 'テキストを入力',
                                  border: OutlineInputBorder(),
                                ),

                                onChanged: (value) {
                                  setDialogState(() {
                                    tempLabelText = value;
                                  });
                                },
                              ),

                              const SizedBox(height: 12),
                              const Text('表示位置'),
                              const SizedBox(height: 12),

                              SegmentedButton<QrTextPosition>(
                                segments: const [
                                  ButtonSegment(
                                    value: QrTextPosition.top,
                                    label: Text('上部'),
                                  ),
                                  ButtonSegment(
                                    value: QrTextPosition.bottom,
                                    label: Text('下部'),
                                  ),
                                ],
                                selected: {tempTextPosition},
                                onSelectionChanged: (value) {
                                  setDialogState(() {
                                    tempTextPosition = value.first;
                                  });
                                },
                              ),

                              const SizedBox(height: 24),

                              Text('文字サイズ: ${tempTextSize.toInt()} px'),

                              Slider(
                                value: tempTextSize,
                                min: 12,
                                max: 32,
                                divisions: 20,
                                label: '${tempTextSize.toInt()} px',
                                onChanged: (value) {
                                  setDialogState(() {
                                    tempTextSize = value;
                                  });
                                },
                              ),

                              const SizedBox(height: 24),
                              const Text('フォント'),
                              const SizedBox(height: 12),

                              DropdownButton<QrFontStyle>(
                                value: tempFontStyle,
                                isExpanded: true,

                                items: const [
                                  DropdownMenuItem(
                                    value: QrFontStyle.gothic,
                                    child: Text('ゴシック体'),
                                  ),
                                  DropdownMenuItem(
                                    value: QrFontStyle.serif,
                                    child: Text('明朝体'),
                                  ),

                                  DropdownMenuItem(
                                    value: QrFontStyle.rounded,
                                    child: Text('丸ゴシック体'),
                                  ),

                                  DropdownMenuItem(
                                    value: QrFontStyle.bold,
                                    child: Text('極太ゴシック体'),
                                  ),
                                ],

                                onChanged: (value) {
                                  if (value != null) {
                                    setDialogState(() {
                                      tempFontStyle = value;
                                    });
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 24),

                    SizedBox(
                      width: 300,
                      // 右側：リアルタイムプレビュー
                      child: Column(
                        children: [
                          const Text(
                            'プレビュー',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 24),

                          Expanded(
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: buildQrCode(
                                  tempQrColor,
                                  tempBackgroundColor,
                                  240,
                                  tempLogoImage,
                                  tempFrameStyle,
                                  tempFrameColor,
                                  tempLabelText,
                                  tempTextPosition,
                                  tempTextSize,
                                  tempFontStyle,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          const Text(
                            '変更内容はリアルタイムで反映されます',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('キャンセル'),
                ),

                FilledButton(
                  onPressed: () {
                    setState(() {
                      qrColor = tempQrColor;
                      backgroundColor = tempBackgroundColor;
                      logoImage = tempLogoImage;
                      frameStyle = tempFrameStyle;

                      frameColor = tempFrameColor;

                      labelText = tempLabelText;
                      textPosition = tempTextPosition;
                      textSize = tempTextSize;
                      fontStyle = tempFontStyle;
                    });

                    Navigator.pop(dialogContext);
                  },
                  child: const Text('適用'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String? validateInput() {
    //Stringの後の?はnullを返すため
    final text = controller.text.trim(); //前後の空白を取り除く

    if (text.isEmpty) {
      return '内容を入力してください';
    }

    if (inputType == 'URL') {
      final uri = Uri.tryParse(text);

      if (uri == null ||
          (uri.scheme != 'https' && uri.scheme != 'http') ||
          uri.host.isEmpty ||
          RegExp(r'\s').hasMatch(text)) {
        return '正しいURLを入力してください';
      }
    }

    return null;
  } //バリデーション

  Widget buildSectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.blue),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget buildColorCircle(
    Color color,
    Color selectedColor,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey),
        ),

        child: color == selectedColor
            ? Icon(
                Icons.check,
                size: 20,
                color: color.computeLuminance() > 0.5
                    ? Colors.black
                    : Colors.white,
              )
            : null,
      ),
    );
  }

  Widget buildQrCode(
    Color foreground,
    Color background,
    double size,
    Uint8List? logo,
    QrFrameStyle frame,
    Color frameColor,
    String labelText,
    QrTextPosition textPosition,
    double textSize,
    QrFontStyle fontStyle,
  ) {
    if (validateInput() != null) {
      return Icon(Icons.qr_code_2, size: size, color: Colors.grey);
    }

    return DecoratedQrCode(
      data: inputType == 'URL' ? controller.text.trim() : controller.text,

      foreground: foreground,
      background: background,
      size: size,
      logo: logo,
      frameStyle: frame,
      frameColor: frameColor,
      labelText: labelText,
      textPosition: textPosition,
      textSize: textSize,
      fontStyle: fontStyle,
    );
  }

  Future<void> downloadQrCode() async {
    if (validateInput() != null) {
      return;
    }

    try {
      await GoogleFonts.pendingFonts();

      await WidgetsBinding.instance.endOfFrame;

      if (!mounted) {
        return;
      }

      final renderObject = qrKey.currentContext?.findRenderObject();

      if (renderObject is! RenderRepaintBoundary) {
        throw StateError('保存対象が見つかりません');
      }

      final boundary = renderObject;

      final pixelRatio = 1024 / boundary.size.width; //1024ピクセルに拡大

      final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);

      final byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      ); //データ変換

      image.dispose();

      if (byteData == null) {
        throw StateError('PNGへの変換に失敗しました');
      }

      final pngBytes = byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      );

      await FileSaver.instance.saveFile(
        name: 'qr_code',
        bytes: pngBytes,
        fileExtension: 'png',
        mimeType: MimeType.png,
      ); //保存
    } catch (e, stackTrace) {
      debugPrint('PNG保存エラー: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('画像の挿入に失敗しました')));
    }
  }
}
