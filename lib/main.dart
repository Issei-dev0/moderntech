import 'package:flutter/material.dart';
import 'package:flutter_application/screens/main_screen.dart';

import 'package:sqflite_common/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'database/database_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); //run appより先にflutterの初期化

  databaseFactory = databaseFactoryFfiWeb; //SQLiteのweb対応版

  final db = await DatabaseHelper.instance.database;

  debugPrint('データベース接続成功: ${db.path}');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QR Maker',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.blueGrey),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}
