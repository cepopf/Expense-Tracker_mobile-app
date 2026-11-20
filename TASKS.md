# Bloomie — Task ทั้งหมด (ITCS259)

> อ้างอิงจาก proposal: Scope ข้อ 1 (Mobile App + Local Database)
> Stack: Flutter + Dart, sqflite, fl_chart, flutter_local_notifications, intl
> สถานะ: setup + โครงแบบ Quiz 4 Q1 (`lib/main.dart` + `lib/pages/`) + รันบน Chrome ได้ เสร็จแล้ว
> ต่อไป: เชื่อม DB เองตาม `DB_GUIDE.md` (ตารางว่า Step ไหนแก้ไฟล์ไหนอยู่ในนั้น)
> schema ฉบับจริงอยู่ใน `lib/main.dart` (ด้านล่างเป็นฉบับร่าง) · โครงโฟลเดอร์ใน Phase 1 ด้านล่างเป็นแผนเก่า ใช้ไม่ได้แล้ว

---

## Phase 0 — Proposal (ส่ง 26 พ.ย. 2026)

- [ ] อ่าน proposal ให้จบ (เพื่อนเจนมา) — ต้องอธิบายได้ทุกข้อ เพราะอาจารย์จะเทียบแอปจริงกับ proposal
- [ ] เช็คชื่อ + รหัสนักศึกษาสมาชิกทุกคนให้ถูก
- [ ] ตัดสินใจว่าจะตัด/ลดขอบเขต feature ไหนไหม **ก่อนส่ง** (ส่งไปแล้วถือว่าสัญญาไว้ 8 feature)
- [ ] ทุกคนในกลุ่มส่งไฟล์เดียวกันใน MyCourse

## Phase 1 — Setup

- [ ] ติดตั้ง/เช็ค: `flutter doctor` ต้องผ่าน Android toolchain (Android Studio + emulator) หรือ Xcode (iOS Simulator)
- [x] รันบน Chrome ได้ด้วย `sqflite_common_ffi_web` (`flutter run -d chrome`) เหมือนตอนสอบ — emulator เอาไว้ทดสอบตอนท้าย
- [ ] `git init` + สร้าง repo บน GitHub + เชิญเพื่อนในกลุ่ม (ตอนนี้โฟลเดอร์ยังไม่เป็น git repo)
- [ ] แก้ `pubspec.yaml`: description, เพิ่ม dependency
  ```bash
  flutter pub add sqflite path intl fl_chart flutter_local_notifications
  ```
- [ ] ลบโค้ด counter ตัวอย่างใน `lib/main.dart` และ `test/widget_test.dart`
- [ ] วางโครงโฟลเดอร์
  ```
  lib/
    main.dart
    theme.dart              // สี pastel, font, ThemeData
    models/                 // TransactionModel, Category, Budget, SavingsGoal
    db/database_helper.dart // เปิด DB, สร้างตาราง, CRUD
    screens/                // หน้าจอแต่ละหน้า
    widgets/                // widget ที่ใช้ซ้ำ (การ์ด, list tile, progress bar)
    utils/format.dart       // format เงิน/วันที่ด้วย intl
    services/notification_service.dart
  ```

## Phase 2 — Design (ทำก่อนเขียนโค้ด จะได้ไม่หลง)

- [ ] กำหนดธีม pastel: สีหลัก 4–5 สี (เช่น ชมพู, เขียวมิ้นต์, ม่วงลาเวนเดอร์, เหลือง), สีรายรับ (เขียว) / รายจ่าย (แดงอ่อน)
- [ ] ร่างหน้าจอ (กระดาษหรือ Figma ก็ได้) ทั้ง 7 หน้า ด้านล่าง
- [ ] การนำทาง: `BottomNavigationBar` 4 แท็บ = Home / History / Stats / Goals + ปุ่ม FAB "+" เพิ่มรายการ + หน้า Settings (Budget, Categories) จากไอคอนมุมขวาบน

## Phase 3 — Database (หัวใจของงาน Scope 1)

- [ ] `openBloomieDatabase()` ใน main.dart: `openDatabase('bloomie.db', version: 1, onCreate: ...)` แล้วส่ง `Database` ให้ทุกหน้า (แบบ Q1, ไม่มี model ใช้ Map)
- [ ] สร้างตาราง

  ```sql
  CREATE TABLE categories (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    type TEXT NOT NULL,        -- 'income' | 'expense'
    icon TEXT NOT NULL,        -- key เช่น 'food' (ดู categoryIcons ใน lib/main.dart)
    color INTEGER NOT NULL     -- Color.value
  );

  CREATE TABLE transactions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    type TEXT NOT NULL,        -- 'income' | 'expense'
    amount REAL NOT NULL,
    category_id INTEGER NOT NULL,
    note TEXT,
    date TEXT NOT NULL,        -- ISO 8601 'yyyy-MM-dd'
    FOREIGN KEY (category_id) REFERENCES categories(id)
  );

  CREATE TABLE budgets (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    month TEXT NOT NULL UNIQUE, -- 'yyyy-MM'
    amount REAL NOT NULL
  );

  CREATE TABLE savings_goals (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    target_amount REAL NOT NULL,
    saved_amount REAL NOT NULL DEFAULT 0,
    deadline TEXT              -- nullable
  );
  ```
