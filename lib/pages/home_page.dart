import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../main.dart';
import '../widgets/transaction_tile.dart';
import 'budget_page.dart';
import 'categories_page.dart';
import 'goals_page.dart';
import 'history_page.dart';
import 'stats_page.dart';
import 'transaction_form_page.dart';

/// F3 Dashboard: the first page after the database opens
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
  double? _monthBudget; // null = no budget for this month
  List<Map<String, dynamic>> _recent = [];

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    final month = monthKey(DateTime.now());

    // Total balance = all income - all expenses
    final balanceResult = await widget.database.rawQuery('''
      SELECT SUM(CASE WHEN type = 'income' THEN amount ELSE -amount END) AS balance
      FROM transactions
    ''');
    final balance = toDouble(balanceResult.first['balance']);

    // Income and expense of this month
    final monthResult = await widget.database.rawQuery(
      '''
      SELECT type, SUM(amount) AS total
      FROM transactions
      WHERE date LIKE ?
      GROUP BY type
    ''',
      ['$month%'],
    );
    double income = 0;
    double expense = 0;
    for (final row in monthResult) {
      if (row['type'] == 'income') {
        income = toDouble(row['total']);
      } else {
        expense = toDouble(row['total']);
      }
    }

    // Budget of this month
    final budgetResult = await widget.database.query(
      'budgets',
      where: 'month = ?',
      whereArgs: [month],
    );
    double? budget;
    if (budgetResult.isNotEmpty) {
      budget = toDouble(budgetResult.first['amount']);
    }

    // 5 latest transactions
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

  /// Open another page, then reload the dashboard when we come back
  Future<void> _open(Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
    _loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    final db = widget.database;

    return Scaffold(
      appBar: AppBar(title: const Text('Bloomie')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _open(TransactionFormPage(database: db)),
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Total balance (pink card)
          Card(
            color: AppColors.pink,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total balance'),
                  Text(
                    formatMoney(_totalBalance),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'Make your money bloom ✿',
                    style: TextStyle(color: AppColors.primary),
                  ),
                ],
              ),
            ),
          ),
          // Income / expense this month (mint / peach cards)
          Row(
            children: [
              Expanded(
                child: _buildSmallCard(
                  'Income this month',
                  _monthIncome,
                  Colors.green,
                  AppColors.mint,
                ),
              ),
              Expanded(
                child: _buildSmallCard(
                  'Expenses this month',
                  _monthExpense,
                  Colors.red,
                  AppColors.peach,
                ),
              ),
            ],
          ),
          _buildBudgetCard(),
          const SizedBox(height: 16),

          // Menu: buttons to the other pages
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _open(HistoryPage(database: db)),
                  child: const Text('Transactions'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _open(StatsPage(database: db)),
                  child: const Text('Statistics'),
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _open(BudgetPage(database: db)),
                  child: const Text('Budget'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _open(GoalsPage(database: db)),
                  child: const Text('Savings'),
                ),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: () => _open(CategoriesPage(database: db)),
            child: const Text('Categories'),
          ),
          const SizedBox(height: 16),

          const Text(
            'Recent transactions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          if (_recent.isEmpty) const Text('No transactions yet. Tap + to add.'),
          for (final t in _recent)
            TransactionTile(
              transaction: t,
              onTap: () => _open(TransactionFormPage(database: db, transaction: t)),
            ),
        ],
      ),
    );
  }

  /// Small card: label + amount. [color] = text color, [background] = card color
  Widget _buildSmallCard(
    String label,
    double amount,
    Color color,
    Color background,
  ) {
    return Card(
      color: background,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label),
            Text(
              formatMoney(amount),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBudgetCard() {
    if (_monthBudget == null) {
      return const Card(
        color: AppColors.lavender,
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Text('Budget: not set for this month'),
        ),
      );
    }

    final budget = _monthBudget!;
    final left = budget - _monthExpense;
    final percent = _monthExpense / budget * 100;

    return Card(
      color: AppColors.lavender,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Budget: ${formatMoney(budget)}'),
            Text('Left: ${formatMoney(left)}'),
            Text(
              'Used ${percent.toStringAsFixed(0)}%',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: budgetColor(percent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}