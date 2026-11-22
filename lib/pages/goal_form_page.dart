import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../main.dart';

/// Add / edit a savings goal (opened from GoalsPage)
///
/// Add new:  GoalFormPage(database: db)
/// Edit:     GoalFormPage(database: db, goal: row)
class GoalFormPage extends StatefulWidget {
  final Database database;
  final Map<String, dynamic>? goal;
  const GoalFormPage({super.key, required this.database, this.goal});

  @override
  State<GoalFormPage> createState() => _GoalFormPageState();
}

class _GoalFormPageState extends State<GoalFormPage> {
  final _nameController = TextEditingController();
  final _targetController = TextEditingController();
  final _savedController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final g = widget.goal;
    if (g != null) {
      // Edit mode: fill the form with the old values
      _nameController.text = '${g['name']}';
      _targetController.text = toDouble(g['target_amount']).toStringAsFixed(0);
      _savedController.text = toDouble(g['saved_amount']).toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _savedController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save() async {
    // 1. Validate
    final name = _nameController.text.trim();
    final target = double.tryParse(_targetController.text);
    double? saved = 0;
    if (_savedController.text != '') {
      saved = double.tryParse(_savedController.text);
    }

    if (name == '') {
      _showMessage('Please enter a goal name');
      return;
    }
    if (target == null || target <= 0) {
      _showMessage('Target must be a number greater than 0');
      return;
    }
    if (saved == null || saved < 0) {
      _showMessage('Saved amount must be 0 or more');
      return;
    }

    // 2. Insert (new) or update (edit)
    final data = {'name': name, 'target_amount': target, 'saved_amount': saved};
    if (widget.goal == null) {
      await widget.database.insert('savings_goals', data);
    } else {
      await widget.database.update(
        'savings_goals',
        data,
        where: 'id = ?',
        whereArgs: [widget.goal!['id']],
      );
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    String title = 'New savings goal';
    if (widget.goal != null) {
      title = 'Edit goal';
    }

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Goal name (e.g. New iPad)',
            ),
          ),
          TextField(
            controller: _targetController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Target amount (฿)'),
          ),
          TextField(
            controller: _savedController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Saved so far (฿, optional)',
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
    );
  }
}