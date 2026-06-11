import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const Color primary    = Color(0xFF6C63FF);
  static const Color secondary  = Color(0xFF03DAC6);
  static const Color error      = Color(0xFFCF6679);
  static const Color bgLight    = Color(0xFFF8F9FE);

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: bgLight,
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: bgLight,
    ),
    cardTheme: CardTheme(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: primary,
      foregroundColor: Colors.white,
      elevation: 4,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primary, width: 2),
      ),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.dark,
    ),
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
    ),
    cardTheme: CardTheme(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
  );
}

class AppStrings {
  AppStrings._();
  static const String appName         = 'Smart Task Manager';
  static const String noTasks         = 'No tasks yet';
  static const String noTasksSubtitle = 'Tap the mic to create your first task with voice!';
  static const String deleteConfirm   = 'Delete this task?';
  static const String deleteMsg       = 'This action cannot be undone.';
  static const String cancel          = 'Cancel';
  static const String delete          = 'Delete';
  static const String undo            = 'Undo';
  static const String taskDeleted     = 'Task deleted';
  static const String listening       = 'Listening...';
  static const String processing      = 'AI is processing your voice...';
  static const String tapToSpeak      = 'Tap to speak';
}