- [ ] ใส่หมวดหมู่เริ่มต้นใน `onCreate`: Food, Transportation, Shopping, Education, Entertainment, Others (expense) / Salary, Allowance, Part-time, Others (income)
- [ ] CRUD: insert / update / delete / query ของทุกตาราง
- [ ] Query สรุปที่ต้องใช้
  - [ ] รวมรายรับ/รายจ่ายของเดือน: `SELECT type, SUM(amount) FROM transactions WHERE date LIKE '2026-11%' GROUP BY type`
  - [ ] รายจ่ายแยกตามหมวด (ใช้ทำ pie chart): `JOIN categories ... GROUP BY category_id`
  - [ ] รายจ่ายรายเดือนย้อนหลัง 6 เดือน (ใช้ทำ bar chart): `GROUP BY substr(date,1,7)`
  - [ ] ค้นหา/กรอง: `WHERE note LIKE ? AND type = ? AND category_id = ? AND date BETWEEN ? AND ?`
- [ ] ตัดสินใจ: ลบหมวดที่มีรายการใช้อยู่ → ไม่ให้ลบ หรือย้ายรายการไป "Others"

## Phase 4 — หน้าจอ / Feature (ตาม proposal ทั้ง 8 ข้อ)

### F1. Income & Expense Tracking — หน้า Add/Edit Transaction
- [ ] สลับ Income / Expense (`SegmentedButton` หรือ `ToggleButtons`)
- [ ] ช่องจำนวนเงิน (`TextFormField`, keyboard ตัวเลข), validate > 0
- [ ] เลือกหมวด (Dropdown/Grid ไอคอน) — แสดงเฉพาะหมวดของ type ที่เลือก
- [ ] เลือกวันที่ (`showDatePicker`), โน้ต
- [ ] ปุ่ม Save → insert หรือ update (ถ้าเปิดมาจากโหมดแก้ไข)
- [ ] ลบ: ปัดซ้ายใน list (`Dismissible`) + ถามยืนยัน (`AlertDialog`)

### F2. Category Management — หน้า Categories
- [ ] list หมวดแยก income / expense
- [ ] เพิ่ม/แก้ไข: ชื่อ, เลือกไอคอนจากชุดที่กำหนดไว้, เลือกสี pastel
- [ ] ลบ (ตามกฎที่ตัดสินใจใน Phase 3)

### F3. Dashboard — หน้า Home
- [ ] การ์ดยอดคงเหลือ (Total balance = รายรับทั้งหมด − รายจ่ายทั้งหมด)
- [ ] รายรับ / รายจ่าย ของเดือนนี้
- [ ] งบคงเหลือของเดือน + `LinearProgressIndicator` (เปลี่ยนสีเมื่อเกิน 80% / 100%)
- [ ] รายการล่าสุด 5 รายการ + ปุ่ม "ดูทั้งหมด"
- [ ] รีเฟรชข้อมูลทุกครั้งที่กลับมาจากหน้าเพิ่ม/แก้ไข (`await Navigator.push(...)` แล้ว reload)

### F4. Transaction History — หน้า History
- [ ] list ทั้งหมด เรียงวันที่ใหม่→เก่า, จัดกลุ่มตามวัน
- [ ] ช่องค้นหา (ค้นจาก note / ชื่อหมวด)
- [ ] ตัวกรอง: type, หมวด, เดือน/ช่วงวันที่ (bottom sheet)
- [ ] แตะรายการ → ไปหน้า Edit

### F5. Budget Planning — หน้า Budget
- [ ] ตั้งงบรวมต่อเดือน (insert หรือ update ตาม `month`)
- [ ] แสดง ใช้ไป / งบ / เหลือ / %
- [ ] (ถ้ามีเวลา) งบแยกตามหมวด — **ไม่ได้สัญญาใน proposal ไม่ต้องทำก็ได้**

### F6. Financial Statistics — หน้า Stats (fl_chart)
- [ ] เลือกเดือน (ลูกศร ◀ ▶)
- [ ] `PieChart` รายจ่ายแยกหมวด + legend เป็น %
- [ ] `BarChart` รายจ่ายย้อนหลัง 6 เดือน (หรือ รายรับ vs รายจ่าย)
- [ ] กรณีไม่มีข้อมูล → แสดง empty state แทนกราฟว่าง

