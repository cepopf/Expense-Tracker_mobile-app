import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';

import '../main.dart';

/// F6 Statistics (กราฟด้วย fl_chart) — mockup: artboard "4 · Statistics"
class StatsPage extends StatefulWidget {
  final Database database;
  const StatsPage({super.key, required this.database});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  DateTime _month = DateTime.now();

  /// รายจ่ายแยกหมวด (เดือนที่เลือก): name, color, total -> กราฟวงกลม
  List<Map<String, dynamic>> _byCategory = [];

  /// 6 เดือนย้อนหลัง: month (DateTime), income, expense -> กราฟแท่ง
  List<Map<String, dynamic>> _last6Months = [];

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final month = monthKey(_month);

    // 1. รายจ่ายแยกหมวด เยอะสุดขึ้นก่อน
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

    // 2. รายรับ / รายจ่าย 6 เดือนย้อนหลัง (วน query ทีละเดือน)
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

  /// ◀ = -1 เดือน, ▶ = +1 เดือน
  void _changeMonth(int step) {
    setState(() {
      _month = DateTime(_month.year, _month.month + step, 1);
    });
    _loadStats();
  }

  /// รวมรายจ่ายทุกหมวด
  double _totalSpent() {
    double total = 0;
    for (final row in _byCategory) {
      total = total + toDouble(row['total']);
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Statistics',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 14),
            _buildMonthSwitcher(),
            const SizedBox(height: 14),
            _buildPieCard(),
            const SizedBox(height: 14),
            _buildBarCard(),
          ],
        ),
      ),
    );
  }

  /// กล่องขาว:  ‹   November 2026   ›
  Widget _buildMonthSwitcher() {
    return Container(
      decoration: whiteCard(),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => _changeMonth(-1),
          ),
          Expanded(
            child: Text(
              DateFormat('MMMM yyyy').format(_month), // เช่น November 2026
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () => _changeMonth(1),
          ),
        ],
      ),
    );
  }

  /// การ์ด "Spending by category": กราฟโดนัท (ยอดรวมตรงกลาง) + รายชื่อหมวด
  Widget _buildPieCard() {
    final total = _totalSpent();

    List<PieChartSectionData> sections = [];
    List<Widget> legend = [];

    for (int i = 0; i < _byCategory.length; i++) {
      final row = _byCategory[i];
      final value = toDouble(row['total']);
      final percent = value / total * 100;
      // สีวนใช้ซ้ำถ้าหมวดเกิน 6 หมวด (% = หารเอาเศษ)
      final color = chartColors[i % chartColors.length];

      sections.add(
        PieChartSectionData(
          value: value,
          color: color,
          radius: 26, // ความหนาของวง
          showTitle: false, // ไม่เขียนตัวเลขบนวง (ดูที่ legend แทน)
        ),
      );

      legend.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              Icon(Icons.circle, size: 10, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${row['name']}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Text(
                '${percent.toStringAsFixed(0)}%',
                style: const TextStyle(color: AppColors.muted),
              ),
            ],
          ),
        ),
      );
    }

    // เนื้อหาในการ์ด: ไม่มีข้อมูล = ข้อความ, มีข้อมูล = กราฟ + legend
    Widget content;
    if (_byCategory.isEmpty) {
      content = const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'No expenses this month',
          style: TextStyle(color: AppColors.muted),
        ),
      );
    } else {
      content = Row(
        children: [
          SizedBox(
            width: 140,
            height: 140,
            // Stack = วางของซ้อนกัน: กราฟอยู่ล่าง ข้อความยอดรวมอยู่บนตรงกลาง
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sections: sections,
                    centerSpaceRadius: 42, // รูตรงกลาง = กราฟโดนัท
                    sectionsSpace: 2,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(fontSize: 11, color: AppColors.muted),
                    ),
                    Text(
                      formatMoney(total),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(child: Column(children: legend)),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: whiteCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Spending by category',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          content,
        ],
      ),
    );
  }

  /// การ์ด "Last 6 months": กราฟแท่ง รายรับ (เขียว) vs รายจ่าย (ชมพู)
  Widget _buildBarCard() {
    // หาค่ามากสุด เอาไว้กำหนดความสูงกราฟ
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

    Widget chart;
    if (maxValue == 0) {
      chart = const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'No data for the last 6 months',
          style: TextStyle(color: AppColors.muted),
        ),
      );
    } else {
      List<BarChartGroupData> groups = [];
      for (int i = 0; i < _last6Months.length; i++) {
        final m = _last6Months[i];
        groups.add(
          BarChartGroupData(
            x: i,
            barsSpace: 3,
            barRods: [
              BarChartRodData(
                toY: toDouble(m['income']),
                color: AppColors.mintBar,
                width: 12,
              ),
              BarChartRodData(
                toY: toDouble(m['expense']),
                color: AppColors.primary,
                width: 12,
              ),
            ],
          ),
        );
      }

      chart = SizedBox(
        height: 170,
        child: BarChart(
          BarChartData(
            maxY: maxValue * 1.2, // เผื่อที่ว่างเหนือแท่งที่สูงสุด
            barGroups: groups,
            gridData: const FlGridData(show: false), // ไม่เอาเส้นตาราง
            borderData: FlBorderData(show: false), // ไม่เอากรอบ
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
              // ชื่อเดือนใต้แท่ง เช่น Jun, Jul, ...
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    final d = _last6Months[value.toInt()]['month'] as DateTime;
                    return Text(
                      DateFormat('MMM').format(d),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: whiteCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Last 6 months',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
              Icon(Icons.square_rounded, size: 12, color: AppColors.mintBar),
              SizedBox(width: 4),
              Text('Income', style: TextStyle(fontSize: 12)),
              SizedBox(width: 12),
              Icon(Icons.square_rounded, size: 12, color: AppColors.primary),
              SizedBox(width: 4),
              Text('Expense', style: TextStyle(fontSize: 12)),
            ],
          ),
          const SizedBox(height: 14),
          chart,
        ],
      ),
    );
  }
}
