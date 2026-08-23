import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state_widget.dart';
import '../../services/language_service.dart';
import './widgets/category_filter_chips_widget.dart';
import './widgets/date_group_header_widget.dart';
import './widgets/expense_detail_sheet_widget.dart';
import './widgets/expense_list_item_widget.dart';
import './widgets/history_app_bar_widget.dart';
import './widgets/promo_banner_widget.dart';
import './widgets/time_filter_widget.dart';

class _ExpenseModel {
  final String id;
  final String category;
  final String description;
  final double amount;
  final DateTime date;
  final String time;
  final int photoCount;
  final String imageUrl;
  final String semanticLabel;
  final String notes;

  const _ExpenseModel({
    required this.id,
    required this.category,
    required this.description,
    required this.amount,
    required this.date,
    required this.time,
    required this.photoCount,
    required this.imageUrl,
    required this.semanticLabel,
    required this.notes,
  });

  factory _ExpenseModel.fromMap(Map<String, dynamic> m) => _ExpenseModel(
    id: m['id'] as String,
    category: m['category'] as String,
    description: m['description'] as String,
    amount: (m['amount'] as num).toDouble(),
    date: m['date'] as DateTime,
    time: m['time'] as String,
    photoCount: m['photoCount'] as int,
    imageUrl: m['imageUrl'] as String,
    semanticLabel: m['semanticLabel'] as String,
    notes: m['notes'] as String,
  );
}

class ExpenseHistoryScreen extends StatefulWidget {
  const ExpenseHistoryScreen({super.key});

  @override
  State<ExpenseHistoryScreen> createState() => _ExpenseHistoryScreenState();
}

class _ExpenseHistoryScreenState extends State<ExpenseHistoryScreen> {
  // TODO: Replace with Riverpod/Bloc for production
  String _selectedPeriod = 'MONTH';
  String? _selectedCategory;
  bool _showBanner = true;
  final LanguageService _lang = LanguageService();

  static final List<Map<String, dynamic>> _expenseMaps = [
    {
      'id': 'E001',
      'category': 'Petrol',
      'description': 'Diesel fill-up at HP pump',
      'amount': 2840.0,
      'date': DateTime(2026, 8, 23),
      'time': '08:14 AM',
      'photoCount': 1,
      'imageUrl':
          'https://images.unsplash.com/photo-1638425637198-f4ebe6ef341a',
      'semanticLabel':
          'Fuel station pump with diesel nozzle at HP petrol station',
      'notes': 'Full tank — 42 litres at ₹67.50/litre',
    },
    {
      'id': 'E002',
      'category': 'Repair',
      'description': 'Hydraulic pump seal replacement',
      'amount': 8400.0,
      'date': DateTime(2026, 8, 22),
      'time': '02:30 PM',
      'photoCount': 3,
      'imageUrl':
          'https://img.rocket.new/generatedImages/rocket_gen_img_15caf548f-1772177991510.png',
      'semanticLabel': 'Mechanic repairing hydraulic pump in workshop',
      'notes': 'Raju Mechanic, Bhiwandi workshop. Parts + labour.',
    },
    {
      'id': 'E003',
      'category': 'EMI',
      'description': 'August EMI payment — SBI loan',
      'amount': 22000.0,
      'date': DateTime(2026, 8, 20),
      'time': '10:00 AM',
      'photoCount': 1,
      'imageUrl': '',
      'semanticLabel': 'Bank receipt for EMI payment',
      'notes': 'Loan A/C: XXXX4821. EMI 14 of 36.',
    },
    {
      'id': 'E004',
      'category': 'Other',
      'description': 'Operator daily wages',
      'amount': 900.0,
      'date': DateTime(2026, 8, 19),
      'time': '06:00 PM',
      'photoCount': 0,
      'imageUrl': '',
      'semanticLabel': '',
      'notes': 'Ramesh Kumar — 1 day wages',
    },
    {
      'id': 'E005',
      'category': 'Petrol',
      'description': 'Diesel fill-up — Bharat Petroleum',
      'amount': 3120.0,
      'date': DateTime(2026, 8, 18),
      'time': '07:45 AM',
      'photoCount': 1,
      'imageUrl':
          'https://img.rocket.new/generatedImages/rocket_gen_img_1038a8600-1766168781725.png',
      'semanticLabel': 'Bharat Petroleum fuel station exterior with pumps',
      'notes': '',
    },
    {
      'id': 'E006',
      'category': 'Repair',
      'description': 'Track shoe bolt tightening',
      'amount': 1200.0,
      'date': DateTime(2026, 8, 16),
      'time': '11:20 AM',
      'photoCount': 2,
      'imageUrl':
          'https://img.rocket.new/generatedImages/rocket_gen_img_1542e0e1b-1787465918437.png',
      'semanticLabel': 'Mechanic tightening track shoe bolts on excavator',
      'notes': 'Preventive maintenance — no major issue found',
    },
    {
      'id': 'E007',
      'category': 'Miscellaneous',
      'description': 'Grease and lubricants',
      'amount': 680.0,
      'date': DateTime(2026, 8, 15),
      'time': '09:00 AM',
      'photoCount': 1,
      'imageUrl': '',
      'semanticLabel': 'Lubricant cans purchased for machine maintenance',
      'notes': 'Castrol grease × 2 cartridges',
    },
    {
      'id': 'E008',
      'category': 'Petrol',
      'description': 'Diesel fill-up — Indian Oil',
      'amount': 2490.0,
      'date': DateTime(2026, 8, 14),
      'time': '06:30 AM',
      'photoCount': 1,
      'imageUrl':
          'https://img.rocket.new/generatedImages/rocket_gen_img_1ed6d041a-1766168784252.png',
      'semanticLabel':
          'Indian Oil fuel station with pump attendant filling diesel',
      'notes': '',
    },
    {
      'id': 'E009',
      'category': 'Other',
      'description': 'Site entry pass charges',
      'amount': 500.0,
      'date': DateTime(2026, 8, 12),
      'time': '08:00 AM',
      'photoCount': 0,
      'imageUrl': '',
      'semanticLabel': '',
      'notes': 'Weekly site access permit renewal',
    },
    {
      'id': 'E010',
      'category': 'Repair',
      'description': 'Engine air filter replacement',
      'amount': 4600.0,
      'date': DateTime(2026, 8, 10),
      'time': '03:15 PM',
      'photoCount': 2,
      'imageUrl': '',
      'semanticLabel': 'New air filter component for excavator engine',
      'notes': 'Genuine Komatsu part. Replaced at 2200 hours.',
    },
  ];

