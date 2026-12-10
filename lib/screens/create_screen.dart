import 'package:flutter/material.dart';

import 'package:qr_flutter/qr_flutter.dart';

import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:file_saver/file_saver.dart';

class CreateScreen extends StatefulWidget {
  const CreateScreen({super.key});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  String inputType = 'URL';

  final TextEditingController controller = //入力欄の内容を管理するクラス
      TextEditingController(); //コントローラーのインスタンス

  Color qrColor = Colors.black;
  Color backgroundColor = Colors.white;

  Uint8List? logoImage;
  final ImagePicker imagePicker = ImagePicker();
  final GlobalKey qrKey = GlobalKey();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  } //画面のstateが破棄されたらコントローラーが使用していたリソースの開放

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
                                child: RepaintBoundary(
                                  key: qrKey,
                                  child: buildQrCode(
                                    qrColor,
                                    backgroundColor,
                                    220,
                                    logoImage,
                                  ),
                                ),
                              ),
                            ),

                            SizedBox(height: 12),

                            Text(
                              '1024 x 1024 px',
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
                              onPressed: () {},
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

  void showCustomizeDialog() {
    Color tempQrColor = qrColor;
    Color tempBackgroundColor = backgroundColor;
    Uint8List? tempLogoImage = logoImage;

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('カスタマイズ'),

              content: SizedBox(
                width: 600,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 左側：カスタマイズ
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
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
                          const Text('ロゴ画像'),
                          const SizedBox(height: 12),

                          OutlinedButton.icon(
                            onPressed: () async {
                              //asyncは非同期処理を行う
                              final XFile? image = await imagePicker.pickImage(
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
                        ],
                      ),
                    ),

                    const SizedBox(width: 24),

                    // 右側：リアルタイムプレビュー
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'プレビュー',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 16),

                        buildQrCode(
                          tempQrColor,
                          tempBackgroundColor,
                          200,
                          tempLogoImage,
                        ),
                      ],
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
  ) {
    if (validateInput() != null) {
      return Icon(Icons.qr_code_2, size: size, color: Colors.grey);
    }

    return QrImageView(
      data: inputType == 'URL' ? controller.text.trim() : controller.text,

      version: QrVersions.auto,
      size: size,
      backgroundColor: background,

      errorCorrectionLevel: QrErrorCorrectLevel.H, //誤り訂正レベル

      eyeStyle: QrEyeStyle(eyeShape: QrEyeShape.square, color: foreground),

      dataModuleStyle: QrDataModuleStyle(
        dataModuleShape: QrDataModuleShape.square,
        color: foreground,
      ),

      embeddedImage: logo == null ? null : MemoryImage(logo),

      embeddedImageStyle: QrEmbeddedImageStyle(
        size: Size(size * 0.2, size * 0.2),
      ),
    );
  }

  Future<void> downloadQrCode() async {
    if (validateInput() != null) {
      return;
    }

    try {
      final boundary =
          qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;

      final pixelRatio = 1024 / boundary.size.width; //1024ピクセルに拡大

      final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);

      final byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      ); //データ変換

      image.dispose();

      if (byteData == null) {
        return;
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
