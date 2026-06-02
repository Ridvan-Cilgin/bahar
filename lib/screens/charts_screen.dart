import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/timestamp_entry.dart';

class ChartsScreen extends StatefulWidget {
  final List<TimestampEntry> entries;

  const ChartsScreen({super.key, required this.entries});

  @override
  State<ChartsScreen> createState() => _ChartsScreenState();
}

class _ChartsScreenState extends State<ChartsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ── Daily data: counts per hour for today ──
  List<BarChartGroupData> _getDailyData() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final Map<int, int> hourCounts = {};
    for (int h = 0; h < 24; h++) {
      hourCounts[h] = 0;
    }

    for (final e in widget.entries) {
      final d = DateTime(e.timestamp.year, e.timestamp.month, e.timestamp.day);
      if (d == today) {
        hourCounts[e.timestamp.hour] = (hourCounts[e.timestamp.hour] ?? 0) + 1;
      }
    }

    return hourCounts.entries.map((e) {
      final isCurrentHour = e.key == now.hour;
      return BarChartGroupData(
        x: e.key,
        barRods: [
          BarChartRodData(
            toY: e.value.toDouble(),
            color: isCurrentHour
                ? const Color(0xFFE63946)
                : const Color(0xFFE63946).withOpacity(0.3),
            width: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      );
    }).toList();
  }

  // ── Weekly data: counts per day for last 7 days ──
  List<BarChartGroupData> _getWeeklyData() {
    final now = DateTime.now();
    final Map<int, int> dayCounts = {};
    final List<DateTime> days = [];

    for (int i = 6; i >= 0; i--) {
      final d = DateTime(now.year, now.month, now.day - i);
      days.add(d);
      dayCounts[6 - i] = 0;
    }

    for (final e in widget.entries) {
      final entryDay = DateTime(
        e.timestamp.year,
        e.timestamp.month,
        e.timestamp.day,
      );
      for (int i = 0; i < days.length; i++) {
        if (days[i] == entryDay) {
          dayCounts[i] = (dayCounts[i] ?? 0) + 1;
          break;
        }
      }
    }

    return dayCounts.entries.map((e) {
      final isToday = e.key == 6;
      return BarChartGroupData(
        x: e.key,
        barRods: [
          BarChartRodData(
            toY: e.value.toDouble(),
            color: isToday
                ? const Color(0xFFE63946)
                : const Color(0xFFE63946).withOpacity(0.3),
            width: 22,
            borderRadius: BorderRadius.circular(6),
          ),
        ],
      );
    }).toList();
  }

  List<DateTime> _getLast7Days() {
    final now = DateTime.now();
    return List.generate(7, (i) {
      return DateTime(now.year, now.month, now.day - (6 - i));
    });
  }

  int get _todayCount {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return widget.entries.where((e) {
      final d = DateTime(e.timestamp.year, e.timestamp.month, e.timestamp.day);
      return d == today;
    }).length;
  }

  int get _weekCount {
    final now = DateTime.now();
    final weekStart = DateTime(now.year, now.month, now.day - 6);
    return widget.entries.where((e) => e.timestamp.isAfter(weekStart)).length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildStats(),
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [_buildDailyChart(), _buildWeeklyChart()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A2E).withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                color: Color(0xFF1A1A2E),
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 16),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'İstatistikler',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF1A1A2E),
                  letterSpacing: -1,
                ),
              ),
              Text(
                'Günlük & Haftalık',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF888899),
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStats() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFE63946),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE63946).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _StatItem(
              label: 'BUGÜN',
              value: '$_todayCount',
              icon: Icons.today_rounded,
            ),
          ),
          Container(width: 1, height: 40, color: Colors.white.withOpacity(0.3)),
          Expanded(
            child: _StatItem(
              label: 'BU HAFTA',
              value: '$_weekCount',
              icon: Icons.date_range_rounded,
            ),
          ),
          Container(width: 1, height: 40, color: Colors.white.withOpacity(0.3)),
          Expanded(
            child: _StatItem(
              label: 'TOPLAM',
              value: '${widget.entries.length}',
              icon: Icons.all_inclusive_rounded,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A1A2E).withOpacity(0.04),
            blurRadius: 8,
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: const Color(0xFFE63946),
          borderRadius: BorderRadius.circular(10),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorPadding: const EdgeInsets.all(4),
        labelColor: Colors.white,
        unselectedLabelColor: const Color(0xFF888899),
        labelStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 13,
          letterSpacing: 0.5,
        ),
        dividerColor: Colors.transparent,
        tabs: const [
          Tab(text: 'GÜNLÜK'),
          Tab(text: 'HAFTALIK'),
        ],
      ),
    );
  }

  Widget _buildDailyChart() {
    final data = _getDailyData();
    final maxY = data
        .map((g) => g.barRods.first.toY)
        .fold(0.0, (a, b) => a > b ? a : b);
    final chartMax = (maxY < 4 ? 4 : maxY + 1).toDouble();

    if (widget.entries.isEmpty) return _buildEmptyState();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 4),
            child: Text(
              DateFormat('d MMMM yyyy', 'tr_TR').format(DateTime.now()),
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF888899),
                letterSpacing: 0.3,
              ),
            ),
          ),
          Expanded(
            child: BarChart(
              BarChartData(
                maxY: chartMax,
                barGroups: data,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 1,
                  getDrawingHorizontalLine: (v) => FlLine(
                    color: const Color(0xFF1A1A2E).withOpacity(0.06),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      interval: 1,
                      getTitlesWidget: (v, _) {
                        if (v == v.floorToDouble() && v > 0) {
                          return Text(
                            '${v.toInt()}',
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF888899),
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 22,
                      getTitlesWidget: (v, _) {
                        final h = v.toInt();
                        if (h % 4 == 0) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '${h.toString().padLeft(2, '0')}',
                              style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFF888899),
                              ),
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                ),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => const Color(0xFF1A1A2E),
                    tooltipRoundedRadius: 8,
                    getTooltipItem: (group, _, rod, __) {
                      if (rod.toY == 0) return null;
                      return BarTooltipItem(
                        '${rod.toY.toInt()} kayıt\n${group.x.toString().padLeft(2, '0')}:00',
                        const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyChart() {
    final data = _getWeeklyData();
    final days = _getLast7Days();
    final maxY = data
        .map((g) => g.barRods.first.toY)
        .fold(0.0, (a, b) => a > b ? a : b);
    final chartMax = (maxY < 4 ? 4 : maxY + 1).toDouble();

    if (widget.entries.isEmpty) return _buildEmptyState();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 4),
            child: Text(
              'Son 7 Gün',
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF888899),
                letterSpacing: 0.3,
              ),
            ),
          ),
          Expanded(
            child: BarChart(
              BarChartData(
                maxY: chartMax,
                barGroups: data,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 1,
                  getDrawingHorizontalLine: (v) => FlLine(
                    color: const Color(0xFF1A1A2E).withOpacity(0.06),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      interval: 1,
                      getTitlesWidget: (v, _) {
                        if (v == v.floorToDouble() && v > 0) {
                          return Text(
                            '${v.toInt()}',
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF888899),
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      getTitlesWidget: (v, _) {
                        final i = v.toInt();
                        if (i >= 0 && i < days.length) {
                          final isToday = i == 6;
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Column(
                              children: [
                                Text(
                                  DateFormat('E', 'tr_TR').format(days[i]),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: isToday
                                        ? FontWeight.w800
                                        : FontWeight.w500,
                                    color: isToday
                                        ? const Color(0xFFE63946)
                                        : const Color(0xFF888899),
                                  ),
                                ),
                                Text(
                                  '${days[i].day}',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: isToday
                                        ? const Color(0xFFE63946)
                                        : const Color(0xFFBBBBCC),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                ),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => const Color(0xFF1A1A2E),
                    tooltipRoundedRadius: 8,
                    getTooltipItem: (group, _, rod, __) {
                      if (rod.toY == 0) return null;
                      final i = group.x;
                      final label = i >= 0 && i < days.length
                          ? DateFormat('d MMM', 'tr_TR').format(days[i])
                          : '';
                      return BarTooltipItem(
                        '${rod.toY.toInt()} kayıt\n$label',
                        const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFE63946).withOpacity(0.06),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.bar_chart_rounded,
              size: 36,
              color: Color(0xFFE63946),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Henüz kayıt yok',
            style: TextStyle(fontSize: 15, color: Color(0xFF888899)),
          ),
          const SizedBox(height: 4),
          const Text(
            'Ana ekranda butona basarak başla',
            style: TextStyle(fontSize: 12, color: Color(0xFFBBBBCC)),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white.withOpacity(0.8), size: 18),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            height: 1,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.white.withOpacity(0.7),
            letterSpacing: 1,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
