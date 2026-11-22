import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'notifications.dart';
import 'pages/main_page.dart';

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

/// เปิด DB (สร้างตาราง + หมวดเริ่มต้นตอนเปิดครั้งแรก)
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
//  สี + ไอคอน (ตรงกับ Style guide ใน mockup)
// =============================================================================

class AppColors {
  static const background = Color(0xFFFFF8FA); // พื้นหลังทุกหน้า (ชมพูอ่อนมาก)
  static const white = Color(0xFFFFFFFF); // การ์ด
  static const primary = Color(0xFFE8709A); // ปุ่มหลัก, ปุ่ม +
  static const balanceCard = Color(0xFFF7B6CC); // การ์ดยอดเงินหน้า Home
  static const pinkText = Color(0xFFA8325E); // ตัวหนังสือสีชมพูเข้ม
  static const text = Color(0xFF3A2A33); // ตัวหนังสือหลัก
  static const muted = Color(0xFF7A6670); // ตัวหนังสือรอง
  static const income = Color(0xFF1D7350); // รายรับ (เขียว)
  static const expense = Color(0xFFB23A2E); // รายจ่าย (แดง)
  static const border = Color(0xFFF3E3EA); // เส้นขอบการ์ด
  static const progressBg = Color(0xFFF6EAF0); // พื้นหลังแถบ progress

  // สีพาสเทล (พื้นหลังการ์ด / กล่อง)
  static const pink = Color(0xFFFCE0EA);
  static const mint = Color(0xFFD8F3E7);
  static const peach = Color(0xFFFFE1D3);
  static const lavender = Color(0xFFE9E3FA);
  static const butter = Color(0xFFFFF1C2);

  // สีเข้มขึ้นมาหน่อย (แถบ progress / กราฟ)
  static const mintBar = Color(0xFF7FCBA8);
  static const butterBar = Color(0xFFF2CF63);
  static const lavenderBar = Color(0xFFB3A2EE);
  static const peachBar = Color(0xFFF4A27E);
  static const skyBar = Color(0xFF8EC3F0);
  static const roseBar = Color(0xFFF29BBA);
}

/// สีของกราฟวงกลม (ใช้วนตามลำดับหมวด)
const List<Color> chartColors = [
  AppColors.peachBar,
  AppColors.lavenderBar,
  AppColors.roseBar,
  AppColors.butterBar,
  AppColors.skyBar,
  AppColors.mintBar,
];

/// คอลัมน์ icon ใน DB เก็บเป็น key เช่น 'food' -> แปลงเป็นไอคอนด้วย map นี้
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

/// สีพื้นหลังหมวด (คอลัมน์ color ใน DB) -> สีไอคอนที่เข้มกว่า (อ่านง่าย)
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

/// สีพื้นหลังของหมวด (ไม่มีค่า = เทา)
Color backgroundFor(Object? color) {
  if (color == null) {
    return const Color(0xFFF1EDF0);
  }
  return Color(color as int);
}

/// สีไอคอนของหมวด
Color foregroundFor(Object? color) {
  final c = categoryForeground[color];
  if (c == null) {
    return AppColors.text;
  }
  return c;
}

/// กล่องไอคอนหมวด (สี่เหลี่ยมมุมมน สีพาสเทล + ไอคอนสีเข้ม) ใช้หลายหน้า
Widget categoryIconBox(Object? icon, Object? color, double size) {
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: backgroundFor(color),
      borderRadius: BorderRadius.circular(size / 3),
    ),
    child: Icon(iconFor(icon), color: foregroundFor(color), size: size / 2),
  );
}

/// สีของ "ใช้ไป xx%": เขียว (ปกติ), ส้ม (80%+), แดง (100%+)
Color budgetColor(double percent) {
  if (percent >= 100) {
    return AppColors.expense;
  }
  if (percent >= 80) {
    return const Color(0xFF8A5A00);
  }
  return AppColors.income;
}

/// สีของแถบ progress งบ: เขียว (ปกติ), เหลือง (80%+), แดง (100%+)
Color budgetBarColor(double percent) {
  if (percent >= 100) {
    return const Color(0xFFE57373);
  }
  if (percent >= 80) {
    return AppColors.butterBar;
  }
  return AppColors.mintBar;
}

/// กล่องสีขาวมุมมน มีเส้นขอบ (การ์ดหลักของทุกหน้า)
BoxDecoration whiteCard() {
  return BoxDecoration(
    color: AppColors.white,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: AppColors.border),
  );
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
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
        ),
        scaffoldBackgroundColor: AppColors.background,
        // แถบบนทุกหน้า: สีเดียวกับพื้นหลัง ตัวหนังสือเข้ม
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.text,
          elevation: 0,
          titleTextStyle: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.text,
          ),
        ),
        // ช่องกรอกทุกช่อง: พื้นขาว มุมมน มีเส้นขอบ
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border),
          ),
        ),
        // ปุ่ม ElevatedButton ทุกปุ่ม: ชมพูสด ตัวหนังสือขาว มุมมน สูง 54
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(0, 54),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            textStyle: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        // ปุ่ม + ลอย: ชมพูสด วงกลม
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: CircleBorder(),
        ),
      ),
      home: const StartPage(),
    );
  }
}

/// หน้าแรกสุด: เปิด DB ครั้งเดียว เสร็จแล้วไปหน้า MainPage (ที่มีเมนูล่าง)
/// แล้วส่ง Database ตัวเดียวกันให้ทุกหน้า (เหมือน Quiz 4 Q1)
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
      return MainPage(database: _db!);
    }
    // ยังเปิด DB ไม่เสร็จ (หรือเปิดไม่ได้)
    return Scaffold(
      body: Center(child: Text(_error ?? 'Opening database...')),
    );
  }
}
