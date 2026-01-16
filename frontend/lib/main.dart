import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'screens/dashboard_screen.dart';
import 'theme/cyberpunk_theme.dart';

void main() {
  runApp(
    const ProviderScope(
      child: MinerSlayerApp(),
    ),
  );
}

class MinerSlayerApp extends StatelessWidget {
  const MinerSlayerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MinerSlayer',
      debugShowCheckedModeBanner: false,
      theme: cyberpunkTheme,
      darkTheme: cyberpunkTheme,
      themeMode: ThemeMode.dark,
      home: const DashboardScreen(),
    );
  }
}
