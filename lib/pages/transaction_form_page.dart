// ลบบรรทัดนี้ได้หลังเขียน TODO เสร็จ (ตอนนี้ตัวแปรยังไม่ถูก setState เลยมี warning)
// ignore_for_file: prefer_final_fields, unused_field

import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../main.dart';

/// F1 Add / Edit transaction — mockup: artboard "2 · Add / Edit Transaction"
///
/// เปิดแบบเพิ่มใหม่:  TransactionFormPage(database: db)
/// เปิดแบบแก้ไข:     TransactionFormPage(database: db, transaction: row)   ← row = Map จากหน้า History
class TransactionFormPage extends StatefulWidget {
  final Database database;
  final Map<String, dynamic>? transaction;
  const TransactionFormPage({
    super.key,
    required this.database,
    this.transaction,
  });

  @override
  State<TransactionFormPage> createState() => _TransactionFormPageState();
}

class _TransactionFormPageState extends State<TransactionFormPage> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  String _type = 'expense'; // 'income' | 'expense'
  int? _categoryId;
  DateTime _date = DateTime.now();
  List<Map<String, dynamic>> _categories = [];

  bool get _isEdit => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final t = widget.transaction;
    if (t != null) {
      _type = t['type'] as String;
      _amountController.text = '${t['amount']}';
      _noteController.text = (t['note'] as String?) ?? '';
      _categoryId = t['category_id'] as int;
      _date = DateTime.parse(t['date'] as String);
    }
    _loadCategories();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    // TODO (Step 3): อ่านหมวดเฉพาะ type ที่เลือกอยู่ (_type) เก็บใน _categories แล้ว setState
    // เรียกใหม่ทุกครั้งที่ผู้ใช้สลับ Income/Expense
    final data = await widget.database.query(
      'categories',
      where: 'type = ?',
      whereArgs: [_type],
    );
    setState(() {
      _categories = data;
    });
  }

  Future<void> _saveTransaction() async {
    // TODO (Step 4–5):
    // 1. อ่านค่าจาก controller (amount ต้องเป็นตัวเลข > 0, ต้องเลือกหมวดแล้ว)
    // 2. สร้าง Map: type, amount, category_id, note, date (ใช้ dateKey(_date))
    // 3. _isEdit ? update ตาม id เดิม : insert ใหม่
    // 4. Navigator.pop(context) กลับหน้าเดิม
    final amount = double.tryParse(_amountController.text);
    if (amount == null || _categoryId == null) {
      return;
    }

    final data = {
      'type': _type,
      'amount': amount,
      'category_id': _categoryId,
      'note': _noteController.text,
      'date': dateKey(_date),
    };

    if (_isEdit) {
      await widget.database.update(
        'transactions',
        data,
        where: 'id = ?',
        whereArgs: [widget.transaction!['id']],
      );
    } else {
      await widget.database.insert('transactions', data);
    }
    if (!mounted) return;
    Navigator.pop(context);
  }

  Future<void> _deleteTransaction() async {
    // TODO (Step 5): ลบตาม widget.transaction!['id'] แล้ว Navigator.pop(context)
    await widget.database.delete('transactions',
    where: 'id = ?',
    whereArgs: [widget.transaction!['id']],
    );
    if (!mounted) return;
    Navigator.pop(context);
  }

  // TODO (UI): ทำหน้าตาตาม mockup (ปุ่มสลับ Expense/Income, ช่องเงิน, grid หมวด, วันที่, โน้ต, ปุ่ม Save)
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit transaction' : 'Add transaction'),
        actions: [
          if (_isEdit)
            IconButton(
              onPressed: _deleteTransaction,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'type: $_type  ·  date: ${dateKey(_date)}  ·  category_id: $_categoryId',
          ),
          TextField(
            controller: _amountController,
            decoration: const InputDecoration(labelText: 'Amount'),
          ),
          TextField(
            controller: _noteController,
            decoration: const InputDecoration(labelText: 'Note'),
          ),
          const SizedBox(height: 8),
          for (final c in _categories)
            ListTile(
              title: Text('${c['name']}'),
              selected: c['id'] == _categoryId,
              onTap: () {
                setState(() {
                  _categoryId = c['id'];
                });
              },
            ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _saveTransaction, child: const Text('Save')),
        ],
      ),
    );
  }
}
