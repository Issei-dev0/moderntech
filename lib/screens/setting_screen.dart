import 'package:flutter/material.dart';

class SettingScreen extends StatelessWidget {
  //保持する可変の状態がないからstateless
  const SettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Row(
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
      ),

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '設定',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),

                SizedBox(height: 24),
                Card(
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'データ管理',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        const Divider(), //水平の区切り

                        ListTile(
                          leading: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          title: const Text(
                            '履歴をすべて削除',
                            style: TextStyle(color: Colors.red),
                          ),

                          subtitle: const Text('保存されたすべての履歴を削除します。'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.layers_outlined),
                  title: Text('バージョン'),
                  trailing: Text('1.0.0'),
                ),

                Divider(),

                ListTile(
                  leading: Icon(Icons.storage),
                  title: Text('保存方法'),
                  trailing: Text('ローカルストレージ'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
