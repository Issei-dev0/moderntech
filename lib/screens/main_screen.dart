import 'package:flutter/material.dart';

import 'create_screen.dart';
import 'history_screen.dart';
import 'setting_screen.dart';
import '../widgets/app_header.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int currentIndex = 0; //表示中の画面の識別

  final List<Widget> screens = const [
    CreateScreen(),
    HistoryScreen(),
    SettingScreen(),
  ];

  void changePage(int index) {
    setState(() {
      currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppHeader(currentIndex: currentIndex, onPageChanged: changePage),

      body: IndexedStack(
        index: currentIndex,
        children: screens,
      ), //指定したWidgetのみ表示する
    );
  }
}