  late List<_ExpenseModel> _allExpenses;
  late List<_ExpenseModel> _filteredExpenses;

  @override
  void initState() {
    super.initState();
    _lang.addListener(_onLangChange);
    _allExpenses = _expenseMaps.map(_ExpenseModel.fromMap).toList();
    _applyFilters();
  }

  void _onLangChange() => setState(() {});

  @override
  void dispose() {
    _lang.removeListener(_onLangChange);
    super.dispose();
  }

  void _applyFilters() {
    List<_ExpenseModel> filtered = List.from(_allExpenses);
    if (_selectedCategory != null) {
      filtered = filtered
          .where((e) => e.category == _selectedCategory)
          .toList();
    }
    setState(() => _filteredExpenses = filtered);
  }

  Map<String, List<_ExpenseModel>> get _groupedExpenses {
    final Map<String, List<_ExpenseModel>> groups = {};
    final now = DateTime(2026, 8, 23);
    for (final expense in _filteredExpenses) {
      final diff = now.difference(expense.date).inDays;
      String key;
      if (diff == 0) {
        key = 'TODAY, ${_fmt(expense.date)}';
      } else if (diff == 1) {
        key = 'YESTERDAY, ${_fmt(expense.date)}';
      } else {
        key = _fmt(expense.date).toUpperCase();
      }
      groups.putIfAbsent(key, () => []).add(expense);
    }
    return groups;
  }

  String _fmt(DateTime d) {
    const months = [
      '',
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];
    return '${d.day} ${months[d.month]}';
  }

  double get _periodTotal =>
      _filteredExpenses.fold(0, (sum, e) => sum + e.amount);

