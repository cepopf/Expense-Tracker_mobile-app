import 'package:flutter/material.dart';

import '../../backend/db/database_helper.dart';
import '../../backend/models/category.dart';
import '../../backend/models/summaries.dart';
import '../../backend/models/transaction_model.dart';
import '../../backend/models/transaction_type.dart';
import '../../core/category_style.dart';
import '../../core/format.dart';
import '../../core/theme.dart';

/// หน้าทดสอบชั่วคราว: เอาไว้ดูว่าการเชื่อม DB ใช้งานได้จริงบน emulator
/// (ตัวอย่างการเรียก backend จาก frontend ด้วย — สังเกตว่าไฟล์นี้ไม่ได้ import sqflite เลย)
///
/// ลบหน้านี้ทิ้งได้เมื่อทำหน้าจอจริงแล้ว
class DbTestScreen extends StatefulWidget {
  const DbTestScreen({super.key});

  @override
  State<DbTestScreen> createState() => _DbTestScreenState();
}

class _DbTestScreenState extends State<DbTestScreen> {
  final _db = DatabaseHelper.instance;

  List<Category> _categories = [];
  List<TransactionModel> _recent = [];
  MonthSummary? _summary;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// แพทเทิร์นหลักของทุกหน้าจอ: ดึงข้อมูลจาก DB -> setState -> หน้าจอวาดใหม่
  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final categories = await _db.getCategories();
      final recent = await _db.getTransactions(limit: 5);
      final summary = await _db.getMonthSummary(monthKey(DateTime.now()));
      setState(() {
        _categories = categories;
        _recent = recent;
        _summary = summary;
        _error = null;
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _addSample() async {
    try {
      final food = _categories.firstWhere((c) => c.type == TransactionType.expense);
      await _db.insertTransaction(TransactionModel(
        type: TransactionType.expense,
        amount: 65,
        categoryId: food.id!,
        note: 'Test lunch',
        date: DateTime.now(),
      ));
      await _load(); // เพิ่มเสร็จ -> โหลดใหม่
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('DB test')),
      floatingActionButton: FloatingActionButton(
        onPressed: _categories.isEmpty ? null : _addSample,
        tooltip: 'Add sample expense',
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (_error != null)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1C2),
                        borderRadius: BorderRadius.circular(AppRadius.tile),
                      ),
                      child: Text('ยังไม่เสร็จ / error:\n$_error'),
                    ),
                  if (_summary != null) ...[
                    Text('This month', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text('Income ${formatMoney(_summary!.income)}',
                        style: const TextStyle(color: AppColors.income)),
                    Text('Expense ${formatMoney(_summary!.expense)}',
                        style: const TextStyle(color: AppColors.expense)),
                    const SizedBox(height: 20),
                  ],
                  Text('Recent (${_recent.length})',
                      style: Theme.of(context).textTheme.titleMedium),
                  for (final t in _recent)
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: backgroundFor(t.categoryColor),
                        foregroundColor: foregroundFor(t.categoryColor),
                        child: Icon(iconFor(t.categoryIcon), size: 20),
                      ),
                      title: Text(t.note ?? t.categoryName ?? '-'),
                      subtitle: Text('${t.categoryName} · ${formatDate(t.date)}'),
                      trailing: Text(formatMoney(t.amount)),
                    ),
                  const SizedBox(height: 20),
                  Text('Categories (${_categories.length})',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final c in _categories)
                        Chip(
                          avatar: Icon(iconFor(c.icon), size: 18, color: foregroundFor(c.color)),
                          label: Text(c.name),
                          backgroundColor: backgroundFor(c.color),
                        ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
