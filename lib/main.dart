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
    const background = Color(0xFF292B2C);
    const accent = Color(0xFFB8A77A);

    return MaterialApp(
      title: 'Last Move',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: const ColorScheme.dark(
          primary: accent,
          secondary: Color(0xFFF0E8D8),
          surface: Color(0xFF35383A),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          foregroundColor: Color(0xFFF0E8D8),
          elevation: 0,
        ),
        useMaterial3: true,
      ),
      home: const MainMenu(),
    );
  }
}
