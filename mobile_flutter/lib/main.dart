import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'screens/home_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VibeMapApp());
}

class VibeMapApp extends StatelessWidget {
  const VibeMapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VibeMap',
      debugShowCheckedModeBanner: false,
      theme: VibeTheme.darkGlass,
      home: const HomeShell(),
    );
  }
}