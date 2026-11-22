import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../main.dart';
import 'add_money_page.dart';
import 'goal_form_page.dart';

/// F7 Savings goals (opened from the Home page)
class GoalsPage extends StatefulWidget {
  final Database database;
  const GoalsPage({super.key, required this.database});

  @override
  State<GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends State<GoalsPage> {
  List<Map<String, dynamic>> _goals = [];

  /// Pastel card colors, one per goal (repeats after 5)
  final List<Color> _cardColors = [
    const Color(0xFFFDE8EF), // soft pink
    const Color(0xFFE3F6EC), // soft mint
    const Color(0xFFFFE9DE), // soft peach
    const Color(0xFFEFEAFB), // soft lavender
    const Color(0xFFFFF5D6), // soft butter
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
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Deleted')));
    _refreshGoals();
  }

  /// Open another page, then reload when we come back
  Future<void> _open(Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
    _refreshGoals();
  }

  @override
  Widget build(BuildContext context) {
    // Total of all goals
    double totalSaved = 0;
    double totalTarget = 0;
    for (final g in _goals) {
      totalSaved = totalSaved + toDouble(g['saved_amount']);
      totalTarget = totalTarget + toDouble(g['target_amount']);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Savings goals')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _open(GoalFormPage(database: widget.database)),
        child: const Icon(Icons.add),
      ),
      body: _goals.isEmpty
          ? const Center(child: Text('No savings goals yet. Tap + to add one.'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Total saved: ${formatMoney(totalSaved)} / ${formatMoney(totalTarget)}',
                  style: const TextStyle(fontSize: 16),
                ),
                for (int i = 0; i < _goals.length; i++)
                  _buildGoalCard(_goals[i], i),
              ],
            ),
    );
  }

  Widget _buildGoalCard(Map<String, dynamic> g, int index) {
    final saved = toDouble(g['saved_amount']);
    final target = toDouble(g['target_amount']);
    final percent = saved / target * 100;

    String message = '${formatMoney(target - saved)} to go';
    if (saved >= target) {
      message = 'Goal reached! 🎉';
    }

    return Card(
      color:
          _cardColors[index % _cardColors.length], // different color per goal
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${g['name']}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,

                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () =>
                      _open(GoalFormPage(database: widget.database, goal: g)),
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _deleteGoal(g['id'] as int),
                ),
              ],
            ),
            Text(
              '${formatMoney(saved)} of ${formatMoney(target)} '
              '(${percent.toStringAsFixed(0)}%)',
            ),
            Text(message),
            TextButton(
              onPressed: () =>
                  _open(AddMoneyPage(database: widget.database, goal: g)),
              child: const Text('+ Add money'),
            ),
          ],
        ),
      ),
    );
  }
}
