import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../routes/app_routes.dart';
import '../../services/language_service.dart';
import '../../theme/app_theme.dart';

class MachineDashboardScreen extends StatefulWidget {
  const MachineDashboardScreen({super.key});

  @override
  State<MachineDashboardScreen> createState() => _MachineDashboardScreenState();
}

class _MachineDashboardScreenState extends State<MachineDashboardScreen> {
  final LanguageService _lang = LanguageService();

  // Editable KPI values
  String _machineStatus = 'WORKING';
  String _currentLocation = 'Site A, Pune';
  double _todayHours = 7.5;
  double _monthlyHours = 214.0;
  double _monthRevenue = 180000;
  double _driverCost = 22000;
  double _maintenanceCost = 8500;
  double _emiAmount = 43750;
  double _healthPercent = 87.0;

  double get _netCash =>
      _monthRevenue - _driverCost - _maintenanceCost - _emiAmount;

  bool get _isMachineWorking => _machineStatus.toUpperCase() == 'WORKING';

  Color get _statusColor =>
      _isMachineWorking ? AppTheme.success : AppTheme.error;

  Color get _healthColor {
    if (_healthPercent >= 75) return AppTheme.success;
    if (_healthPercent >= 40) return AppTheme.warning;
    return AppTheme.error;
  }

  @override
  void initState() {
    super.initState();
    _lang.addListener(_onLangChange);
  }

  void _onLangChange() => setState(() {});

  @override
  void dispose() {
    _lang.removeListener(_onLangChange);
    super.dispose();
  }

