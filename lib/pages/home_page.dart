import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../main.dart';
import '../widgets/transaction_tile.dart';
import 'budget_page.dart';
import 'categories_page.dart';
import 'history_page.dart';
import 'transaction_form_page.dart';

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
  double? _monthBudget; // null = ยังไม่ตั้งงบเดือนนี้
  List<Map<String, dynamic>> _recent = [];

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    final month = monthKey(DateTime.now());

    // 1. ยอดคงเหลือ = รายรับทั้งหมด - รายจ่ายทั้งหมด
    final balanceResult = await widget.database.rawQuery('''
      SELECT SUM(CASE WHEN type = 'income' THEN amount ELSE -amount END) AS balance
      FROM transactions
    ''');
    final balance = toDouble(balanceResult.first['balance']);

    // 2. รายรับ / รายจ่าย เดือนนี้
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

    // 3. งบเดือนนี้
    final budgetResult = await widget.database.query(
      'budgets',
      where: 'month = ?',
      whereArgs: [month],
    );
    double? budget;
    if (budgetResult.isNotEmpty) {
      budget = toDouble(budgetResult.first['amount']);
    }

    // 4. 5 รายการล่าสุด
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

  /// เปิดหน้าอื่น แล้วกลับมาโหลดข้อมูลใหม่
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
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildHeader(),
            const SizedBox(height: 18),
            _buildBalanceCard(),
            const SizedBox(height: 18),
            _buildBudgetCard(),
            const SizedBox(height: 18),

            // หัวข้อ "Recent" + ปุ่ม See all
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Recent',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => _open(HistoryPage(database: db)),
                  child: const Text(
                    'See all',
                    style: TextStyle(color: AppColors.pinkText),
                  ),
                ),
              ],
            ),
            if (_recent.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No transactions yet. Tap + to add one.',
                  style: TextStyle(color: AppColors.muted),
                ),
              ),
            for (final t in _recent)
              TransactionTile(
                transaction: t,
                onTap: () => _open(
                  TransactionFormPage(database: db, transaction: t),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// "Hello again, Bloomie" + ปุ่มไปหน้า Categories
  Widget _buildHeader() {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello again,',
                style: TextStyle(fontSize: 14, color: AppColors.muted),
              ),
              Text(
                'Bloomie',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
        ),
        // ปุ่มวงกลมขาว ไอคอนเฟือง -> หน้า Categories
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border),
          ),
          child: IconButton(
            icon: const Icon(Icons.settings_outlined, color: AppColors.text),
            onPressed: () => _open(CategoriesPage(database: widget.database)),
          ),
        ),
      ],
    );
  }

  /// การ์ดชมพู: ยอดคงเหลือ + กล่องขาวเล็ก 2 กล่อง (รายรับ / รายจ่ายเดือนนี้)
  Widget _buildBalanceCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.balanceCard,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total balance',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF5C1F38),
            ),
          ),
          Text(
            formatMoney(_totalBalance),
            style: const TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.bold,
              color: Color(0xFF3A1424),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildSmallBox(
                  'Income · this month',
                  '+${formatMoney(_monthIncome)}',
                  AppColors.income,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildSmallBox(
                  'Expense · this month',
                  '−${formatMoney(_monthExpense)}',
                  AppColors.expense,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// กล่องขาวเล็ก: ชื่อ + ตัวเลข
  Widget _buildSmallBox(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  /// การ์ดงบประมาณ: ใช้ไป / งบ + แถบ progress (กดแล้วไปหน้า Budget)
  Widget _buildBudgetCard() {
    // ยังไม่ตั้งงบ -> การ์ดชวนตั้งงบ
    if (_monthBudget == null || _monthBudget! <= 0) {
      return InkWell(
        onTap: () => _open(BudgetPage(database: widget.database)),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: whiteCard(),
          child: const Row(
            children: [
              Expanded(
                child: Text(
                  'Monthly budget: not set yet',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Text('Set budget ›', style: TextStyle(color: AppColors.pinkText)),
            ],
          ),
        ),
      );
    }

    final budget = _monthBudget!;
    final left = budget - _monthExpense;
    final percent = _monthExpense / budget * 100;

    // แถบ progress รับค่า 0.0 - 1.0 (เกิน 100% ก็ให้เต็มแถบพอ)
    double progress = _monthExpense / budget;
    if (progress > 1) {
      progress = 1;
    }

    return InkWell(
      onTap: () => _open(BudgetPage(database: widget.database)),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: whiteCard(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Monthly budget',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),
                ),
                Text(
                  '${formatMoney(_monthExpense)} / ${formatMoney(budget)}',
                  style: const TextStyle(fontSize: 13, color: AppColors.muted),
                ),
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: progress,
              minHeight: 12,
              borderRadius: BorderRadius.circular(6),
              color: budgetBarColor(percent),
              backgroundColor: AppColors.progressBg,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${percent.toStringAsFixed(0)}% used',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: budgetColor(percent),
                    ),
                  ),
                ),
                Text(
                  '${formatMoney(left)} left',
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
