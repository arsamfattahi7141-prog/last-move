
import 'package:flutter/material.dart';

import 'screens/main_menu.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LastMoveApp());
}

class LastMoveApp extends StatelessWidget {
  const LastMoveApp({super.key});

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF171D20);
    const surface = Color(0xFF263438);
    const accent = Color(0xFF55D6BE);
    const orange = Color(0xFFFFB45C);
    const cream = Color(0xFFE8E9DF);

    return MaterialApp(
      title: 'Last Move',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: const ColorScheme.dark(
          primary: accent,
          secondary: orange,
          surface: surface,
          onPrimary: background,
          onSecondary: background,
          onSurface: cream,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          foregroundColor: cream,
          elevation: 0,
          centerTitle: false,
        ),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: accent,
        ),
        useMaterial3: true,
      ),
      home: const MainMenu(),
    );
  }
}
