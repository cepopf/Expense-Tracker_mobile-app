import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../main.dart';
import '../notifications.dart';

/// F5 Budget (this month only)
class BudgetPage extends StatefulWidget {
  final Database database;
  const BudgetPage({super.key, required this.database});

  @override
  State<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends State<BudgetPage> {
  final _budgetController = TextEditingController();
  final String _month = monthKey(DateTime.now()); // e.g. '2026-11'
  double? _budget; // null = not set yet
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
    // 1. This month's budget (no row = null)
    final budgetRows = await widget.database.query(
      'budgets',
      where: 'month = ?',
      whereArgs: [_month],
    );
    double? budget;
    if (budgetRows.isNotEmpty) {
      budget = toDouble(budgetRows.first['amount']);
    }

    // 2. This month's total expenses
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

    // The month column is UNIQUE (1 row per month):
    // no row yet -> insert, already has a row -> update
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
      // New budget -> reset notified_level so alerts can be sent again
      await widget.database.update(
        'budgets',
        {'amount': amount, 'notified_level': 0},
        where: 'month = ?',
        whereArgs: [_month],
      );
    }

    // If spending is already over 80% of the new budget, notify now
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
    return Scaffold(
      appBar: AppBar(title: const Text('Budget')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Month: $_month', style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 8),
          _buildBudgetCard(),
          const SizedBox(height: 16),
          TextField(
            controller: _budgetController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Monthly budget (฿)',
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: _saveBudget,
            child: const Text('Save budget'),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetCard() {
    if (_budget == null) {
      return const Card(
        color: AppColors.lavender,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No budget for this month yet. Set one below.'),
        ),
      );
    }

    final budget = _budget!;
    final left = budget - _spent;
    final percent = _spent / budget * 100;

    // Message changes at 80% and 100%
    String message = 'You are doing great!';
    if (percent >= 100) {
      message = 'You went over your budget!';
    } else if (percent >= 80) {
      message = 'Careful! You used more than 80%.';
    }

    return Card(
      color: AppColors.lavender,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Budget: ${formatMoney(budget)}'),
            Text('Spent: ${formatMoney(_spent)}'),
            Text('Left: ${formatMoney(left)}'),
            const SizedBox(height: 8),
            Text(
              'Used ${percent.toStringAsFixed(0)}%',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: budgetColor(percent),
              ),
            ),
            Text(message),
          ],
        ),
      ),
    );
  }
}