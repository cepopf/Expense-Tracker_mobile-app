import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';

import '../main.dart';
import '../notifications.dart';

/// F5 Budget (เฉพาะเดือนนี้) — mockup: artboard "6 · Budget"
class BudgetPage extends StatefulWidget {
  final Database database;
  const BudgetPage({super.key, required this.database});

  @override
  State<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends State<BudgetPage> {
  final _budgetController = TextEditingController();
  final String _month = monthKey(DateTime.now()); // เช่น '2026-11'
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
    // 1. งบเดือนนี้ (ไม่มีแถว = null)
    final budgetRows = await widget.database.query(
      'budgets',
      where: 'month = ?',
      whereArgs: [_month],
    );
    double? budget;
    if (budgetRows.isNotEmpty) {
      budget = toDouble(budgetRows.first['amount']);
    }

    // 2. รายจ่ายรวมเดือนนี้
    final spentRows = await widget.database.rawQuery(
      '''
      SELECT SUM(amount) AS total
      FROM transactions
      WHERE type = 'expense' AND date LIKE ?
    ''',
      ['$_month%'],
    );
    final spent = toDouble(spentRows.first['total']);

    setState(() {
      _budget = budget;
      _spent = spent;
    });
  }

  Future<void> _saveBudget() async {
    final amount = double.tryParse(_budgetController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an amount greater than 0')),
      );
      return;
    }

    // คอลัมน์ month เป็น UNIQUE (1 เดือน 1 แถว):
    // ยังไม่มีแถว -> insert, มีแล้ว -> update
    final existing = await widget.database.query(
      'budgets',
      where: 'month = ?',
      whereArgs: [_month],
    );
    if (existing.isEmpty) {
      await widget.database.insert('budgets', {
        'month': _month,
        'amount': amount,
        'notified_level': 0,
      });
    } else {
      // งบใหม่ -> รีเซ็ต notified_level ให้แจ้งเตือนใหม่ได้
      await widget.database.update(
        'budgets',
        {'amount': amount, 'notified_level': 0},
        where: 'month = ?',
        whereArgs: [_month],
      );
    }

    // ถ้าใช้เกิน 80% ของงบใหม่อยู่แล้ว ให้แจ้งเตือนเลย
    await checkBudgetAndNotify(widget.database);

    _budgetController.clear();
    await _loadBudget();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Budget saved')));
  }

  @override
  Widget build(BuildContext context) {
    // ใช้ไปกี่ % (ยังไม่ตั้งงบ = 0)
    double percent = 0;
    if (_budget != null && _budget! > 0) {
      percent = _spent / _budget! * 100;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Monthly budget')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildSummaryCard(percent),
          const SizedBox(height: 16),
          _buildWarning(percent),

          const Text(
            'Set budget for this month',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _budgetController,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            decoration: const InputDecoration(
              hintText: 'e.g. 6000',
              hintStyle: TextStyle(
                fontWeight: FontWeight.normal,
                color: AppColors.muted,
              ),
              prefixText: '฿ ',
              prefixStyle: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.pinkText,
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _saveBudget,
            child: const Text('Save budget'),
          ),
        ],
      ),
    );
  }

  /// การ์ดขาว: ชื่อเดือน + วงกลม % + Budget / Spent / Left
  Widget _buildSummaryCard(double percent) {
    // วงกลม progress รับ 0.0 - 1.0 (เกิน 100% = เต็มวง)
    double progress = percent / 100;
    if (progress > 1) {
      progress = 1;
    }

    String budgetText = '-';
    String leftText = '-';
    String percentText = '-';
    if (_budget != null) {
      budgetText = formatMoney(_budget!);
      leftText = formatMoney(_budget! - _spent);
      percentText = '${percent.toStringAsFixed(0)}%';
    }

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: whiteCard(),
      child: Column(
        children: [
          Text(
            DateFormat('MMMM yyyy').format(DateTime.now()), // เช่น November 2026
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: 160,
            height: 160,
            // Stack: วงกลมอยู่ล่าง ตัวเลข % อยู่บนตรงกลาง
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 160,
                  height: 160,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 18,
                    color: budgetBarColor(percent),
                    backgroundColor: AppColors.progressBg,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      percentText,
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: budgetColor(percent),
                      ),
                    ),
                    const Text(
                      'used',
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildNumber('Budget', budgetText, AppColors.text)),
              Expanded(
                child: _buildNumber(
                  'Spent',
                  formatMoney(_spent),
                  AppColors.expense,
                ),
              ),
              Expanded(child: _buildNumber('Left', leftText, AppColors.income)),
            ],
          ),
        ],
      ),
    );
  }

  /// ตัวเลข 1 ช่อง: ชื่อเล็กๆ ด้านบน + ตัวเลขด้านล่าง
  Widget _buildNumber(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  /// กล่องเตือน: ยังไม่ตั้งงบ / ใช้เกิน 80% / ใช้เกิน 100%
  Widget _buildWarning(double percent) {
    String message = '';
    Color background = AppColors.butter;

    if (_budget == null) {
      message = 'No budget for this month yet. Set one below.';
      background = AppColors.lavender;
    } else if (percent >= 100) {
      message = 'You went over your budget this month!';
      background = AppColors.peach;
    } else if (percent >= 80) {
      message = "You have used over 80% of this month's budget. Spend carefully!";
    }

    // ไม่มีอะไรต้องเตือน -> ไม่ต้องโชว์กล่อง
    if (message == '') {
      return const SizedBox(height: 4);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Color(0xFF6B4600)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6B4600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
