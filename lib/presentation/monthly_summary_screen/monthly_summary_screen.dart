import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../services/language_service.dart';
import '../../theme/app_theme.dart';
import '../partner_ledger_screen/partner_ledger_screen.dart';

class MonthlySummaryScreen extends StatefulWidget {
  const MonthlySummaryScreen({super.key});

  @override
  State<MonthlySummaryScreen> createState() => _MonthlySummaryScreenState();
}

class _MonthlySummaryScreenState extends State<MonthlySummaryScreen> {
  final LanguageService _lang = LanguageService();
  late String _selectedMonth;

  // Static machine hours data per month (synced from daily reports)
  final Map<String, double> _machineHoursData = {
    'August 2025': 214.0,
    'July 2025': 198.5,
    'June 2025': 221.0,
    'May 2025': 185.0,
    'April 2025': 207.5,
    'March 2025': 195.0,
  };

  // Rent data (mirrors RentManagementScreen structure)
  final Map<String, Map<String, double>> _rentData = {
    'August 2025': {
      'Sunrise Constructions': 180000,
      'Bharat Infra Ltd': 100000,
    },
    'July 2025': {'Sunrise Constructions': 180000, 'Bharat Infra Ltd': 165000},
    'June 2025': {'Sunrise Constructions': 180000, 'Bharat Infra Ltd': 165000},
    'May 2025': {'Sunrise Constructions': 180000, 'Bharat Infra Ltd': 140000},
    'April 2025': {'Sunrise Constructions': 180000, 'Bharat Infra Ltd': 165000},
    'March 2025': {'Sunrise Constructions': 175000, 'Bharat Infra Ltd': 155000},
  };

  static const List<String> _allMonths = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  void initState() {
    super.initState();
    _lang.addListener(_onLangChange);
    _selectedMonth = _currentMonthLabel();
  }

  void _onLangChange() => setState(() {});

  @override
  void dispose() {
    _lang.removeListener(_onLangChange);
    super.dispose();
  }

  bool get _isGu => _lang.isGujarati;

  String _currentMonthLabel() {
    final now = DateTime.now();
    return '${_allMonths[now.month - 1]} ${now.year}';
  }

  List<String> get _availableMonths {
    final months = <String>{};
    months.addAll(_machineHoursData.keys);
    months.addAll(_rentData.keys);
    for (final e in LedgerStore.entries) {
      months.add(e.month);
    }
    final list = months.toList()..sort((a, b) => b.compareTo(a));
    final cur = _currentMonthLabel();
    if (!list.contains(cur)) list.insert(0, cur);
    return list;
  }

  // ── Computed values for selected month ─────────────────────────────────────
  List<LedgerEntry> get _monthEntries =>
      LedgerStore.entries.where((e) => e.month == _selectedMonth).toList();

  double get _totalRentCollected {
    final rentMap = _rentData[_selectedMonth];
    if (rentMap != null) return rentMap.values.fold(0, (s, v) => s + v);
    // Fallback: sum credit entries from ledger
    return _monthEntries
        .where((e) => e.type == LedgerType.credit)
        .fold(0.0, (s, e) => s + e.amount);
  }

  double get _totalExpenses => _monthEntries
      .where((e) => e.type == LedgerType.debit)
      .fold(0.0, (s, e) => s + e.amount);

  double get _totalCredit => _monthEntries
      .where((e) => e.type == LedgerType.credit)
      .fold(0.0, (s, e) => s + e.amount);

  double get _netBalance => _totalCredit - _totalExpenses;
  double get _partnerShare => _netBalance / 2;
  double get _machineHours => _machineHoursData[_selectedMonth] ?? 0.0;

  // ── Chart data: last 6 months ───────────────────────────────────────────────
  List<String> get _last6Months {
    final all = _availableMonths;
    final idx = all.indexOf(_selectedMonth);
    if (idx < 0) return all.take(6).toList().reversed.toList();
    final end = idx + 1;
    final start = (end - 6).clamp(0, all.length);
    return all.sublist(start, end).reversed.toList();
  }

