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

มี 2 แบบ:

| แบบ | คำสั่ง | ข้อมูลอยู่ข้ามรอบไหม |
|---|---|---|
| ง่ายสุด | `flutter run -d chrome` | ❌ มักหาย |
| **แนะนำ** | `flutter run -d web-server --web-port=5555` แล้วเปิด http://localhost:5555 ใน Chrome ปกติของเราเอง | ✅ อยู่ (ทดสอบแล้วในบทที่ 8) |

**ทำไม `-d chrome` ข้อมูลหาย?**
1. IndexedDB แยกตาม "origin" (เช่น `http://localhost:5555`) ถ้าไม่ล็อก port ทุกครั้งจะได้ port ใหม่ Chrome มองเป็นคนละเว็บ (เจอในบทที่ 7)
2. ถึงจะล็อก port แล้ว `-d chrome` ก็ยังเปิด Chrome ด้วย **profile ชั่วคราวของ Flutter** ไม่ใช่ Chrome ปกติของเรา Flutter พยายามเก็บข้อมูลไว้ให้ แต่มักไม่ติด (เจอในบทที่ 8: ใส่ `--web-port=5555` แล้ว History ก็ยังว่าง)

**ทำไม `-d web-server` ข้อมูลไม่หาย?**
Flutter แค่เปิด server ไว้ที่ port 5555 เราเปิดเว็บเองใน Chrome ปกติ ข้อมูลเลยเก็บใน profile ของเราเอง ที่ไม่ถูกลบ
- ถ้ากด `R` ใน terminal แล้วหน้าไม่เปลี่ยน ให้กด refresh ในเบราว์เซอร์
- ล้าง DB: F12 → Application → Storage → Clear site data (ทำใน Chrome ปกติ)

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
