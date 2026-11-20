# คู่มือเชื่อม SQLite ด้วยตัวเอง (Bloomie)

ไฟล์ที่คุณต้องแก้มีไฟล์เดียว: **`lib/backend/db/database_helper.dart`**
ทุกอย่างอื่น (model, schema, theme, format) เตรียมไว้ให้แล้ว

---

## 0. ภาพรวม: แยก backend / frontend

```
lib/
├── main.dart                      จุดเริ่มแอป
├── core/                          ของที่ใช้ร่วมกันทั้งสองฝั่ง
│   ├── theme.dart                 สี, ฟอนต์, ThemeData
│   ├── format.dart                format เงิน/วันที่ + dateKey()/monthKey() สำหรับเก็บลง DB
│   └── category_style.dart        key ไอคอน -> IconData, สีหมวด
├── backend/                       ฝั่ง "ข้อมูล" — ไม่มี widget เลย
│   ├── models/                    class ที่ตรงกับตาราง (มี toMap / fromMap)
│   └── db/
│       ├── schema.dart            SQL สร้างตาราง + หมวดเริ่มต้น
│       └── database_helper.dart   ★ ตัวเชื่อม DB (คุณเขียน)
└── frontend/                      ฝั่ง "หน้าจอ" — ไม่ import sqflite เด็ดขาด
    ├── screens/
    └── widgets/
```

**กฎข้อเดียว:** frontend คุยกับ DB ผ่าน `DatabaseHelper.instance` เท่านั้น

```
หน้าจอ (frontend)  ──เรียก──▶  DatabaseHelper (backend)  ──SQL──▶  SQLite (ไฟล์ bloomie.db ในเครื่อง)
                   ◀──ได้ model กลับ──                     ◀──ได้ Map กลับ──
```

ให้นึกว่า `DatabaseHelper` คือ "API" ของ backend
ในคาบเรียนที่ backend เป็น server ฝั่ง frontend เรียกผ่าน HTTP แต่งานนี้เป็น Scope 1 (local DB)
backend จึงอยู่ในแอปเดียวกัน หลักการยังเหมือนเดิม: **หน้าจอไม่รู้ว่าข้างหลังเป็น SQL**
ถ้าวันหนึ่งเปลี่ยนไปใช้ server จริง ก็แก้แค่ฝั่ง backend หน้าจอไม่ต้องแก้

> **เรื่อง `.env`:** ไฟล์ `.env` ใช้เก็บค่าที่ต่างกันตาม environment หรือเป็นความลับ เช่น URL ของ server, รหัส DB, API key
> แอปนี้ไม่มี server และไม่มีความลับ **จึงไม่ต้องมี `.env`**
> ค่า config ทั้งหมด (ชื่อไฟล์ DB, version) อยู่ใน `schema.dart`

### model ทำหน้าที่อะไร

SQLite รับ/คืนข้อมูลเป็น `Map<String, Object?>` (key = ชื่อคอลัมน์) ส่วนหน้าจออยากได้ object
model จึงมี 2 ฟังก์ชันไว้แปลงไปมา:

```dart
final map = transaction.toMap();              // object -> Map   (ก่อน insert/update)
final t   = TransactionModel.fromMap(row);    // Map -> object   (หลัง query)
```

---

## วิธีเช็คงานตัวเอง

ทำเสร็จแต่ละ Step ให้รันเทสของ Step นั้น (รันบน Mac ได้เลย ไม่ต้องเปิด emulator):

```bash
flutter test test/database_helper_test.dart --plain-name "Step 1"
```

เขียว = ผ่าน, แดง = อ่านข้อความ error/`reason` แล้วแก้
พอผ่านครบทุก Step ให้ลองรันแอปจริงบน emulator (`flutter run`) จะเปิดมาที่หน้า **DB test**
กดปุ่ม + แล้วต้องเห็นรายการเพิ่มขึ้น ปิดแอปแล้วเปิดใหม่ รายการต้องยังอยู่

---

## Step 1 — เปิด DB

