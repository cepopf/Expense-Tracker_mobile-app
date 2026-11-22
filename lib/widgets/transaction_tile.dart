import 'package:flutter/material.dart';

import '../main.dart';

/// One transaction row (used in Home and Transactions).
/// [transaction] comes from the JOIN query, so it has category_name,
/// category_icon and category_color.
class TransactionTile extends StatelessWidget {
  final Map<String, dynamic> transaction;
  final VoidCallback? onTap;
  final VoidCallback? onDelete; // null = no delete button
  final bool showDate;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.onTap,
    this.onDelete,
    this.showDate = true,
  });

  @override
  Widget build(BuildContext context) {
    final t = transaction;

    // Title = note. If there is no note, use the category name.
    String title = '${t['category_name']}';
    final note = t['note'] as String?;
    if (note != null && note != '') {
      title = note;
    }

    String subtitle = '${t['category_name']}';
    if (showDate) {
      subtitle = '$subtitle · ${formatDate(t['date'] as String)}';
    }

    // Income = green "+", expense = red "-"
    String amountText = '-${formatMoney(toDouble(t['amount']))}';
    Color amountColor = Colors.red;
    if (t['type'] == 'income') {
      amountText = '+${formatMoney(toDouble(t['amount']))}';
      amountColor = Colors.green;
    }

    final amount = Text(
      amountText,
      style: TextStyle(color: amountColor, fontWeight: FontWeight.bold),
    );

    // With a delete button: amount + trash icon in a Row
    Widget trailing = amount;
    if (onDelete != null) {
      trailing = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          amount,
          IconButton(icon: const Icon(Icons.delete), onPressed: onDelete),
        ],
      );
    }

    return ListTile(
      onTap: onTap,
      leading: Icon(iconFor(t['category_icon'])),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: trailing,
    );
  }
}