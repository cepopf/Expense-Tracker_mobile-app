# ADR 0002 — โครงโฟลเดอร์แบบ Quiz 4 Q1 (`main.dart` + `pages/`)

- **สถานะ:** Accepted (มาแทนโครงแบบแยกชั้น ซึ่งเลิกใช้แล้ว)
- **วันที่:** 2026-11-21

## บริบท

ต้องเลือกว่าจะจัดไฟล์ใน `lib/` ยังไง ตอนแรกลองทำแบบ "มืออาชีพ" แยกเป็นหลายชั้น:

```
lib/
  core/        (theme, format)
  backend/
    models/    (class Category, TransactionModel, Budget, SavingsGoal)
    db/        (schema.dart, database_helper.dart แบบ singleton)
  frontend/
    screens/
```

แต่พอทำจริง เจอปัญหา:
- **อ่านไม่เข้าใจ:** มีหลายไฟล์ หลายชั้น ต้องกระโดดไปมา
- **ไม่เหมือนที่เรียน:** โค้ดอาจารย์ใน Quiz 4 Q1 มีแค่ `main.dart` + `pages/`
- **เจ้าของงานต้องอธิบายได้:** ถ้าอาจารย์ถามแล้วตอบไม่ได้ เพราะไม่ได้เขียนเอง ก็ไม่มีประโยชน์

## ทางเลือก

| ทาง | หน้าตา | ข้อดี | ข้อเสีย |
|---|---|---|---|
| A. แยกชั้นเต็มรูปแบบ (เลิกใช้) | `models/` `db/` `screens/` `core/` | SQL อยู่ที่เดียว แก้ง่ายตอนแอปใหญ่ | ซับซ้อน, ไม่ตรงกับที่เรียน, อ่านยาก |
| B. แบบกลาง | `main.dart` `pages/` `database/` `models/` | สมดุล | ยังต้องเรียนเรื่อง model / helper เพิ่ม |
| **C. แบบ Quiz 4 Q1 เป๊ะๆ** | `main.dart` + `pages/` | เหมือนโค้ดอาจารย์ 100% อ่านง่าย ฝึกแบบเดียวกับข้อสอบ | SQL บางอันซ้ำกันหลายหน้า |

## การตัดสินใจ

เลือก **C: แบบ Quiz 4 Q1 เป๊ะๆ**

```
lib/
├── main.dart     ← เปิด DB ครั้งเดียว + SQL สร้างตาราง + สี/format ที่ใช้ร่วมกัน
└── pages/        ← หน้าจอแต่ละหน้า
    ├── home_page.dart
    ├── transaction_form_page.dart
    ├── history_page.dart
    ├── stats_page.dart
    ├── goals_page.dart
    ├── budget_page.dart
    └── categories_page.dart
```

## มันทำงานยังไง (เหมือน Q1)

**1. main.dart เปิด DB ครั้งเดียว**
```dart
final db = await openBloomieDatabase();
```

**2. ส่ง DB ให้หน้าอื่นผ่าน constructor**
```dart
Navigator.push(context, MaterialPageRoute(
  builder: (context) => HistoryPage(database: db),
));
```

**3. หน้าจอรับ DB มาแล้วใช้เอง**
```dart
class HistoryPage extends StatefulWidget {
  final Database database;                       // ← รับมาตรงนี้
  const HistoryPage({super.key, required this.database});
  ...
}

// ข้างใน State
final data = await widget.database.query('transactions');   // ← ใช้ตรงนี้
setState(() { _transactions = data; });
```

## เหตุผล

1. **อ่านแล้วเข้าใจ** เปิดไฟล์หน้าไหนก็เห็นเลยว่าหน้านั้นทำอะไรกับ DB
2. **ฝึกแบบเดียวกับข้อสอบ** ทำโปรเจ็คนี้ได้ = ทำ Quiz แบบ Q1 ได้
3. **เจ้าของงานเขียนเองได้ทั้งหมด**

## ผลที่ตามมา

- ✅ เทียบกับ Q1 ได้ทีละบรรทัด
- ⚠️ SQL บางอันซ้ำกัน เช่น "JOIN หมวด" ใช้ทั้งหน้า Home และ History ยอมรับได้ เพราะแอปไม่ใหญ่มาก
- ⚠️ `main.dart` ยาวหน่อย เพราะรวมของที่ใช้ร่วมกันไว้ (SQL, สี, format) อ่านเฉพาะส่วนที่ต้องใช้ก็พอ
- ⚠️ ไฟล์ใน `pages/` import `../main.dart` และ `main.dart` ก็ import pages กลับ (Dart อนุญาตให้ import วนกันแบบนี้ได้)

## ไฟล์ที่เกี่ยวข้อง

- `lib/main.dart` · `lib/pages/*.dart`
- โค้ดอาจารย์ที่ใช้อ้างอิง: Quiz 4 Q1 (`main.dart`, `pages/course_*_page.dart`)
