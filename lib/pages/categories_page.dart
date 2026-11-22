import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../main.dart';
import 'category_form_page.dart';

/// F2 Category management — mockup: artboard "7 · Categories"
class CategoriesPage extends StatefulWidget {
  final Database database;
  const CategoriesPage({super.key, required this.database});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  String _type = 'expense'; // แท็บที่เลือกอยู่
  List<Map<String, dynamic>> _categories = [];

  @override
  void initState() {
    super.initState();
    _refreshCategories();
  }

  Future<void> _refreshCategories() async {
    // อ่านหมวด + นับว่าแต่ละหมวดมีกี่รายการ (item_count)
    // LEFT JOIN = เอาหมวดมาทุกหมวด ถึงจะยังไม่มีรายการเลยก็ตาม (นับได้ 0)
    final data = await widget.database.rawQuery(
      '''
      SELECT categories.*, COUNT(transactions.id) AS item_count
      FROM categories
      LEFT JOIN transactions ON transactions.category_id = categories.id
      WHERE categories.type = ?
      GROUP BY categories.id
      ORDER BY categories.id
    ''',
      [_type],
    );
    setState(() {
      _categories = data;
    });
  }

  void _changeType(String newType) {
    setState(() {
      _type = newType;
    });
    _refreshCategories();
  }

  Future<void> _deleteCategory(int id) async {
    // หมวดที่ยังมีรายการใช้อยู่ ห้ามลบ (ADR 0010)
    final result = await widget.database.rawQuery(
      'SELECT COUNT(*) AS n FROM transactions WHERE category_id = ?',
      [id],
    );
    final count = result.first['n'] as int;

    if (count > 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Cannot delete: $count transaction(s) use this category'),
        ),
      );
      return;
    }

    await widget.database.delete(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
    _refreshCategories();
  }

  /// เปิดหน้าเพิ่ม/แก้หมวด (category == null = เพิ่มใหม่)
  Future<void> _openForm(Map<String, dynamic>? category) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CategoryFormPage(
          database: widget.database,
          type: _type,
          category: category,
        ),
      ),
    );
    _refreshCategories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        actions: [
          // ปุ่ม + วงกลมชมพู มุมขวาบน
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              style: IconButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.add),
              onPressed: () => _openForm(null),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ปุ่มสลับ Expense / Income
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.progressBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(child: _buildTypeButton('Expense', 'expense')),
                const SizedBox(width: 4),
                Expanded(child: _buildTypeButton('Income', 'income')),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // รายการหมวดในการ์ดขาว
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: whiteCard(),
            child: Column(
              children: [
                for (final c in _categories) _buildCategoryRow(c),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Categories in use cannot be deleted — move their items to "Others" first',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }

  /// ปุ่ม Expense / Income: ตัวที่เลือก = พื้นขาว ตัวหนา
  Widget _buildTypeButton(String label, String type) {
    final selected = _type == type;

    Color background = Colors.transparent;
    Color textColor = AppColors.muted;
    if (selected) {
      background = AppColors.white;
      textColor = AppColors.text;
    }

    return InkWell(
      onTap: () => _changeType(type),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
        ),
      ),
    );
  }

  /// แถวหมวด 1 แถว: กล่องไอคอน + ชื่อ + จำนวนรายการ + ปุ่มแก้ + ปุ่มลบ
  Widget _buildCategoryRow(Map<String, dynamic> c) {
    final count = c['item_count'] as int;
    String countText = '$count items';
    if (count == 1) {
      countText = '1 item';
    }

    return SizedBox(
      height: 60,
      child: Row(
        children: [
          categoryIconBox(c['icon'], c['color'], 36),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${c['name']}',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
          Text(
            countText,
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.muted),
            onPressed: () => _openForm(c),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.muted),
            onPressed: () => _deleteCategory(c['id'] as int),
          ),
        ],
      ),
    );
  }
}
