/// งบประมาณรวมของ 1 เดือน ตรงกับตาราง `budgets`
/// 1 เดือนมีได้แค่ 1 แถว (คอลัมน์ month เป็น UNIQUE)
class Budget {
  final int? id;
  final String month; // 'yyyy-MM' เช่น '2026-11' (ใช้ monthKey() ใน core/format.dart)
  final double amount;

  /// แจ้งเตือนเดือนนี้ไปแล้วถึงระดับไหน: 0 = ยังไม่แจ้ง, 80 = แจ้ง 80% แล้ว, 100 = แจ้ง 100% แล้ว
  /// ใช้กันไม่ให้แจ้งเตือนซ้ำทุกครั้งที่เพิ่มรายจ่าย
  final int notifiedLevel;

  const Budget({
    this.id,
    required this.month,
    required this.amount,
    this.notifiedLevel = 0,
  });

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'month': month,
        'amount': amount,
        'notified_level': notifiedLevel,
      };

  factory Budget.fromMap(Map<String, Object?> map) => Budget(
        id: map['id'] as int?,
        month: map['month'] as String,
        amount: (map['amount'] as num).toDouble(),
        notifiedLevel: map['notified_level'] as int? ?? 0,
      );

  Budget copyWith({double? amount, int? notifiedLevel}) => Budget(
        id: id,
        month: month,
        amount: amount ?? this.amount,
        notifiedLevel: notifiedLevel ?? this.notifiedLevel,
      );

  @override
  String toString() => 'Budget($month, $amount, notified=$notifiedLevel)';
}
