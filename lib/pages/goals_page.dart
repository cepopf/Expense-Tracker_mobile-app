import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../main.dart';
import 'goal_form_page.dart';

/// F7 Savings goals — mockup: artboard "5 · Savings Goals"
///
/// วิธีคิด (ADR 0016): ผู้ใช้ตั้งแค่ "อยากมีเงินเท่าไหร่"
/// ความคืบหน้า = ยอดคงเหลือในบัญชี ÷ เป้า (ไม่ต้องกรอกยอดออมเอง)
/// ใช้เงินเพิ่ม -> ยอดคงเหลือลด -> % ลดเอง, ได้เงินเพิ่ม -> % เพิ่มเอง
class GoalsPage extends StatefulWidget {
  final Database database;
  const GoalsPage({super.key, required this.database});

  @override
  State<GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends State<GoalsPage> {
  List<Map<String, dynamic>> _goals = [];
  double _balance = 0; // ยอดคงเหลือ = รายรับทั้งหมด - รายจ่ายทั้งหมด (เหมือนหน้า Home)

  /// สีกล่องไอคอนของแต่ละเป้า (พื้นอ่อน, ไอคอน/แถบเข้ม) วนใช้ซ้ำ
  final List<Color> _boxColors = [
    AppColors.lavender,
    AppColors.butter,
    AppColors.mint,
    AppColors.pink,
    AppColors.peach,
  ];
  final List<Color> _barColors = [
    AppColors.lavenderBar,
    AppColors.butterBar,
    AppColors.mintBar,
    AppColors.roseBar,
    AppColors.peachBar,
  ];

  @override
  void initState() {
    super.initState();
    _refreshGoals();
  }

  Future<void> _refreshGoals() async {
    // 1. เป้าทั้งหมด
    final data = await widget.database.query('savings_goals', orderBy: 'id');

    // 2. ยอดคงเหลือ (SQL เดียวกับหน้า Home)
    final balanceResult = await widget.database.rawQuery('''
      SELECT SUM(CASE WHEN type = 'income' THEN amount ELSE -amount END) AS balance
      FROM transactions
    ''');
    final balance = toDouble(balanceResult.first['balance']);

    setState(() {
      _goals = data;
      _balance = balance;
    });
  }

  Future<void> _deleteGoal(int id) async {
    await widget.database.delete(
      'savings_goals',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Deleted')));
    _refreshGoals();
  }

  /// เปิดหน้าอื่น แล้วกลับมาโหลดใหม่
  Future<void> _open(Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
    _refreshGoals();
  }

  @override
  Widget build(BuildContext context) {
    // นับว่ามีกี่เป้าที่ยอดคงเหลือถึงแล้ว
    int done = 0;
    for (final g in _goals) {
      if (_balance >= toDouble(g['target_amount'])) {
        done = done + 1;
      }
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // หัวข้อ + ปุ่ม New goal
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Savings goals',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      _open(GoalFormPage(database: widget.database)),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.text,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('+ New goal'),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // การ์ดเขียว: ยอดคงเหลือ (ตัวที่เอาไปเทียบกับทุกเป้า)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.mint,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Your balance',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1D5A40),
                          ),
                        ),
                        Text(
                          formatMoney(_balance),
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF12402C),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '$done of ${_goals.length} reached',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1D5A40),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Goals use your balance: spend less and your goals get closer.',
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
            const SizedBox(height: 14),

            if (_goals.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(
                  child: Text(
                    'No savings goals yet. Tap "+ New goal".',
                    style: TextStyle(color: AppColors.muted),
                  ),
                ),
              ),
            for (int i = 0; i < _goals.length; i++)
              _buildGoalCard(_goals[i], i),
          ],
        ),
      ),
    );
  }

  /// การ์ดเป้า 1 อัน: ไอคอน + ชื่อ + % + แถบ progress + ข้อความล่างขวา
  Widget _buildGoalCard(Map<String, dynamic> g, int index) {
    final target = toDouble(g['target_amount']);

    // เงินที่ใช้คิดความคืบหน้า = ยอดคงเหลือ (ถ้าติดลบ ให้นับเป็น 0)
    double have = _balance;
    if (have < 0) {
      have = 0;
    }
    // % ไม่ให้เกิน 100 (ยอดคงเหลือเกินเป้าไปเยอะ ก็โชว์แค่ 100%)
    double percent = have / target * 100;
    if (percent > 100) {
      percent = 100;
    }
    final reached = have >= target;

    // แถบ progress รับ 0.0 - 1.0
    double progress = have / target;
    if (progress > 1) {
      progress = 1;
    }

    // สีของเป้านี้ (% = หารเอาเศษ ให้สีวนซ้ำ)
    final boxColor = _boxColors[index % _boxColors.length];
    final barColor = _barColors[index % _barColors.length];

    // ล่างขวา: ถึงเป้าแล้ว = ป้าย "Goal reached!", ยังไม่ถึง = บอกว่าขาดอีกเท่าไหร่
    Widget bottomRight;
    if (reached) {
      bottomRight = Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.mint,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Text(
          'Goal reached! 🎉',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: AppColors.income,
          ),
        ),
      );
    } else {
      bottomRight = Text(
        '${formatMoney(target - have)} to go',
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AppColors.pinkText,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: whiteCard(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // กล่องไอคอน
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: boxColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.savings_rounded, color: AppColors.text),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${g['name']}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  '${percent.toStringAsFixed(0)}%',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, color: AppColors.muted),
                  onPressed: () =>
                      _open(GoalFormPage(database: widget.database, goal: g)),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppColors.muted),
                  onPressed: () => _deleteGoal(g['id'] as int),
                ),
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              borderRadius: BorderRadius.circular(5),
              color: barColor,
              backgroundColor: AppColors.progressBg,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Goal ${formatMoney(target)}',
                    style: const TextStyle(fontSize: 13, color: AppColors.muted),
                  ),
                ),
                bottomRight,
              ],
            ),
          ],
        ),
      ),
    );
  }
}
