# ADR 0013 — คำนวณยอดสรุปด้วย SQL (SUM / CASE WHEN / GROUP BY)

- **สถานะ:** Accepted (หน้า Home เสร็จบทที่ 7 · หน้า Stats เสร็จบทที่ 8)
- **วันที่:** 2026-11-21

## บริบท

หน้า Home (F3) กับ Stats (F6) ต้องโชว์ตัวเลขสรุป:
- ยอดคงเหลือทั้งหมด = รายรับทั้งหมด − รายจ่ายทั้งหมด
- รายรับ / รายจ่าย ของเดือนนี้
- งบเดือนนี้
- 5 รายการล่าสุด
- (บทที่ 8) รายจ่ายแยกหมวด, ยอด 6 เดือนย้อนหลัง

## ทางเลือก

| ทาง | ทำงานยังไง | ข้อดี | ข้อเสีย |
|---|---|---|---|
| A. ดึงทุกรายการมาบวกใน Dart | `query('transactions')` แล้ววน `for` บวกเอง | ไม่ต้องรู้ SQL เยอะ | ดึงข้อมูลมาเยอะเกินจำเป็น, โค้ด Dart ยาว |
| **B. ให้ SQL คำนวณ** | ใช้ `SUM`, `CASE WHEN`, `GROUP BY` ได้ผลลัพธ์กลับมาไม่กี่แถว | ส่งกลับแค่ตัวเลข, ตรงกับที่เรียน SQL | ต้องเข้าใจ SQL มากขึ้น |

## การตัดสินใจ

เลือก **B: ให้ SQL คำนวณ** แล้วใช้ Dart แค่เอาตัวเลขไปใส่ตัวแปร

## ทำงานยังไง (หน้า Home: `_loadDashboard()`)

### 1. ยอดคงเหลือ
```sql
SELECT SUM(CASE WHEN type = 'income' THEN amount ELSE -amount END) AS balance
FROM transactions
```
- `CASE WHEN ... THEN ... ELSE ... END` = `if` ของ SQL
- รายรับนับเป็นบวก รายจ่ายนับเป็นลบ แล้ว `SUM` รวม
- ใช้ได้เพราะ `amount` เก็บเป็นบวกเสมอ (ADR 0004)
- ตัวอย่างที่ทดสอบจริง: รายจ่าย 50 + 30 ไม่มีรายรับ → **−80** ✔

### 2. รายรับ/รายจ่ายเดือนนี้
```sql
SELECT type, SUM(amount) AS total
FROM transactions
WHERE date LIKE ?          -- '2026-11%'
GROUP BY type
```
- `GROUP BY type` = แยกกลุ่มตาม type แล้ว SUM แต่ละกลุ่ม → ได้ไม่เกิน 2 แถว
- **เดือนไหนไม่มีรายรับ จะไม่มีแถว income กลับมาเลย** → ใน Dart ตั้ง `income = 0` ไว้ก่อน แล้ววน `for` ใส่ค่าเฉพาะแถวที่มี

### 3. งบเดือนนี้
```dart
query('budgets', where: 'month = ?', whereArgs: [month])
```
ไม่มีแถว = ยังไม่ตั้งงบ → `null` → หน้าจอโชว์ `-`

### 4. 5 รายการล่าสุด
SQL JOIN เดียวกับหน้า History (บทที่ 4) + `LIMIT 5`

### setState ครั้งเดียวตอนท้าย
หาทั้ง 4 อย่างให้ครบก่อน แล้วค่อย `setState` ครั้งเดียว หน้าจอจะได้วาดใหม่รอบเดียว

### `toDouble()` (ใน main.dart)
- ตัวเลขจาก SQLite อาจเป็น `int` หรือ `double` → แปลงเป็น `double` เสมอ
- `SUM` ของตารางว่างได้ `null` → `toDouble` แปลงเป็น 0 ให้ เลยไม่ต้องใช้ `COALESCE`

## หน้า Stats (`_loadStats()`, บทที่ 8)

### รายจ่ายแยกหมวด
```sql
SELECT categories.name AS name, categories.color AS color, SUM(transactions.amount) AS total
FROM transactions
JOIN categories ON categories.id = transactions.category_id
WHERE transactions.type = 'expense' AND transactions.date LIKE ?
GROUP BY categories.id
ORDER BY total DESC
```
ทดสอบจริง: Food 50, Transportation 30 → ได้ 2 แถว Food อยู่บน ✔

### 6 เดือนย้อนหลัง: วน query ทีละเดือน
- ทางที่เลือก: วน `for (int i = 5; i >= 0; i--)` ทำ query แบบเดียวกับหน้า Home **6 ครั้ง** แล้ว `last6.add({'month': m, 'income': ..., 'expense': ...})`
- ทางที่ไม่เลือก: query ครั้งเดียวด้วย `GROUP BY substr(date, 1, 7)` แล้วจับคู่เดือนเองใน Dart → เร็วกว่า แต่โค้ดซับซ้อนกว่า (ต้องเติมเดือนที่ไม่มีข้อมูลเอง)
- เหตุผล: ใช้ query ที่รู้จักแล้ว อ่านง่ายกว่า และได้ครบ 6 เดือนเสมอ ส่วนเรื่องความเร็ว 6 query ไม่มีผลกับแอปขนาดนี้
- `DateTime(ปี, เดือน - i, 1)` ถ้าเลขเดือนเป็น 0 หรือติดลบ Dart เลื่อนไปปีที่แล้วให้เอง (ทดสอบกด ‹ 11 ครั้งแล้ว ข้ามเป็น 2025-12 ถูกต้อง)
- บนเว็บตัวเลข `0.0` จะพิมพ์ออกมาเป็น `0` ไม่ใช่บั๊ก

## ผลที่ตามมา

- ✅ โค้ด Dart สั้น แค่รับตัวเลขไปใส่ตัวแปร
- ✅ ได้ฝึก SQL aggregate (`SUM`, `GROUP BY`) ซึ่งเป็นเนื้อหาสอบได้
- ⚠️ ต้องจำว่า `GROUP BY` ไม่คืนแถวของกลุ่มที่ไม่มีข้อมูล → ต้องตั้งค่าเริ่มต้นเป็น 0 เสมอ
- ✅ (อัปเดต 2026-11-22) หน้า Home เป็นหน้าแรกแล้ว เปิดหน้าอื่นด้วย `_open()` ซึ่ง `await Navigator.push(...)` แล้วเรียก `_loadDashboard()` ใหม่ทุกครั้งที่กลับมา

## ไฟล์ที่เกี่ยวข้อง

- `lib/pages/home_page.dart` → `_loadDashboard()`
- `lib/pages/stats_page.dart` → `_loadStats()` (บทที่ 8)
- `lib/main.dart` → `toDouble()`, `monthKey()`
