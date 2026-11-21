# ADR 0006 — ไม่มี backend server / ไม่มี `.env`

- **สถานะ:** Accepted
- **วันที่:** 2026-11-21

## บริบท

ในคาบเรียนสอนเรื่อง "แยก env ฝั่ง backend กับฝั่ง frontend" (Quiz 4 Q2) ซึ่งหน้าตาเป็นแบบนี้:

```
quiz4_q2/
├── backend/          ← Python Flask (มี venv ของตัวเอง = env แยก)
│   ├── app.py
│   ├── shipper_crud.py
│   └── db_config.py  ← รหัส MySQL
├── frontend/         ← Flutter
│   └── lib/
│       ├── config.dart   ← baseUrl = http://127.0.0.1:5000
│       └── pages/
└── northwind.sql
```

Flutter ส่ง HTTP (`http.get`, `http.post`) ไปหา Flask แล้ว Flask ค่อยคุยกับ MySQL อีกที

คำถามคือ Bloomie ต้องทำแบบนี้ไหม

## เปรียบเทียบ Q1 กับ Q2

| | Q1 (Course) | Q2 (Shipper) |
|---|---|---|
| ตรงกับ Scope | **1** | 2.1 |
| DB | SQLite ในเครื่อง | MySQL บน server |
| Flutter คุยกับ DB ยังไง | `database.query()` ตรงๆ | HTTP → Flask → MySQL |
| ต้องรัน server | ไม่ต้อง | ต้อง `python app.py` |
| env แยก | ไม่มี | Python venv สำหรับ backend |

## การตัดสินใจ

Bloomie เป็น **Scope 1** ใช้แบบ **Q1** เลย **ไม่มี backend server, ไม่มี Python, ไม่มี HTTP, ไม่มีไฟล์ `.env`**

## เหตุผล

1. Scope 1 = ฐานข้อมูลในเครื่อง ไม่ต้องมี server ตามนิยามอยู่แล้ว
2. `.env` มีไว้เก็บค่าลับหรือค่าที่เปลี่ยนตาม environment เช่น URL ของ server, รหัส DB, API key แอปนี้**ไม่มีสักอย่าง**
3. ค่า config ทั้งหมดที่มี (ชื่อไฟล์ DB, version) ไม่ใช่ความลับ เลยใส่เป็นค่าคงที่ใน `main.dart`

## แล้ว "แยก backend / frontend" ยังมีในแอปนี้ไหม

มีในแง่ของ**หน้าที่** แต่ไม่ได้แยกเป็นโปรแกรมคนละตัว:
- ส่วนที่คุยกับ DB = คำสั่ง `widget.database.xxx(...)` ในแต่ละหน้า
- ส่วนหน้าจอ = `build()` ในแต่ละหน้า

## ผลที่ตามมา

- ✅ demo ง่าย กด `flutter run -d chrome` ทีเดียวจบ
- ✅ ไม่ต้องติดตั้ง Python / MySQL
- ⚠️ ถ้าวันหนึ่งอยากให้ข้อมูล sync ข้ามเครื่อง ต้องเปลี่ยนเป็น Scope 2 หรือ Firebase (นอกขอบเขตงานนี้)

## ไฟล์ที่เกี่ยวข้อง

- `lib/main.dart` → `dbName`, `dbVersion`
