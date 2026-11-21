// ลบบรรทัดนี้ได้หลังเขียน TODO เสร็จ (ตอนนี้ตัวแปรยังไม่ถูก setState เลยมี warning)
// ignore_for_file: prefer_final_fields, unused_field

import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../main.dart';

/// F2 Category management — mockup: artboard "7 · Categories"
class CategoriesPage extends StatefulWidget {
  final Database database;
  const CategoriesPage({super.key, required this.database});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  final _nameController = TextEditingController();
  String _type = 'expense'; // แท็บที่เลือกอยู่
  List<Map<String, dynamic>> _categories = [];

  @override
  void initState() {
    super.initState();
    _refreshCategories();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _refreshCategories() async {
    // TODO (Step 3): อ่านหมวดของ _type แล้ว setState
    final data = await widget.database.query(
      'categories',
      where: 'type = ?',
      whereArgs: [_type],
    );
    setState(() {
      _categories = data;
    });
  }

  Future<void> _insertCategory() async {
    // TODO (Step 3): insert name (จาก _nameController), type (_type), icon ('others'), color (เลือกจาก categoryForeground.keys)
    // แล้ว refresh
    await widget.database.insert('categories', {
      'name': _nameController.text,
      'type': _type,
      'icon': 'others',
      'color': 0xFFF1EDF0,
    });
    _nameController.clear();
    _refreshCategories();
  }

  Future<void> _updateCategory(int id, String newName) async {
    // TODO (Step 3): แก้ชื่อหมวดตาม id แล้ว refresh
    await widget.database.update(
      'categories',
      {'name': newName},
      where: 'id = ?',
      whereArgs: [id],
    );
    _refreshCategories();
  }

  Future<void> _deleteCategory(int id) async {
    // TODO (Step 5): ถ้ายังมีรายการที่ใช้หมวดนี้อยู่ -> ห้ามลบ (แสดง SnackBar บอกผู้ใช้)
    // ถ้าไม่มี -> ลบ แล้ว refresh
    final result = await widget.database.rawQuery(
      'SELECT COUNT(*) AS n FROM transactions WHERE category_id = ?',
      [id],
    );
    final count = result.first['n'] as int;

    if (count > 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot be deleted; there are items using this category.')),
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

  // TODO (UI): ทำหน้าตาตาม mockup — แท็บ Expense/Income, list หมวดพร้อมไอคอน (iconFor) และสี (foregroundFor)
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Categories · $_type')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'New category name'),
          ),
          FilledButton(onPressed: _insertCategory, child: const Text('Add')),
          const Divider(),
          for (final c in _categories)
            ListTile(
              leading: Icon(
                iconFor(c['icon']),
                color: foregroundFor(c['color']),
              ),
              title: Text('${c['name']}'),
              onLongPress: () =>
                  _updateCategory(c['id'] as int, '${c['name']} (edited)'),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _deleteCategory(c['id'] as int),
              ),
            ),
        ],
      ),
    );
  }
}
