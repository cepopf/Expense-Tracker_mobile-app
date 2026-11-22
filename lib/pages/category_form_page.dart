import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

/// Add / edit a category (opened from CategoriesPage)
///
/// Add new:  CategoryFormPage(database: db, type: 'expense')
/// Edit:     CategoryFormPage(database: db, type: 'expense', category: row)
class CategoryFormPage extends StatefulWidget {
  final Database database;
  final String type; // 'income' | 'expense'
  final Map<String, dynamic>? category;
  const CategoryFormPage({
    super.key,
    required this.database,
    required this.type,
    this.category,
  });

  @override
  State<CategoryFormPage> createState() => _CategoryFormPageState();
}

class _CategoryFormPageState extends State<CategoryFormPage> {
  final _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.category != null) {
      _nameController.text = '${widget.category!['name']}';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name == '') {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a name')));
      return;
    }

    if (widget.category == null) {
      // New category: use the default "others" icon and a grey color
      await widget.database.insert('categories', {
        'name': name,
        'type': widget.type,
        'icon': 'others',
        'color': 0xFFF1EDF0,
      });
    } else {
      await widget.database.update(
        'categories',
        {'name': name},
        where: 'id = ?',
        whereArgs: [widget.category!['id']],
      );
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    String title = 'New category';
    if (widget.category != null) {
      title = 'Edit category';
    }

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Type: ${widget.type}'),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Category name'),
          ),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
    );
  }
}