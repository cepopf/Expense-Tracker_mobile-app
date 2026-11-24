import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../main.dart';

/// เพิ่ม / แก้ เป้าออม (เปิดจากหน้า Goals)
///
/// เพิ่มใหม่: GoalFormPage(database: db)
/// แก้ไข:    GoalFormPage(database: db, goal: row)
///
/// กรอกแค่ชื่อ + จำนวนเงินเป้าหมาย ไม่ต้องกรอกยอดออม
/// เพราะความคืบหน้าคิดจากยอดคงเหลือในบัญชีเอง (ADR 0016)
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

  @override
  void initState() {
    super.initState();
    final g = widget.goal;
    if (g != null) {
      // โหมดแก้ไข: เติมค่าเดิมลงฟอร์ม
      _nameController.text = '${g['name']}';
      _targetController.text = toDouble(g['target_amount']).toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save() async {
    // 1. เช็คข้อมูล
    final name = _nameController.text.trim();
    final target = double.tryParse(_targetController.text);

    if (name == '') {
      _showMessage('Please enter a goal name');
      return;
    }
    if (target == null || target <= 0) {
      _showMessage('Target must be a number greater than 0');
      return;
    }

    // 2. เพิ่มใหม่ = insert, แก้ไข = update
    // (คอลัมน์ saved_amount ยังอยู่ในตาราง แต่ไม่ได้ใช้แล้ว ปล่อยเป็นค่าเริ่มต้น 0)
    final data = {'name': name, 'target_amount': target};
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
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Goal name',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(hintText: 'e.g. New laptop'),
          ),
          const SizedBox(height: 14),
          const Text(
            'How much do you want to have?',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _targetController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: '25000',
              prefixText: '฿ ',
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Progress uses your balance (income − expenses). No need to enter savings.',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
    );
  }
}
