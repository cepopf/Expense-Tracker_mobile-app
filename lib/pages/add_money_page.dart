import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../main.dart';

/// Add money to one savings goal (opened from GoalsPage)
class AddMoneyPage extends StatefulWidget {
  final Database database;
  final Map<String, dynamic> goal;
  const AddMoneyPage({super.key, required this.database, required this.goal});

  @override
  State<AddMoneyPage> createState() => _AddMoneyPageState();
}

class _AddMoneyPageState extends State<AddMoneyPage> {
  final _amountController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _addMoney() async {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an amount greater than 0')),
      );
      return;
    }

    // saved_amount = saved_amount + amount (add inside SQL)
    await widget.database.rawUpdate(
      'UPDATE savings_goals SET saved_amount = saved_amount + ? WHERE id = ?',
      [amount, widget.goal['id']],
    );

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Added ${formatMoney(amount)}')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final saved = toDouble(widget.goal['saved_amount']);
    final target = toDouble(widget.goal['target_amount']);

    return Scaffold(
      appBar: AppBar(title: const Text('Add money')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${widget.goal['name']}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text('Saved ${formatMoney(saved)} of ${formatMoney(target)}'),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Amount to add (฿)'),
          ),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: _addMoney, child: const Text('Add')),
        ],
      ),
    );
  }
}