import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const StageLogApp());
}

class StageLogApp extends StatelessWidget {
  const StageLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StageLog',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