  void _showDetail(_ExpenseModel expense) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ExpenseDetailSheetWidget(
        id: expense.id,
        category: expense.category,
        description: expense.description,
        amount: expense.amount,
        date: '${expense.date.day} Aug 2026',
        time: expense.time,
        photoCount: expense.photoCount,
        imageUrl: expense.imageUrl,
        semanticLabel: expense.semanticLabel,
        notes: expense.notes,
        onEdit: () {
          Navigator.pop(context);
          context.push(
            AppRoutes.addEditExpenseScreen,
            extra: {
              'id': expense.id,
              'category': expense.category,
              'description': expense.description,
              'amount': expense.amount,
              'notes': expense.notes,
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width >= 600;
    final theme = Theme.of(context);
    final groups = _groupedExpenses;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: isTablet
            ? _buildTabletLayout(theme, groups)
            : _buildPhoneLayout(theme, groups),
      ),
    );
  }

  Widget _buildPhoneLayout(
    ThemeData theme,
    Map<String, List<_ExpenseModel>> groups,
  ) {
    return Column(
      children: [
        HistoryAppBarWidget(
          periodTotal: _periodTotal,
          expenseCount: _filteredExpenses.length,
        ),
        if (_showBanner)
          PromoBannerWidget(
            onDismiss: () => setState(() => _showBanner = false),
            onTap: () => context.go(AppRoutes.addEditExpenseScreen),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _lang.t('Transactions', 'વ્યવહારો'),
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    'Aug 1–23, 2026',
                    style: TextStyle(
                      fontSize: 11,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              HistoryTimeFilterWidget(
                selected: _selectedPeriod,
                onChanged: (p) => setState(() => _selectedPeriod = p),
              ),
              const SizedBox(height: 12),
              CategoryFilterChipsWidget(
                selected: _selectedCategory,
                onChanged: (c) {
                  setState(() => _selectedCategory = c);
                  _applyFilters();
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _filteredExpenses.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.receipt_long_rounded,
                  title: _lang.t('No expenses found', 'કોઈ ખર્ચ મળ્યો નથી'),
                  subtitle: _lang.t(
                    'No expenses match the selected filter. Try a different category or period.',
                    'ફિલ્ટર સાથે કોઈ ખર્ચ મળ્યો નથી. અલગ શ્રેણી અજમાવો.',
                  ),
                  ctaLabel: _lang.t('Add Expense', 'ખર્ચ ઉમેરો'),
                  onCta: () => context.go(AppRoutes.addEditExpenseScreen),
                )
              : RefreshIndicator(
                  color: AppTheme.primary,
                  onRefresh: () async {
                    // TODO: Refresh from database
                    await Future.delayed(const Duration(milliseconds: 800));
                  },
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    itemCount: _buildListItems(groups).length,
                    itemBuilder: (context, index) {
                      return _buildListItems(groups)[index];
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildTabletLayout(
    ThemeData theme,
    Map<String, List<_ExpenseModel>> groups,
  ) {
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: Column(
            children: [
              HistoryAppBarWidget(
                periodTotal: _periodTotal,
                expenseCount: _filteredExpenses.length,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _lang.t('Transactions', 'વ્યવહારો'),
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          'Aug 2026',
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    HistoryTimeFilterWidget(
                      selected: _selectedPeriod,
                      onChanged: (p) => setState(() => _selectedPeriod = p),
                    ),
                    const SizedBox(height: 12),
                    CategoryFilterChipsWidget(
                      selected: _selectedCategory,
                      onChanged: (c) {
                        setState(() => _selectedCategory = c);
                        _applyFilters();
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _filteredExpenses.isEmpty
                    ? EmptyStateWidget(
                        icon: Icons.receipt_long_rounded,
                        title: _lang.t(
                          'No expenses found',
                          'કોઈ ખર્ચ મળ્યો નથી',
                        ),
                        subtitle: _lang.t(
                          'Try a different filter.',
                          'અલગ ફિલ્ટર અજમાવો.',
                        ),
                      )
                    : RefreshIndicator(
                        color: AppTheme.primary,
                        onRefresh: () async {
                          await Future.delayed(
                            const Duration(milliseconds: 800),
                          );
                        },
                        child: ListView.builder(
                          physics: const BouncingScrollPhysics(
                            parent: AlwaysScrollableScrollPhysics(),
                          ),
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                          itemCount: _buildListItems(groups).length,
                          itemBuilder: (context, index) =>
                              _buildListItems(groups)[index],
                        ),
                      ),
              ),
            ],
          ),
        ),
        Container(width: 1, color: AppTheme.outlineVariantLight),
        Expanded(
          flex: 6,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.touch_app_rounded,
                  size: 48,
                  color: AppTheme.outlineLight,
                ),
                const SizedBox(height: 12),
                Text(
                  _lang.t(
                    'Tap any expense to view details',
                    'વિગત જોવા ખર્ચ ટેપ કરો',
                  ),
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildListItems(Map<String, List<_ExpenseModel>> groups) {
    final items = <Widget>[];
    for (final entry in groups.entries) {
      items.add(DateGroupHeaderWidget(label: entry.key));
      for (final expense in entry.value) {
        items.add(
          ExpenseListItemWidget(
            id: expense.id,
            category: expense.category,
            description: expense.description,
            amount: expense.amount,
            time: expense.time,
            photoCount: expense.photoCount,
            onTap: () => _showDetail(expense),
          ),
        );
      }
    }
    return items;
  }
}
