// =============================================================================
//  DatabaseHelper — "ประตู" เดียวระหว่างแอปกับ SQLite   (ส่วนนี้คุณเขียนเอง)
// =============================================================================
//
//  frontend (หน้าจอ) ห้าม import sqflite เอง ให้เรียกผ่าน class นี้อย่างเดียว เช่น
//      final list = await DatabaseHelper.instance.getTransactions(limit: 5);
//
//  ทำตามคู่มือ DB_GUIDE.md ทีละ Step แล้วลบ `throw UnimplementedError()` ออก
//  พอทำเสร็จแต่ละ Step ให้รันเทสของ Step นั้น เช่น
//      flutter test test/database_helper_test.dart --plain-name "Step 1"
// =============================================================================

// ลบบรรทัด ignore นี้ได้เมื่อทำ Step 1–3 เสร็จ (ตอนนี้บาง import/ฟังก์ชันยังไม่ถูกใช้)
// ignore_for_file: unused_import, unused_element

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/budget.dart';
import '../models/category.dart';
import '../models/savings_goal.dart';
import '../models/summaries.dart';
import '../models/transaction_model.dart';
import '../models/transaction_type.dart';
import 'schema.dart';

class DatabaseHelper {
  // ---- Singleton: ทั้งแอปมี DatabaseHelper แค่ตัวเดียว (เขียนให้แล้ว) ----
  DatabaseHelper._(); // constructor แบบ private -> ข้างนอกเรียก DatabaseHelper() ไม่ได้
  static final DatabaseHelper instance = DatabaseHelper._();

  /// ใช้ตอนเทสเท่านั้น (เทสจะตั้งให้เป็น DB ในหน่วยความจำ) แอปจริงปล่อยเป็น null
  static String? overridePath;

  /// connection ที่เปิดไว้แล้ว (null = ยังไม่ได้เปิด)
  Database? _database;

  /// ปิด DB (เขียนให้แล้ว ใช้ในเทส)
  Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  // ===========================================================================
  // STEP 1 — เปิด DB
  // ===========================================================================

  /// ทุกฟังก์ชันด้านล่างจะเรียก `final db = await database;` ก่อนใช้งาน
  /// TODO(step1): ถ้า _database ยังเป็น null ให้เรียก _initDatabase() แล้วเก็บไว้ จากนั้น return
  Future<Database> get database async {
    throw UnimplementedError('Step 1: get database');
  }

  /// TODO(step1):
  ///   1. หา path ของไฟล์:  overridePath ?? join(await getDatabasesPath(), dbName)
  ///   2. return openDatabase(path, version: ..., onConfigure: ..., onCreate: ...)
  Future<Database> _initDatabase() async {
    throw UnimplementedError('Step 1: _initDatabase');
  }

  // ===========================================================================
  // STEP 2 — สร้างตาราง (+ STEP 3 ใส่หมวดเริ่มต้น)
  // ===========================================================================

  /// ถูกเรียกทุกครั้งที่เปิด DB (ก่อน onCreate)
  /// TODO(step2): เปิด foreign key ->  await db.execute('PRAGMA foreign_keys = ON');
  Future<void> _onConfigure(Database db) async {}

  /// ถูกเรียก "ครั้งเดียว" ตอนไฟล์ DB ยังไม่มี (ลงแอปครั้งแรก)
  /// TODO(step2): วนลูป allCreateStatements แล้ว db.execute() ทีละคำสั่ง
  /// TODO(step3): insert defaultCategories ลงตาราง categories
  Future<void> _onCreate(Database db, int version) async {}

  // ===========================================================================
  // STEP 3 — Categories
  // ===========================================================================

  /// type = null -> ได้ทุกหมวด, ใส่ type -> ได้เฉพาะ income หรือ expense
  Future<List<Category>> getCategories({TransactionType? type}) async {
    throw UnimplementedError('Step 3: getCategories');
  }

  /// return id ของแถวใหม่
  Future<int> insertCategory(Category c) async {
    throw UnimplementedError('Step 3: insertCategory');
  }

  /// return จำนวนแถวที่ถูกแก้
  Future<int> updateCategory(Category c) async {
    throw UnimplementedError('Step 3: updateCategory');
  }

  // ===========================================================================
  // STEP 4 — เพิ่ม / อ่าน รายการ
  // ===========================================================================

