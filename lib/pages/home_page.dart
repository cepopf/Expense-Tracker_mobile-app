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
    final month = monthKey(DateTime.now());
    //total balance
    final balanceResult = await widget.database.rawQuery('''
      SELECT SUM(CASE WHEN type = 'income' THEN amount ELSE -amount END) AS balance
      FROM transactions
    ''');
    final balance = toDouble(balanceResult.first['balance']);
    //รายรับรายจาก in this month
    final monthResult = await widget.database.rawQuery('''
      SELECT type, SUM(amount) AS total
      FROM transactions
      WHERE date LIKE ?
      GROUP BY type
    ''', ['$month%']);
    double income = 0;
    double expense = 0;
    for (final row in monthResult) {
      if (row['type'] == 'income') {
        income = toDouble(row['total']);
      } else {
        expense = toDouble(row['total']);
      }
    }
    //budget in this month
    final budgetResult = await widget.database.query(
      'budgets',
      where: 'month = ?',
      whereArgs: [month],
    );
    double? budget;
    if (budgetResult.isNotEmpty) {
      budget = toDouble(budgetResult.first['amount']);
    }
    //last transaction
    final recent = await widget.database.rawQuery('''
      SELECT transactions.*,
             categories.name AS category_name,
             categories.icon AS category_icon,
             categories.color AS category_color
      FROM transactions
      JOIN categories ON categories.id = transactions.category_id
      ORDER BY transactions.date DESC, transactions.id DESC
      LIMIT 5
    ''');

    setState(() {
      _totalBalance = balance;
      _monthIncome = income;
      _monthExpense = expense;
      _monthBudget = budget;
      _recent = recent;
    });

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
