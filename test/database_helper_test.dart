// เทสสำหรับเช็คว่าคุณเชื่อม DB ถูกหรือยัง — ทำเสร็จแต่ละ Step แล้วรันเทสของ Step นั้น
//
//   flutter test test/database_helper_test.dart --plain-name "Step 1"
//   flutter test test/database_helper_test.dart          (รันทั้งหมด)
//
// เทสนี้รันบน Mac ได้เลย ไม่ต้องเปิด emulator
// (ใช้ sqflite_common_ffi แทน sqflite จริง และใช้ DB ในหน่วยความจำ ไม่ได้สร้างไฟล์)

import 'package:bloomie/backend/db/database_helper.dart';
import 'package:bloomie/backend/models/budget.dart';
import 'package:bloomie/backend/models/category.dart';
import 'package:bloomie/backend/models/savings_goal.dart';
import 'package:bloomie/backend/models/transaction_model.dart';
import 'package:bloomie/backend/models/transaction_type.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  final helper = DatabaseHelper.instance;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    DatabaseHelper.overridePath = inMemoryDatabasePath;
  });

  // ทุกเทสเริ่มด้วย DB ว่างใหม่
  tearDown(() => helper.close());

  Future<int> foodId() async => (await helper.getCategories(type: TransactionType.expense))
      .firstWhere((c) => c.name == 'Food')
      .id!;

  Future<int> allowanceId() async => (await helper.getCategories(type: TransactionType.income))
      .firstWhere((c) => c.name == 'Allowance')
      .id!;

  TransactionModel tx(TransactionType type, double amount, int cat, String date, [String? note]) =>
      TransactionModel(type: type, amount: amount, categoryId: cat, date: DateTime.parse(date), note: note);

  group('Step 1 - เปิด DB', () {
    test('เปิด DB ได้ และได้ object เดิมทุกครั้ง', () async {
      final db1 = await helper.database;
      final db2 = await helper.database;
      expect(db1.isOpen, isTrue);
      expect(identical(db1, db2), isTrue, reason: 'ต้องเปิดแค่ครั้งเดียว (ใช้ ??=)');
    });
  });

  group('Step 2 - สร้างตาราง', () {
    test('มีครบ 4 ตาราง', () async {
      final db = await helper.database;
      final rows = await db.rawQuery("SELECT name FROM sqlite_master WHERE type = 'table'");
      final names = rows.map((r) => r['name']).toSet();
      expect(names, containsAll(['categories', 'transactions', 'budgets', 'savings_goals']));
    });

    test('เปิด foreign key แล้ว', () async {
      final db = await helper.database;
      final r = await db.rawQuery('PRAGMA foreign_keys');
      expect(r.first.values.first, 1, reason: 'ลืม onConfigure: PRAGMA foreign_keys = ON');
    });
  });

  group('Step 3 - หมวดเริ่มต้น + อ่านหมวด', () {
    test('มีหมวดเริ่มต้น 12 หมวด', () async {
      expect((await helper.getCategories()).length, 12);
    });

    test('กรองตาม type ได้', () async {
      expect((await helper.getCategories(type: TransactionType.expense)).length, 8);
      expect((await helper.getCategories(type: TransactionType.income)).length, 4);
    });

    test('เพิ่ม / แก้ หมวดได้', () async {
      final id = await helper.insertCategory(const Category(
          name: 'Pets', type: TransactionType.expense, icon: 'others', color: 0xFFFCE0EA));
      expect(id, greaterThan(0));
      await helper.updateCategory(Category(
          id: id, name: 'Pet food', type: TransactionType.expense, icon: 'others', color: 0xFFFCE0EA));
      final all = await helper.getCategories();
      expect(all.any((c) => c.name == 'Pet food'), isTrue);
    });
  });

  group('Step 4 - เพิ่มและอ่านรายการ', () {
    test('insert แล้วได้ id กลับมา', () async {
      final id = await helper.insertTransaction(
          tx(TransactionType.expense, 65, await foodId(), '2026-11-21', 'Lunch'));
      expect(id, greaterThan(0));
    });

    test('getTransactions เรียงใหม่ -> เก่า และมีชื่อหมวดจาก JOIN', () async {
      final food = await foodId();
      await helper.insertTransaction(tx(TransactionType.expense, 10, food, '2026-11-01'));
      await helper.insertTransaction(tx(TransactionType.expense, 20, food, '2026-11-20'));
      await helper.insertTransaction(tx(TransactionType.expense, 30, food, '2026-11-10'));
      final list = await helper.getTransactions();
      expect(list.map((t) => t.amount), [20, 30, 10]);
      expect(list.first.categoryName, 'Food', reason: 'ต้อง JOIN categories และตั้งชื่อ AS category_name');
    });

    test('getTransactions(limit: 2) ได้แค่ 2 รายการ', () async {
      final food = await foodId();
      for (var i = 1; i <= 5; i++) {
        await helper.insertTransaction(tx(TransactionType.expense, i.toDouble(), food, '2026-11-0$i'));
      }
      expect((await helper.getTransactions(limit: 2)).length, 2);
    });
  });

  group('Step 5 - แก้ไข / ลบ / ค้นหา', () {
    test('update แก้จำนวนเงินได้', () async {
      final id = await helper.insertTransaction(tx(TransactionType.expense, 65, await foodId(), '2026-11-21'));
      final old = (await helper.getTransactions()).first;
      await helper.updateTransaction(old.copyWith(amount: 99));
      final updated = (await helper.getTransactions()).first;
      expect(updated.id, id);
      expect(updated.amount, 99);
    });

    test('delete ลบได้', () async {
      final id = await helper.insertTransaction(tx(TransactionType.expense, 65, await foodId(), '2026-11-21'));
      await helper.deleteTransaction(id);
      expect(await helper.getTransactions(), isEmpty);
    });

    test('ลบหมวดที่มีรายการใช้อยู่ไม่ได้ (คืน false)', () async {
      final food = await foodId();
      await helper.insertTransaction(tx(TransactionType.expense, 65, food, '2026-11-21'));
      expect(await helper.deleteCategory(food), isFalse);
    });

    test('search ด้วย keyword / type / month', () async {
      final food = await foodId();
      final allowance = await allowanceId();
      await helper.insertTransaction(tx(TransactionType.expense, 65, food, '2026-11-21', 'Bubble tea'));
      await helper.insertTransaction(tx(TransactionType.expense, 40, food, '2026-10-02', 'Noodles'));
      await helper.insertTransaction(tx(TransactionType.income, 3000, allowance, '2026-11-01'));

      expect((await helper.searchTransactions(keyword: 'tea')).length, 1);
      expect((await helper.searchTransactions(keyword: 'food')).length, 2, reason: 'ค้นจากชื่อหมวดด้วย');
      expect((await helper.searchTransactions(type: TransactionType.income)).length, 1);
      expect((await helper.searchTransactions(month: '2026-11')).length, 2);
      expect((await helper.searchTransactions()).length, 3, reason: 'ไม่ใส่ filter = ได้ทั้งหมด');
    });
  });

  group('Step 6 - สรุปยอด', () {
    setUp(() async {
      final food = await foodId();
      final allowance = await allowanceId();
      await helper.insertTransaction(tx(TransactionType.income, 3000, allowance, '2026-11-01'));
      await helper.insertTransaction(tx(TransactionType.expense, 100, food, '2026-11-05'));
      await helper.insertTransaction(tx(TransactionType.expense, 50, food, '2026-11-06'));
      await helper.insertTransaction(tx(TransactionType.expense, 200, food, '2026-10-15'));
    });

    test('getMonthSummary', () async {
      final s = await helper.getMonthSummary('2026-11');
      expect(s.income, 3000);
      expect(s.expense, 150);
    });

    test('getMonthSummary เดือนที่ไม่มีข้อมูล = 0', () async {
      final s = await helper.getMonthSummary('2025-01');
      expect(s.income, 0);
      expect(s.expense, 0);
    });

    test('getTotalBalance = รายรับทั้งหมด - รายจ่ายทั้งหมด', () async {
      expect(await helper.getTotalBalance(), 3000 - 100 - 50 - 200);
    });

    test('getExpenseByCategory', () async {
      final list = await helper.getExpenseByCategory('2026-11');
      expect(list.length, 1);
      expect(list.first.name, 'Food');
      expect(list.first.total, 150);
    });

    test('getMonthlyTotals คืนครบทุกเดือนที่ขอ (เดือนว่าง = 0)', () async {
      final list = await helper.getMonthlyTotals(['2026-09', '2026-10', '2026-11']);
      expect(list.map((m) => m.month), ['2026-09', '2026-10', '2026-11']);
      expect(list[0].expense, 0);
      expect(list[1].expense, 200);
      expect(list[2].income, 3000);
    });
  });

  group('Step 7 - งบประมาณ', () {
    test('ยังไม่ตั้งงบ = null', () async {
      expect(await helper.getBudget('2026-11'), isNull);
    });

    test('ตั้งงบ แล้วตั้งซ้ำเดือนเดิม = แก้ค่า (ไม่เพิ่มแถวใหม่)', () async {
      await helper.saveBudget(const Budget(month: '2026-11', amount: 6000));
      await helper.saveBudget(const Budget(month: '2026-11', amount: 7000));
      final b = await helper.getBudget('2026-11');
      expect(b!.amount, 7000);
      final db = await helper.database;
      final count = (await db.rawQuery('SELECT COUNT(*) AS n FROM budgets')).first['n'];
      expect(count, 1);
    });
  });

  group('Step 8 - เป้าหมายการออม', () {
    test('เพิ่ม / อ่าน / เติมเงิน / ลบ', () async {
      final id = await helper.insertGoal(const SavingsGoal(name: 'Laptop', targetAmount: 25000));
      await helper.addToGoal(id, 1000);
      await helper.addToGoal(id, 500);
      var goals = await helper.getGoals();
      expect(goals.single.savedAmount, 1500);

      await helper.updateGoal(goals.single.copyWith(name: 'New laptop'));
      goals = await helper.getGoals();
      expect(goals.single.name, 'New laptop');

      await helper.deleteGoal(id);
      expect(await helper.getGoals(), isEmpty);
    });
  });
}
