import 'package:flutter/material.dart';
import 'package:flutter_application/screens/create_screen.dart';

void main() {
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
      home: const CreateScreen(),
    );
  }
}
