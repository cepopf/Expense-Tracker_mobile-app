# ADR 0012 — ค้นหา/กรองด้วย SQL ที่ต่อเงื่อนไขตามที่เลือก

- **สถานะ:** Accepted (ทำเสร็จในบทที่ 6)
- **วันที่:** 2026-11-21

## บริบท

proposal F4 สัญญาไว้ว่า "view, search, and filter their previous transactions" หน้า History ต้อง:
- ค้นหาจากคำที่พิมพ์ (ในโน้ต หรือชื่อหมวด)
- กรองตามประเภท (ทั้งหมด / รายรับ / รายจ่าย)
- กรองตามเดือน (เดือนนี้ / ทุกเดือน)

ผู้ใช้จะเลือกกี่อย่างก็ได้ หรือไม่เลือกเลยก็ได้ เลยมีหลายแบบที่ต้องรองรับ

## ทางเลือก

| ทาง | ทำงานยังไง | ข้อดี | ข้อเสีย |
|---|---|---|---|
| A. ดึงทุกรายการมา แล้วกรองใน Dart | `rawQuery` ทั้งหมด → ใช้ `if` ใน Dart คัดออก | SQL ง่าย | ข้อมูลเยอะแล้วช้า, ไม่ได้ฝึก SQL |
| B. เขียน SQL แยกทุกแบบ | ทำ `if` 8 กรณี แต่ละกรณี SQL คนละอัน | ตรงไปตรงมา | โค้ดซ้ำมาก แก้ทีต้องแก้ 8 ที่ |
| **C. ต่อ SQL ตามที่เลือก** | เริ่มจาก SQL พื้นฐาน แล้ว `sql += ' AND ...'` ทีละเงื่อนไข | SQL อันเดียว ให้ DB กรองให้ | ต้องระวังเรื่องลำดับ `?` กับ `args` |

## การตัดสินใจ

เลือก **C: ต่อ SQL ตามที่ผู้ใช้เลือก**

## ทำงานยังไง

```dart
String sql = '''
  SELECT transactions.*, categories.name AS category_name, ...
  FROM transactions
  JOIN categories ON categories.id = transactions.category_id
  WHERE 1 = 1
''';
List<Object?> args = [];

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
```

### เทคนิคที่ใช้

**`WHERE 1 = 1`**
`1 = 1` เป็นจริงเสมอ ไม่ได้กรองอะไรออก ที่ใส่ไว้เพื่อให้เงื่อนไขทุกอันขึ้นต้นด้วย `AND` ได้เลย ไม่ต้องคิดว่าอันไหนเป็นอันแรก (ถ้าไม่มี อันแรกต้องเป็น `WHERE` อันต่อไปเป็น `AND` ซึ่งยุ่งกว่า)

**`LIKE` กับ `%`**
- `%` = "อะไรก็ได้ กี่ตัวก็ได้"
- `'%tea%'` = มีคำว่า tea อยู่ตรงไหนก็ได้
- `'2026-11%'` = ขึ้นต้นด้วย 2026-11 = ทุกวันในเดือนนั้น (ใช้ได้เพราะเก็บวันที่เป็น `yyyy-MM-dd` ดู ADR 0004)
- SQLite เทียบ `LIKE` แบบไม่สนตัวพิมพ์เล็ก/ใหญ่ (กับตัวอักษรอังกฤษ) พิมพ์ `food` เลยเจอ `Food`

**`?` + `args` (กัน SQL injection)**
- มี `?` กี่ตัว ต้อง `args.add` กี่ครั้ง **ตามลำดับ**
- คำค้นมี `?` 2 ตัว (note กับชื่อหมวด) → `add` 2 ครั้ง
- ห้ามเอาคำที่ผู้ใช้พิมพ์ไปต่อเป็น SQL ตรงๆ เพราะถ้าพิมพ์ `'` SQL จะพัง (ทดสอบแล้ว พิมพ์ `'` แอปไม่พัง)

### UI ชั่วคราว
- ช่อง Search: `onChanged` เรียก `_refreshTransactions()` ทุกครั้งที่พิมพ์ (ค้นหาทันที)
- `ChoiceChip` All / Expense / Income → เปลี่ยน `_filterType`
- `FilterChip` "This month only" → เปลี่ยน `_filterMonth` ระหว่าง `monthKey(DateTime.now())` กับ `null`
- ค่าเริ่มต้น: เปิดหน้ามาจะเห็นเฉพาะ**เดือนนี้**

## ผลที่ตามมา

- ✅ SQL อันเดียวรองรับทุกแบบ
- ✅ ให้ SQLite กรองเอง ไม่ต้องดึงข้อมูลทั้งหมดมาก่อน
- ⚠️ เพิ่มเงื่อนไขใหม่ต้องจำ: เติมทั้ง `sql +=` **และ** `args.add` ให้ครบ ไม่งั้นจำนวน `?` กับ args ไม่ตรงกันแล้ว error
- ⚠️ ตัวกรองเดือนยังทดสอบไม่ครบ เพราะหน้าฟอร์มยังเลือกวันที่ไม่ได้ (ทุกรายการเป็นวันนี้) จะเห็นผลตอนทำ `showDatePicker`
- ยังไม่ได้ทำ: กรองตามหมวด (TASKS เดิมเคยเขียนไว้ แต่ proposal ไม่ได้บังคับ) ถ้าจะเพิ่มก็ใช้วิธีเดียวกัน: `AND transactions.category_id = ?`

## ไฟล์ที่เกี่ยวข้อง

- `lib/pages/history_page.dart` → `_refreshTransactions()`, `Wrap` ของปุ่มกรองใน `build`