### แนวคิด
- `openDatabase(path, ...)` เปิดไฟล์ DB ถ้ายังไม่มีไฟล์ จะสร้างให้แล้วเรียก `onCreate`
- `getDatabasesPath()` คืนโฟลเดอร์ที่ Android/iOS อนุญาตให้เก็บ DB
- `join()` (จาก package `path`) ต่อ path ให้ถูกตาม OS
- การเปิด DB ใช้เวลา จึงควรเปิด **ครั้งเดียว** แล้วเก็บไว้ใน `_database` ใช้ซ้ำ (lazy initialization)

### ตัวอย่าง syntax `??=`
```dart
_x ??= await createX();   // ถ้า _x เป็น null ค่อยสร้าง ถ้าไม่ null ก็ใช้ของเดิม
```

### สิ่งที่ต้องเขียน
1. `get database` ใช้ `??=` กับ `_initDatabase()` แล้ว return `_database!`
2. `_initDatabase()`:
   ```dart
   final path = overridePath ?? join(await getDatabasesPath(), dbName);
   return openDatabase(
     path,
     version: /* ค่าจาก schema.dart */,
     onConfigure: /* ฟังก์ชันไหน? */,
     onCreate: /* ฟังก์ชันไหน? */,
   );
   ```
   (ส่งชื่อฟังก์ชันไปเลย ไม่ต้องใส่วงเล็บ เช่น `onCreate: _onCreate`)

✅ `--plain-name "Step 1"`

---

## Step 2 — สร้างตาราง

### แนวคิด
- `onCreate` ทำงาน **ครั้งเดียวตลอดชีวิตแอป** ตอนไฟล์ DB ยังไม่มี
- `db.execute(sql)` ใช้รัน SQL ที่ไม่ต้องการผลลัพธ์ เช่น CREATE TABLE
- SQLite **ปิด foreign key ไว้เป็นค่าเริ่มต้น** ต้องเปิดเองทุกครั้งที่เปิด DB → เปิดใน `onConfigure`

### สิ่งที่ต้องเขียน
- `_onConfigure`: execute `'PRAGMA foreign_keys = ON'`
- `_onCreate`: วนลูป `allCreateStatements` (อยู่ใน `schema.dart`) แล้ว `await db.execute(sql)` ทีละอัน

> ⚠️ **กับดักที่เจอบ่อยที่สุด:** ถ้าเคยรันแอปบน emulator ไปแล้วแล้วค่อยมาแก้ `onCreate`
> มันจะ **ไม่ทำงานซ้ำ** เพราะไฟล์ DB มีอยู่แล้ว
> วิธีแก้: ลบแอปออกจาก emulator (กดค้างที่ไอคอน → Uninstall) แล้ว `flutter run` ใหม่
> (เทสไม่เจอปัญหานี้ เพราะใช้ DB ในหน่วยความจำที่สร้างใหม่ทุกครั้ง)

✅ `--plain-name "Step 2"`

---

## Step 3 — ใส่หมวดเริ่มต้น + CRUD ของ Categories

### 3.1 insert หลายแถวรวดเดียวด้วย batch
```dart
final batch = db.batch();
for (final row in someList) {
  batch.insert('table_name', row);
}
await batch.commit(noResult: true);
```
เอาไปใส่ท้าย `_onCreate` โดยใช้ `defaultCategories` กับ `Tables.categories`

### 3.2 อ่านข้อมูลด้วย `db.query`
```dart
final rows = await db.query(
  'table_name',
  where: 'column = ?',        // ? คือช่องว่างให้ใส่ค่า
  whereArgs: [value],         // ค่าที่จะไปแทน ? ตามลำดับ
  orderBy: 'id',
);
// rows คือ List<Map<String, Object?>>
return rows.map(SomeModel.fromMap).toList();
```

> 🔒 **ทำไมต้องใช้ `?` แทนการต่อ string?**
> `where: "name = '$keyword'"` ← อันตราย ถ้าผู้ใช้พิมพ์ `'` แอปจะพัง (SQL injection)
> `where: 'name = ?', whereArgs: [keyword]` ← sqflite จัดการให้ปลอดภัย

`getCategories({type})`: ถ้า `type == null` ให้ส่ง `where: null` (ได้ทุกแถว)
ถ้ามี type ให้กรองด้วย `type.name` (เพราะใน DB เก็บเป็นข้อความ `'income'`/`'expense'`)

