import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../main.dart';
import 'goals_page.dart';
import 'history_page.dart';
import 'home_page.dart';
import 'stats_page.dart';
import 'transaction_form_page.dart';

/// หน้าหลักที่มีเมนูล่าง 4 แท็บ + ปุ่ม + ตรงกลาง (ตาม mockup)
///   Home | History | (+) | Stats | Goals
class MainPage extends StatefulWidget {
  final Database database;
  const MainPage({super.key, required this.database});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _tab = 0; // แท็บที่เลือกอยู่: 0 Home, 1 History, 2 Stats, 3 Goals

  // เลขนี้เพิ่มทุกครั้งที่เพิ่มรายการเสร็จ
  // เอาไปใส่เป็น key ของหน้า -> key เปลี่ยน = Flutter สร้างหน้าใหม่ = initState โหลดข้อมูลใหม่
  int _reload = 0;

  /// กด + : เปิดหน้าเพิ่มรายการ กลับมาแล้วโหลดแท็บที่เปิดอยู่ใหม่
  Future<void> _addTransaction() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TransactionFormPage(database: widget.database),
      ),
    );
    setState(() {
      _reload = _reload + 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final db = widget.database;

    // หน้าที่จะโชว์ตามแท็บที่เลือก
    Widget page;
    if (_tab == 0) {
      page = HomePage(key: ValueKey(_reload), database: db);
    } else if (_tab == 1) {
      page = HistoryPage(key: ValueKey(_reload), database: db);
    } else if (_tab == 2) {
      page = StatsPage(key: ValueKey(_reload), database: db);
    } else {
      page = GoalsPage(key: ValueKey(_reload), database: db);
    }

    return Scaffold(
      body: page,
      floatingActionButton: FloatingActionButton(
        onPressed: _addTransaction,
        child: const Icon(Icons.add, size: 30),
      ),
      // ปุ่ม + อยู่ตรงกลาง ทับเมนูล่าง
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (index) {
          setState(() {
            _tab = index;
          });
        },
        type: BottomNavigationBarType.fixed, // ให้ครบ 4 ปุ่มโชว์ชื่อทุกปุ่ม
        backgroundColor: AppColors.white,
        selectedItemColor: AppColors.pinkText,
        unselectedItemColor: AppColors.muted,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_rounded),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pie_chart_rounded),
            label: 'Stats',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.track_changes_rounded),
            label: 'Goals',
          ),
        ],
      ),
    );
  }
}
