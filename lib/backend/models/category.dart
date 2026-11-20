import 'transaction_type.dart';

/// หมวดหมู่ เช่น Food, Transportation, Salary
/// ตรงกับตาราง `categories`
class Category {
  final int? id; // null = ยังไม่เคยบันทึกลง DB (SQLite จะสร้าง id ให้ตอน insert)
  final String name;
  final TransactionType type;
  final String icon; // key ของไอคอน เช่น 'food' (ดู lib/core/category_style.dart)
  final int color; // สีพื้นหลัง pastel เก็บเป็น int เช่น 0xFFFFE1D3

  const Category({
    this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
  });

  /// object -> Map สำหรับส่งเข้า db.insert / db.update
  /// key ต้องตรงกับชื่อคอลัมน์ในตาราง
  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'type': type.name,
        'icon': icon,
        'color': color,
      };

  /// Map ที่ได้จาก db.query -> object
  factory Category.fromMap(Map<String, Object?> map) => Category(
        id: map['id'] as int?,
        name: map['name'] as String,
        type: TransactionType.fromName(map['type'] as String),
        icon: map['icon'] as String,
        color: map['color'] as int,
      );

  Category copyWith({int? id, String? name, String? icon, int? color}) =>
      Category(
        id: id ?? this.id,
        name: name ?? this.name,
        type: type,
        icon: icon ?? this.icon,
        color: color ?? this.color,
      );

  @override
  String toString() => 'Category($id, $name, ${type.name})';
}