  List<BarChartGroupData> _buildRentBars() {
    return _last6Months.asMap().entries.map((e) {
      final month = e.value;
      final rentMap = _rentData[month];
      double total = 0;
      if (rentMap != null) total = rentMap.values.fold(0, (s, v) => s + v);
      return BarChartGroupData(
        x: e.key,
        barRods: [
          BarChartRodData(
            toY: total / 1000,
            color: AppTheme.primary,
            width: 18,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      );
    }).toList();
  }

  List<FlSpot> _buildExpenseSpots() {
    return _last6Months.asMap().entries.map((e) {
      final month = e.value;
      final exp = LedgerStore.entries
          .where((le) => le.month == month && le.type == LedgerType.debit)
          .fold(0.0, (s, le) => s + le.amount);
      return FlSpot(e.key.toDouble(), exp / 1000);
    }).toList();
  }

  List<FlSpot> _buildHoursSpots() {
    return _last6Months.asMap().entries.map((e) {
      final hours = _machineHoursData[e.value] ?? 0.0;
      return FlSpot(e.key.toDouble(), hours);
    }).toList();
  }

  String _shortMonth(String month) {
    final parts = month.split(' ');
    if (parts.isEmpty) return '';
    return parts[0].substring(0, 3);
  }

  String _fmt(double v) {
    if (v.abs() >= 100000) return '₹${(v / 100000).toStringAsFixed(1)}L';
    if (v.abs() >= 1000) return '₹${(v / 1000).toStringAsFixed(1)}K';
    return '₹${v.toStringAsFixed(0)}';
  }

  Future<void> _pickMonth() async {
    final parts = _selectedMonth.split(' ');
    int selYear =
        int.tryParse(parts.length == 2 ? parts[1] : '') ?? DateTime.now().year;
    int selMonth = _allMonths.indexOf(parts.isNotEmpty ? parts[0] : '') + 1;
    if (selMonth <= 0) selMonth = DateTime.now().month;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            _isGu ? 'મહિનો પસંદ કરો' : 'Select Month',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded),
                    onPressed: () => setS(() => selYear--),
                  ),
                  Text(
                    '$selYear',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded),
                    onPressed: () => setS(() => selYear++),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 2.2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: 12,
                itemBuilder: (_, i) {
                  final isSelected = i + 1 == selMonth;
                  return GestureDetector(
                    onTap: () => setS(() => selMonth = i + 1),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primary
                            : AppTheme.surfaceVariantLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _allMonths[i].substring(0, 3),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : AppTheme.primary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(_isGu ? 'રદ' : 'Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(
                  () => _selectedMonth = '${_allMonths[selMonth - 1]} $selYear',
                );
                Navigator.pop(ctx);
              },
              child: Text(_isGu ? 'ઓકે' : 'OK'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundLight,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isGu ? 'માસિક સારાંશ' : 'Monthly Summary',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          GestureDetector(
            onTap: _pickMonth,
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.primary.withAlpha(26),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.primary.withAlpha(77)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _selectedMonth,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 16,
                    color: AppTheme.primary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildKpiGrid(theme),
            const SizedBox(height: 20),
            _buildRentChart(theme),
            const SizedBox(height: 16),
            _buildExpenseChart(theme),
            const SizedBox(height: 16),
            _buildHoursChart(theme),
            const SizedBox(height: 16),
            _buildPartnerBalanceCard(theme),
            const SizedBox(height: 16),
            _buildTopExpenses(theme),
          ],
        ),
      ),
    );
  }

  // ── KPI Grid ────────────────────────────────────────────────────────────────
  Widget _buildKpiGrid(ThemeData theme) {
    final kpis = [
      _KpiData(
        icon: Icons.home_work_rounded,
        label: _isGu ? 'ભાડું એકત્ર' : 'Rent Collected',
        value: _fmt(_totalRentCollected),
        color: AppTheme.primary,
        bg: AppTheme.primary.withAlpha(20),
      ),
      _KpiData(
        icon: Icons.trending_down_rounded,
        label: _isGu ? 'ખર્ચ' : 'Expenses',
        value: _fmt(_totalExpenses),
        color: AppTheme.error,
        bg: AppTheme.error.withAlpha(20),
      ),
      _KpiData(
        icon: Icons.account_balance_rounded,
        label: _isGu ? 'ચોખ્ખો બેલેન્સ' : 'Net Balance',
        value: _fmt(_netBalance),
        color: _netBalance >= 0 ? AppTheme.success : AppTheme.error,
        bg: (_netBalance >= 0 ? AppTheme.success : AppTheme.error).withAlpha(
          20,
        ),
      ),
      _KpiData(
        icon: Icons.timer_rounded,
        label: _isGu ? 'મશીન કલાક' : 'Machine Hours',
        value: '${_machineHours.toStringAsFixed(1)}h',
        color: const Color(0xFF7C3AED),
        bg: const Color(0xFF7C3AED).withAlpha(20),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.6,
      ),
      itemCount: kpis.length,
      itemBuilder: (_, i) => _buildKpiCard(theme, kpis[i]),
    );
  }

  Widget _buildKpiCard(ThemeData theme, _KpiData kpi) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.outlineVariantLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: kpi.bg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(kpi.icon, size: 16, color: kpi.color),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                kpi.value,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: kpi.color,
                  fontSize: 18,
                ),
              ),
              Text(
                kpi.label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Rent Collected Bar Chart ─────────────────────────────────────────────────
  Widget _buildRentChart(ThemeData theme) {
    final bars = _buildRentBars();
    return _buildChartCard(
      theme,
      title: _isGu
          ? 'ભાડું એકત્ર (₹K) — છેલ્લા 6 મહિના'
          : 'Rent Collected (₹K) — Last 6 Months',
      icon: Icons.home_work_rounded,
      iconColor: AppTheme.primary,
      child: SizedBox(
        height: 160,
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: bars.isEmpty
                ? 400
                : (bars
                          .map((b) => b.barRods.first.toY)
                          .reduce((a, b) => a > b ? a : b) *
                      1.3),
            barGroups: bars,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (_) =>
                  FlLine(color: AppTheme.outlineVariantLight, strokeWidth: 1),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 36,
                  getTitlesWidget: (v, _) => Text(
                    '${v.toInt()}K',
                    style: const TextStyle(
                      fontSize: 9,
                      color: Color(0xFF4A5E5E),
                    ),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (v, _) {
                    final idx = v.toInt();
                    if (idx < 0 || idx >= _last6Months.length) {
                      return const SizedBox();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        _shortMonth(_last6Months[idx]),
                        style: const TextStyle(
                          fontSize: 9,
                          color: Color(0xFF4A5E5E),
                        ),
                      ),
                    );
                  },
                ),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                    BarTooltipItem(
                      '₹${(rod.toY * 1000).toStringAsFixed(0)}',
                      const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Expense Line Chart ───────────────────────────────────────────────────────
  Widget _buildExpenseChart(ThemeData theme) {
    final spots = _buildExpenseSpots();
    final maxY = spots.isEmpty
        ? 20.0
        : spots.map((s) => s.y).reduce((a, b) => a > b ? a : b) * 1.4;
    return _buildChartCard(
      theme,
      title: _isGu
          ? 'ખર્ચ (₹K) — છેલ્લા 6 મહિના'
          : 'Expenses (₹K) — Last 6 Months',
      icon: Icons.trending_down_rounded,
      iconColor: AppTheme.error,
      child: SizedBox(
        height: 150,
        child: LineChart(
          LineChartData(
            minY: 0,
            maxY: maxY <= 0 ? 20 : maxY,
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                color: AppTheme.error,
                barWidth: 2.5,
                dotData: FlDotData(
                  getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                    radius: 4,
                    color: AppTheme.error,
                    strokeWidth: 2,
                    strokeColor: Colors.white,
                  ),
                ),
                belowBarData: BarAreaData(
                  show: true,
                  color: AppTheme.error.withAlpha(30),
                ),
              ),
            ],
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (_) =>
                  FlLine(color: AppTheme.outlineVariantLight, strokeWidth: 1),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 36,
                  getTitlesWidget: (v, _) => Text(
                    '${v.toInt()}K',
                    style: const TextStyle(
                      fontSize: 9,
                      color: Color(0xFF4A5E5E),
                    ),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (v, _) {
                    final idx = v.toInt();
                    if (idx < 0 || idx >= _last6Months.length) {
                      return const SizedBox();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        _shortMonth(_last6Months[idx]),
                        style: const TextStyle(
                          fontSize: 9,
                          color: Color(0xFF4A5E5E),
                        ),
                      ),
                    );
                  },
                ),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                getTooltipItems: (spots) => spots
                    .map(
                      (s) => LineTooltipItem(
                        '₹${(s.y * 1000).toStringAsFixed(0)}',
                        const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Machine Hours Line Chart ─────────────────────────────────────────────────
  Widget _buildHoursChart(ThemeData theme) {
    final spots = _buildHoursSpots();
    final maxY = spots.isEmpty
        ? 250.0
        : spots.map((s) => s.y).reduce((a, b) => a > b ? a : b) * 1.3;
    return _buildChartCard(
      theme,
      title: _isGu
          ? 'મશીન કલાક — છેલ્લા 6 મહિના'
          : 'Machine Hours — Last 6 Months',
      icon: Icons.timer_rounded,
      iconColor: const Color(0xFF7C3AED),
      child: SizedBox(
        height: 150,
        child: LineChart(
          LineChartData(
            minY: 0,
            maxY: maxY <= 0 ? 250 : maxY,
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                color: const Color(0xFF7C3AED),
                barWidth: 2.5,
                dotData: FlDotData(
                  getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                    radius: 4,
                    color: const Color(0xFF7C3AED),
                    strokeWidth: 2,
                    strokeColor: Colors.white,
                  ),
                ),
                belowBarData: BarAreaData(
                  show: true,
                  color: const Color(0xFF7C3AED).withAlpha(30),
                ),
              ),
            ],
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (_) =>
                  FlLine(color: AppTheme.outlineVariantLight, strokeWidth: 1),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 36,
                  getTitlesWidget: (v, _) => Text(
                    '${v.toInt()}h',
                    style: const TextStyle(
                      fontSize: 9,
                      color: Color(0xFF4A5E5E),
                    ),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (v, _) {
                    final idx = v.toInt();
                    if (idx < 0 || idx >= _last6Months.length) {
                      return const SizedBox();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        _shortMonth(_last6Months[idx]),
                        style: const TextStyle(
                          fontSize: 9,
                          color: Color(0xFF4A5E5E),
                        ),
                      ),
                    );
                  },
                ),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Partner Balance Card ─────────────────────────────────────────────────────
  Widget _buildPartnerBalanceCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primary, AppTheme.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.handshake_rounded,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                _isGu ? 'ભાગીદારી બેલેન્સ (50/50)' : 'Partner Balance (50/50)',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildPartnerTile('Partner A', _partnerShare)),
              const SizedBox(width: 12),
              Expanded(child: _buildPartnerTile('Partner B', _partnerShare)),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(30),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _isGu ? 'ચોખ્ખો નફો' : 'Net Profit',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Text(
                  _fmt(_netBalance),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPartnerTile(String name, double amount) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(30),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _fmt(amount),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            _isGu ? '50% ભાગ' : '50% share',
            style: const TextStyle(color: Colors.white60, fontSize: 10),
          ),
        ],
      ),
    );
  }

  // ── Top Expenses ─────────────────────────────────────────────────────────────
  Widget _buildTopExpenses(ThemeData theme) {
    final debits =
        _monthEntries.where((e) => e.type == LedgerType.debit).toList()
          ..sort((a, b) => b.amount.compareTo(a.amount));
    final top = debits.take(5).toList();

    if (top.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.outlineVariantLight),
        ),
        child: Center(
          child: Text(
            _isGu ? 'આ મહિને કોઈ ખર્ચ નથી' : 'No expenses this month',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.outlineVariantLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppTheme.error.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.receipt_long_rounded,
                  size: 16,
                  color: AppTheme.error,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                _isGu ? 'ટોચના ખર્ચ' : 'Top Expenses',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...top.asMap().entries.map((e) {
            final entry = e.value;
            final pct = _totalExpenses > 0
                ? entry.amount / _totalExpenses
                : 0.0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          entry.description,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        _fmt(entry.amount),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.error,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: pct,
                      minHeight: 5,
                      backgroundColor: AppTheme.outlineVariantLight,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppTheme.error.withAlpha(180),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ── Chart Card wrapper ───────────────────────────────────────────────────────
  Widget _buildChartCard(
    ThemeData theme, {
    required String title,
    required IconData icon,
    required Color iconColor,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.outlineVariantLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: iconColor.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: iconColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _KpiData {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final Color bg;

  const _KpiData({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.bg,
  });
}
