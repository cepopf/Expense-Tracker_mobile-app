import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../main.dart';
import 'category_form_page.dart';

/// F2 Category management (opened from the Home page)
class CategoriesPage extends StatefulWidget {
  final Database database;
  const CategoriesPage({super.key, required this.database});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  String _type = 'expense'; // which type is shown
  List<Map<String, dynamic>> _categories = [];

  @override
  void initState() {
    super.initState();
    _refreshCategories();
  }

  Future<void> _refreshCategories() async {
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

  void _changeType(String newType) {
    setState(() {
      _type = newType;
    });
    _refreshCategories();
  }

  Future<void> _deleteCategory(int id) async {
    // A category that is still used by transactions cannot be deleted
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

  /// Open the add/edit page (category == null = add new)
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
    String expenseLabel = 'Expense';
    String incomeLabel = 'Income';
    if (_type == 'expense') {
      expenseLabel = '✓ Expense';
    } else {
      incomeLabel = '✓ Income';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(null),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => _changeType('expense'),
                  child: Text(expenseLabel),
                ),
              ),
              Expanded(
                child: TextButton(
                  onPressed: () => _changeType('income'),
                  child: Text(incomeLabel),
                ),
              ),
            ],
          ),
          Expanded(
            child: ListView(
              children: [
                for (final c in _categories)
                  ListTile(
                    leading: Icon(iconFor(c['icon'])),
                    title: Text('${c['name']}'),
                    onTap: () => _openForm(c),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => _deleteCategory(c['id'] as int),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}