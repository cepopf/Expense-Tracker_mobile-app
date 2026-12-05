# Bloomie — Task ทั้งหมด (ITCS259)

> อ้างอิงจาก proposal: Scope ข้อ 1 (Mobile App + Local Database)
> Stack: Flutter + Dart, sqflite (+ sqflite_common_ffi_web สำหรับ Chrome), fl_chart, flutter_local_notifications, intl
> โครงโปรเจ็ค: แบบ Quiz 4 Q1 → `lib/main.dart` + `lib/pages/` (มี `main_page.dart` = เมนูล่าง) + `lib/widgets/transaction_tile.dart` (เหตุผลอยู่ใน `docs/adr/`)
> **UI ใกล้ mockup ด้วย widget ง่ายๆ** (ADR 0015 — แทนเรื่องหน้าตาใน ADR 0014)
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
| 9 | งบประมาณ | `budget_page.dart` | ✅ |
| 10 | เป้าออม | `goals_page.dart`, `goal_form_page.dart` | ✅ (เปลี่ยนเป็นใช้ยอดคงเหลือ 2026-11-24 · ADR 0016) |
| 11 | UI จริงทุกหน้า (ใช้แค่ widget ในสไลด์) + แจ้งเตือนงบ | ทุกหน้า, `notifications.dart` | ✅ (2026-11-22) |
| 12 | UI ใหม่ให้ใกล้ mockup (เมนูล่าง, การ์ดมุมมน, progress, grid หมวด) | ทุกหน้า + `main_page.dart` | ✅ เขียนแล้ว (2026-11-22) · รันบน emulator `Medium_Phone` แล้ว (2026-11-24): เช็คครบ 7 หน้า (Home, Add, History, Stats, Goals, Budget, Categories) · แก้ ฿ ให้ติดตัวเลข, hint งบเป็นสีเทา |

> บทที่ 9–11 มาจาก commit `0400a65` (Pimarla, 2026-11-22) · ตรวจแล้ว: `flutter analyze` ไม่มี error, เทส 4 ข้อผ่าน, `flutter build web` ผ่าน · ทุกคนในกลุ่มควรอ่านโค้ดส่วนนี้ให้เข้าใจก่อน demo (ดูข้อสุดท้ายของ Phase 7)

---

## Phase 0 — Proposal (ส่ง 26 พ.ย. 2026)

- [x] อ่าน proposal ให้จบ (เพื่อนเจนมา) — ต้องอธิบายได้ทุกข้อ เพราะอาจารย์จะเทียบแอปจริงกับ proposal
- [x] เช็คชื่อ + รหัสนักศึกษาสมาชิกทุกคนให้ถูก
- [x] ตัดสินใจว่าจะตัด/ลดขอบเขต feature ไหนไหม **ก่อนส่ง** (ส่งไปแล้วถือว่าสัญญาไว้ 8 feature)
- [x] ทุกคนในกลุ่มส่งไฟล์เดียวกันใน MyCourse

## Phase 1 — Setup

