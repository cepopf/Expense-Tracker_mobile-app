/// DB schema ของ Bloomie: ชื่อไฟล์ DB, คำสั่งสร้างตาราง และหมวดหมู่เริ่มต้น
///
/// ไฟล์นี้มีแค่ "ข้อมูล" (ข้อความ SQL) ไม่มีการเชื่อมต่อ DB
/// คนที่เอา SQL พวกนี้ไปรันจริงคือ database_helper.dart (ส่วนที่คุณเขียนเอง)
library;

const String dbName = 'bloomie.db';

/// ถ้าแก้ schema หลังจากลงแอปไปแล้ว ต้องเพิ่มเลขนี้ และเขียน onUpgrade
/// (ช่วงพัฒนา ใช้วิธีลบแอปออกจาก emulator แล้วลงใหม่แทนได้)
const int dbVersion = 1;

/// ชื่อตาราง เก็บเป็นค่าคงที่ จะได้ไม่พิมพ์ผิด
class Tables {
  static const categories = 'categories';
  static const transactions = 'transactions';
  static const budgets = 'budgets';
  static const savingsGoals = 'savings_goals';
}

// ---------------------------------------------------------------------------
// CREATE TABLE
// ---------------------------------------------------------------------------

const String createCategoriesTable = '''
CREATE TABLE categories (
  id    INTEGER PRIMARY KEY AUTOINCREMENT,
  name  TEXT    NOT NULL,
  type  TEXT    NOT NULL CHECK (type IN ('income', 'expense')),
  icon  TEXT    NOT NULL,
  color INTEGER NOT NULL
)
''';

const String createTransactionsTable = '''
CREATE TABLE transactions (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  type        TEXT    NOT NULL CHECK (type IN ('income', 'expense')),
  amount      REAL    NOT NULL CHECK (amount > 0),
  category_id INTEGER NOT NULL,
  note        TEXT,
  date        TEXT    NOT NULL,
  FOREIGN KEY (category_id) REFERENCES categories (id)
)
''';

const String createBudgetsTable = '''
CREATE TABLE budgets (
  id             INTEGER PRIMARY KEY AUTOINCREMENT,
  month          TEXT    NOT NULL UNIQUE,
  amount         REAL    NOT NULL CHECK (amount >= 0),
  notified_level INTEGER NOT NULL DEFAULT 0
)
''';

const String createSavingsGoalsTable = '''
CREATE TABLE savings_goals (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  name          TEXT    NOT NULL,
  target_amount REAL    NOT NULL CHECK (target_amount > 0),
  saved_amount  REAL    NOT NULL DEFAULT 0,
  deadline      TEXT
)
''';

/// index ช่วยให้ค้นหาตามวันที่/หมวดเร็วขึ้น (ไม่ใส่ก็ทำงานได้)
const String createTransactionsDateIndex =
    'CREATE INDEX idx_transactions_date ON transactions (date)';

/// รวมทุกคำสั่งไว้ใน list เดียว เอาไปวนลูป db.execute() ได้เลย
const List<String> allCreateStatements = [
  createCategoriesTable,
  createTransactionsTable,
  createBudgetsTable,
  createSavingsGoalsTable,
  createTransactionsDateIndex,
];

// ---------------------------------------------------------------------------
// หมวดหมู่เริ่มต้น (insert ตอนสร้าง DB ครั้งแรก)
// key ของแต่ละ Map = ชื่อคอลัมน์ในตาราง categories
// สีตรงกับ Style guide ใน mockup
// ---------------------------------------------------------------------------

const List<Map<String, Object>> defaultCategories = [
  // expense (8)
  {'name': 'Food', 'type': 'expense', 'icon': 'food', 'color': 0xFFFFE1D3},
  {'name': 'Transportation', 'type': 'expense', 'icon': 'transport', 'color': 0xFFE9E3FA},
  {'name': 'Shopping', 'type': 'expense', 'icon': 'shopping', 'color': 0xFFFCE0EA},
  {'name': 'Education', 'type': 'expense', 'icon': 'education', 'color': 0xFFFFF1C2},
  {'name': 'Entertainment', 'type': 'expense', 'icon': 'entertainment', 'color': 0xFFDCEEFF},
  {'name': 'Health', 'type': 'expense', 'icon': 'health', 'color': 0xFFD8F3E7},
  {'name': 'Bills', 'type': 'expense', 'icon': 'bills', 'color': 0xFFEDEAE6},
  {'name': 'Others', 'type': 'expense', 'icon': 'others', 'color': 0xFFF1EDF0},
  // income (4)
  {'name': 'Allowance', 'type': 'income', 'icon': 'allowance', 'color': 0xFFD8F3E7},
  {'name': 'Salary', 'type': 'income', 'icon': 'salary', 'color': 0xFFDCEEFF},
  {'name': 'Part-time', 'type': 'income', 'icon': 'parttime', 'color': 0xFFFFF1C2},
  {'name': 'Others', 'type': 'income', 'icon': 'others', 'color': 0xFFF1EDF0},
];
