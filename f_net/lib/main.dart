import 'package:flutter/material.dart';
import 'pages/welcome_page.dart';
import 'theme/app_style.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FNetApp());
}

class FNetApp extends StatelessWidget {
  const FNetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'F-Net',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppStyle.bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppStyle.cyan,
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppStyle.bg,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: AppStyle.card,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppStyle.blue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppStyle.field,
          labelStyle: const TextStyle(color: Colors.white70),
          hintStyle: const TextStyle(color: Colors.white38),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: Colors.white.withOpacity(0.10),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(
              color: AppStyle.cyan,
              width: 1.5,
            ),
          ),
        ),
      ),
      home: const WelcomePage(),
    );
  }
}