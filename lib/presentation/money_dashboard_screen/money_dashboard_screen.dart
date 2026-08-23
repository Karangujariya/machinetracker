import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/language_service.dart';

class MoneyDashboardScreen extends StatefulWidget {
  const MoneyDashboardScreen({super.key});

  @override
  State<MoneyDashboardScreen> createState() => _MoneyDashboardScreenState();
}

class _MoneyDashboardScreenState extends State<MoneyDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final LanguageService _lang = LanguageService();

  // P&L values
  double _rentalIncome = 180000;
  double _driverCost = 22000;
  double _maintenanceCost = 8500;
  double _insuranceReserve = 3500;
  double _tyreReserve = 2000;
  double _otherCost = 1500;
  double _emiAmount = 43750;

  // EMI Simulator
  double _machinePrice = 2100000;
  double _downPayment = 525000;
  double _interestRate = 12;
  int _tenureMonths = 36;
  int _downPaymentPercent = 25;

  double get _loanAmount => _machinePrice - _downPayment;
  double get _totalExpenses =>
      _driverCost +
      _maintenanceCost +
      _insuranceReserve +
      _tyreReserve +
      _otherCost +
      _emiAmount;
  double get _netProfit => _rentalIncome - _totalExpenses;

  double get _calculatedEmi {
    if (_loanAmount <= 0 || _tenureMonths <= 0) return 0;
    final r = _interestRate / 100 / 12;
    if (r == 0) return _loanAmount / _tenureMonths;
    return _loanAmount *
        r *
        (1 + r).pow(_tenureMonths) /
        ((1 + r).pow(_tenureMonths) - 1);
  }

  double get _totalInterest => (_calculatedEmi * _tenureMonths) - _loanAmount;
  double get _totalRepayment => _calculatedEmi * _tenureMonths;
  double get _monthlySurplus => _rentalIncome - _totalExpenses;
  double get _breakEvenRental => _totalExpenses;
  double get _monthsToRecoverDownPayment =>
      _monthlySurplus > 0 ? _downPayment / _monthlySurplus : double.infinity;

  @override
  void initState() {
    super.initState();
    _lang.addListener(_onLangChange);
    _tabController = TabController(length: 2, vsync: this);
  }

  void _onLangChange() => setState(() {});

  @override
  void dispose() {
    _lang.removeListener(_onLangChange);
    _tabController.dispose();
    super.dispose();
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
          _lang.t('Money Dashboard', 'નાણા ડેશબોર્ડ'),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primary,
          unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
          indicatorColor: AppTheme.primary,
          indicatorWeight: 3,
          labelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
          tabs: const [
            Tab(text: 'Monthly P&L'),
            Tab(text: 'EMI Simulator'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildPnLTab(theme), _buildEmiSimulatorTab(theme)],
      ),
    );
  }

  Widget _buildPnLTab(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildNetProfitCard(theme),
          const SizedBox(height: 20),
          _buildIncomeSection(theme),
          const SizedBox(height: 20),
          _buildExpensesSection(theme),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildNetProfitCard(ThemeData theme) {
    final isProfit = _netProfit >= 0;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isProfit
              ? [AppTheme.success, const Color(0xFF1A5C3A)]
              : [AppTheme.error, const Color(0xFF7F1D1D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'MONTHLY P&L',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Colors.white.withAlpha(204),
                  letterSpacing: 1.5,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(51),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isProfit ? '✓ PROFIT' : '✗ LOSS',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '₹${_formatAmount(_netProfit.abs())}',
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -1,
            ),
          ),
          Text(
            'NET ${isProfit ? 'PROFIT' : 'LOSS'} this month',
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withAlpha(204),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildPnLStat(
                'Income',
                '₹${_formatAmount(_rentalIncome)}',
                Colors.white,
              ),
              Container(
                width: 1,
                height: 30,
                color: Colors.white.withAlpha(77),
                margin: const EdgeInsets.symmetric(horizontal: 16),
              ),
              _buildPnLStat(
                'Expenses',
                '₹${_formatAmount(_totalExpenses)}',
                Colors.white,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPnLStat(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: color.withAlpha(179),
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildIncomeSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '💰 Income',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        _buildEditableRow(
          theme,
          label: 'Rental Income',
          value: _rentalIncome,
          color: AppTheme.success,
          onEdit: (v) => setState(
            () => _rentalIncome = double.tryParse(v) ?? _rentalIncome,
          ),
        ),
      ],
    );
  }

  Widget _buildExpensesSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '📉 Expenses',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.outlineLight, width: 1),
          ),
          child: Column(
            children: [
              _buildExpenseRow(
                theme,
                '👨‍🔧 Driver',
                _driverCost,
                (v) => setState(
                  () => _driverCost = double.tryParse(v) ?? _driverCost,
                ),
              ),
              _buildDivider(),
              _buildExpenseRow(
                theme,
                '🔧 Maintenance',
                _maintenanceCost,
                (v) => setState(
                  () =>
                      _maintenanceCost = double.tryParse(v) ?? _maintenanceCost,
                ),
              ),
              _buildDivider(),
              _buildExpenseRow(
                theme,
                '🛡️ Insurance Reserve',
                _insuranceReserve,
                (v) => setState(
                  () => _insuranceReserve =
                      double.tryParse(v) ?? _insuranceReserve,
                ),
              ),
              _buildDivider(),
              _buildExpenseRow(
                theme,
                '🔄 Tyre Reserve',
                _tyreReserve,
                (v) => setState(
                  () => _tyreReserve = double.tryParse(v) ?? _tyreReserve,
                ),
              ),
              _buildDivider(),
              _buildExpenseRow(
                theme,
                '📦 Other',
                _otherCost,
                (v) => setState(
                  () => _otherCost = double.tryParse(v) ?? _otherCost,
                ),
              ),
              _buildDivider(),
              _buildExpenseRow(
                theme,
                '💳 EMI',
                _emiAmount,
                (v) => setState(
                  () => _emiAmount = double.tryParse(v) ?? _emiAmount,
                ),
                isHighlighted: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExpenseRow(
    ThemeData theme,
    String label,
    double value,
    Function(String) onEdit, {
    bool isHighlighted = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isHighlighted ? FontWeight.w800 : FontWeight.w600,
                color: isHighlighted
                    ? AppTheme.error
                    : theme.colorScheme.onSurface,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => _editValue(label, value.toString(), onEdit),
            child: Row(
              children: [
                Text(
                  '₹${_formatAmount(value)}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: isHighlighted ? AppTheme.error : AppTheme.warning,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.edit_rounded,
                  size: 14,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableRow(
    ThemeData theme, {
    required String label,
    required double value,
    required Color color,
    required Function(String) onEdit,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withAlpha(77), width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
          GestureDetector(
            onTap: () => _editValue(label, value.toString(), onEdit),
            child: Row(
              children: [
                Text(
                  '₹${_formatAmount(value)}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.edit_rounded, size: 16, color: color),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(height: 1, color: AppTheme.outlineVariantLight, indent: 16);
  }

  Widget _buildEmiSimulatorTab(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'EMI / Loan Simulator',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Enter loan details to calculate EMI and break-even',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          _buildEmiInputCard(theme),
          const SizedBox(height: 20),
          _buildDownPaymentButtons(theme),
          const SizedBox(height: 20),
          _buildEmiResultsCard(theme),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildEmiInputCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.outlineLight, width: 1),
      ),
      child: Column(
        children: [
          _buildEmiField(
            theme,
            'Machine Price (₹)',
            _machinePrice,
            (v) => setState(() {
              _machinePrice = double.tryParse(v) ?? _machinePrice;
              _downPayment = _machinePrice * _downPaymentPercent / 100;
            }),
          ),
          _buildDivider(),
          _buildEmiField(
            theme,
            'Down Payment (₹)',
            _downPayment,
            (v) => setState(
              () => _downPayment = double.tryParse(v) ?? _downPayment,
            ),
          ),
          _buildDivider(),
          _buildEmiField(
            theme,
            'Interest Rate (%)',
            _interestRate,
            (v) => setState(
              () => _interestRate = double.tryParse(v) ?? _interestRate,
            ),
          ),
          _buildDivider(),
          _buildEmiField(
            theme,
            'Tenure (months)',
            _tenureMonths.toDouble(),
            (v) => setState(
              () => _tenureMonths = int.tryParse(v) ?? _tenureMonths,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmiField(
    ThemeData theme,
    String label,
    double value,
    Function(String) onEdit,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
          GestureDetector(
            onTap: () => _editValue(label, value.toString(), onEdit),
            child: Row(
              children: [
                Text(
                  label.contains('%')
                      ? '${value.toStringAsFixed(1)}%'
                      : label.contains('months')
                      ? '${value.toInt()} mo'
                      : '₹${_formatAmount(value)}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.edit_rounded,
                  size: 14,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDownPaymentButtons(ThemeData theme) {
    final percents = [10, 15, 20, 25, 30];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Down Payment %',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: percents
              .map(
                (p) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: p == percents.last ? 0 : 8),
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _downPaymentPercent = p;
                        _downPayment = _machinePrice * p / 100;
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _downPaymentPercent == p
                              ? AppTheme.primary
                              : AppTheme.surfaceLight,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _downPaymentPercent == p
                                ? AppTheme.primary
                                : AppTheme.outlineLight,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          '$p%',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: _downPaymentPercent == p
                                ? Colors.white
                                : theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildEmiResultsCard(ThemeData theme) {
    final results = [
      _EmiResult(
        label: 'Monthly EMI',
        value: '₹${_formatAmount(_calculatedEmi)}',
        color: AppTheme.primary,
        isLarge: true,
      ),
      _EmiResult(
        label: 'Total Interest',
        value: '₹${_formatAmount(_totalInterest)}',
        color: AppTheme.warning,
      ),
      _EmiResult(
        label: 'Total Repayment',
        value: '₹${_formatAmount(_totalRepayment)}',
        color: AppTheme.error,
      ),
      _EmiResult(
        label: 'Monthly Surplus',
        value: '₹${_formatAmount(_monthlySurplus)}',
        color: _monthlySurplus >= 0 ? AppTheme.success : AppTheme.error,
      ),
      _EmiResult(
        label: 'Break-even Rental',
        value: '₹${_formatAmount(_breakEvenRental)}',
        color: const Color(0xFF7C3AED),
      ),
      _EmiResult(
        label: 'Months to Recover DP',
        value: _monthsToRecoverDownPayment.isInfinite
            ? '∞'
            : '${_monthsToRecoverDownPayment.toStringAsFixed(0)} mo',
        color: const Color(0xFF0891B2),
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primary.withAlpha(20),
            AppTheme.primary.withAlpha(5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primary.withAlpha(51), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Simulation Results',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.8,
            ),
            itemCount: results.length,
            itemBuilder: (ctx, i) {
              final r = results[i];
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: r.color.withAlpha(51), width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      r.label,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      r.value,
                      style: TextStyle(
                        fontSize: r.isLarge ? 18 : 15,
                        fontWeight: FontWeight.w900,
                        color: r.color,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _editValue(String label, String current, Function(String) onSave) {
    final ctrl = TextEditingController(text: current);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Edit $label',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: label,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              onSave(ctrl.text.trim());
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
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

class _EmiResult {
  final String label;
  final String value;
  final Color color;
  final bool isLarge;
  const _EmiResult({
    required this.label,
    required this.value,
    required this.color,
    this.isLarge = false,
  });
}

extension _DoubleExt on double {
  double pow(int exp) {
    double result = 1;
    for (int i = 0; i < exp; i++) {
      result *= this;
    }
    return result;
  }
}
