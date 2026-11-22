import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'notifications.dart';
import 'pages/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }
  // Set up local notifications once when the app starts (skipped on web)
  await initNotifications();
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
//  ICONS + COLORS
// =============================================================================

/// Pastel colors used for cards and backgrounds
class AppColors {
  static const primary = Color(0xFFE8709A); // bright pink (buttons)
  static const background = Color(0xFFFFF8FA); // very light pink (page)
  static const pink = Color(0xFFFCE0EA);
  static const mint = Color(0xFFD8F3E7);
  static const peach = Color(0xFFFFE1D3);
  static const lavender = Color(0xFFE9E3FA);
  static const butter = Color(0xFFFFF1C2);
}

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

/// Color of the "Used xx%" text: green (normal), orange (80%+), red (100%+)
Color budgetColor(double percent) {
  if (percent >= 100) {
    return Colors.red;
  }
  if (percent >= 80) {
    return Colors.orange;
  }
  return Colors.green;
}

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
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
        scaffoldBackgroundColor: AppColors.background,
        // All ElevatedButtons: bright pink with white text
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
        ),
      ),
      home: const StartPage(),
    );
  }
}

/// First screen: opens the database once, then shows HomePage.
/// The same Database object is passed to every page.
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
      setState(() {
        _db = db;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_db != null) {
      return HomePage(database: _db!);
    }
    // Still opening the database (or it failed)
    return Scaffold(
      body: Center(child: Text(_error ?? 'Opening database...')),
    );
  }
}