/// ประเภทของรายการ: รายรับ หรือ รายจ่าย
/// เก็บลง DB เป็นข้อความ 'income' / 'expense' (ใช้ `.name`)
enum TransactionType {
  income,
  expense;

  /// แปลงข้อความจาก DB กลับเป็น enum เช่น 'income' -> TransactionType.income
  static TransactionType fromName(String name) =>
      TransactionType.values.byName(name);
}