### 3.3 insert / update
```dart
final newId = await db.insert('table_name', model.toMap());     // คืน id ใหม่

final changed = await db.update(
  'table_name',
  model.toMap(),
  where: 'id = ?',
  whereArgs: [model.id],
);                                                              // คืนจำนวนแถวที่แก้
```
> ⚠️ `update` ถ้าลืมใส่ `where` จะแก้ **ทุกแถว** ในตาราง

✅ `--plain-name "Step 3"`

---

## Step 4 — เพิ่มและอ่านรายการ (JOIN)

### แนวคิด
ตาราง `transactions` เก็บแค่ `category_id` (ตัวเลข) แต่หน้าจออยากโชว์ **ชื่อหมวด ไอคอน สี**
→ ต้อง JOIN กับ `categories` ซึ่ง `db.query` ทำไม่ได้ ต้องใช้ `db.rawQuery` (เขียน SQL เอง)

```dart
final rows = await db.rawQuery('SELECT ... FROM ... WHERE x = ?', [value]);
```

### SQL ที่ต้องเขียน (เติมเอง)
```sql
SELECT t.*,
       c.name  AS category_name,
       c.icon  AS category_icon,
       c.color AS category_color
FROM transactions t
JOIN categories c ON c.id = t.category_id
ORDER BY ________                 -- วันที่ใหม่ -> เก่า, แล้ว id มาก -> น้อย
```
- `AS category_name` สำคัญมาก เพราะ `TransactionModel.fromMap` อ่าน key ชื่อนี้
- `limit`: ถ้าไม่ใช่ null ให้ต่อ `' LIMIT ?'` ท้าย SQL และใส่ `limit` ใน argument list

`insertTransaction` ใช้ `db.insert` เหมือน Step 3

✅ `--plain-name "Step 4"`

---

## Step 5 — แก้ไข / ลบ / ค้นหา

### delete
```dart
await db.delete('table_name', where: 'id = ?', whereArgs: [id]);
```

### deleteCategory: ห้ามลบหมวดที่มีคนใช้
1. นับก่อน: `SELECT COUNT(*) AS n FROM transactions WHERE category_id = ?`
2. อ่านค่าออกมา: `rows.first['n'] as int`
3. ถ้า > 0 → `return false` ถ้าไม่มี → delete แล้ว `return true`

### searchTransactions: สร้าง WHERE ตาม filter ที่ส่งมา
เทคนิค: เก็บเงื่อนไขกับค่าไว้ใน list 2 อัน แล้วค่อยต่อกันทีหลัง
```dart
final where = <String>[];
final args = <Object?>[];

if (type != null) {
  where.add('t.type = ?');
  args.add(type.name);
}
// ... ทำแบบเดียวกันกับ categoryId, month, keyword

final whereSql = where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}';
// แล้วเอา whereSql ไปแทรกระหว่าง JOIN กับ ORDER BY ของ SQL ใน Step 4
```
คำใบ้:
- month `'2026-11'` → `t.date LIKE ?` โดยค่าคือ `'2026-11%'` (`%` = อะไรก็ได้ต่อท้าย)
- keyword → `(t.note LIKE ? OR c.name LIKE ?)` ค่าคือ `'%keyword%'` ใส่ args **2 ครั้ง**

✅ `--plain-name "Step 5"`

---

## Step 6 — สรุปยอด (SUM / GROUP BY)

### getMonthSummary
```sql
SELECT type, SUM(amount) AS total
FROM transactions
WHERE date LIKE ?
GROUP BY type
```
ได้กลับมาไม่เกิน 2 แถว (`income` กับ `expense`) และ **อาจไม่มีเลย** ถ้าเดือนนั้นว่าง
→ ตั้ง `double income = 0, expense = 0;` แล้ววนลูปแถวที่ได้ ใส่ค่าตาม `row['type']`
→ ตัวเลขจาก SQLite อาจเป็น `int` หรือ `double` ให้อ่านแบบ `(row['total'] as num).toDouble()`

