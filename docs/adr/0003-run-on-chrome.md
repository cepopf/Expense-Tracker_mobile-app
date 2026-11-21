# ADR 0003 — รันบน Chrome ด้วย `sqflite_common_ffi_web`

- **สถานะ:** Accepted
- **วันที่:** 2026-11-21

## บริบท

- ปกติ `sqflite` ใช้ได้แค่บน **Android / iOS / macOS** ถ้ารันบน Chrome แอปจะพังทันที
- เครื่องที่ใช้พัฒนา**ยังไม่มี Android emulator** (`flutter doctor` ยังไม่ผ่าน: ขาด cmdline-tools กับ licenses)
- Lecture 13 (สไลด์หน้า 23–25) และคู่มือ Quiz 4 บอกว่าอาจารย์ใช้ **Chrome เป็นตัวสำรอง** เพราะ emulator ช้าหรือพังบ่อยตอนสอบ

## ทางเลือก

| ทาง | ข้อดี | ข้อเสีย |
|---|---|---|
| รอติดตั้ง emulator ให้เสร็จก่อน | ได้ทดสอบบนมือถือจริงๆ | เสียเวลา, เครื่องช้า, เริ่มงานไม่ได้ |
| **ใช้ Chrome + `sqflite_common_ffi_web`** | เริ่มได้ทันที, เหมือนตอนสอบ, โค้ดเดิมใช้ได้ทั้งสองแบบ | notification บนเว็บไม่เหมือนบนมือถือ |

## การตัดสินใจ

ใช้ **Chrome** เป็นหลักระหว่างพัฒนา ส่วน emulator เอาไว้ทดสอบตอนท้าย

## ทำยังไง

**1. เพิ่ม package**
```bash
flutter pub add sqflite_common_ffi_web
```

**2. สร้างไฟล์ 2 ไฟล์ในโฟลเดอร์ `web/`**
```bash
dart run sqflite_common_ffi_web:setup
```
ได้ไฟล์ `web/sqflite_sw.js` กับ `web/sqlite3.wasm` ซึ่งเป็นตัว SQLite ที่รันในเบราว์เซอร์ได้

> คู่มือ Quiz 4 บอกว่าที่มหาลัยห้ามใช้ `dart run` เพราะเน็ตบล็อก GitHub ให้ copy 2 ไฟล์จาก zip ของอาจารย์แทน
> โปรเจ็คนี้ทำที่บ้านเลยใช้ `dart run` ได้ ข้อดีคือเวอร์ชันตรงกับ package ที่ติดตั้งแน่นอน

**3. ใน `main()` บอก sqflite ว่าถ้าเป็นเว็บให้ใช้ตัวเว็บ** (เหมือน Q1 เป๊ะ)
```dart
if (kIsWeb) {
  databaseFactory = databaseFactoryFfiWeb;
}
```
- `kIsWeb` = กำลังรันบนเว็บอยู่ไหม
- ถ้าใช่ → ใช้ตัวเว็บ (เก็บข้อมูลใน **IndexedDB** ของ Chrome)
- ถ้าไม่ใช่ (มือถือ) → ไม่เข้า if ใช้ sqflite ปกติ

**4. เพิ่ม `flutter_web_plugins` ใน pubspec**
ต้องเพิ่ม เพราะ `flutter_local_notifications` มีส่วนที่เป็นเว็บ ถ้าไม่เพิ่ม `flutter build web` จะ error ว่าหา `flutter_web_plugins` ไม่เจอ

## วิธีรัน

```bash
flutter run -d chrome --web-port=5555
```

**ทำไมต้องใส่ `--web-port=5555`?**
IndexedDB แยกตาม "origin" (เช่น `http://localhost:5555`) ถ้าไม่ล็อก port ทุกครั้งที่ `flutter run` จะได้ port ใหม่ Chrome มองเป็นคนละเว็บ เลยเห็น DB ว่างทุกรอบ ทั้งที่ข้อมูลรอบก่อนยังอยู่ (เจอจริงในบทที่ 7: หน้า Home ขึ้น ฿0.00 เพราะเปิดรอบใหม่แล้วยังไม่มีรายการ)
นอกจากนี้ Flutter เปิด Chrome ด้วย profile แยกของโปรเจ็ค ไม่ใช่ Chrome ปกติของเรา ข้อมูลจะถูกเก็บต่อเมื่อปิดแอปด้วยการกด `q` ใน terminal

## ผลที่ตามมา

- ✅ ทำงานได้ทันทีโดยไม่ต้องมี emulator
- ✅ โค้ดเดียวรันได้ทั้ง Chrome และมือถือ
- ⚠️ ข้อมูลบน Chrome อยู่ใน IndexedDB ถ้าอยากล้าง DB ให้กด F12 → Application → Storage → **Clear site data**
- ⚠️ `onCreate` ทำงานครั้งเดียว ถ้าแก้ SQL สร้างตารางแล้วอยากให้มีผล ต้อง Clear site data ก่อน
- ⚠️ notification (F8) ต้องทดสอบบน emulator หรือมือถือจริง (ดู ADR 0009)
- ⚠️ ถ้าโฟลเดอร์ `web/` หาย ให้รัน `dart run sqflite_common_ffi_web:setup` ใหม่

## ไฟล์ที่เกี่ยวข้อง

- `lib/main.dart` → `main()`
- `web/sqflite_sw.js`, `web/sqlite3.wasm`
- `pubspec.yaml` → `sqflite_common_ffi_web`, `flutter_web_plugins`
