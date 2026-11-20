import 'package:flutter/material.dart';

/// สีทั้งหมดของแอป (ตรงกับ Style guide ใน mockup)
class AppColors {
  static const background = Color(0xFFFFF8FA);
  static const surface = Color(0xFFFFFFFF);
  static const primary = Color(0xFFE8709A); // ปุ่มหลัก, FAB
  static const balanceCard = Color(0xFFF7B6CC);
  static const pinkText = Color(0xFFA8325E); // ข้อความ/ลิงก์สีชมพู
  static const text = Color(0xFF3A2A33);
  static const muted = Color(0xFF7A6670);
  static const income = Color(0xFF1D7350);
  static const expense = Color(0xFFB23A2E);
  static const border = Color(0xFFF3E3EA);
  static const progressBg = Color(0xFFF6EAF0);

  // สีแถบ progress / กราฟ
  static const mint = Color(0xFF7FCBA8);
  static const butter = Color(0xFFF2CF63);
  static const lavender = Color(0xFFB3A2EE);
  static const peach = Color(0xFFF4A27E);
  static const sky = Color(0xFF8EC3F0);
  static const rose = Color(0xFFF29BBA);
}

/// ขนาดความโค้งมุม
class AppRadius {
  static const card = 20.0;
  static const tile = 16.0;
  static const input = 14.0;
  static const button = 18.0;
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    surface: AppColors.surface,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.text,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: AppColors.text,
      ),
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: AppColors.text),
      titleLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.text),
      titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.text),
      bodyLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.text),
      bodyMedium: TextStyle(fontSize: 14, color: AppColors.text),
      bodySmall: TextStyle(fontSize: 12, color: AppColors.muted),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: AppColors.border),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.button),
        ),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      shape: CircleBorder(),
    ),
  );
}
