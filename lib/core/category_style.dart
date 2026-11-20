import 'package:flutter/material.dart';

/// แปลง key ไอคอนที่เก็บใน DB (เช่น 'food') เป็น IconData
///
/// ทำไมไม่เก็บ IconData.codePoint ลง DB ตรงๆ?
/// เพราะตอน `flutter build apk` Flutter จะตัดไอคอนที่ไม่ได้ใช้ทิ้ง (tree shaking)
/// ถ้าสร้าง IconData จากตัวเลขตอนรันไทม์ build จะ error -> เลยใช้ map ของ const แทน
const Map<String, IconData> categoryIcons = {
  'food': Icons.restaurant_rounded,
  'transport': Icons.directions_bus_rounded,
  'shopping': Icons.shopping_bag_rounded,
  'education': Icons.menu_book_rounded,
  'entertainment': Icons.movie_rounded,
  'health': Icons.favorite_rounded,
  'bills': Icons.receipt_long_rounded,
  'allowance': Icons.wallet_rounded,
  'salary': Icons.payments_rounded,
  'parttime': Icons.work_rounded,
  'gift': Icons.card_giftcard_rounded,
  'others': Icons.more_horiz_rounded,
};

IconData iconFor(String? key) => categoryIcons[key] ?? Icons.more_horiz_rounded;

/// สีพื้นหลัง pastel ที่ให้เลือกตอนสร้างหมวด -> สีไอคอน (เข้มกว่า อ่านง่าย)
const Map<int, Color> _foregroundFor = {
  0xFFFFE1D3: Color(0xFFA6461B), // peach
  0xFFE9E3FA: Color(0xFF5B47A8), // lavender
  0xFFFCE0EA: Color(0xFFA8325E), // pink
  0xFFFFF1C2: Color(0xFF8A5A00), // butter
  0xFFDCEEFF: Color(0xFF2A5F97), // sky
  0xFFD8F3E7: Color(0xFF1D7350), // mint
  0xFFEDEAE6: Color(0xFF5E554C), // stone
  0xFFF1EDF0: Color(0xFF6B5A63), // grey
};

/// สีพื้นหลังที่ให้ผู้ใช้เลือกในหน้า Categories
final List<int> categoryColorChoices = _foregroundFor.keys.toList();

Color backgroundFor(int? color) => Color(color ?? 0xFFF1EDF0);

Color foregroundFor(int? color) =>
    _foregroundFor[color] ?? const Color(0xFF3A2A33);