  void _editKpi(
    String label,
    String currentValue,
    Function(String) onSave, {
    bool isNumeric = false,
  }) {
    final ctrl = TextEditingController(text: currentValue);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          '${_lang.t('Edit', 'સંપાદિત')} $label',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: isNumeric
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          decoration: InputDecoration(
            labelText: label,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_lang.t('Cancel', 'રદ કરો')),
          ),
          ElevatedButton(
            onPressed: () {
              onSave(ctrl.text.trim());
              Navigator.pop(ctx);
            },
            child: Text(_lang.t('Save', 'સાચવો')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildHeader(theme)),
            SliverToBoxAdapter(child: _buildMachineStatusCard(theme)),
            SliverToBoxAdapter(child: _buildKpiGrid(theme)),
            SliverToBoxAdapter(child: _buildHealthIndicator(theme)),
            SliverToBoxAdapter(child: _buildQuickActions(theme)),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AJAX ARGO 4000',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                Text(
                  _lang.t(
                    'Machine Tracker · Live Dashboard',
                    'મશીન ટ્રેકર · લાઇવ ડેશબોર્ડ',
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          // Language Toggle Button
          GestureDetector(
            onTap: () async {
              await _lang.toggleLanguage();
            },
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.primary.withAlpha(26),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppTheme.primary.withAlpha(77),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _lang.isGujarati ? 'EN' : 'ગુ',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.translate_rounded,
                    size: 14,
                    color: AppTheme.primary,
                  ),
                ],
              ),
            ),
          ),
          GestureDetector(
            onTap: () => context.push(AppRoutes.machineProfileScreen),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.primary.withAlpha(26),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppTheme.primary.withAlpha(77),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.precision_manufacturing_rounded,
                    size: 16,
                    color: AppTheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _lang.t('Profile', 'પ્રોફાઇલ'),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMachineStatusCard(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [_statusColor.withAlpha(31), _statusColor.withAlpha(10)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _statusColor.withAlpha(77), width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: _statusColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _statusColor.withAlpha(128),
                    blurRadius: 6,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _lang.t('Machine Status', 'મશીન સ્થિતિ'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    _isMachineWorking
                        ? _lang.t('WORKING', 'કાર્યરત')
                        : _lang.t('IDLE', 'નિષ્ક્રિય'),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: _statusColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => _editKpi(
                _lang.t('Machine Status', 'મશીન સ્થિતિ'),
                _machineStatus,
                (v) => setState(() => _machineStatus = v.toUpperCase()),
              ),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _statusColor.withAlpha(38),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.edit_rounded, size: 16, color: _statusColor),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      size: 14,
                      color: AppTheme.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _lang.t('Location', 'સ્થાન'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                GestureDetector(
                  onTap: () => _editKpi(
                    _lang.t('Current Location', 'વર્તમાન સ્થાન'),
                    _currentLocation,
                    (v) => setState(() => _currentLocation = v),
                  ),
                  child: Row(
                    children: [
                      Text(
                        _currentLocation,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.edit_rounded,
                        size: 12,
                        color: AppTheme.primary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiGrid(ThemeData theme) {
    final kpis = [
      _KpiItem(
        icon: '⏱️',
        label: _lang.t("Today's Hours", 'આજના કલાક'),
        value: '${_todayHours}h',
        rawValue: _todayHours.toString(),
        color: const Color(0xFF2563EB),
        onEdit: (v) =>
            setState(() => _todayHours = double.tryParse(v) ?? _todayHours),
      ),
      _KpiItem(
        icon: '📅',
        label: _lang.t('Monthly Hours', 'માસિક કલાક'),
        value: '${_monthlyHours.toStringAsFixed(0)}h',
        rawValue: _monthlyHours.toString(),
        color: const Color(0xFF7C3AED),
        onEdit: (v) =>
            setState(() => _monthlyHours = double.tryParse(v) ?? _monthlyHours),
      ),
      _KpiItem(
        icon: '💰',
        label: _lang.t('Month Revenue', 'માસિક આવક'),
        value: '₹${_formatAmount(_monthRevenue)}',
        rawValue: _monthRevenue.toString(),
        color: AppTheme.success,
        onEdit: (v) =>
            setState(() => _monthRevenue = double.tryParse(v) ?? _monthRevenue),
      ),
      _KpiItem(
        icon: '👨‍🔧',
        label: _lang.t('Driver Cost', 'ડ્રાઇવર ખર્ચ'),
        value: '₹${_formatAmount(_driverCost)}',
        rawValue: _driverCost.toString(),
        color: const Color(0xFFD97706),
        onEdit: (v) =>
            setState(() => _driverCost = double.tryParse(v) ?? _driverCost),
      ),
      _KpiItem(
        icon: '🔧',
        label: _lang.t('Maintenance', 'જાળવણી'),
        value: '₹${_formatAmount(_maintenanceCost)}',
        rawValue: _maintenanceCost.toString(),
        color: const Color(0xFF0891B2),
        onEdit: (v) => setState(
          () => _maintenanceCost = double.tryParse(v) ?? _maintenanceCost,
        ),
      ),
      _KpiItem(
        icon: '💳',
        label: _lang.t('EMI', 'ઈ.એમ.આઈ.'),
        value: '₹${_formatAmount(_emiAmount)}',
        rawValue: _emiAmount.toString(),
        color: const Color(0xFF7C3AED),
        onEdit: (v) =>
            setState(() => _emiAmount = double.tryParse(v) ?? _emiAmount),
      ),
      _KpiItem(
        icon: '💰',
        label: _lang.t('Net Cash', 'ચોખ્ખી રોકડ'),
        value: '₹${_formatAmount(_netCash)}',
        rawValue: _netCash.toString(),
        color: _netCash >= 0 ? AppTheme.success : AppTheme.error,
        onEdit: null,
        isReadOnly: true,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _lang.t('KPI Overview', 'KPI ઝાંખી'),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.7,
            ),
            itemCount: kpis.length,
            itemBuilder: (ctx, i) => _buildKpiCard(theme, kpis[i]),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCard(ThemeData theme, _KpiItem kpi) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kpi.color.withAlpha(51), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(kpi.icon, style: const TextStyle(fontSize: 16)),
              const Spacer(),
              if (!kpi.isReadOnly && kpi.onEdit != null)
                GestureDetector(
                  onTap: () => _editKpi(
                    kpi.label,
                    kpi.rawValue,
                    kpi.onEdit!,
                    isNumeric: true,
                  ),
                  child: Icon(
                    Icons.edit_rounded,
                    size: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                kpi.value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: kpi.color,
                ),
              ),
              Text(
                kpi.label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHealthIndicator(ThemeData theme) {
    final healthLabel = _healthPercent >= 75
        ? _lang.t('HEALTHY', 'સ્વસ્થ')
        : _healthPercent >= 40
        ? _lang.t('MODERATE', 'મધ્યમ')
        : _lang.t('CRITICAL', 'ગંભીર');

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [_healthColor.withAlpha(31), _healthColor.withAlpha(8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _healthColor.withAlpha(89), width: 1.5),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _healthColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _healthColor.withAlpha(128),
                        blurRadius: 6,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  healthLabel,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: _healthColor,
                    letterSpacing: 1.5,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => _editKpi(
                    _lang.t('Health %', 'આરોગ્ય %'),
                    _healthPercent.toString(),
                    (v) => setState(() {
                      final parsed = double.tryParse(v);
                      if (parsed != null && parsed >= 0 && parsed <= 100) {
                        _healthPercent = parsed;
                      }
                    }),
                    isNumeric: true,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _healthColor.withAlpha(38),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Text(
                          '${_healthPercent.toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: _healthColor,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(Icons.edit_rounded, size: 14, color: _healthColor),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: LinearProgressIndicator(
                value: _healthPercent / 100,
                minHeight: 12,
                backgroundColor: _healthColor.withAlpha(38),
                valueColor: AlwaysStoppedAnimation<Color>(_healthColor),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _lang.t('Machine Health Indicator', 'મશીન આરોગ્ય સૂચક'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  _lang.t('Tap % to edit', '% ટેપ કરો'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(ThemeData theme) {
    final actions = [
      _QuickAction(
        icon: Icons.assignment_rounded,
        label: _lang.t('Daily Report', 'દૈનિક અહેવાલ'),
        color: const Color(0xFF2563EB),
        route: AppRoutes.dailyReportScreen,
      ),
      _QuickAction(
        icon: Icons.people_rounded,
        label: _lang.t('Customers', 'ગ્રાહકો'),
        color: const Color(0xFF059669),
        route: AppRoutes.customerManagementScreen,
      ),
      _QuickAction(
        icon: Icons.account_balance_wallet_rounded,
        label: _lang.t('P&L', 'નફો-નુકસાન'),
        color: const Color(0xFF7C3AED),
        route: AppRoutes.moneyDashboardScreen,
      ),
      _QuickAction(
        icon: Icons.build_circle_rounded,
        label: _lang.t('Maintenance', 'જાળવણી'),
        color: const Color(0xFFD97706),
        route: AppRoutes.maintenanceScreen,
      ),
    ];

    final actions2 = [
      _QuickAction(
        icon: Icons.account_balance_rounded,
        label: _lang.t('Partner Ledger', 'ભાગીદારી ખાતો'),
        color: const Color(0xFF0891B2),
        route: AppRoutes.partnerLedgerScreen,
      ),
      _QuickAction(
        icon: Icons.home_work_rounded,
        label: _lang.t('Rent Mgmt', 'ભાડા વ્યવસ્થા'),
        color: const Color(0xFFB45309),
        route: AppRoutes.rentManagementScreen,
      ),
      _QuickAction(
        icon: Icons.bar_chart_rounded,
        label: _lang.t('Summary', 'સારાંશ'),
        color: const Color(0xFF7C3AED),
        route: AppRoutes.monthlySummaryScreen,
      ),
      _QuickAction(
        icon: Icons.handshake_rounded,
        label: _lang.t('Settlements', 'સેટલમેન્ટ'),
        color: const Color(0xFF059669),
        route: AppRoutes.settlementScreen,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _lang.t('Quick Actions', 'ઝડપી ક્રિયાઓ'),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          _buildActionRow(theme, actions),
          const SizedBox(height: 10),
          _buildActionRow(theme, actions2),
        ],
      ),
    );
  }

  Widget _buildActionRow(ThemeData theme, List<_QuickAction> actions) {
    return Row(
      children: actions.asMap().entries.map((e) {
        final a = e.value;
        final isLast = e.key == actions.length - 1;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: isLast ? 0 : 10),
            child: GestureDetector(
              onTap: () => context.push(a.route),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: a.color.withAlpha(20),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: a.color.withAlpha(64), width: 1),
                ),
                child: Column(
                  children: [
                    Icon(a.icon, size: 22, color: a.color),
                    const SizedBox(height: 6),
                    Text(
                      a.label,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: a.color,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  String _formatAmount(double amount) {
    if (amount.abs() >= 100000) {
      return '${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount.abs() >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    }
    return amount.toStringAsFixed(0);
  }
}

class _KpiItem {
  final String icon;
  final String label;
  final String value;
  final String rawValue;
  final Color color;
  final Function(String)? onEdit;
  final bool isReadOnly;

  const _KpiItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.rawValue,
    required this.color,
    this.onEdit,
    this.isReadOnly = false,
  });
}

class _QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final String route;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.route,
  });
}
