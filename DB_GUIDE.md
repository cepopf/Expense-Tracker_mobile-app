# คู่มือเชื่อม SQLite ด้วยตัวเอง (Bloomie · โครงแบบ Quiz 4 Q1)

> **สถานะ (2026-11-22):** ทุก Step ทำเสร็จแล้ว และ UI จริงเสร็จแล้ว (commit `0400a65`) คู่มือนี้เก็บไว้**ทบทวน**ว่าแต่ละฟังก์ชันคุยกับ DB ยังไง
> ส่วนที่ล้าสมัยแล้ว: "UI ชั่วคราว", "TODO (Step N)", หน้าปุ่ม 7 ปุ่ม → ตอนนี้เปิดแอปแล้วเข้าหน้า Home เลย และไปหน้าอื่นด้วยปุ่มในหน้า Home (ADR 0014)

## 0. ภาพรวม

```
bloomie/
├── lib/
│   ├── main.dart        เปิด DB ครั้งเดียว + SQL สร้างตาราง + สี/format ที่ใช้ร่วมกัน
│   └── pages/           หน้าจอ 7 หน้า แต่ละหน้ารับ Database มาทาง constructor แล้วเรียก DB เอง
├── web/
│   ├── sqflite_sw.js    ┐ ไฟล์ที่ทำให้ sqflite รันบน Chrome ได้
│   └── sqlite3.wasm     ┘ (สร้างจาก dart run sqflite_common_ffi_web:setup)
└── test/database_test.dart   เทสของ Step 1–3
```

ทำงานเหมือน Quiz 4 Q1 ทุกอย่าง:

```dart
// main.dart
if (kIsWeb) databaseFactory = databaseFactoryFfiWeb;     // บน Chrome ใช้ตัว web
final db = await openBloomieDatabase();                    // ← Step 1–3 คุณเขียน
Navigator.push(..., HistoryPage(database: db));            // ส่ง db ให้หน้าอื่น

// pages/history_page.dart
final rows = await widget.database.query('transactions');  // ← หน้าจอเรียก DB เอง
setState(() => _transactions = rows);
```

- ไม่มี model class ข้อมูลทุกแถวเป็น `Map<String, dynamic>` อ่านค่าด้วย `row['amount']`, `row['category_name']`
- ทุกหน้ามีฟังก์ชัน `// TODO (Step N)` รอให้คุณเติม
- ทุกหน้ามี UI ชั่วคราวที่พิมพ์ข้อมูลดิบออกมา จะได้เห็นว่า DB ทำงานไหม ค่อยเปลี่ยนเป็น UI ตาม mockup ทีหลัง (`// TODO (UI)`)

### รันแอป

```bash
flutter run -d chrome
```

ไม่ต้องมี emulator (เหมือนตอนสอบ) ข้อมูลเก็บใน IndexedDB ของ Chrome

> ⚠️ `flutter run -d chrome` เปิด Chrome แบบชั่วคราวของ Flutter **ข้อมูลมักหายทุกครั้งที่รันใหม่** (เจอจริงในบทที่ 7–8 แม้ล็อก port แล้วก็ยังหาย)
> ถ้าอยากให้ข้อมูลอยู่ข้ามรอบ ให้รันแบบนี้แทน แล้วเปิด **http://localhost:5555** ใน Chrome ปกติของเราเอง:
> ```bash
> flutter run -d web-server --web-port=5555
> ```
> ข้อมูลจะเก็บอยู่ใน Chrome ปกติ ปิด/เปิดใหม่ก็ยังอยู่ (ถ้ากด `R` แล้วหน้าไม่เปลี่ยน ให้กด refresh ในเบราว์เซอร์)

### ตารางงาน: Step ไหนแก้ไฟล์ไหน

