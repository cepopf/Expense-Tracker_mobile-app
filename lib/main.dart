import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'pages/budget_page.dart';
import 'pages/categories_page.dart';
import 'pages/goals_page.dart';
import 'pages/history_page.dart';
import 'pages/home_page.dart';
import 'pages/stats_page.dart';
import 'pages/transaction_form_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }
  runApp(const BloomieApp());
}

// =============================================================================
//  DATABASE
// =============================================================================

const String dbName = 'bloomie.db';
const int dbVersion = 1;

/// TODO
Future<Database> openBloomieDatabase({String? path}) async {
  final dbPath = await getDatabasesPath();
  final dbFile = path ?? p.join(dbPath, 'bloomie.db');

  return await openDatabase(
    dbFile,
    version: 1,
    onConfigure: (db) async {
      await db.execute('PRAGMA foreign_keys = ON');
    },
    onCreate: (db, version) async {
      await db.execute(createCategoriesTable);
      await db.execute(createTransactionsTable);
      await db.execute(createBudgetsTable);
      await db.execute(createSavingsGoalsTable);

      for (final c in defaultCategories) {
        await db.insert('categories', c);
      }
    },
  );
}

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

/// เอาไปวนลูป db.execute() ใน onCreate
const List<String> allCreateStatements = [
  createCategoriesTable,
  createTransactionsTable,
  createBudgetsTable,
  createSavingsGoalsTable,
];

/// หมวดเริ่มต้น 12 หมวด (insert ใน onCreate) — key = ชื่อคอลัมน์
const List<Map<String, Object>> defaultCategories = [
  {'name': 'Food', 'type': 'expense', 'icon': 'food', 'color': 0xFFFFE1D3},
  {
    'name': 'Transportation',
    'type': 'expense',
    'icon': 'transport',
    'color': 0xFFE9E3FA,
  },
  {
    'name': 'Shopping',
    'type': 'expense',
    'icon': 'shopping',
    'color': 0xFFFCE0EA,
  },
  {
    'name': 'Education',
    'type': 'expense',
    'icon': 'education',
    'color': 0xFFFFF1C2,
  },
  {
    'name': 'Entertainment',
    'type': 'expense',
    'icon': 'entertainment',
    'color': 0xFFDCEEFF,
  },
  {'name': 'Health', 'type': 'expense', 'icon': 'health', 'color': 0xFFD8F3E7},
  {'name': 'Bills', 'type': 'expense', 'icon': 'bills', 'color': 0xFFEDEAE6},
  {'name': 'Others', 'type': 'expense', 'icon': 'others', 'color': 0xFFF1EDF0},
  {
    'name': 'Allowance',
    'type': 'income',
    'icon': 'allowance',
    'color': 0xFFD8F3E7,
  },
  {'name': 'Salary', 'type': 'income', 'icon': 'salary', 'color': 0xFFDCEEFF},
  {
    'name': 'Part-time',
    'type': 'income',
    'icon': 'parttime',
    'color': 0xFFFFF1C2,
  },
  {'name': 'Others', 'type': 'income', 'icon': 'others', 'color': 0xFFF1EDF0},
];

// =============================================================================
//  FORMAT (วันที่/เงิน)
// =============================================================================

