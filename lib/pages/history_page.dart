// ลบบรรทัดนี้ได้หลังเขียน TODO เสร็จ (ตอนนี้ตัวแปรยังไม่ถูก setState เลยมี warning)
// ignore_for_file: prefer_final_fields, unused_field

import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import 'transaction_form_page.dart';

import '../main.dart';

/// F4 Transaction history (ค้นหา + กรอง) — mockup: artboard "3 · Transaction History"
class HistoryPage extends StatefulWidget {
  final Database database;
  const HistoryPage({super.key, required this.database});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final _searchController = TextEditingController();
  String? _filterType; // null = ทั้งหมด, 'income', 'expense'
  String? _filterMonth = monthKey(DateTime.now()); // null = ทุกเดือน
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
    // TODO (Step 4–5):
    // - JOIN categories ให้ได้ category_name / category_icon / category_color
    // - กรองด้วย keyword (_searchController.text ค้นใน note หรือชื่อหมวด), _filterType, _filterMonth
    //   (filter ไหนเป็น null/ว่าง = ไม่กรอง)
    // - เรียงวันที่ใหม่ -> เก่า
    // แล้ว setState(() => _transactions = rows)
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
    if (keyword.isNotEmpty) {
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
    // TODO (Step 5): ลบตาม id แล้วเรียก _refreshTransactions()
    await widget.database.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
    _refreshTransactions();
  }

  // TODO (UI): ทำหน้าตาตาม mockup (ช่องค้นหา, chip กรอง, จัดกลุ่มตามวัน, ปัดซ้ายเพื่อลบด้วย Dismissible)
  // แตะรายการ -> เปิด TransactionFormPage(database: widget.database, transaction: row) แล้ว refresh
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(labelText: 'Search'),
            onChanged: (_) => _refreshTransactions(),
          ),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: _filterType == null,
                onSelected: (_) {
                  setState(() {
                    _filterType = null;
                  });
                  _refreshTransactions();
                },
              ),
              ChoiceChip(
                label: const Text('Expense'),
                selected: _filterType == 'expense',
                onSelected: (_) {
                  setState(() {
                    _filterType = 'expense';
                  });
                  _refreshTransactions();
                },
              ),
              ChoiceChip(
                label: const Text('Income'),
                selected: _filterType == 'income',
                onSelected: (_) {
                  setState(() {
                    _filterType = 'income';
                  });
                  _refreshTransactions();
                },
              ),
              FilterChip(
                label: const Text('This month only'),
                selected: _filterMonth != null,
                onSelected: (on) {
                  setState(() {
                    if (on) {
                      _filterMonth = monthKey(DateTime.now());
                    } else {
                      _filterMonth = null;
                    }
                  });
                  _refreshTransactions();
                },
              ),
            ],
          ),
          Expanded(
            child: ListView(
              children: [
                for (final t in _transactions)
                  ListTile(
                    title: Text('${t['note'] ?? t['category_name']}'),
                    subtitle: Text('$t'),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TransactionFormPage(
                            database: widget.database,
                            transaction: t,
                          ),
                        ),
                      );
                      _refreshTransactions();
                    },
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _deleteTransaction(t['id'] as int),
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
