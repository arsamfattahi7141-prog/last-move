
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
    return MaterialApp(
      title: 'Last Move',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090D16),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF55D6BE),
          surface: Color(0xFF151D2C),
        ),
        useMaterial3: true,
      ),
      home: const MainMenu(),
    );
  }
}
