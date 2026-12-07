import 'package:flutter/material.dart';

class CreateScreen extends StatefulWidget {
  const CreateScreen({super.key});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  @override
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
            onPressed: () {},
            icon: const Icon(Icons.history),
            label: const Text('履歴'),
          ),

          const SizedBox(width: 16), //ボタン間の余白

          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.settings),
            label: const Text('設定'),
          ),

          const SizedBox(width: 24),
        ],
      ),
      body: const Center(child: Text('QRコード作成画面')),
    );
  }
}
