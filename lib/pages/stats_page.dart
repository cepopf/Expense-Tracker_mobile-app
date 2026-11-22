import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../main.dart';

/// F6 Statistics (charts with fl_chart)
class StatsPage extends StatefulWidget {
  final Database database;
  const StatsPage({super.key, required this.database});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  DateTime _month = DateTime.now();

  /// Expenses by category (selected month): name, color, total -> PieChart
  List<Map<String, dynamic>> _byCategory = [];

  /// Last 6 months: month (DateTime), income, expense -> BarChart
  List<Map<String, dynamic>> _last6Months = [];

  /// Colors for the pie chart slices
  final List<Color> _pieColors = [
    Colors.pink.shade200, // soft pastel colors so labels are easy to read
    Colors.purple.shade200,
    Colors.orange.shade200,
    Colors.teal.shade200,
    Colors.blue.shade200,
    Colors.amber.shade200,
  ];

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final month = monthKey(_month);

    // Expenses grouped by category, biggest first
    final byCategory = await widget.database.rawQuery(
      '''
      SELECT categories.name AS name,
             categories.color AS color,
             SUM(transactions.amount) AS total
      FROM transactions
      JOIN categories ON categories.id = transactions.category_id
      WHERE transactions.type = 'expense' AND transactions.date LIKE ?
      GROUP BY categories.id
      ORDER BY total DESC
    ''',
      ['$month%'],
    );

    // Income / expense of the last 6 months
    List<Map<String, dynamic>> last6 = [];
    for (int i = 5; i >= 0; i--) {
      final d = DateTime(_month.year, _month.month - i, 1);
      final m = monthKey(d);

      final result = await widget.database.rawQuery(
        '''
        SELECT type, SUM(amount) AS total
        FROM transactions
        WHERE date LIKE ?
        GROUP BY type
      ''',
        ['$m%'],
      );

      double income = 0;
      double expense = 0;
      for (final row in result) {
        if (row['type'] == 'income') {
          income = toDouble(row['total']);
        } else {
          expense = toDouble(row['total']);
        }
      }
      last6.add({'month': d, 'income': income, 'expense': expense});
    }

    setState(() {
      _byCategory = byCategory;
      _last6Months = last6;
    });
  }

  void _changeMonth(int step) {
    setState(() {
      _month = DateTime(_month.year, _month.month + step, 1);
    });
    _loadStats();
  }

  double _totalSpent() {
    double total = 0;
    for (final row in _byCategory) {
      total = total + toDouble(row['total']);
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    String topCategory = '-';
    if (_byCategory.isNotEmpty) {
      // Rows are sorted by total DESC, so the first row is the biggest
      topCategory = '${_byCategory.first['name']}';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // < 2026-11 >
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () => _changeMonth(-1),
              ),
              Expanded(
                child: Text(
                  monthKey(_month),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () => _changeMonth(1),
              ),
            ],
          ),
          Text('Total spent: ${formatMoney(_totalSpent())}'),
          Text('Top category: $topCategory'),
          const SizedBox(height: 16),
          const Text(
            'Spending by category',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          _buildPieChart(),
          const SizedBox(height: 24),
          const Text(
            'Income (green) vs expenses (red), last 6 months',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildBarChart(),
        ],
      ),
    );
  }

  Widget _buildPieChart() {
    if (_byCategory.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('No expenses this month'),
      );
    }

    final total = _totalSpent();
    final List<PieChartSectionData> sections = [];
    final List<Widget> legend = [];

    for (int i = 0; i < _byCategory.length; i++) {
      final row = _byCategory[i];
      final value = toDouble(row['total']);
      final percent = value / total * 100;
      // Repeat the colors if there are more than 6 categories
      final color = _pieColors[i % _pieColors.length];

      sections.add(
        PieChartSectionData(
          value: value,
          color: color,
          title: '${percent.toStringAsFixed(0)}%',
        ),
      );

      // Legend row: colored icon + name + percent
      legend.add(
        Row(
          children: [
            Icon(Icons.circle, color: color, size: 14),
            const SizedBox(width: 8),
            Expanded(child: Text('${row['name']}')),
            Text('${percent.toStringAsFixed(1)}%  ${formatMoney(value)}'),
          ],
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PieChart(PieChartData(sections: sections)),
        ),
        Column(children: legend),
      ],
    );
  }

  Widget _buildBarChart() {
    double maxValue = 0;
    for (final m in _last6Months) {
      final income = toDouble(m['income']);
      final expense = toDouble(m['expense']);
      if (income > maxValue) {
        maxValue = income;
      }
      if (expense > maxValue) {
        maxValue = expense;
      }
    }
    if (maxValue == 0) {
      return const Text('No data for the last 6 months');
    }

    final List<BarChartGroupData> groups = [];
    for (int i = 0; i < _last6Months.length; i++) {
      final m = _last6Months[i];
      groups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(toY: toDouble(m['income']), color: Colors.green),
            BarChartRodData(toY: toDouble(m['expense']), color: Colors.red),
          ],
        ),
      );
    }

    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          maxY: maxValue * 1.2, // a little space above the tallest bar
          barGroups: groups,
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            // Month number under each group of bars (6, 7, 8, ...)
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final d = _last6Months[value.toInt()]['month'] as DateTime;
                  return Text('${d.month}');
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}