// class เล็กๆ สำหรับเก็บผลลัพธ์ของ query สรุปยอด (ไม่ใช่ตารางใน DB)

/// ยอดรวมรายรับ/รายจ่ายของ 1 เดือน (ใช้ในหน้า Home และ Budget)
class MonthSummary {
  final double income;
  final double expense;

  const MonthSummary({required this.income, required this.expense});

  double get balance => income - expense;

  @override
  String toString() => 'MonthSummary(income: $income, expense: $expense)';
}

/// ยอดรายจ่ายของ 1 หมวด (ใช้ทำ PieChart หน้า Stats)
class CategoryTotal {
  final int categoryId;
  final String name;
  final int color;
  final double total;

  const CategoryTotal({
    required this.categoryId,
    required this.name,
    required this.color,
    required this.total,
  });

  @override
  String toString() => 'CategoryTotal($name, $total)';
}

/// ยอดรวมของ 1 เดือน (ใช้ทำ BarChart ย้อนหลัง 6 เดือน)
class MonthTotal {
  final String month; // 'yyyy-MM'
  final double income;
  final double expense;

  const MonthTotal({
    required this.month,
    required this.income,
    required this.expense,
  });

  @override
  String toString() => 'MonthTotal($month, +$income, -$expense)';
}
