import '../../core/format.dart';
import 'transaction_type.dart';

/// รายการรายรับ/รายจ่าย 1 รายการ ตรงกับตาราง `transactions`
///
/// ชื่อ class ไม่ใช้ `Transaction` เพราะชนกับ `Transaction` ของ sqflite
class TransactionModel {
  final int? id;
  final TransactionType type;
  final double amount; // เป็นบวกเสมอ ดูว่าบวก/ลบจาก type
  final int categoryId;
  final String? note;
  final DateTime date; // เก็บลง DB เป็น 'yyyy-MM-dd'

  // ---- ข้อมูลจากการ JOIN กับตาราง categories (ไม่ได้เก็บในตาราง transactions) ----
  // จะมีค่าเฉพาะตอน query แบบ JOIN เท่านั้น ใช้สำหรับแสดงผลใน list
  final String? categoryName;
  final String? categoryIcon;
  final int? categoryColor;

  const TransactionModel({
    this.id,
    required this.type,
    required this.amount,
    required this.categoryId,
    this.note,
    required this.date,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
  });

  bool get isExpense => type == TransactionType.expense;

  /// ส่งเข้า DB: ส่งเฉพาะคอลัมน์ของตาราง transactions (ไม่ส่ง field ที่ได้จาก JOIN)
  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'type': type.name,
        'amount': amount,
        'category_id': categoryId,
        'note': note,
        'date': dateKey(date),
      };

  /// รับจาก DB: ถ้า query แบบ JOIN และตั้งชื่อคอลัมน์ว่า
  /// category_name / category_icon / category_color ก็จะอ่านมาให้ด้วย
  factory TransactionModel.fromMap(Map<String, Object?> map) =>
      TransactionModel(
        id: map['id'] as int?,
        type: TransactionType.fromName(map['type'] as String),
        amount: (map['amount'] as num).toDouble(),
        categoryId: map['category_id'] as int,
        note: map['note'] as String?,
        date: DateTime.parse(map['date'] as String),
        categoryName: map['category_name'] as String?,
        categoryIcon: map['category_icon'] as String?,
        categoryColor: map['category_color'] as int?,
      );

  TransactionModel copyWith({
    int? id,
    TransactionType? type,
    double? amount,
    int? categoryId,
    String? note,
    DateTime? date,
  }) =>
      TransactionModel(
        id: id ?? this.id,
        type: type ?? this.type,
        amount: amount ?? this.amount,
        categoryId: categoryId ?? this.categoryId,
        note: note ?? this.note,
        date: date ?? this.date,
      );

  @override
  String toString() =>
      'TransactionModel($id, ${type.name}, $amount, cat=$categoryId, ${dateKey(date)})';
}
