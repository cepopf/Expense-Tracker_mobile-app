import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../main.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_form_page.dart';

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
    // JOIN หมวด ให้ได้ชื่อ/ไอคอน/สี
    // "WHERE 1 = 1" = ให้ทุกเงื่อนไขต่อด้วย " AND ..." ได้เลย (ADR 0012)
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

  /// เปิดหน้าแก้ไข แล้วกลับมาโหลดใหม่
  Future<void> _openForm(Map<String, dynamic> transaction) async {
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

  void _toggleMonth() {
    setState(() {
      if (_filterMonth == null) {
        _filterMonth = monthKey(DateTime.now());
      } else {
        _filterMonth = null;
      }
    });
    _refreshTransactions();
  }

  @override
  Widget build(BuildContext context) {
    // ทำ list ที่มี "หัววันที่" คั่นระหว่างรายการ (จัดกลุ่มตามวัน)
    // รายการเรียงวันที่ใหม่ -> เก่าอยู่แล้ว เลยแค่เช็คว่าวันเปลี่ยนหรือยัง
    List<Widget> rows = [];
    String lastDate = '';
    for (final t in _transactions) {
      final date = t['date'] as String;
      if (date != lastDate) {
        rows.add(
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 6, left: 4),
            child: Text(
              formatDate(date),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.muted,
              ),
            ),
          ),
        );
        lastDate = date;
      }
      rows.add(
        TransactionTile(
          transaction: t,
          onTap: () => _openForm(t),
          onDelete: () => _deleteTransaction(t['id'] as int),
        ),
      );
    }

    // หน้านี้เปิดได้ 2 ทาง: เป็นแท็บในเมนูล่าง หรือกด "See all" จากหน้า Home
    // ถ้าเปิดจาก See all (มีหน้าก่อนหน้าให้ย้อนกลับ) -> ใส่ AppBar ให้มีปุ่ม ←
    AppBar? appBar;
    if (Navigator.canPop(context)) {
      appBar = AppBar();
    }

    return Scaffold(
      appBar: appBar,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'History',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 14),

            // ช่องค้นหา
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search note or category',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => _refreshTransactions(),
            ),
            const SizedBox(height: 12),

            // ปุ่มกรอง (แบบเม็ดยา): ตัวที่เลือก = พื้นเข้ม ตัวหนังสือขาว
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildFilterButton('All', _filterType == null, () {
                  _setType(null);
                }),
                _buildFilterButton('Expense', _filterType == 'expense', () {
                  _setType('expense');
                }),
                _buildFilterButton('Income', _filterType == 'income', () {
                  _setType('income');
                }),
                _buildFilterButton(
                  'This month only',
                  _filterMonth != null,
                  _toggleMonth,
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (_transactions.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(
                  child: Text(
                    'No transactions',
                    style: TextStyle(color: AppColors.muted),
                  ),
                ),
              ),
            ...rows, // ... = เอาทุกตัวใน list rows มาใส่ตรงนี้
          ],
        ),
      ),
    );
  }

  /// ปุ่มกรอง 1 ปุ่ม: [selected] = เลือกอยู่ไหม, [onPressed] = กดแล้วทำอะไร
  Widget _buildFilterButton(
    String label,
    bool selected,
    VoidCallback onPressed,
  ) {
    Color background = AppColors.white;
    Color textColor = AppColors.text;
    if (selected) {
      background = AppColors.text;
      textColor = Colors.white;
    }

    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
