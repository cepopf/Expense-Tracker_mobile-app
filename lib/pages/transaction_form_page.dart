import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../main.dart';
import '../notifications.dart';

/// F1 Add / Edit transaction — mockup: artboard "2 · Add / Edit Transaction"
///
/// เพิ่มใหม่:  TransactionFormPage(database: db)
/// แก้ไข:     TransactionFormPage(database: db, transaction: row)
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
      // โหมดแก้ไข: เติมค่าเดิมลงฟอร์ม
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

  /// อ่านเฉพาะหมวดของ type ที่เลือก (income หรือ expense)
  Future<void> _loadCategories() async {
    final data = await widget.database.query(
      'categories',
      where: 'type = ?',
      whereArgs: [_type],
      orderBy: 'id',
    );
    setState(() {
      _categories = data;
    });
  }

  /// สลับ Expense <-> Income แล้วโหลดหมวดของ type นั้น
  void _changeType(String newType) {
    setState(() {
      _type = newType;
      _categoryId = null; // หมวดเดิมเป็นของอีก type
    });
    _loadCategories();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _date = picked;
      });
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _saveTransaction() async {
    // 1. เช็คข้อมูล (ผิด -> SnackBar แล้วหยุด)
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      _showMessage('Please enter an amount greater than 0');
      return;
    }
    if (_categoryId == null) {
      _showMessage('Please choose a category');
      return;
    }

    // 2. ข้อมูลที่จะบันทึก (key = ชื่อคอลัมน์)
    final data = {
      'type': _type,
      'amount': amount,
      'category_id': _categoryId,
      'note': _noteController.text,
      'date': dateKey(_date),
    };

    // 3. แก้ไข -> update แถวเดิม, เพิ่มใหม่ -> insert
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

    // 4. ยอดใช้จ่ายเปลี่ยน -> เช็คงบ (แจ้งเตือนที่ 80% / 100%)
    await checkBudgetAndNotify(widget.database);

    if (!mounted) return;
    _showMessage('Saved');
    Navigator.pop(context);
  }

  Future<void> _deleteTransaction() async {
    await widget.database.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [widget.transaction!['id']],
    );
    if (!mounted) return;
    _showMessage('Deleted');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    String title = 'Add transaction';
    if (_isEdit) {
      title = 'Edit transaction';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (_isEdit)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _deleteTransaction,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildTypeSwitch(),
          const SizedBox(height: 20),

          // จำนวนเงิน: ตัวใหญ่ตรงกลาง
          const Center(
            child: Text(
              'Amount',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.muted,
              ),
            ),
          ),
          // ฿ กับช่องตัวเลขวางคู่กันใน Row ตรงกลาง (฿ จะได้อยู่ติดตัวเลขเสมอ)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                '฿',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.pinkText,
                ),
              ),
              const SizedBox(width: 6),
              // IntrinsicWidth = ให้ช่องกว้างเท่าตัวเลขที่พิมพ์ ฿ จะได้ติดตัวเลขพอดี
              IntrinsicWidth(
                child: TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                  decoration: const InputDecoration(
                    hintText: '0.00',
                    // ช่องนี้ไม่เอากรอบ ให้ดูเป็นตัวเลขใหญ่ๆ
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // หมวด: ตาราง 4 คอลัมน์
          const Text(
            'Category',
            style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.text),
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 4,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.85,
            shrinkWrap: true, // สูงเท่าที่มีของ (อยู่ใน ListView)
            physics: const NeverScrollableScrollPhysics(), // ให้ ListView เลื่อนแทน
            children: [
              for (final c in _categories) _buildCategoryButton(c),
            ],
          ),
          const SizedBox(height: 20),

          // วันที่
          const Text(
            'Date',
            style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.text),
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: _pickDate,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_month, color: AppColors.muted),
                  const SizedBox(width: 10),
                  Text(formatDate(dateKey(_date))),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // โน้ต
          const Text(
            'Note',
            style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.text),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _noteController,
            decoration: const InputDecoration(hintText: 'e.g. Lunch at canteen'),
          ),
          const SizedBox(height: 24),

          ElevatedButton(onPressed: _saveTransaction, child: const Text('Save')),
        ],
      ),
    );
  }

  /// ปุ่มสลับ Expense / Income: กล่องชมพูอ่อน ข้างในมีปุ่ม 2 ปุ่ม
  /// ปุ่มที่เลือกอยู่ = พื้นขาว ตัวหนา
  Widget _buildTypeSwitch() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.progressBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTypeButton('Expense', 'expense', AppColors.expense),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildTypeButton('Income', 'income', AppColors.income),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeButton(String label, String type, Color selectedColor) {
    final selected = _type == type;

    Color background = Colors.transparent;
    Color textColor = AppColors.muted;
    if (selected) {
      background = AppColors.white;
      textColor = selectedColor;
    }

    return InkWell(
      onTap: () => _changeType(type),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
      ),
    );
  }

  /// ปุ่มหมวด 1 ปุ่มในตาราง: กล่องไอคอน + ชื่อ, ตัวที่เลือกมีขอบชมพู
  Widget _buildCategoryButton(Map<String, dynamic> c) {
    final selected = c['id'] == _categoryId;

    Color borderColor = AppColors.border;
    if (selected) {
      borderColor = AppColors.primary;
    }

    return InkWell(
      onTap: () {
        setState(() {
          _categoryId = c['id'] as int;
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            categoryIconBox(c['icon'], c['color'], 36),
            const SizedBox(height: 6),
            Text(
              '${c['name']}',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis, // ชื่อยาวเกิน = ตัดเป็น ...
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
