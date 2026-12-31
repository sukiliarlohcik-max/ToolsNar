
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ToolsNarApp());
}

class ToolsNarApp extends StatefulWidget {
  const ToolsNarApp({super.key});
  @override
  State<ToolsNarApp> createState() => _ToolsNarAppState();
}

class _ToolsNarAppState extends State<ToolsNarApp> {
  ThemeMode _themeMode = ThemeMode.dark;
  Color _accent = AppTheme.blue;
  bool _entered = false;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ToolsNar',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(accent: _accent),
    darkTheme: AppTheme.dark(accent: _accent),
    themeMode: _themeMode,
    home: _entered
      ? HomeScreen(themeMode: _themeMode, accent: _accent,
          onThemeChanged: (v) => setState(() => _themeMode = v),
          onAccentChanged: (v) => setState(() => _accent = v))
      : WelcomeScreen(onContinue: () => setState(() => _entered = true)),
  );
}
