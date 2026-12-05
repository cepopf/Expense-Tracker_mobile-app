-- =============================================================================
--  Bloomie — SQLite database schema
-- =============================================================================
--  ไฟล์นี้เป็นสำเนาของ SQL ที่แอปรันจริงใน lib/main.dart -> openBloomieDatabase()
--  แอปสร้างตารางเองตอนเปิดครั้งแรก (onCreate) ไม่ต้องรันไฟล์นี้ก่อนใช้แอป
--  ใช้ไฟล์นี้เพื่อดูโครงสร้าง หรือสร้าง DB ทดลองด้วยคำสั่ง:
--      sqlite3 bloomie.db < database/schema.sql
--
--  Database: bloomie.db (version 1)
--  วันที่เก็บเป็น TEXT รูปแบบ 'yyyy-MM-dd' และเดือนเป็น 'yyyy-MM'
-- =============================================================================

PRAGMA foreign_keys = ON;

-- หมวดหมู่รายรับ / รายจ่าย
CREATE TABLE categories (
  id    INTEGER PRIMARY KEY AUTOINCREMENT,
  name  TEXT    NOT NULL,
  type  TEXT    NOT NULL CHECK (type IN ('income', 'expense')),
  icon  TEXT    NOT NULL,
  color INTEGER NOT NULL
);

-- รายการรายรับ / รายจ่าย
CREATE TABLE transactions (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  type        TEXT    NOT NULL CHECK (type IN ('income', 'expense')),
  amount      REAL    NOT NULL CHECK (amount > 0),
  category_id INTEGER NOT NULL,
  note        TEXT,
  date        TEXT    NOT NULL,
  FOREIGN KEY (category_id) REFERENCES categories (id)
);

-- งบประมาณรายเดือน (1 เดือน = 1 แถว)
-- notified_level: 0 = ยังไม่เตือน, 80 = เตือนใช้ไป 80% แล้ว, 100 = เตือนเกินงบแล้ว
CREATE TABLE budgets (
  id             INTEGER PRIMARY KEY AUTOINCREMENT,
  month          TEXT    NOT NULL UNIQUE,
  amount         REAL    NOT NULL CHECK (amount >= 0),
  notified_level INTEGER NOT NULL DEFAULT 0
);

-- เป้าหมายการออม
CREATE TABLE savings_goals (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  name          TEXT    NOT NULL,
  target_amount REAL    NOT NULL CHECK (target_amount > 0),
  saved_amount  REAL    NOT NULL DEFAULT 0,
  deadline      TEXT
);

-- =============================================================================
--  หมวดเริ่มต้น 12 หมวด (ตรงกับ defaultCategories ใน lib/main.dart)
--  color = ค่าสี ARGB เป็นเลขฐานสิบ (เช่น 0xFFFFE1D3 = 4294959571)
-- =============================================================================

INSERT INTO categories (name, type, icon, color) VALUES
  ('Food',           'expense', 'food',          4294959571),  -- 0xFFFFE1D3
  ('Transportation', 'expense', 'transport',     4293518330),  -- 0xFFE9E3FA
  ('Shopping',       'expense', 'shopping',      4294762730),  -- 0xFFFCE0EA
  ('Education',      'expense', 'education',     4294963650),  -- 0xFFFFF1C2
  ('Entertainment',  'expense', 'entertainment', 4292669183),  -- 0xFFDCEEFF
  ('Health',         'expense', 'health',        4292408295),  -- 0xFFD8F3E7
  ('Bills',          'expense', 'bills',         4293782246),  -- 0xFFEDEAE6
  ('Others',         'expense', 'others',        4294045168),  -- 0xFFF1EDF0
  ('Allowance',      'income',  'allowance',     4292408295),  -- 0xFFD8F3E7
  ('Salary',         'income',  'salary',        4292669183),  -- 0xFFDCEEFF
  ('Part-time',      'income',  'parttime',      4294963650),  -- 0xFFFFF1C2
  ('Others',         'income',  'others',        4294045168);  -- 0xFFF1EDF0