| Step | เรื่อง | ไฟล์ → ฟังก์ชัน | เช็คด้วย |
|---|---|---|---|
| 1 | เปิด DB | `main.dart` → `openBloomieDatabase()` | `flutter test --plain-name "Step 1"` |
| 2 | สร้างตาราง + foreign key | `main.dart` → `openBloomieDatabase()` | `flutter test --plain-name "Step 2"` |
| 3 | หมวดเริ่มต้น + อ่าน/เพิ่ม/แก้หมวด | `main.dart` (seed), `categories_page` → `_refreshCategories` `_insertCategory` `_updateCategory`, `transaction_form_page` → `_loadCategories` | `flutter test --plain-name "Step 3"` + หน้า Categories |
| 4 | เพิ่มรายการ + อ่านแบบ JOIN | `transaction_form_page` → `_saveTransaction` (insert), `history_page` → `_refreshTransactions` | กด Add แล้วไปดู History |
| 5 | แก้ไข / ลบ / ค้นหา | `transaction_form_page` → `_saveTransaction` (update) `_deleteTransaction`, `history_page` → `_deleteTransaction` + filter, `categories_page` → `_deleteCategory` | หน้า History / Categories |
| 6 | สรุปยอด | `home_page` → `_loadDashboard`, `stats_page` → `_loadStats` | หน้า Home / Statistics |
| 7 | งบประมาณ | `budget_page` → `_loadBudget` `_saveBudget` | หน้า Budget |
| 8 | เป้าออม | `goals_page` → ทุกฟังก์ชัน | หน้า Goals |

ทำเสร็จแต่ละ Step ให้ commit เช่น `feat(db): open database and create tables`

---

## Step 1 — เปิด DB (`main.dart`)

- `openDatabase(ชื่อไฟล์, ...)` เปิดไฟล์ DB ถ้ายังไม่มีไฟล์ จะสร้างให้แล้วเรียก `onCreate`
- ใส่แค่ชื่อไฟล์ (`'bloomie.db'`) ได้เลยเหมือน Q1 (`openDatabase('quiz4_q1.db', ...)`) sqflite จะหาโฟลเดอร์ให้เอง
- พารามิเตอร์ `path` มีไว้ให้เทสส่ง DB ในหน่วยความจำมา → ใช้ `path ?? dbName`

```dart
Future<Database> openBloomieDatabase({String? path}) async {
  return openDatabase(
    path ?? dbName,
    version: dbVersion,
    onConfigure: (db) async { /* Step 2 */ },
    onCreate: (db, version) async { /* Step 2 + 3 */ },
  );
}
```

✅ `flutter test --plain-name "Step 1"`

---

## Step 2 — สร้างตาราง (`main.dart`)

- `onCreate` ทำงาน **ครั้งเดียว** ตอนไฟล์ DB ยังไม่มี
- `db.execute(sql)` ใช้รัน SQL ที่ไม่ต้องการผลลัพธ์ เช่น CREATE TABLE
- SQL ทั้ง 4 ตารางเตรียมไว้ใน `allCreateStatements` แล้ว ให้วนลูป execute ทีละอัน
- SQLite **ปิด foreign key ไว้เป็นค่าเริ่มต้น** → ใน `onConfigure` ให้ execute `'PRAGMA foreign_keys = ON'`

> ⚠️ **กับดัก:** ถ้าเคยรันแอปไปแล้วแล้วค่อยมาแก้ `onCreate` มันจะไม่ทำงานซ้ำ เพราะ DB มีอยู่แล้ว
> - บน Chrome: เปิด DevTools (F12) → Application → Storage → **Clear site data** แล้วรันใหม่
> - บน emulator: ลบแอป (Uninstall) แล้วรันใหม่

✅ `flutter test --plain-name "Step 2"`

---

## Step 3 — หมวดเริ่มต้น + CRUD หมวด

### 3.1 seed ใน `onCreate` (`main.dart`)
ต่อท้าย `onCreate` ให้วนลูป `defaultCategories` แล้ว `await db.insert('categories', c)`

✅ `flutter test --plain-name "Step 3"` (ถึงตรงนี้เทสต้องผ่านครบ 4 ข้อ)

### 3.2 อ่านด้วย `query` (`categories_page`, `transaction_form_page`)
```dart
final rows = await widget.database.query(
  'categories',
  where: 'type = ?',          // ? = ช่องว่างให้ใส่ค่า
  whereArgs: [_type],         // ค่าที่จะไปแทน ? ตามลำดับ
  orderBy: 'id',
);
setState(() => _categories = rows);
```

