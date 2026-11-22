import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../main.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_form_page.dart';

/// F4 Transaction history (search + filter)
class HistoryPage extends StatefulWidget {
  final Database database;
  const HistoryPage({super.key, required this.database});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final _searchController = TextEditingController();
  String? _filterType; // null = all, 'income', 'expense'
  String? _filterMonth = monthKey(DateTime.now()); // null = all months
  List<Map<String, dynamic>> _transactions = [];

  @override
  void initState() {
    super.initState();
    _refreshTransactions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshTransactions() async {
    // JOIN categories to get the category name / icon / color.
    // "WHERE 1 = 1" lets us add every filter with " AND ..."
    String sql = '''
    SELECT transactions.*,
           categories.name AS category_name,
           categories.icon AS category_icon,
           categories.color AS category_color
    FROM transactions
    JOIN categories ON categories.id = transactions.category_id
    WHERE 1 = 1
  ''';
    List<Object?> args = [];

    final keyword = _searchController.text;
    if (keyword != '') {
      sql += ' AND (transactions.note LIKE ? OR categories.name LIKE ?)';
      args.add('%$keyword%');
      args.add('%$keyword%');
    }

    if (_filterType != null) {
      sql += ' AND transactions.type = ?';
      args.add(_filterType);
    }

    if (_filterMonth != null) {
      sql += ' AND transactions.date LIKE ?';
      args.add('$_filterMonth%');
    }

    sql += ' ORDER BY transactions.date DESC, transactions.id DESC';

    final data = await widget.database.rawQuery(sql, args);
    setState(() {
      _transactions = data;
    });
  }

  Future<void> _deleteTransaction(int id) async {
    await widget.database.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Deleted')));
    _refreshTransactions();
  }

  /// Open the add/edit page, then reload when we come back
  Future<void> _openForm(Map<String, dynamic>? transaction) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TransactionFormPage(
          database: widget.database,
          transaction: transaction,
        ),
      ),
    );
    _refreshTransactions();
  }

  void _setType(String? type) {
    setState(() {
      _filterType = type;
    });
    _refreshTransactions();
  }

  /// Button label with a check mark when that filter is selected
  String _label(String text, String? type) {
    if (_filterType == type) {
      return '✓ $text';
    }
    return text;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(null),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Search note or category',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => _refreshTransactions(),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => _setType(null),
                  child: Text(_label('All', null)),
                ),
              ),
              Expanded(
                child: TextButton(
                  onPressed: () => _setType('expense'),
                  child: Text(_label('Expense', 'expense')),
                ),
              ),
              Expanded(
                child: TextButton(
                  onPressed: () => _setType('income'),
                  child: Text(_label('Income', 'income')),
                ),
              ),
            ],
          ),
          Row(
            children: [
              Checkbox(
                value: _filterMonth != null,
                onChanged: (value) {
                  setState(() {
                    if (value == true) {
                      _filterMonth = monthKey(DateTime.now());
                    } else {
                      _filterMonth = null;
                    }
                  });
                  _refreshTransactions();
                },
              ),
              const Text('This month only'),
            ],
          ),
          Expanded(
            child: _transactions.isEmpty
                ? const Center(child: Text('No transactions'))
                : ListView(
                    children: [
                      for (final t in _transactions)
                        TransactionTile(
                          transaction: t,
                          onTap: () => _openForm(t),
                          onDelete: () => _deleteTransaction(t['id'] as int),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}