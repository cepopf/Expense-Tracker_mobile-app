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
    final month = monthKey(_month);

    // รายจ่ายแยกหมวด (ของเดือนที่เลือก)
    final byCategory = await widget.database.rawQuery(
      '''
      SELECT categories.name AS name,
             categories.color AS color,
             SUM(transactions.amount) AS total
      FROM transactions
      JOIN categories ON categories.id = transactions.category_id
      WHERE transactions.type = 'expense' AND transactions.date LIKE ?
      GROUP BY categories.id
      ORDER BY total DESC
    ''',
      ['$month%'],
    );

    //ยอด 6 เดือนย้อนหลัง
    List<Map<String, dynamic>> last6 = [];

    for (int i = 5; i >= 0; i--) {
      final d = DateTime(_month.year, _month.month - i, 1);
      final m = monthKey(d);

      final result = await widget.database.rawQuery(
        '''
        SELECT type, SUM(amount) AS total
        FROM transactions
        WHERE date LIKE ?
        GROUP BY type
      ''',
        ['$m%'],
      );

      double income = 0;
      double expense = 0;
      for (final row in result) {
        if (row['type'] == 'income') {
          income = toDouble(row['total']);
        } else {
          expense = toDouble(row['total']);
        }
      }

      last6.add({'month': m, 'income': income, 'expense': expense});
    }
    setState(() {
      _byCategory = byCategory;
      _last6Months = last6;
    });
  }

  // TODO (UI): ทำหน้าตาตาม mockup — ปุ่ม ◀ ▶ เปลี่ยน _month แล้วเรียก _loadStats(), PieChart, BarChart
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Statistics · ${monthKey(_month)}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () {
              setState(() {
                _month = DateTime(_month.year, _month.month - 1, 1);
              });
              _loadStats();
            },
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              setState(() {
                _month = DateTime(_month.year, _month.month + 1, 1);
              });
              _loadStats();
            },
          ),
        ],
      ),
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
