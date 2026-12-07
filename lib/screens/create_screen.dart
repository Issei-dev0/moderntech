import 'package:flutter/material.dart';

import 'history_screen.dart';

import 'setting_screen.dart';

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
    return Scaffold(
      appBar: AppBar(
        //ヘッダー用のWidget
        backgroundColor: Colors.white,

        title: const Row(
          //子widgetを横並べ。const定数。
          children: [
            Icon(Icons.qr_code, color: Colors.black, size: 32),
            SizedBox(width: 12),
            Text(
              'QR Maker',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        actions: [
          //appBarの右側に表示するWidgetのリスト
          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add_circle_outline),
            label: const Text('新規作成'),
            style: TextButton.styleFrom(
              foregroundColor: Colors.blue,
              backgroundColor: Colors.white,
            ),
          ),

          const SizedBox(width: 16), //ボタン間の余白

          TextButton.icon(
            onPressed: () {
              Navigator.push(
                //画面遷移のための関数
                context,
                MaterialPageRoute(builder: (context) => const HistoryScreen()),
              ); //履歴画面に遷移する
            },
            icon: const Icon(Icons.history),
            label: const Text('履歴'),
          ),

          const SizedBox(width: 16), //ボタン間の余白

          TextButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingScreen()),
              );
            },
            icon: const Icon(Icons.settings),
            label: const Text('設定'),
          ),

          const SizedBox(width: 24),
        ],
      ),
      body: Center(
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
                                  ButtonSegment(
                                    value: 'URL',
                                    label: Text('URL'),
                                  ),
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
                                maxLines: 5,
                                decoration: InputDecoration(
                                  border: const OutlineInputBorder(),
                                  hintText: inputType == 'URL'
                                      ? 'https://example.com'
                                      : 'テキストを入力してください',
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
                                  child: Icon(
                                    Icons.qr_code_2,
                                    size: 220,
                                    color: Colors.black,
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
}
