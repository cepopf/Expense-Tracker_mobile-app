// ลบบรรทัดนี้ได้หลังเขียน TODO เสร็จ (ตอนนี้ตัวแปรยังไม่ถูก setState เลยมี warning)
// ignore_for_file: prefer_final_fields, unused_field

import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../main.dart';

/// F7 Savings goals — mockup: artboard "5 · Savings Goals"
class GoalsPage extends StatefulWidget {
  final Database database;
  const GoalsPage({super.key, required this.database});

  @override
  State<GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends State<GoalsPage> {
  final _nameController = TextEditingController();
  final _targetController = TextEditingController();
  List<Map<String, dynamic>> _goals = [];

  @override
  void initState() {
    super.initState();
    _refreshGoals();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _refreshGoals() async {
    // TODO (Step 8): อ่านทุกแถวจาก savings_goals แล้ว setState
  }

  Future<void> _insertGoal() async {
    // TODO (Step 8): insert name, target_amount (saved_amount เริ่มที่ 0) แล้ว refresh
  }

  Future<void> _addMoney(int id, double amount) async {
    // TODO (Step 8): saved_amount = saved_amount + amount ของเป้าหมาย id นี้ แล้ว refresh
  }

  Future<void> _deleteGoal(int id) async {
    // TODO (Step 8): ลบตาม id แล้ว refresh
  }

  // TODO (UI): ทำหน้าตาตาม mockup — การ์ดเป้าหมาย + LinearProgressIndicator(value: saved / target),
  // ปุ่ม "+ New goal" เปิด dialog กรอกชื่อ/เป้า, ปุ่ม "+ Add money" เปิด dialog กรอกจำนวน
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Savings goals')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Goal name')),
          TextField(controller: _targetController, decoration: const InputDecoration(labelText: 'Target')),
          FilledButton(onPressed: _insertGoal, child: const Text('Add goal')),
          const Divider(),
          for (final g in _goals)
            ListTile(
              title: Text('${g['name']}'),
              subtitle: Text('${formatMoney(toDouble(g['saved_amount']))} / ${formatMoney(toDouble(g['target_amount']))}'),
              trailing: Wrap(children: [
                IconButton(icon: const Icon(Icons.add), onPressed: () => _addMoney(g['id'] as int, 100)),
                IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _deleteGoal(g['id'] as int)),
              ]),
            ),
        ],
      ),
    );
  }
}
