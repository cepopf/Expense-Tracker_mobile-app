import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../main.dart';
import 'add_money_page.dart';
import 'goal_form_page.dart';

/// F7 Savings goals — mockup: artboard "5 · Savings Goals"
class GoalsPage extends StatefulWidget {
  final Database database;
  const GoalsPage({super.key, required this.database});

  @override
  State<GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends State<GoalsPage> {
  List<Map<String, dynamic>> _goals = [];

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
    final data = await widget.database.query('savings_goals', orderBy: 'id');
    setState(() {
      _goals = data;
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
    // ยอดออมรวม + จำนวนเป้าที่ครบแล้ว
    double totalSaved = 0;
    int done = 0;
    for (final g in _goals) {
      totalSaved = totalSaved + toDouble(g['saved_amount']);
      if (toDouble(g['saved_amount']) >= toDouble(g['target_amount'])) {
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

            // การ์ดเขียว: ออมรวม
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
                          'Total saved',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1D5A40),
                          ),
                        ),
                        Text(
                          formatMoney(totalSaved),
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
                    '${_goals.length} goals · $done done',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1D5A40),
                    ),
                  ),
                ],
              ),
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

  /// การ์ดเป้า 1 อัน: ไอคอน + ชื่อ + % + แถบ progress + ปุ่ม
  Widget _buildGoalCard(Map<String, dynamic> g, int index) {
    final saved = toDouble(g['saved_amount']);
    final target = toDouble(g['target_amount']);
    final percent = saved / target * 100;
    final reached = saved >= target;

    // แถบ progress รับ 0.0 - 1.0
    double progress = saved / target;
    if (progress > 1) {
      progress = 1;
    }

    // สีของเป้านี้ (% = หารเอาเศษ ให้สีวนซ้ำ)
    final boxColor = _boxColors[index % _boxColors.length];
    final barColor = _barColors[index % _barColors.length];

    // ปุ่มล่างขวา: ครบเป้า = ป้าย "Goal reached!", ยังไม่ครบ = ปุ่ม "+ Add money"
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
      bottomRight = TextButton(
        onPressed: () =>
            _open(AddMoneyPage(database: widget.database, goal: g)),
        style: TextButton.styleFrom(
          backgroundColor: AppColors.pink,
          foregroundColor: AppColors.pinkText,
        ),
        child: const Text('+ Add money'),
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
                    '${formatMoney(saved)} / ${formatMoney(target)}',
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
