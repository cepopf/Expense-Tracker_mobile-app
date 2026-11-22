import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../main.dart';
import '../notifications.dart';

/// F1 Add / Edit transaction
///
/// Add new:  TransactionFormPage(database: db)
/// Edit:     TransactionFormPage(database: db, transaction: row)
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
      // Edit mode: fill the form with the old values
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

  /// Read only the categories of the selected type (income or expense)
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

  /// Switch Expense <-> Income, then load that type's categories
  void _changeType(String newType) {
    setState(() {
      _type = newType;
      _categoryId = null; // the old category belongs to the other type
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
    // 1. Validate (wrong input -> show a SnackBar and stop)
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      _showMessage('Please enter an amount greater than 0');
      return;
    }
    if (_categoryId == null) {
      _showMessage('Please choose a category');
      return;
    }

    // 2. Data to save (keys = column names)
    final data = {
      'type': _type,
      'amount': amount,
      'category_id': _categoryId,
      'note': _noteController.text,
      'date': dateKey(_date),
    };

    // 3. Edit -> update the old row, Add -> insert a new row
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

    // 4. Spending changed -> check the budget (notify at 80% / 100%)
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

    // Show a check mark on the selected type
    String expenseLabel = 'Expense';
    String incomeLabel = 'Income';
    if (_type == 'expense') {
      expenseLabel = '✓ Expense';
    } else {
      incomeLabel = '✓ Income';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (_isEdit)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteTransaction,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Expense / Income
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _changeType('expense'),
                  child: Text(expenseLabel),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _changeType('income'),
                  child: Text(incomeLabel),
                ),
              ),
            ],
          ),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Amount (฿)'),
          ),
          TextField(
            controller: _noteController,
            decoration: const InputDecoration(labelText: 'Note (optional)'),
          ),
          ListTile(
            leading: const Icon(Icons.calendar_month),
            title: Text('Date: ${formatDate(dateKey(_date))}'),
            trailing: const Icon(Icons.edit),
            onTap: _pickDate,
          ),
          const SizedBox(height: 8),
          const Text(
            'Category',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          for (final c in _categories)
            ListTile(
              leading: Icon(iconFor(c['icon'])),
              title: Text('${c['name']}'),
              selected: c['id'] == _categoryId,
              trailing: c['id'] == _categoryId
                  ? const Icon(Icons.check)
                  : null,
              onTap: () {
                setState(() {
                  _categoryId = c['id'] as int;
                });
              },
            ),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: _saveTransaction, child: const Text('Save')),
        ],
      ),
    );
  }
}