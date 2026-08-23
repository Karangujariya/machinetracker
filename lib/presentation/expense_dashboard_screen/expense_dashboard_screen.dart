import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../services/language_service.dart';
import './widgets/account_card_widget.dart';
import './widgets/dashboard_app_bar_widget.dart';
import './widgets/hero_balance_widget.dart';
import './widgets/kpi_grid_widget.dart';
import './widgets/overview_chart_widget.dart';
import './widgets/partnership_balance_widget.dart';
import './widgets/recent_expenses_widget.dart';
import './widgets/time_filter_widget.dart';

class ExpenseDashboardScreen extends StatefulWidget {
  const ExpenseDashboardScreen({super.key});

  @override
  State<ExpenseDashboardScreen> createState() => _ExpenseDashboardScreenState();
}

class _ExpenseDashboardScreenState extends State<ExpenseDashboardScreen> {
  // TODO: Replace with Riverpod/Bloc for production
  String _selectedPeriod = 'MONTH';
  final LanguageService _lang = LanguageService();

  // Mock expense summary data
  final Map<String, double> _monthlySummary = {
    'Petrol': 8450,
    'Repair': 14200,
    'EMI': 22000,
    'Other': 3180,
  };

  double get _totalSpent => _monthlySummary.values.fold(0, (a, b) => a + b);

  // Chart data by period
  Map<String, Map<String, double>> get _periodData => {
    'DAY': {'Petrol': 280, 'Repair': 0, 'EMI': 0, 'Other': 120},
    'WEEK': {'Petrol': 1840, 'Repair': 2400, 'EMI': 0, 'Other': 680},
    'MONTH': _monthlySummary,
    'YEAR': {'Petrol': 98400, 'Repair': 167200, 'EMI': 264000, 'Other': 38160},
  };

  Map<String, double> get _currentData => _periodData[_selectedPeriod]!;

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

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width >= 600;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            DashboardAppBarWidget(onNotificationTap: () {}, onMenuTap: () {}),
            Expanded(
              child: isTablet
                  ? _buildTabletLayout(theme)
                  : _buildPhoneLayout(theme),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go(AppRoutes.addEditExpenseScreen),
        icon: const Icon(Icons.add_rounded),
        label: Text(_lang.t('Add Expense', 'ખર્ચ ઉમેરો')),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildPhoneLayout(ThemeData theme) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                HeroBalanceWidget(
                  totalSpent: _totalSpent,
                  period: _selectedPeriod,
                  onViewHistory: () =>
                      context.go(AppRoutes.expenseHistoryScreen),
                ),
                const SizedBox(height: 16),
                PartnershipBalanceWidget(
                  onViewSplits: () => context.push(AppRoutes.settlementScreen),
                ),
                const SizedBox(height: 16),
                TimeFilterWidget(
                  selected: _selectedPeriod,
                  onChanged: (p) => setState(() => _selectedPeriod = p),
                ),
                const SizedBox(height: 16),
                OverviewChartWidget(
                  data: _currentData,
                  period: _selectedPeriod,
                  onViewHistory: () =>
                      context.go(AppRoutes.expenseHistoryScreen),
                ),
                const SizedBox(height: 16),
                KpiGridWidget(
                  totalSpent: _currentData.values.fold(0, (a, b) => a + b),
                  petrolCost: _currentData['Petrol'] ?? 0,
                  repairCost: _currentData['Repair'] ?? 0,
                  emiPaid: _currentData['EMI'] ?? 0,
                ),
                const SizedBox(height: 16),
                _buildSectionHeader(theme, 'Category Breakdown', 'કેટેગરી વિભાજન'),
                const SizedBox(height: 12),
                SizedBox(
                  height: 130,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    children: _currentData.entries.map((e) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: AccountCardWidget(
                          label: e.key,
                          amount: e.value,
                          percentage: _totalSpent > 0
                              ? (e.value / _totalSpent * 100)
                              : 0,
                          color: AppTheme.categoryColor(e.key),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
                _buildSectionHeader(theme, 'Recent Expenses', 'તાજેતરના ખર્ચ'),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
          sliver: RecentExpensesWidget(
            onEditExpense: (data) =>
                context.push(AppRoutes.addEditExpenseScreen, extra: data),
          ),
        ),
      ],
    );
  }

  Widget _buildTabletLayout(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 6,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  HeroBalanceWidget(
                    totalSpent: _totalSpent,
                    period: _selectedPeriod,
                    onViewHistory: () =>
                        context.go(AppRoutes.expenseHistoryScreen),
                  ),
                  const SizedBox(height: 16),
                  TimeFilterWidget(
                    selected: _selectedPeriod,
                    onChanged: (p) => setState(() => _selectedPeriod = p),
                  ),
                  const SizedBox(height: 16),
                  OverviewChartWidget(
                    data: _currentData,
                    period: _selectedPeriod,
                    onViewHistory: () =>
                        context.go(AppRoutes.expenseHistoryScreen),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            flex: 4,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  KpiGridWidget(
                    totalSpent: _currentData.values.fold(0, (a, b) => a + b),
                    petrolCost: _currentData['Petrol'] ?? 0,
                    repairCost: _currentData['Repair'] ?? 0,
                    emiPaid: _currentData['EMI'] ?? 0,
                  ),
                  const SizedBox(height: 16),
                  _buildSectionHeader(theme, 'Recent Expenses', 'તાજેતરના ખર્ચ'),
                  const SizedBox(height: 12),
                  RecentExpensesWidget(
                    onEditExpense: (data) => context.push(
                      AppRoutes.addEditExpenseScreen,
                      extra: data,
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

  Widget _buildSectionHeader(ThemeData theme, String titleEn, String titleGu) {
    final title = _lang.t(titleEn, titleGu);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: theme.textTheme.titleSmall),
        if (titleEn == 'Recent Expenses')
          GestureDetector(
            onTap: () => context.go(AppRoutes.expenseHistoryScreen),
            child: Text(
              _lang.t('VIEW ALL', 'બધા જુઓ'),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.primary,
                letterSpacing: 0.4,
              ),
            ),
          ),
      ],
    );
  }
}