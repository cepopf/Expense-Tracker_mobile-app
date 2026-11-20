import 'package:intl/intl.dart';

// ---------- รูปแบบที่ใช้เก็บลง DB ----------

/// DateTime -> 'yyyy-MM-dd' (เก็บในคอลัมน์ date)
String dateKey(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

/// DateTime -> 'yyyy-MM' (เก็บในคอลัมน์ month ของ budgets / ใช้ค้นหารายการทั้งเดือน)
String monthKey(DateTime d) => DateFormat('yyyy-MM').format(d);

// ---------- รูปแบบที่ใช้แสดงผลบนหน้าจอ ----------

final _money = NumberFormat.currency(locale: 'th_TH', symbol: '฿', decimalDigits: 2);
final _moneyShort = NumberFormat.currency(locale: 'th_TH', symbol: '฿', decimalDigits: 0);

/// 1234.5 -> '฿1,234.50'
String formatMoney(double v) => _money.format(v);

/// 1234.5 -> '฿1,235' (ไม่มีทศนิยม ใช้ในการ์ดเล็กๆ)
String formatMoneyShort(double v) => _moneyShort.format(v);

/// วันที่ -> '21 Nov 2026'
String formatDate(DateTime d) => DateFormat('d MMM yyyy').format(d);

/// '2026-11' -> 'November 2026'
String formatMonth(String month) =>
    DateFormat('MMMM yyyy').format(DateTime.parse('$month-01'));