- [x] รันบน Android emulator ได้แล้ว: ต้องตั้ง `compileSdk = 37` ใน `android/app/build.gradle.kts` เพราะ `flutter_local_notifications` ต้องการ
- [x] รันบน Chrome ได้ด้วย `sqflite_common_ffi_web` เหมือนตอนสอบ — ถ้าอยากให้ข้อมูลอยู่ข้ามรอบ ใช้ `flutter run -d web-server --web-port=5555` แล้วเปิด http://localhost:5555 ใน Chrome ปกติ (ดู ADR 0003)
- [x] `git init` + repo บน GitHub (https://github.com/cepopf/Expense-Tracker_mobile-app) + push แล้ว
- [x] เชิญเพื่อนในกลุ่มเข้า repo แล้ว
- [x] เพิ่ม dependency ใน `pubspec.yaml` (sqflite, sqflite_common_ffi_web, intl, fl_chart, flutter_local_notifications)
- [x] ลบโค้ด counter ตัวอย่าง
- [x] วางโครงโฟลเดอร์แบบ Quiz 4 Q1
  ```
  lib/
    main.dart           // เปิด DB + SQL สร้างตาราง + format + ไอคอนหมวด
    notifications.dart  // แจ้งเตือนงบ 80% / 100%
    pages/              // หน้าจอ 10 หน้า รับ Database ทาง constructor
    widgets/            // transaction_tile.dart (แถวรายการ ใช้ใน Home + Transactions)
  web/
    sqflite_sw.js, sqlite3.wasm   // ให้ sqflite รันบน Chrome ได้
  ```

## Phase 2 — Design

- [x] ธีม pastel ตาม Style guide ใน mockup: สีทั้งหมดใน `AppColors`, ช่องกรอก/แถบบน/ปุ่มตั้งใน `ThemeData` (ADR 0015)
- [x] ร่างหน้าจอทั้ง 7 หน้า → mockup: https://claude.ai/artifact/SECf6MXLe3p7hRNPLCZwSf (ของจริงใกล้ mockup แล้ว ส่วนที่ยังต่างดู ADR 0015)
- [x] การนำทาง: เมนูล่าง `BottomNavigationBar` = Home / History / (+) / Stats / Goals · Budget = กดการ์ดงบในหน้า Home · Categories = ปุ่มเฟือง ⚙️ หน้า Home (ADR 0015)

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
  - [x] budgets: อ่าน / บันทึก (บทที่ 9)
  - [x] savings_goals: อ่าน / เพิ่ม / แก้ / ลบ (บทที่ 10) — ความคืบหน้าใช้ยอดคงเหลือ ไม่ใช้ `saved_amount` แล้ว (ADR 0016)
- [x] Query สรุป
  - [x] ยอดคงเหลือทั้งหมด (บทที่ 7)
  - [x] รวมรายรับ/รายจ่ายของเดือน (บทที่ 7)
  - [x] 5 รายการล่าสุด (บทที่ 7)
  - [x] รายจ่ายแยกตามหมวด — pie chart (บทที่ 8)
  - [x] ยอดย้อนหลัง 6 เดือน — bar chart (บทที่ 8)

## Phase 4 — หน้าจอ / Feature (ตาม proposal ทั้ง 8 ข้อ)

> UI จริงเสร็จแล้ว (2026-11-22) และปรับให้ใกล้ mockup แล้ว (ADR 0015) · รายละเอียดข้อย่อยด้านล่างบางข้อเขียนตามเวอร์ชัน ADR 0014 — หน้าตาปัจจุบันดู ADR 0015

### F1. Income & Expense Tracking — `transaction_form_page.dart`
- [x] สลับ Income / Expense (`ElevatedButton` 2 ปุ่ม ตัวที่เลือกมี ✓)
- [x] ช่องจำนวนเงิน (`TextField` คีย์บอร์ดตัวเลข) — ไม่ใช่ตัวเลข / ≤ 0 → `SnackBar` แจ้ง
- [x] เลือกหมวด (`ListTile` ตัวที่เลือกมี ✓) — แสดงเฉพาะหมวดของ type ที่เลือก
- [x] เลือกวันที่ (`showDatePicker`), โน้ต
- [x] ปุ่ม Save → insert หรือ update (ถ้าเปิดมาจากโหมดแก้ไข)
- [x] ลบ: ปุ่ม 🗑 ในหน้าแก้ไข และในหน้า Transactions (ลบทันที + SnackBar ไม่มีกล่องถามยืนยัน)

### F2. Category Management — `categories_page.dart` + `category_form_page.dart`
- [x] list หมวดแยก income / expense (`TextButton` 2 ปุ่ม)
- [x] เพิ่ม/แก้ชื่อ: กด + หรือแตะชื่อหมวด → เปิดหน้า `CategoryFormPage` (หมวดใหม่ใช้ไอคอน "others" สีเทา ไม่มีตัวเลือกไอคอน/สี)
- [x] ลบ (ห้ามลบหมวดที่มีรายการใช้อยู่ → SnackBar บอกผู้ใช้)

### F3. Dashboard — `home_page.dart`
- [x] การ์ดยอดคงเหลือ (Total balance = รายรับทั้งหมด − รายจ่ายทั้งหมด)
- [x] รายรับ / รายจ่าย ของเดือนนี้ (เขียว / แดง)
- [x] งบของเดือน: Budget / Left / "Used xx%" เปลี่ยนสีที่ 80% / 100% (`budgetColor()` ใน main.dart)
- [x] รายการล่าสุด 5 รายการ
- [x] ปุ่มไปหน้าอื่น 5 ปุ่ม + ปุ่ม + เพิ่มรายการ
- [x] รีเฟรชข้อมูลทุกครั้งที่กลับมา (`await Navigator.push(...)` แล้ว `_loadDashboard()`)

### F4. Transaction History — `history_page.dart`
- [x] list ทั้งหมด เรียงวันที่ใหม่→เก่า (วันที่อยู่ใต้ชื่อรายการ ไม่ได้จัดกลุ่มตามวัน)
- [x] ช่องค้นหา (ค้นจาก note / ชื่อหมวด)
- [x] ตัวกรอง: type (`TextButton` 3 ปุ่ม), เดือนนี้ (`Checkbox`)
- [x] แตะรายการ → ไปหน้า Edit, กด 🗑 → ลบ

### F5. Budget Planning — `budget_page.dart`
- [x] ตั้งงบรวมต่อเดือน: `TextField` + ปุ่ม Save budget ในหน้า (บันทึกซ้ำเดือนเดิม = update แทน)
- [x] แสดง Budget / Spent / Left / Used % + ข้อความเตือนที่ 80% / 100%
- [ ] (ถ้ามีเวลา) งบแยกตามหมวด — **ไม่ได้สัญญาใน proposal ไม่ต้องทำก็ได้**

### F6. Financial Statistics — `stats_page.dart` (fl_chart)
- [x] เลือกเดือน (ลูกศร ◀ ▶)
- [x] ยอดใช้จ่ายรวม + หมวดที่ใช้มากที่สุด
- [x] `PieChart` รายจ่ายแยกหมวด + legend เป็น %
- [x] `BarChart` รายรับ (เขียว) vs รายจ่าย (แดง) ย้อนหลัง 6 เดือน
- [x] ไม่มีข้อมูล → แสดงข้อความแทนกราฟ

### F7. Savings Goals — `goals_page.dart` + `goal_form_page.dart` (ADR 0016)
- [x] ตั้งเป้าแค่ "ชื่อ + จำนวนเงินที่อยากมี" (ไม่มีช่อง Saved so far แล้ว)
- [x] ความคืบหน้า = ยอดคงเหลือในบัญชี ÷ เป้า (ไม่ต้องกรอกยอดออมเอง) — ใช้เงินเพิ่ม % ลดเอง
- [x] การ์ด "Your balance" + "x of y reached", แต่ละเป้ามีแถบ progress + "฿xx to go"
- [x] แก้ / ลบเป้าหมาย
- [x] ถึงเป้า → แสดง "Goal reached! 🎉" (% ไม่เกิน 100)
- [x] ลบหน้า `add_money_page.dart` + ปุ่ม "+ Add money" ออกแล้ว

### F8. Budget Notifications — `notifications.dart`
- [x] Android: เปิด core library desugaring + `compileSdk = 37` ใน `android/app/build.gradle.kts`
- [x] init notifications ใน `main()` (`initNotifications()`)
- [x] Logic: หลังบันทึกรายการ / บันทึกงบ → `checkBudgetAndNotify(db)` คำนวณ % งบเดือนนี้ → ข้าม 80% หรือ 100% ครั้งแรก → แจ้งเตือน
- [x] กันแจ้งซ้ำด้วยคอลัมน์ `notified_level` (บันทึกงบใหม่ = รีเซ็ตเป็น 0)
- [ ] ⚠️ permission: **ตัดกล่อง "Allow notifications?" ออกแล้ว** → ก่อน demo ต้องเปิดเองใน emulator: Settings → Apps → bloomie → Notifications (หรือเคยกด Allow ไว้แล้วก็ใช้ได้)
- หมายเหตุ: บน Chrome ข้ามการแจ้งเตือนทั้งหมด ต้องทดสอบบน emulator (ADR 0009)

## Phase 5 — ของที่ต้องมีทุกหน้า

- [x] ฟังก์ชัน format เงิน/วันที่ (`formatMoney`, `formatDate`, `dateKey`, `monthKey` ใน main.dart)
- [x] ใช้ format เงิน/วันที่ในทุกหน้า
- [x] validate ทุกฟอร์ม (ผิด → `SnackBar`)
- [x] empty state เป็นข้อความธรรมดา (ยังไม่มีรายการ / ยังไม่ตั้งงบ / ยังไม่มีเป้าหมาย)
- [x] `SnackBar` หลัง save/delete
- [x] ชื่อแอป "Bloomie" (Android + iOS)
- [ ] icon แอป

## Phase 6 — Testing

- [x] เทสอัตโนมัติ Step 1–3 (`test/database_test.dart`) ผ่าน
- [ ] ทดสอบด้วยมือตาม checklist: เพิ่ม/แก้/ลบ ทุก feature, ปิดแอปแล้วเปิดใหม่ข้อมูลยังอยู่
- [ ] ทดสอบ edge case: ไม่มีข้อมูล, จำนวนเงินมาก, ข้ามเดือน, งบ = 0
- [x] `flutter analyze` ไม่มี error (เช็คหลังเปลี่ยน UI ครั้งล่าสุด 2026-11-22)
- [ ] build จริง: `flutter build apk` ลองลงมือถือ

## Phase 7 — ส่งงานสุดท้าย (เช็คกับอาจารย์ว่าต้องส่งอะไรบ้าง)

- [ ] ใส่ข้อมูลตัวอย่างไว้ใช้ตอน demo จะได้มีกราฟสวยๆ
- [x] สไลด์นำเสนอ 8 หน้า (architecture / tech stack / demo ตามที่อาจารย์ขอ) → https://claude.ai/artifact/YA3GLoSheotZRQK6xY3GP1
- [ ] อัดวิดีโอเดโม (ไม่บังคับ แต่อาจารย์แนะนำ) — Cepo ทำเอง
- [ ] ใส่ลิงก์สไลด์ใน Excel ของอาจารย์ (ต้องกด Share สไลด์ก่อน)
- [ ] นำเสนอ พฤ. 26 พ.ย. 9:00–11:00 (บังคับ 4 นาที + ถาม 1 นาที) · ส่งงานได้ถึง 5 ธ.ค.
- [x] README: วิธีติดตั้ง + วิธีรัน + โครงสร้างโปรเจ็ค
- [x] `database/schema.sql` (สำเนา SQL จาก `main.dart`) สำหรับส่งเป็น SQL file
- [ ] README: เพิ่ม screenshot, รายชื่อสมาชิก
- [ ] ซ้อม demo: เตรียมอธิบาย DB schema, การทำงานของ sqflite, การคำนวณงบ, notification (อ่าน `docs/adr/` ประกอบ)
- [ ] ทุกคนอ่านโค้ดที่ตัวเองไม่ได้เขียนให้เข้าใจ: `budget_page`, `goals_page`, `goal_form_page`, `category_form_page`, `notifications.dart`, `widgets/transaction_tile.dart`
- [ ] ทดสอบ UI ใหม่ (ADR 0015) ทุกหน้าบน Chrome และ emulator
- [ ] เตรียมตอบเรื่องที่ไม่อยู่ในสไลด์ (เพิ่ม: `BottomNavigationBar`, `GridView`, `LinearProgressIndicator`, `CircularProgressIndicator` + `Stack`, `InkWell`, `LEFT JOIN` — ADR 0015): `fl_chart`, `flutter_local_notifications`, `intl`, `showDatePicker`, SQL `SUM` / `GROUP BY` / `CASE WHEN` (ADR 0014, 0013, 0009)

---

## แบ่งงาน 3 คน (ตัวอย่าง)

| คน | งาน |
|---|---|
| A | DB (Phase 3), Budget + Notification (F5, F8) |
| B | Theme, Add/Edit, History, Categories (F1, F2, F4) |
| C | Dashboard, Stats + charts, Savings Goals (F3, F6, F7) |