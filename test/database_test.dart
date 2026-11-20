// เทสเช็คว่า openBloomieDatabase() ใน main.dart ทำถูกหรือยัง (Step 1–3)
//
//   flutter test --plain-name "Step 1"
//   flutter test                          (รันทั้งหมด)
//
// รันบน Mac ได้เลย ไม่ต้องเปิด Chrome/emulator (ใช้ sqflite_common_ffi + DB ในหน่วยความจำ)
// ส่วน Step 4–8 อยู่ในหน้า pages/ ให้ทดสอบโดยรันแอปจริง: flutter run -d chrome

import 'package:bloomie/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    db = await openBloomieDatabase(path: inMemoryDatabasePath);
  });

  tearDown(() => db.close());

  group('Step 1 - เปิด DB', () {
    test('เปิดได้ และ version = dbVersion', () async {
      expect(db.isOpen, isTrue);
      expect(await db.getVersion(), dbVersion);
    });
  });

  group('Step 2 - สร้างตาราง', () {
    test('มีครบ 4 ตาราง', () async {
      final rows = await db.rawQuery("SELECT name FROM sqlite_master WHERE type = 'table'");
      final names = rows.map((r) => r['name']).toSet();
      expect(names, containsAll(['categories', 'transactions', 'budgets', 'savings_goals']));
    });

    test('เปิด foreign key แล้ว', () async {
      final r = await db.rawQuery('PRAGMA foreign_keys');
      expect(r.first.values.first, 1, reason: 'ลืม onConfigure: PRAGMA foreign_keys = ON');
    });
  });

  group('Step 3 - หมวดเริ่มต้น', () {
    test('มี 12 หมวด (expense 8, income 4)', () async {
      expect((await db.query('categories')).length, 12);
      expect((await db.query('categories', where: 'type = ?', whereArgs: ['expense'])).length, 8);
      expect((await db.query('categories', where: 'type = ?', whereArgs: ['income'])).length, 4);
    });
  });
}
