# ADR 0005 — ใช้ `Map` ตรงๆ ไม่สร้าง model class

- **สถานะ:** Accepted (มาแทนการใช้ model class ซึ่งเลิกใช้แล้ว)
- **วันที่:** 2026-11-21

## บริบท

ข้อมูลที่ได้จาก `sqflite` จะมาเป็น `List<Map<String, Object?>>` เช่น:

```dart
[
  {'id': 1, 'name': 'Food', 'type': 'expense', 'icon': 'food', 'color': 4294959571},
  {'id': 2, 'name': 'Transportation', ...},
]
```

มี 2 วิธีที่จะใช้ข้อมูลนี้

## ทางเลือก

**A. สร้าง model class (เคยทำแล้วเลิกใช้)**
```dart
class Category {
  final int? id;
  final String name;
  ...
  Map<String, Object?> toMap() => {...};
  factory Category.fromMap(Map<String, Object?> map) => Category(...);
}

final c = Category.fromMap(row);
Text(c.name);
```
- ข้อดี: พิมพ์ชื่อ field ผิด editor จะเตือน
- ข้อเสีย: ต้องเขียน class + `toMap` + `fromMap` ทุกตาราง เพิ่มโค้ดอีกหลายร้อยบรรทัด และ Q1 ไม่ได้ทำแบบนี้

**B. ใช้ Map ตรงๆ แบบ Q1**
```dart
List<Map<String, dynamic>> _categories = [];

final data = await widget.database.query('categories');
setState(() { _categories = data; });

Text('${c['name']}');
```
- ข้อดี: สั้น เหมือน Q1 อ่านง่าย
- ข้อเสีย: พิมพ์ key ผิด (เช่น `c['nmae']`) editor ไม่เตือน ได้ `null` ตอนรัน

## การตัดสินใจ

ใช้ **B: Map ตรงๆ**

## เหตุผล

1. เหมือนโค้ดอาจารย์ (Q1 ใช้ `course['title']`)
2. โค้ดน้อยลงมาก
3. อ่านแล้วรู้เลยว่าข้อมูลมาจากคอลัมน์ไหนในตาราง

## ข้อควรระวัง

| ปัญหา | วิธีกัน |
|---|---|
| พิมพ์ชื่อ key ผิด | key ต้องตรงกับชื่อคอลัมน์ใน SQL เป๊ะ เช่น `category_id` ไม่ใช่ `categoryId` |
| ตัวเลขจาก SQLite บางทีเป็น `int` บางทีเป็น `double` | ใช้ `toDouble(row['amount'])` ที่มีใน main.dart |
| ชื่อตารางพิมพ์ผิด (เคยเจอ `'cetegories'`) | ดู terminal จะมี error `no such table: ...` |

## ไฟล์ที่เกี่ยวข้อง

- ทุกไฟล์ใน `lib/pages/` → ตัวแปร `List<Map<String, dynamic>>`
- `lib/main.dart` → `toDouble()`