> 🔒 **ห้ามต่อ string เป็น SQL** เช่น `where: "name = '$text'"` ถ้าผู้ใช้พิมพ์ `'` แอปจะพัง (SQL injection)
> ใช้ `?` + `whereArgs` เสมอ

### 3.3 insert / update
```dart
await widget.database.insert('categories', {
  'name': _nameController.text,
  'type': _type,
  'icon': 'others',
  'color': 0xFFF1EDF0,
});                                         // คืน id ของแถวใหม่

await widget.database.update(
  'categories',
  {'name': newName},                        // ใส่เฉพาะคอลัมน์ที่จะแก้
  where: 'id = ?',
  whereArgs: [id],
);
```
> ⚠️ `update` / `delete` ถ้าลืมใส่ `where` จะแก้หรือลบ **ทุกแถว**

ทำเสร็จแล้วต้องเรียก `_refreshCategories()` ใหม่ทุกครั้ง หน้าจอถึงจะอัปเดต (เหมือน Q1)

---

## Step 4 — เพิ่มรายการ + อ่านแบบ JOIN

### 4.1 insert (`transaction_form_page` → `_saveTransaction`)
```dart
final amount = double.tryParse(_amountController.text);
if (amount == null || amount <= 0 || _categoryId == null) return;   // validate ก่อน

final data = {
  'type': _type,
  'amount': amount,
  'category_id': _categoryId,
  'note': _noteController.text,
  'date': dateKey(_date),          // เก็บเป็น '2026-11-21'
};
// เพิ่มใหม่: insert / แก้ไข: update (Step 5)
if (!mounted) return;
Navigator.pop(context);
```

### 4.2 JOIN (`history_page` → `_refreshTransactions`)
ตาราง `transactions` มีแค่ `category_id` แต่หน้าจออยากโชว์ชื่อหมวด ไอคอน สี
→ ต้อง JOIN ซึ่ง `query()` ทำไม่ได้ → ใช้ `rawQuery()`

```sql
SELECT t.*,
       c.name  AS category_name,
       c.icon  AS category_icon,
       c.color AS category_color
FROM transactions t
JOIN categories c ON c.id = t.category_id
ORDER BY ________                 -- เติมเอง: วันที่ใหม่ -> เก่า แล้ว id มาก -> น้อย
```
```dart
final rows = await widget.database.rawQuery(sql, [/* ค่าที่แทน ? */]);
```
SQL เดียวกันนี้ใช้ในหน้า Home (5 รายการล่าสุด) ได้ แค่ต่อท้าย `LIMIT 5`

---

## Step 5 — แก้ไข / ลบ / ค้นหา

### update / delete รายการ
```dart
await widget.database.update('transactions', data, where: 'id = ?', whereArgs: [widget.transaction!['id']]);
await widget.database.delete('transactions', where: 'id = ?', whereArgs: [id]);
```

### ห้ามลบหมวดที่มีรายการใช้อยู่ (`categories_page` → `_deleteCategory`)
```dart
final r = await widget.database.rawQuery(
    'SELECT COUNT(*) AS n FROM transactions WHERE category_id = ?', [id]);
final used = r.first['n'] as int;
if (used > 0) {
  ScaffoldMessenger.of(context).showSnackBar(...);   // บอกผู้ใช้
  return;
}
// ไม่มีคนใช้ -> delete
```

### ค้นหา + กรอง (`history_page`)
เก็บเงื่อนไขกับค่าไว้ใน list 2 อัน แล้วค่อยต่อเป็น SQL:
```dart
final where = <String>[];
final args = <Object?>[];

if (_filterType != null) {
  where.add('t.type = ?');
  args.add(_filterType);
}
// ทำแบบเดียวกันกับ _filterMonth และ keyword

final whereSql = where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}';
// เอา whereSql ไปแทรกระหว่าง JOIN ... กับ ORDER BY ...
```
คำใบ้:
- เดือน `'2026-11'` → `t.date LIKE ?` โดยค่าคือ `'2026-11%'` (`%` = อะไรก็ได้ต่อท้าย)
- keyword → `(t.note LIKE ? OR c.name LIKE ?)` ค่าคือ `'%$keyword%'` ต้องใส่ใน args **2 ครั้ง**

---

## Step 6 — สรุปยอด (SUM / GROUP BY)

