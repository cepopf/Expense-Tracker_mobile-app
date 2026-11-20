import 'package:bloomie/backend/models/budget.dart';
import 'package:bloomie/backend/models/category.dart';
import 'package:bloomie/backend/models/savings_goal.dart';
import 'package:bloomie/backend/models/transaction_model.dart';
import 'package:bloomie/backend/models/transaction_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Category toMap / fromMap', () {
    const c = Category(id: 1, name: 'Food', type: TransactionType.expense, icon: 'food', color: 0xFFFFE1D3);
    final back = Category.fromMap(c.toMap());
    expect(back.name, 'Food');
    expect(back.type, TransactionType.expense);
    expect(c.toMap()['type'], 'expense');
  });

  test('TransactionModel เก็บวันที่เป็น yyyy-MM-dd', () {
    final t = TransactionModel(
        type: TransactionType.income, amount: 3000, categoryId: 9, date: DateTime(2026, 11, 1, 15, 30));
    expect(t.toMap()['date'], '2026-11-01');
    expect(t.toMap().containsKey('id'), isFalse, reason: 'id = null ไม่ต้องส่ง ให้ SQLite สร้างเอง');
    final back = TransactionModel.fromMap({...t.toMap(), 'id': 5});
    expect(back.id, 5);
    expect(back.date, DateTime(2026, 11, 1));
  });

  test('Budget / SavingsGoal', () {
    expect(Budget.fromMap(const Budget(month: '2026-11', amount: 6000).toMap()).amount, 6000);
    const g = SavingsGoal(name: 'Laptop', targetAmount: 1000, savedAmount: 250);
    expect(g.progress, 0.25);
    expect(g.isCompleted, isFalse);
  });
}
