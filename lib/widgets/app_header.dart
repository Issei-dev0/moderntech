import 'package:flutter/material.dart';

class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  final int currentIndex; //表示されている画面の識別
  final ValueChanged<int> onPageChanged; //コールバック関数

  const AppHeader({
    super.key,
    required this.currentIndex,
    required this.onPageChanged,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      automaticallyImplyLeading: false,

      title: const Row(
        children: [
          Icon(Icons.qr_code, color: Colors.black, size: 32),
          SizedBox(width: 12),
          Text(
            'QR_Maker',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
        ],
      ),

      actions: [
        buildNavButton(0, Icons.add_circle_outline, '新規作成'),

        const SizedBox(width: 16),

        buildNavButton(1, Icons.history, '履歴'),

        const SizedBox(width: 16),

        buildNavButton(2, Icons.settings, '設定'),

        const SizedBox(width: 24),
      ],
    );
  }

  Widget buildNavButton(int index, IconData icon, String label) {
    return TextButton.icon(
      onPressed: () {
        onPageChanged(index);
      },
      icon: Icon(icon),
      label: Text(label),
      style: TextButton.styleFrom(
        foregroundColor: currentIndex == index ? Colors.blue : Colors.black54,
      ),
    );
  }
}
