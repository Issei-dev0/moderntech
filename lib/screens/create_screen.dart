import 'package:flutter/material.dart';

import 'history_screen.dart';

import 'setting_screen.dart';

import 'package:qr_flutter/qr_flutter.dart';

class CreateScreen extends StatefulWidget {
  const CreateScreen({super.key});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  String inputType = 'URL';

  final TextEditingController controller = //入力欄の内容を管理するクラス
      TextEditingController(); //コントローラーのインスタンス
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
                                child: errorMessage != null
                                    ? const Icon(
                                        Icons.qr_code_2,
                                        size: 220,
                                        color: Colors.grey,
                                      )
                                    : QrImageView(
                                        data: controller
                                            .text, //QRコードに変換するのはテキストだということ
                                        version: QrVersions.auto,
                                        size: 220,
                                        backgroundColor: Colors.white,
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
                              onPressed: () {},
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
    showDialog<void>(
      context: context, //ダイアログを表示するための関数
      builder: (dialogContext) {
        return AlertDialog(
          //ダイアログの内容を定義するWidget
          title: const Text('カスタマイズ'),

          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('QRコードの色'),

                const SizedBox(height: 12),

                Row(
                  children: [
                    buildColorCircle(Colors.black),
                    buildColorCircle(Colors.blue),
                    buildColorCircle(Colors.red),
                    buildColorCircle(Colors.green),
                  ],
                ),

                const SizedBox(height: 24),

                const Text('背景色'),

                const SizedBox(height: 12),

                Row(
                  children: [
                    buildColorCircle(Colors.white),
                    buildColorCircle(Colors.grey),
                    buildColorCircle(Colors.lightBlue.shade100),
                  ],
                ),

                const SizedBox(height: 24),

                const Text('ロゴ画像'),

                const SizedBox(height: 12),

                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.image_outlined),
                  label: const Text('画像を選択'),
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext); //ダイアログを閉じる
              },
              child: const Text('適用'),
            ),
          ],
        );
      },
    );
  }

  Widget buildColorCircle(Color color) {
    return Container(
      width: 32,
      height: 32,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.grey),
      ),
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
}
