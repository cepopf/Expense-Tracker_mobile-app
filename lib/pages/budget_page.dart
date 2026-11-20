// ลบบรรทัดนี้ได้หลังเขียน TODO เสร็จ (ตอนนี้ตัวแปรยังไม่ถูก setState เลยมี warning)
// ignore_for_file: prefer_final_fields, unused_field

import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../main.dart';

/// F5 Budget — mockup: artboard "6 · Budget"
class BudgetPage extends StatefulWidget {
  final Database database;
  const BudgetPage({super.key, required this.database});

  @override
  State<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends State<BudgetPage> {
  final _budgetController = TextEditingController();
  final String _month = monthKey(DateTime.now());
  double? _budget; // null = ยังไม่ได้ตั้ง
  double _spent = 0;

  @override
  void initState() {
    super.initState();
    _loadBudget();
  }

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _loadBudget() async {
    // TODO (Step 7):
    // 1. _budget = amount ของเดือน _month จากตาราง budgets (ไม่มีแถว = null)
    // 2. _spent  = SUM(amount) ของรายจ่ายเดือน _month
    // แล้ว setState(...)
  }

  Future<void> _saveBudget() async {
    // TODO (Step 7): บันทึกงบของเดือน _month
    // ถ้าเดือนนี้มีอยู่แล้วต้อง "แทนที่" ไม่ใช่เพิ่มแถวใหม่ (คอลัมน์ month เป็น UNIQUE)
    // แล้วเรียก _loadBudget()
  }

  // TODO (UI): ทำหน้าตาตาม mockup — วงกลม % ที่ใช้ไป, Budget/Spent/Left, กล่องเตือนเมื่อเกิน 80%
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Budget · $_month')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Budget: ${_budget == null ? '-' : formatMoney(_budget!)}'),
          Text('Spent: ${formatMoney(_spent)}'),
          TextField(controller: _budgetController, decoration: const InputDecoration(labelText: 'Set budget')),
          FilledButton(onPressed: _saveBudget, child: const Text('Save budget')),
        ],
      ),
    );
  }
}
