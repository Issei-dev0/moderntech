import 'package:flutter/material.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final List<Map<String, String>> histories = [
    {
      'title': 'Google',
      'content': 'https://www.google.com',
      'createdAt': '2026/12/07 10:30',
    },
    {
      'title': 'Github',
      'content': 'https://www.github.com',
      'createdAt': '2026/12/06 15:45',
    },
    {
      'title': 'サンプルテキスト',
      'content': 'Hello World',
      'createdAt': '2026/12/03 09:20',
    },
  ]; //ダミー
  String searchQuery = ''; //検索クエリを保持する変数
  @override
  Widget build(BuildContext context) {
    final filteredHistories = histories.where((history) {
      final query = searchQuery.trim().toLowerCase();

      final title = history['title']!.toLowerCase();
      final content = history['content']!.toLowerCase();

      return title.contains(query) || content.contains(query);
    }).toList(); //検索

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
                const Text(
                  '作成履歴',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 24),

                TextField(
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });
                  }, //入力の内容が変更されるたびに実行されるコールバック
                  decoration: const InputDecoration(
                    hintText: '履歴を検索',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),

                const SizedBox(height: 24),

                Text(
                  '${filteredHistories.length}件の履歴',
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(height: 16),

                ListView.builder(
                  //リストのWidgetの生成
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(), //リスト自体のユーザーによるスクロールの無効化
                  itemCount: filteredHistories.length,

                  itemBuilder: (context, index) {
                    final history = filteredHistories[index];

                    return Card(
                      //1件分の履歴カードを返す
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 16),

                      child: Padding(
                        padding: const EdgeInsets.all(24),

                        child: Row(
                          children: [
                            const Icon(
                              Icons.qr_code_2,
                              size: 64,
                              color: Colors.black,
                            ),

                            const SizedBox(width: 24),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,

                                children: [
                                  Text(
                                    history['title']!,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  Text(
                                    history['content']!,
                                    overflow: TextOverflow
                                        .ellipsis, //URLが収まらない場合は省略表示にする
                                  ),

                                  const SizedBox(height: 8),

                                  Text(
                                    history['createdAt']!,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(width: 24),

                            OutlinedButton.icon(
                              onPressed: () {},
                              icon: const Icon(Icons.edit_outlined),
                              label: const Text('再編集'),
                            ),

                            const SizedBox(width: 12),

                            IconButton(
                              onPressed: () {
                                showDeleteDialog(history);
                              },
                              icon: const Icon(Icons.delete_outline),
                              color: Colors.red,
                              tooltip: '削除',
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  } //build

  void showDeleteDialog(Map<String, String> history) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("履歴の削除"),

          content: Text(
            '「${history['title']}」を削除しますか？\n'
            '削除した履歴は復元できません',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('キャンセル'),
            ),

            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                setState(() {
                  histories.remove(history);
                });

                Navigator.pop(dialogContext);
              },
              child: const Text('削除'),
            ),
          ],
        );
      },
    );
  }
}
