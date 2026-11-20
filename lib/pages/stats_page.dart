// ลบบรรทัดนี้ได้หลังเขียน TODO เสร็จ (ตอนนี้ตัวแปรยังไม่ถูก setState เลยมี warning)
// ignore_for_file: prefer_final_fields, unused_field

import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../main.dart';

/// F6 Statistics (fl_chart) — mockup: artboard "4 · Statistics"
class StatsPage extends StatefulWidget {
  final Database database;
  const StatsPage({super.key, required this.database});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  DateTime _month = DateTime.now();

  /// รายจ่ายแยกหมวดของเดือนที่เลือก: แต่ละแถวมี name, color, total (ทำ PieChart)
  List<Map<String, dynamic>> _byCategory = [];

  /// ย้อนหลัง 6 เดือน: แต่ละแถวมี month ('yyyy-MM'), income, expense (ทำ BarChart)
  List<Map<String, dynamic>> _last6Months = [];

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    // TODO (Step 6):
    // 1. _byCategory: SUM(amount) ของรายจ่าย GROUP BY หมวด ของเดือน monthKey(_month) เรียงมาก -> น้อย
    // 2. _last6Months: ยอด income/expense ของ 6 เดือนล่าสุด (เดือนไหนไม่มีข้อมูล ต้องได้ 0 ไม่ใช่หายไป)
    // แล้ว setState(...)
  }

  // TODO (UI): ทำหน้าตาตาม mockup — ปุ่ม ◀ ▶ เปลี่ยน _month แล้วเรียก _loadStats(), PieChart, BarChart
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Statistics · ${monthKey(_month)}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final r in _byCategory) Text('$r'),
          const Divider(),
          for (final r in _last6Months) Text('$r'),
        ],
      ),
    );
  }
}