/// DateTime -> '2026-11-21'  (ใช้ตอน insert ลงคอลัมน์ date)
String dateKey(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

/// DateTime -> '2026-11'  (ใช้กับคอลัมน์ month ของ budgets / ค้นหารายการทั้งเดือน: date LIKE '2026-11%')
String monthKey(DateTime d) => DateFormat('yyyy-MM').format(d);

/// 1234.5 -> '฿1,234.50'
String formatMoney(num v) => NumberFormat.currency(
  locale: 'th_TH',
  symbol: '฿',
  decimalDigits: 2,
).format(v);

/// '2026-11-21' -> '21 Nov 2026'
String formatDate(String date) =>
    DateFormat('d MMM yyyy').format(DateTime.parse(date));

/// ตัวเลขจาก SQLite อาจเป็น int หรือ double -> แปลงเป็น double เสมอ (null = 0)
double toDouble(Object? v) => (v as num?)?.toDouble() ?? 0;

// =============================================================================
//  THEME + สี/ไอคอนหมวด (ตรงกับ Style guide ใน mockup)
// =============================================================================

class AppColors {
  static const background = Color(0xFFFFF8FA);
  static const surface = Color(0xFFFFFFFF);
  static const primary = Color(0xFFE8709A);
  static const balanceCard = Color(0xFFF7B6CC);
  static const pinkText = Color(0xFFA8325E);
  static const text = Color(0xFF3A2A33);
  static const muted = Color(0xFF7A6670);
  static const income = Color(0xFF1D7350);
  static const expense = Color(0xFFB23A2E);
  static const border = Color(0xFFF3E3EA);
  static const progressBg = Color(0xFFF6EAF0);
  static const mint = Color(0xFF7FCBA8);
  static const butter = Color(0xFFF2CF63);
  static const lavender = Color(0xFFB3A2EE);
  static const peach = Color(0xFFF4A27E);
  static const sky = Color(0xFF8EC3F0);
  static const rose = Color(0xFFF29BBA);
}

/// คอลัมน์ icon ใน DB เก็บเป็น key เช่น 'food' -> แปลงเป็น IconData ด้วย map นี้
/// (ห้ามเก็บ IconData.codePoint ลง DB เพราะ flutter build จะ error เรื่อง tree shaking)
const Map<String, IconData> categoryIcons = {
  'food': Icons.restaurant_rounded,
  'transport': Icons.directions_bus_rounded,
  'shopping': Icons.shopping_bag_rounded,
  'education': Icons.menu_book_rounded,
  'entertainment': Icons.movie_rounded,
  'health': Icons.favorite_rounded,
  'bills': Icons.receipt_long_rounded,
  'allowance': Icons.wallet_rounded,
  'salary': Icons.payments_rounded,
  'parttime': Icons.work_rounded,
  'others': Icons.more_horiz_rounded,
};

IconData iconFor(Object? key) => categoryIcons[key] ?? Icons.more_horiz_rounded;

/// สีพื้นหลังหมวด (คอลัมน์ color) -> สีไอคอนที่เข้มกว่า
const Map<int, Color> categoryForeground = {
  0xFFFFE1D3: Color(0xFFA6461B),
  0xFFE9E3FA: Color(0xFF5B47A8),
  0xFFFCE0EA: Color(0xFFA8325E),
  0xFFFFF1C2: Color(0xFF8A5A00),
  0xFFDCEEFF: Color(0xFF2A5F97),
  0xFFD8F3E7: Color(0xFF1D7350),
  0xFFEDEAE6: Color(0xFF5E554C),
  0xFFF1EDF0: Color(0xFF6B5A63),
};

Color foregroundFor(Object? color) =>
    categoryForeground[color] ?? AppColors.text;

ThemeData buildAppTheme() => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    surface: AppColors.surface,
  ),
  scaffoldBackgroundColor: AppColors.background,
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.background,
    foregroundColor: AppColors.text,
    elevation: 0,
  ),
);

// =============================================================================
//  APP
// =============================================================================

class BloomieApp extends StatelessWidget {
  const BloomieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bloomie',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const StartPage(),
    );
  }
}

/// หน้าแรกชั่วคราว (เหมือน HomePage ของ Quiz 4 Q1): เปิด DB แล้วมีปุ่มไปทุกหน้า
/// พอทำหน้าจอจริงเสร็จ ค่อยเปลี่ยนเป็นหน้าที่มี BottomNavigationBar ตาม mockup
class StartPage extends StatefulWidget {
  const StartPage({super.key});

  @override
  State<StartPage> createState() => _StartPageState();
}

class _StartPageState extends State<StartPage> {
  Database? _db;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initDatabase();
  }

  Future<void> _initDatabase() async {
    try {
      final db = await openBloomieDatabase();
      setState(() => _db = db);
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  void _open(Widget Function(Database db) builder) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => builder(_db!)));
  }

  @override
  Widget build(BuildContext context) {
    final db = _db;
    return Scaffold(
      appBar: AppBar(title: const Text('Bloomie')),
      body: db == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  _error ?? 'Opening database...',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final (label, builder)
                    in <(String, Widget Function(Database))>[
                      ('Home / Dashboard', (d) => HomePage(database: d)),
                      (
                        'Add transaction',
                        (d) => TransactionFormPage(database: d),
                      ),
                      ('History', (d) => HistoryPage(database: d)),
                      ('Statistics', (d) => StatsPage(database: d)),
                      ('Savings goals', (d) => GoalsPage(database: d)),
                      ('Budget', (d) => BudgetPage(database: d)),
                      ('Categories', (d) => CategoriesPage(database: d)),
                    ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: FilledButton(
                      onPressed: () => _open(builder),
                      child: Text(label),
                    ),
                  ),
              ],
            ),
    );
  }
}