### getTotalBalance
ใช้ `CASE WHEN` ทำให้รายจ่ายติดลบแล้วรวม:
```sql
SELECT COALESCE(SUM(CASE WHEN type = 'income' THEN amount ELSE -amount END), 0) AS balance
FROM transactions
```
`COALESCE(x, 0)` = ถ้า x เป็น null (ไม่มีข้อมูล) ให้ใช้ 0

### getExpenseByCategory
JOIN เหมือน Step 4 + `WHERE t.type = 'expense' AND t.date LIKE ?` + `GROUP BY c.id` + `ORDER BY total DESC`
แล้วสร้าง `CategoryTotal(...)` จากแต่ละแถวเอง (class นี้ไม่มี fromMap)

### getMonthlyTotals
- `substr(date, 1, 7)` ตัด `'2026-11-21'` → `'2026-11'` ใช้ GROUP BY รายเดือน
- เดือนที่ไม่มีข้อมูลจะไม่มีแถวกลับมา → แปลงผลเป็น `Map` ก่อน แล้ววนตาม `months` ที่รับมา ถ้าไม่เจอให้ใส่ 0

✅ `--plain-name "Step 6"`

---

## Step 7 — Budget

- `getBudget`: `db.query` + `where: 'month = ?'` → ถ้า `rows.isEmpty` return `null` ไม่งั้น `Budget.fromMap(rows.first)`
- `saveBudget`: คอลัมน์ `month` เป็น `UNIQUE` → insert ซ้ำเดือนเดิมจะ error
  ใช้ `conflictAlgorithm` ให้มันแทนที่แถวเดิมแทน:
  ```dart
  await db.insert('table', map, conflictAlgorithm: ConflictAlgorithm.replace);
  ```

✅ `--plain-name "Step 7"`

---

## Step 8 — Savings Goals

- `getGoals / insertGoal / updateGoal / deleteGoal` ใช้แพทเทิร์นเดิมจาก Step 3–5 ทั้งหมด
- `addToGoal`: ให้ SQL บวกเลขเอง (ไม่ต้อง query ก่อน):
  ```dart
  await db.rawUpdate('UPDATE savings_goals SET saved_amount = saved_amount + ? WHERE id = ?', [amount, id]);
  ```

✅ `flutter test` (รันทั้งหมด) ต้องผ่านครบ 24 เทส 🎉

---

## หลังจากนี้: เรียก backend จากหน้าจอ (frontend)

ดูตัวอย่างใน `lib/frontend/screens/db_test_screen.dart` แพทเทิร์นของทุกหน้าคือ:

```dart
class _HomeScreenState extends State<HomeScreen> {
  List<TransactionModel> _recent = [];

  @override
  void initState() {
    super.initState();
    _load();                                   // 1. เปิดหน้า -> โหลด
  }

  Future<void> _load() async {
    final data = await DatabaseHelper.instance.getTransactions(limit: 5);
    setState(() => _recent = data);            // 2. ได้ข้อมูล -> วาดใหม่
  }

  Future<void> _openAdd() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddTransactionScreen()));
    _load();                                   // 3. กลับมาจากหน้าเพิ่ม -> โหลดใหม่
  }
}
```

## ปัญหาที่เจอบ่อย

| อาการ | สาเหตุ / วิธีแก้ |
|---|---|
| `MissingPluginException` / แอปพังทันทีตอนเปิด DB | รันบน Chrome หรือ macOS desktop → sqflite ใช้ไม่ได้ ต้องรันบน Android emulator / iOS simulator |
| แก้ `onCreate` แล้วไม่มีอะไรเปลี่ยน | ไฟล์ DB เดิมยังอยู่ → ลบแอปจาก emulator แล้วรันใหม่ |
| `no such column: xxx` | ชื่อคอลัมน์ใน SQL ไม่ตรงกับ schema.dart (เช่น `categoryId` vs `category_id`) |
| `type 'int' is not a subtype of type 'double'` | อ่านตัวเลขด้วย `(x as num).toDouble()` |
| `FOREIGN KEY constraint failed` | ใส่ `category_id` ที่ไม่มีอยู่จริงในตาราง categories |
| `UNIQUE constraint failed: budgets.month` | ลืม `conflictAlgorithm: ConflictAlgorithm.replace` |
| `database is locked` | ลืม `await` ที่ไหนสักที่ |