  /// return id ของแถวใหม่
  Future<int> insertTransaction(TransactionModel t) async {
    throw UnimplementedError('Step 4: insertTransaction');
  }

  /// เรียงวันที่ใหม่ -> เก่า (ถ้าวันเดียวกัน เรียง id มาก -> น้อย)
  /// ต้อง JOIN categories ให้ได้ category_name / category_icon / category_color ด้วย
  /// limit = null -> ได้ทั้งหมด
  Future<List<TransactionModel>> getTransactions({int? limit}) async {
    throw UnimplementedError('Step 4: getTransactions');
  }

  // ===========================================================================
  // STEP 5 — แก้ไข / ลบ / ค้นหา
  // ===========================================================================

  Future<int> updateTransaction(TransactionModel t) async {
    throw UnimplementedError('Step 5: updateTransaction');
  }

  Future<int> deleteTransaction(int id) async {
    throw UnimplementedError('Step 5: deleteTransaction');
  }

  /// ลบหมวด: ถ้ามีรายการที่ใช้หมวดนี้อยู่ ห้ามลบ -> return false
  Future<bool> deleteCategory(int id) async {
    throw UnimplementedError('Step 5: deleteCategory');
  }

  /// ทุก filter ไม่บังคับ ใส่อันไหนมาก็กรองอันนั้น (ไม่ใส่เลย = ได้ทั้งหมด)
  ///   keyword    -> ค้นใน note หรือ ชื่อหมวด
  ///   month      -> 'yyyy-MM'
  Future<List<TransactionModel>> searchTransactions({
    String? keyword,
    TransactionType? type,
    int? categoryId,
    String? month,
  }) async {
    throw UnimplementedError('Step 5: searchTransactions');
  }

  // ===========================================================================
  // STEP 6 — สรุปยอด (Dashboard / Stats)
  // ===========================================================================

  /// รายรับ / รายจ่าย รวมของเดือน (month = 'yyyy-MM')
  Future<MonthSummary> getMonthSummary(String month) async {
    throw UnimplementedError('Step 6: getMonthSummary');
  }

  /// ยอดคงเหลือ = รายรับทั้งหมด - รายจ่ายทั้งหมด (ทุกเดือน)
  Future<double> getTotalBalance() async {
    throw UnimplementedError('Step 6: getTotalBalance');
  }

  /// รายจ่ายของเดือนแยกตามหมวด เรียงมาก -> น้อย (ทำ PieChart)
  Future<List<CategoryTotal>> getExpenseByCategory(String month) async {
    throw UnimplementedError('Step 6: getExpenseByCategory');
  }

  /// ยอดรายรับ/รายจ่ายของแต่ละเดือนใน [months] (ทำ BarChart)
  /// ต้องคืนครบทุกเดือนตามลำดับที่ขอ เดือนไหนไม่มีข้อมูลให้เป็น 0
  Future<List<MonthTotal>> getMonthlyTotals(List<String> months) async {
    throw UnimplementedError('Step 6: getMonthlyTotals');
  }

  // ===========================================================================
  // STEP 7 — Budget
  // ===========================================================================

  /// ยังไม่ได้ตั้งงบเดือนนั้น -> null
  Future<Budget?> getBudget(String month) async {
    throw UnimplementedError('Step 7: getBudget');
  }

  /// ตั้งงบ: ถ้าเดือนนั้นมีอยู่แล้วให้ "แทนที่" (ไม่เพิ่มแถวใหม่)
  Future<void> saveBudget(Budget b) async {
    throw UnimplementedError('Step 7: saveBudget');
  }

  // ===========================================================================
  // STEP 8 — Savings Goals
  // ===========================================================================

  Future<List<SavingsGoal>> getGoals() async {
    throw UnimplementedError('Step 8: getGoals');
  }

  Future<int> insertGoal(SavingsGoal g) async {
    throw UnimplementedError('Step 8: insertGoal');
  }

  Future<int> updateGoal(SavingsGoal g) async {
    throw UnimplementedError('Step 8: updateGoal');
  }

  Future<int> deleteGoal(int id) async {
    throw UnimplementedError('Step 8: deleteGoal');
  }

  /// เติมเงินเข้าเป้าหมาย: saved_amount = saved_amount + amount
  Future<void> addToGoal(int id, double amount) async {
    throw UnimplementedError('Step 8: addToGoal');
  }
}
