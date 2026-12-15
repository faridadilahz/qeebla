// lib/main.dart
import 'package:flutter/material.dart';
import 'screens/qibla_compass_screen.dart';
import 'utils/app_theme.dart';

void main() {
  runApp(const QeeblaApp());
}

class QeeblaApp extends StatelessWidget {
  const QeeblaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Qeebla',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const QeeblaCompassScreen(),
    );
  }
}