import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'frontend/screens/db_test_screen.dart';

void main() {
  // ต้องเรียกก่อนใช้ plugin (sqflite, notifications) ใน main()
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BloomieApp());
}

class BloomieApp extends StatelessWidget {
  const BloomieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bloomie',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      // ตอนนี้เปิดหน้าทดสอบ DB ไปก่อน
      // พอทำหน้าจอจริงเสร็จ ให้เปลี่ยนเป็น HomeScreen / หน้าที่มี BottomNavigationBar
      home: const DbTestScreen(),
    );
  }
}
