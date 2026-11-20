import '../../core/format.dart';

/// เป้าหมายการออม ตรงกับตาราง `savings_goals`
class SavingsGoal {
  final int? id;
  final String name;
  final double targetAmount;
  final double savedAmount;
  final DateTime? deadline; // ไม่บังคับ

  const SavingsGoal({
    this.id,
    required this.name,
    required this.targetAmount,
    this.savedAmount = 0,
    this.deadline,
  });

  /// ความคืบหน้า 0.0 - 1.0 (เอาไปใส่ LinearProgressIndicator ได้เลย)
  double get progress =>
      targetAmount <= 0 ? 0 : (savedAmount / targetAmount).clamp(0.0, 1.0);

  bool get isCompleted => savedAmount >= targetAmount;

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'target_amount': targetAmount,
        'saved_amount': savedAmount,
        'deadline': deadline == null ? null : dateKey(deadline!),
      };

  factory SavingsGoal.fromMap(Map<String, Object?> map) => SavingsGoal(
        id: map['id'] as int?,
        name: map['name'] as String,
        targetAmount: (map['target_amount'] as num).toDouble(),
        savedAmount: (map['saved_amount'] as num).toDouble(),
        deadline: map['deadline'] == null
            ? null
            : DateTime.parse(map['deadline'] as String),
      );

  SavingsGoal copyWith({
    String? name,
    double? targetAmount,
    double? savedAmount,
    DateTime? deadline,
  }) =>
      SavingsGoal(
        id: id,
        name: name ?? this.name,
        targetAmount: targetAmount ?? this.targetAmount,
        savedAmount: savedAmount ?? this.savedAmount,
        deadline: deadline ?? this.deadline,
      );

  @override
  String toString() => 'SavingsGoal($id, $name, $savedAmount/$targetAmount)';
}
