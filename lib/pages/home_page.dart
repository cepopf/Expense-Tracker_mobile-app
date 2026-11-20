// ลบบรรทัดนี้ได้หลังเขียน TODO เสร็จ (ตอนนี้ตัวแปรยังไม่ถูก setState เลยมี warning)
// ignore_for_file: prefer_final_fields, unused_field

import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../main.dart';

/// F3 Dashboard — mockup: artboard "1 · Home / Dashboard"
class HomePage extends StatefulWidget {
  final Database database;
  const HomePage({super.key, required this.database});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  double _totalBalance = 0;
  double _monthIncome = 0;
  double _monthExpense = 0;
  double? _monthBudget; // null = ยังไม่ได้ตั้งงบเดือนนี้
  List<Map<String, dynamic>> _recent = [];

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    // TODO (Step 6):
    // 1. _totalBalance  = รายรับทั้งหมด - รายจ่ายทั้งหมด (ทุกเดือน)
    // 2. _monthIncome / _monthExpense = ยอดรวมของเดือนนี้ (monthKey(DateTime.now()))
    // 3. _monthBudget   = amount จากตาราง budgets ของเดือนนี้ (ไม่มีแถว = null)
    // 4. _recent        = 5 รายการล่าสุด JOIN categories (ได้ category_name, category_icon, category_color)
    // แล้ว setState(...)
  }

  // TODO (UI): ทำหน้าตาตาม mockup
  // ตอนกลับมาจากหน้าเพิ่มรายการ ให้เรียก _loadDashboard() ใหม่:
  //   await Navigator.push(context, MaterialPageRoute(builder: (_) => TransactionFormPage(database: widget.database)));
  //   _loadDashboard();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Total balance: ${formatMoney(_totalBalance)}'),
          Text('Income this month: ${formatMoney(_monthIncome)}'),
          Text('Expense this month: ${formatMoney(_monthExpense)}'),
          Text('Budget: ${_monthBudget == null ? '-' : formatMoney(_monthBudget!)}'),
          const Divider(),
          for (final t in _recent) Text('$t'),
        ],
      ),
    );
  }
}
