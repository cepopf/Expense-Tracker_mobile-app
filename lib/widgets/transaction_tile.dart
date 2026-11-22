import 'package:flutter/material.dart';

import '../main.dart';

/// แถวรายการ 1 แถว (ใช้ในหน้า Home กับ History) — mockup: การ์ดขาวมุมมน
///
/// [transaction] มาจาก query แบบ JOIN เลยมี category_name / category_icon / category_color
/// [onTap]    = กดที่แถว (null = กดไม่ได้)
/// [onDelete] = กดถังขยะ (null = ไม่มีปุ่มถังขยะ)
class TransactionTile extends StatelessWidget {
  final Map<String, dynamic> transaction;
  final VoidCallback? onTap; // VoidCallback = ฟังก์ชันที่ไม่รับค่า ไม่คืนค่า เช่น () { ... }
  final VoidCallback? onDelete;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final t = transaction;

    // ชื่อ = โน้ต ถ้าไม่มีโน้ตใช้ชื่อหมวด
    String title = '${t['category_name']}';
    final note = t['note'] as String?;
    if (note != null && note != '') {
      title = note;
    }

    // รายรับ = เขียว "+", รายจ่าย = แดง "−"
    String amountText = '−${formatMoney(toDouble(t['amount']))}';
    Color amountColor = AppColors.expense;
    if (t['type'] == 'income') {
      amountText = '+${formatMoney(toDouble(t['amount']))}';
      amountColor = AppColors.income;
    }

    // ส่วนขวา: จำนวนเงิน (+ ถังขยะ ถ้ามี onDelete)
    List<Widget> right = [
      Text(
        amountText,
        style: TextStyle(color: amountColor, fontWeight: FontWeight.bold),
      ),
    ];
    if (onDelete != null) {
      right.add(
        IconButton(
          icon: const Icon(Icons.delete_outline, color: AppColors.muted),
          onPressed: onDelete,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              categoryIconBox(t['category_icon'], t['category_color'], 40),
              const SizedBox(width: 12),
              // ชื่อ + หมวด · วันที่
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),
                    Text(
                      '${t['category_name']} · ${formatDate(t['date'] as String)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Row(children: right),
            ],
          ),
        ),
      ),
    );
  }
}