### ยอดเดือนนี้ (`home_page`)
```sql
SELECT type, SUM(amount) AS total
FROM transactions
WHERE date LIKE ?
GROUP BY type
```
ได้กลับมาไม่เกิน 2 แถว และ **อาจไม่มีเลย** ถ้าเดือนนั้นว่าง → เริ่มที่ 0 แล้ววนลูปใส่ค่า
ตัวเลขจาก SQLite อาจเป็น `int` หรือ `double` → ใช้ `toDouble(row['total'])` (มีใน main.dart)

### ยอดคงเหลือทั้งหมด
```sql
SELECT COALESCE(SUM(CASE WHEN type = 'income' THEN amount ELSE -amount END), 0) AS balance
FROM transactions
```
`COALESCE(x, 0)` = ถ้า x เป็น null (ไม่มีข้อมูลเลย) ให้ใช้ 0

### รายจ่ายแยกหมวด (`stats_page`)
JOIN แบบ Step 4 + `WHERE t.type = 'expense' AND t.date LIKE ?` + `GROUP BY c.id` + `ORDER BY total DESC`
SELECT ให้ได้ `c.name, c.color, SUM(t.amount) AS total`

### ย้อนหลัง 6 เดือน (`stats_page`)
- `substr(date, 1, 7)` ตัด `'2026-11-21'` เหลือ `'2026-11'` → `GROUP BY` รายเดือน
- เดือนที่ไม่มีข้อมูลจะไม่มีแถวกลับมา → สร้าง list 6 เดือนเองก่อน แล้วเติมค่าจากผล query (ไม่เจอ = 0)

---

## Step 7 — งบประมาณ (`budget_page`)

- อ่าน: `query('budgets', where: 'month = ?', whereArgs: [_month])` → `rows.isEmpty ? null : toDouble(rows.first['amount'])`
- บันทึก: คอลัมน์ `month` เป็น `UNIQUE` → insert ซ้ำเดือนเดิมจะ error ให้ใช้ `conflictAlgorithm` แทนที่แถวเดิม:
  ```dart
  await widget.database.insert('budgets', {'month': _month, 'amount': value},
      conflictAlgorithm: ConflictAlgorithm.replace);
  ```

---

## Step 8 — เป้าออม (`goals_page`)

- `_refreshGoals / _insertGoal / _deleteGoal` ใช้แพทเทิร์นเดิมจาก Step 3–5
- `_addMoney`: ให้ SQL บวกเลขเอง ไม่ต้อง query ก่อน
  ```dart
  await widget.database.rawUpdate(
      'UPDATE savings_goals SET saved_amount = saved_amount + ? WHERE id = ?', [amount, id]);
  ```

---

## ปัญหาที่เจอบ่อย

| อาการ | สาเหตุ / วิธีแก้ |
|---|---|
| ค้างที่ "Opening database..." หรือขึ้น `UnimplementedError` | ยังไม่ได้ทำ Step 1 |
| บน Chrome error เรื่อง `sqflite_sw.js` / `sqlite3.wasm` | ไฟล์ใน `web/` หาย → รัน `dart run sqflite_common_ffi_web:setup` ใหม่ (หรือ copy จาก zip ของอาจารย์) |
| แก้ `onCreate` แล้วไม่มีอะไรเปลี่ยน | DB เดิมยังอยู่ → Clear site data (Chrome) / Uninstall (emulator) |
| `no such column: xxx` | ชื่อคอลัมน์ไม่ตรงกับ SQL ใน main.dart (เช่น `categoryId` vs `category_id`) |
| `type 'int' is not a subtype of type 'double'` | ใช้ `toDouble(row['x'])` |
| `FOREIGN KEY constraint failed` | `category_id` ที่ใส่ไม่มีอยู่จริงในตาราง categories |
| `UNIQUE constraint failed: budgets.month` | ลืม `conflictAlgorithm: ConflictAlgorithm.replace` |
| `setState() called after dispose()` / ใช้ `context` หลัง `await` แล้ว warning | เช็ค `if (!mounted) return;` ก่อนใช้ context/setState หลัง await |
| หน้าจอไม่อัปเดตหลัง insert/delete | ลืมเรียกฟังก์ชัน refresh ใหม่ |
