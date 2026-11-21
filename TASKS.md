# Bloomie — Task ทั้งหมด (ITCS259)

> อ้างอิงจาก proposal: Scope ข้อ 1 (Mobile App + Local Database)
> Stack: Flutter + Dart, sqflite (+ sqflite_common_ffi_web สำหรับ Chrome), fl_chart, flutter_local_notifications, intl
> โครงโปรเจ็ค: แบบ Quiz 4 Q1 → `lib/main.dart` + `lib/pages/` (เหตุผลอยู่ใน `docs/adr/`)
> schema ฉบับจริงอยู่ใน `lib/main.dart` · วิธีเชื่อม DB ทีละ Step อยู่ใน `DB_GUIDE.md`

---

## ความคืบหน้าบทเรียน

| บท | เรื่อง | ไฟล์ | สถานะ |
|---|---|---|---|
| 1 | เปิด DB + สร้าง 4 ตาราง | `main.dart` | ✅ |
| 2 | ใส่หมวดเริ่มต้น + เปิด foreign key | `main.dart` | ✅ |
| 3 | อ่าน / เพิ่ม / แก้หมวด | `categories_page.dart` | ✅ |
| 4 | เพิ่มรายการ + ดูรายการ (JOIN) | `transaction_form_page.dart`, `history_page.dart` | ✅ |
| 5 | แก้ไข / ลบ รายการ + ลบหมวด | `transaction_form_page.dart`, `history_page.dart`, `categories_page.dart` | ✅ |
| 6 | ค้นหา / กรอง | `history_page.dart` | ✅ |
| 7 | สรุปยอดหน้า Home (Dashboard) | `home_page.dart` | ✅ |
| 8 | สรุปยอดหน้า Stats (แยกหมวด + 6 เดือน) | `stats_page.dart` | ✅ |
| 9 | งบประมาณ | `budget_page.dart` | ⏳ กำลังทำ |
| 10 | เป้าออม | `goals_page.dart` | |
| 11+ | UI ตาม mockup, แจ้งเตือน | ทุกหน้า | |

---

## Phase 0 — Proposal (ส่ง 26 พ.ย. 2026)

- [x] อ่าน proposal ให้จบ (เพื่อนเจนมา) — ต้องอธิบายได้ทุกข้อ เพราะอาจารย์จะเทียบแอปจริงกับ proposal
- [x] เช็คชื่อ + รหัสนักศึกษาสมาชิกทุกคนให้ถูก
- [x] ตัดสินใจว่าจะตัด/ลดขอบเขต feature ไหนไหม **ก่อนส่ง** (ส่งไปแล้วถือว่าสัญญาไว้ 8 feature)
- [x] ทุกคนในกลุ่มส่งไฟล์เดียวกันใน MyCourse

## Phase 1 — Setup