### F7. Savings Goals — หน้า Goals
- [ ] list เป้าหมาย + progress bar (saved / target)
- [ ] เพิ่ม/แก้ไข/ลบ เป้าหมาย (ชื่อ, เป้า, deadline)
- [ ] ปุ่ม "เพิ่มเงินออม" → บวก `saved_amount`
- [ ] ครบเป้า → แสดง badge/ข้อความยินดี 🎉

### F8. Budget Notifications — flutter_local_notifications
- [ ] `NotificationService.init()` ใน `main()` (ต้อง `WidgetsFlutterBinding.ensureInitialized()` ก่อน)
- [ ] ขอ permission (Android 13+ ต้องขอ `POST_NOTIFICATIONS`, iOS ขอตอน init)
- [ ] Android: เปิด core library desugaring ใน `android/app/build.gradle(.kts)` ตาม README ของ package (ไม่งั้น build ไม่ผ่าน)
- [ ] Logic แบบ basic: หลังบันทึกรายจ่ายทุกครั้ง คำนวณ % ของงบเดือนนี้ → ถ้าข้าม 80% หรือ 100% เป็นครั้งแรกในเดือนนั้น → `show()` แจ้งเตือนทันที
  (ไม่ต้องทำ scheduled/background notification)
- [ ] กันแจ้งซ้ำ: เก็บว่าเดือนนี้แจ้งไปแล้วระดับไหน (เพิ่มคอลัมน์ `notified_level` ในตาราง budgets)

## Phase 5 — ของที่ต้องมีทุกหน้า

- [ ] format เงิน: `NumberFormat.currency(locale: 'th_TH', symbol: '฿')`
- [ ] format วันที่: `DateFormat('d MMM yyyy')`
- [ ] validate ฟอร์มทุกฟอร์ม (`Form` + `GlobalKey<FormState>`)
- [ ] empty state (ยังไม่มีรายการ / ยังไม่ตั้งงบ / ยังไม่มีเป้าหมาย)
- [ ] `SnackBar` หลัง save/delete
- [ ] icon แอป + ชื่อแอป "Bloomie" (Android `AndroidManifest.xml` label, iOS `Info.plist` CFBundleDisplayName)

## Phase 6 — Testing

- [ ] ทดสอบด้วยมือตาม checklist: เพิ่ม/แก้/ลบ ทุก feature, ปิดแอปแล้วเปิดใหม่ข้อมูลยังอยู่
- [ ] ทดสอบ edge case: ไม่มีข้อมูล, จำนวนเงินมาก, ข้ามเดือน, งบ = 0
- [ ] เขียน unit test เล็กๆ สำหรับฟังก์ชันคำนวณ (% งบ, ยอดคงเหลือ) — proposal เขียนไว้ว่า "tested"
- [ ] `flutter analyze` ไม่มี error
- [ ] build จริง: `flutter build apk` ลองลงมือถือ

## Phase 7 — ส่งงานสุดท้าย (เช็คกับอาจารย์ว่าต้องส่งอะไรบ้าง)

- [ ] ใส่ข้อมูลตัวอย่าง (seed) ไว้ใช้ตอน demo จะได้มีกราฟสวยๆ
- [ ] Final report / slide / วิดีโอ demo (แล้วแต่อาจารย์กำหนด)
- [ ] README: วิธีรัน, screenshot, สมาชิก
- [ ] ซ้อม demo: เตรียมอธิบาย DB schema, การทำงานของ sqflite, การคำนวณงบ, notification

---

## แบ่งงาน 3 คน (ตัวอย่าง)

| คน | งาน |
|---|---|
| A | Setup, DB + model ทั้งหมด (Phase 3), Budget + Notification (F5, F8) |
| B | Theme, Add/Edit, History, Categories (F1, F2, F4) |
| C | Dashboard, Stats + charts, Savings Goals (F3, F6, F7) |

ให้ A ทำ openBloomieDatabase() (Step 1–3) ให้เสร็จก่อน คนอื่นทำ UI ด้วยข้อมูลปลอมไปก่อนได้

## ลำดับที่แนะนำ (ถ้าทำเองคนเดียว)

1. Setup → DB + model → Add transaction → Home แสดงรายการ (**ได้แอปที่ใช้งานได้จริงตั้งแต่ตรงนี้**)
2. Edit/Delete → History + search/filter → Categories
3. Budget → Dashboard ครบ → Stats (charts)
4. Savings Goals → Notifications (ยากสุดเรื่อง config เก็บไว้ท้าย)
5. ขัด UI pastel → Testing → เตรียม demo
