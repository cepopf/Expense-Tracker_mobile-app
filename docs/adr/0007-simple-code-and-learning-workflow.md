# ADR 0007 — เขียนโค้ดแบบง่ายตามอาจารย์ + เรียนทีละบท

- **สถานะ:** Accepted
- **วันที่:** 2026-11-21

## บริบท

- นี่คืองานของนักศึกษา **เจ้าของงานต้องเขียนเองและอธิบายได้**
- ตอนแรกผู้ช่วย AI เขียนโค้ดให้เยอะเกินไป และเขียนซับซ้อนเกินระดับวิชา เช่น ใช้ Dart records, singleton, model class, helper หลายชั้น ทำให้**อ่านไม่เข้าใจ**
- ตัวอย่างที่ซับซ้อนเกินไป:
  ```dart
  for (final (label, builder) in <(String, Widget Function(Database))>[ ... ])
  ```
  เทียบกับแบบอาจารย์:
  ```dart
  FilledButton(
    onPressed: () {
      Navigator.push(context, MaterialPageRoute(builder: (context) => HistoryPage(database: _db!)));
    },
    child: const Text('History'),
  ),
  ```

## การตัดสินใจ

### 1. สไตล์โค้ด: แบบโค้ดตั้งต้นของอาจารย์ (Quiz 4 Q1)
- ✅ ใช้: `List<Map<String, dynamic>>`, `widget.database.query/insert/update/delete/rawQuery`, `setState`, `Navigator.push`, `for` loop ธรรมดา, `if` ธรรมดา
- ❌ ไม่ใช้: Dart records/destructuring, extension, singleton, model class, generic, one-liner ฉลาดๆ
- ถ้าต้องซ้ำ 4 บรรทัด ก็เขียนซ้ำ 4 บรรทัดไปเลย ดีกว่าเขียนสั้นแต่อ่านไม่ออก

### 2. วิธีทำงาน: เรียนทีละบท
- แต่ละบทแก้ 1–2 ฟังก์ชัน
- ผู้ช่วยอธิบาย "ทำไม" ก่อน แล้วให้ตัวอย่างสั้นๆ ที่เทียบกับ Q1
- **เจ้าของงานพิมพ์เอง**
- เช็คผล → commit → push → ไปบทต่อไป
- ความคืบหน้าดูได้ที่ตาราง "ความคืบหน้าบทเรียน" ใน `TASKS.md`

### 3. ตัว TODO ในโค้ด
ทุกฟังก์ชันที่ต้องเขียนจะมี comment `// TODO (Step N)` บอกว่าต้องทำอะไร เหมือนโจทย์ Quiz (`// TODO (QUIZ):`)

### 4. UI ชั่วคราว
ทุกหน้ามี UI ง่ายๆ ที่พิมพ์ข้อมูลดิบออกมา เช่น `Text('$row')` เพื่อเช็คว่า DB ทำงาน ค่อยเปลี่ยนเป็นหน้าตาตาม mockup ทีหลัง (`// TODO (UI)`)
ตัวอย่าง: หน้า Categories "กดค้าง = เติมคำว่า (edited)" เป็นแค่ปุ่มทดสอบ `_updateCategory()` ไม่ใช่ UI จริง

## วิธีเช็คงาน

| บท | เช็คยังไง |
|---|---|
| 1–2 (`main.dart`) | `flutter test` มีเทสอัตโนมัติ 4 ข้อใน `test/database_test.dart` |
| 3 เป็นต้นไป (`pages/`) | รัน `flutter run -d chrome` แล้วกดดูเอง |

**ทำไมเทสอัตโนมัติมีแค่ Step 1–3?**
ฟังก์ชันในหน้าจอเป็น private (`_refreshCategories`) และอยู่ใน State ของ widget เทสจากข้างนอกยาก ถ้าจะเทสต้องเขียน widget test ซึ่งเกินระดับวิชา เลยใช้กดดูเองแทน

**เทสรันบน Mac ได้ยังไงโดยไม่เปิด Chrome?**
ใช้ package `sqflite_common_ffi` (dev dependency) ซึ่งเป็น SQLite ที่รันบนคอมได้ + เปิด DB ในหน่วยความจำ (`inMemoryDatabasePath`) เลยไม่สร้างไฟล์ทิ้งไว้ ตรงนี้คือเหตุผลที่ `openBloomieDatabase()` มีพารามิเตอร์ `path` ให้เทสส่งเข้ามา

## เทคนิคหาบั๊ก (จากที่เจอจริง)

| อาการ | ที่ดู | ตัวอย่างที่เจอ |
|---|---|---|
| กดแล้วไม่มีอะไรเกิดขึ้น | terminal ที่รัน `flutter run` หรือ F12 → Console ใน Chrome | `no such table: cetegories` (พิมพ์ชื่อตารางผิด) |
| ข้อมูลไม่ขึ้นหลังแก้ `onCreate` | ล้าง DB: F12 → Application → Clear site data | |

## ผลที่ตามมา

- ✅ เจ้าของงานเข้าใจทุกบรรทัด อธิบายอาจารย์ได้
- ✅ ฝึกแบบเดียวกับข้อสอบ
- ⚠️ ช้ากว่าให้ AI เขียนให้ แต่เป็นงานของเราจริงๆ

## ไฟล์ที่เกี่ยวข้อง

- `DB_GUIDE.md` (คู่มือแต่ละ Step) · `TASKS.md` (ความคืบหน้า) · `test/database_test.dart`

## อัปเดต 2026-11-22: เปลี่ยนวิธีทำงานช่วงท้าย

- เวลาเหลือน้อย เลยให้ผู้ช่วย AI **เขียนโค้ดส่วนที่เหลือให้** (Budget, Savings, แจ้งเตือน, UI จริงทุกหน้า) พร้อม comment อธิบาย แล้วเจ้าของงาน**วางทีละไฟล์**และทดสอบเองทุกขั้น
- รอบแรกโค้ดใช้ widget ที่ไม่ได้เรียนเยอะ (เมนูล่าง, dialog, `Dismissible`, ธีมแต่งเอง) → **เขียนใหม่ให้ใช้แค่ของในสไลด์** ดู [ADR 0014](0014-lecture-widgets-only.md)
- กติกาในข้อ 1 (สไตล์โค้ดแบบอาจารย์) ยังใช้เหมือนเดิม