- [ ] `flutter doctor` ผ่าน Android toolchain (Android Studio + emulator) — **ข้ามไปก่อน** ใช้ Chrome แทน ค่อยทำตอนจะทดสอบบนมือถือ
- [x] รันบน Chrome ได้ด้วย `sqflite_common_ffi_web` เหมือนตอนสอบ — ถ้าอยากให้ข้อมูลอยู่ข้ามรอบ ใช้ `flutter run -d web-server --web-port=5555` แล้วเปิด http://localhost:5555 ใน Chrome ปกติ (ดู ADR 0003)
- [x] `git init` + repo บน GitHub (https://github.com/cepopf/Expense-Tracker_mobile-app) + push แล้ว
- [x] เชิญเพื่อนในกลุ่มเข้า repo แล้ว
- [x] เพิ่ม dependency ใน `pubspec.yaml` (sqflite, sqflite_common_ffi_web, intl, fl_chart, flutter_local_notifications)
- [x] ลบโค้ด counter ตัวอย่าง
- [x] วางโครงโฟลเดอร์แบบ Quiz 4 Q1
  ```
  lib/
    main.dart     // เปิด DB + SQL สร้างตาราง + สี/format ที่ใช้ร่วมกัน
    pages/        // หน้าจอ 7 หน้า รับ Database ทาง constructor
  web/
    sqflite_sw.js, sqlite3.wasm   // ให้ sqflite รันบน Chrome ได้
  ```

## Phase 2 — Design

- [x] กำหนดธีม pastel (สีอยู่ใน `AppColors` ใน main.dart และ Style guide ใน mockup)
- [x] ร่างหน้าจอทั้ง 7 หน้า → mockup: https://claude.ai/artifact/SECf6MXLe3p7hRNPLCZwSf
- [x] ออกแบบการนำทาง: `BottomNavigationBar` = Home / History / + / Stats / Goals, Budget กับ Categories เข้าจากไอคอนมุมขวาบน (ออกแบบแล้วใน mockup ยังไม่ได้เขียนโค้ด)

## Phase 3 — Database (หัวใจของงาน Scope 1)

- [x] `openBloomieDatabase()` ใน main.dart แล้วส่ง `Database` ให้ทุกหน้า (บทที่ 1)
- [x] สร้าง 4 ตาราง: categories, transactions, budgets, savings_goals (บทที่ 1)
- [x] ใส่หมวดเริ่มต้น 12 หมวดใน `onCreate` + เปิด foreign key (บทที่ 2)
- [x] ตัดสินใจ: ลบหมวดที่มีรายการใช้อยู่ → **ไม่ให้ลบ** (ดู `docs/adr/0010-category-delete-rule.md`)
- CRUD แยกตามตาราง
  - [x] categories: อ่าน / เพิ่ม / แก้ (บทที่ 3)
  - [x] categories: ลบ — ห้ามลบถ้ามีรายการใช้อยู่ (บทที่ 5)
  - [x] transactions: เพิ่ม / อ่านแบบ JOIN (บทที่ 4)
  - [x] transactions: แก้ / ลบ (บทที่ 5)
  - [x] transactions: ค้นหา / กรอง (บทที่ 6)
  - [ ] budgets: อ่าน / บันทึก (บทที่ 9)
  - [ ] savings_goals: อ่าน / เพิ่ม / เติมเงิน / ลบ (บทที่ 10)
- [ ] Query สรุป
  - [x] ยอดคงเหลือทั้งหมด (บทที่ 7)
  - [x] รวมรายรับ/รายจ่ายของเดือน (บทที่ 7)
  - [x] 5 รายการล่าสุด (บทที่ 7)
  - [x] รายจ่ายแยกตามหมวด — pie chart (บทที่ 8)
  - [x] ยอดย้อนหลัง 6 เดือน — bar chart (บทที่ 8)

## Phase 4 — หน้าจอ / Feature (ตาม proposal ทั้ง 8 ข้อ)

> ตอนนี้ทุกหน้ามี UI ชั่วคราวที่พิมพ์ข้อมูลดิบออกมา ข้อใน Phase นี้คือ UI จริงตาม mockup

### F1. Income & Expense Tracking — หน้า Add/Edit Transaction
- [ ] สลับ Income / Expense (`SegmentedButton`)
- [ ] ช่องจำนวนเงิน (keyboard ตัวเลข), validate > 0
- [ ] เลือกหมวด (Grid ไอคอน) — แสดงเฉพาะหมวดของ type ที่เลือก
- [ ] เลือกวันที่ (`showDatePicker`), โน้ต
- [ ] ปุ่ม Save → insert หรือ update (ถ้าเปิดมาจากโหมดแก้ไข)
- [ ] ลบ: ปัดซ้ายใน list (`Dismissible`) + ถามยืนยัน (`AlertDialog`)

### F2. Category Management — หน้า Categories
- [ ] list หมวดแยก income / expense
- [ ] เพิ่ม/แก้ไข: ชื่อ, เลือกไอคอน, เลือกสี pastel (ปุ่มดินสอ → dialog)
- [ ] ลบ (ห้ามลบหมวดที่มีรายการใช้อยู่ → SnackBar บอกผู้ใช้)

### F3. Dashboard — หน้า Home
- [ ] การ์ดยอดคงเหลือ (Total balance = รายรับทั้งหมด − รายจ่ายทั้งหมด) — ข้อมูลพร้อมแล้ว (บทที่ 7) เหลือ UI
- [ ] รายรับ / รายจ่าย ของเดือนนี้
- [ ] งบคงเหลือของเดือน + `LinearProgressIndicator` (เปลี่ยนสีเมื่อเกิน 80% / 100%)
- [ ] รายการล่าสุด 5 รายการ + ปุ่ม "ดูทั้งหมด"
- [ ] รีเฟรชข้อมูลทุกครั้งที่กลับมาจากหน้าเพิ่ม/แก้ไข (`await Navigator.push(...)` แล้ว reload)

### F4. Transaction History — หน้า History
- [ ] list ทั้งหมด เรียงวันที่ใหม่→เก่า, จัดกลุ่มตามวัน
- [x] ช่องค้นหา (ค้นจาก note / ชื่อหมวด) — ทำงานแล้วใน UI ชั่วคราว บทที่ 6
- [x] ตัวกรอง: type, เดือน — ทำงานแล้วใน UI ชั่วคราว บทที่ 6 (ตอนทำ UI จริงค่อยแต่งตาม mockup)
- [x] แตะรายการ → ไปหน้า Edit (ทำงานแล้วใน UI ชั่วคราว บทที่ 5)

### F5. Budget Planning — หน้า Budget
- [ ] ตั้งงบรวมต่อเดือน (บันทึกซ้ำเดือนเดิม = แทนที่)
- [ ] แสดง ใช้ไป / งบ / เหลือ / %
- [ ] (ถ้ามีเวลา) งบแยกตามหมวด — **ไม่ได้สัญญาใน proposal ไม่ต้องทำก็ได้**

### F6. Financial Statistics — หน้า Stats (fl_chart)
- [x] เลือกเดือน (ลูกศร ◀ ▶) — ทำงานแล้วใน UI ชั่วคราว บทที่ 8
- [ ] `PieChart` รายจ่ายแยกหมวด + legend เป็น %
- [ ] `BarChart` รายรับ vs รายจ่าย ย้อนหลัง 6 เดือน
- [ ] กรณีไม่มีข้อมูล → แสดง empty state แทนกราฟว่าง

### F7. Savings Goals — หน้า Goals
- [ ] list เป้าหมาย + progress bar (saved / target)
- [ ] เพิ่ม/แก้ไข/ลบ เป้าหมาย (ชื่อ, เป้า, deadline)
- [ ] ปุ่ม "เพิ่มเงินออม" → บวก `saved_amount`
- [ ] ครบเป้า → แสดงข้อความยินดี

### F8. Budget Notifications — flutter_local_notifications
- [x] Android: เปิด core library desugaring ใน `android/app/build.gradle.kts` (ไม่งั้น build ไม่ผ่าน)
- [ ] init notifications ใน `main()`
- [ ] ขอ permission (Android 13+ ต้องขอ `POST_NOTIFICATIONS`, iOS ขอตอน init)
- [ ] Logic แบบ basic: หลังบันทึกรายจ่ายทุกครั้ง คำนวณ % ของงบเดือนนี้ → ถ้าข้าม 80% หรือ 100% เป็นครั้งแรกในเดือนนั้น → แจ้งเตือนทันที
- [ ] กันแจ้งซ้ำ: ใช้คอลัมน์ `notified_level` ในตาราง budgets (มีในตารางแล้ว)
- หมายเหตุ: บน Chrome แจ้งเตือนไม่ทำงานเต็มที่ ต้องทดสอบบน emulator (ดู `docs/adr/0009-basic-budget-notifications.md`)

## Phase 5 — ของที่ต้องมีทุกหน้า

- [x] ฟังก์ชัน format เงิน/วันที่ (`formatMoney`, `formatDate`, `dateKey`, `monthKey` ใน main.dart)
- [ ] ใช้ format เงิน/วันที่ในทุกหน้า
- [ ] validate ฟอร์มทุกฟอร์ม
- [ ] empty state (ยังไม่มีรายการ / ยังไม่ตั้งงบ / ยังไม่มีเป้าหมาย)
- [ ] `SnackBar` หลัง save/delete
- [x] ชื่อแอป "Bloomie" (Android + iOS)
- [ ] icon แอป

## Phase 6 — Testing

- [x] เทสอัตโนมัติ Step 1–3 (`test/database_test.dart`) ผ่าน
- [ ] ทดสอบด้วยมือตาม checklist: เพิ่ม/แก้/ลบ ทุก feature, ปิดแอปแล้วเปิดใหม่ข้อมูลยังอยู่
- [ ] ทดสอบ edge case: ไม่มีข้อมูล, จำนวนเงินมาก, ข้ามเดือน, งบ = 0
- [ ] `flutter analyze` ไม่มี error (เช็คตอนท้ายอีกรอบ)
- [ ] build จริง: `flutter build apk` ลองลงมือถือ

## Phase 7 — ส่งงานสุดท้าย (เช็คกับอาจารย์ว่าต้องส่งอะไรบ้าง)

- [ ] ใส่ข้อมูลตัวอย่างไว้ใช้ตอน demo จะได้มีกราฟสวยๆ
- [ ] Final report / slide / วิดีโอ demo (แล้วแต่อาจารย์กำหนด)
- [ ] README: วิธีรัน, screenshot, สมาชิก
- [ ] ซ้อม demo: เตรียมอธิบาย DB schema, การทำงานของ sqflite, การคำนวณงบ, notification (อ่าน `docs/adr/` ประกอบ)

---

## แบ่งงาน 3 คน (ตัวอย่าง)

| คน | งาน |
|---|---|
| A | DB (Phase 3), Budget + Notification (F5, F8) |
| B | Theme, Add/Edit, History, Categories (F1, F2, F4) |
| C | Dashboard, Stats + charts, Savings Goals (F3, F6, F7) |
