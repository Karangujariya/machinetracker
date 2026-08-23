import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/language_service.dart';
import '../../theme/app_theme.dart';

// ─── Shared ledger store (used by Settlement screen) ─────────────────────────
class LedgerStore {
  static final List<LedgerEntry> entries = [
    LedgerEntry(
      type: LedgerType.credit,
      amount: 90000,
      description: 'Rental income - Sunrise Constructions',
      partsName: '',
      date: '01/08/2025',
      resolvedBy: '',
      month: 'August 2025',
      receiptPath: null,
      isSettled: false,
    ),
    LedgerEntry(
      type: LedgerType.debit,
      amount: 4500,
      description: 'Hydraulic seal replacement',
      partsName: 'Hydraulic Seal Kit',
      date: '05/08/2025',
      resolvedBy: 'Mechanic',
      month: 'August 2025',
      receiptPath: null,
      isSettled: false,
    ),
    LedgerEntry(
      type: LedgerType.debit,
      amount: 1200,
      description: 'Engine oil change',
      partsName: 'Engine Oil 15W-40',
      date: '10/08/2025',
      resolvedBy: 'Self',
      month: 'August 2025',
      receiptPath: null,
      isSettled: false,
    ),
    LedgerEntry(
      type: LedgerType.credit,
      amount: 82500,
      description: 'Rental income - Bharat Infra Ltd',
      partsName: '',
      date: '12/08/2025',
      resolvedBy: '',
      month: 'August 2025',
      receiptPath: null,
      isSettled: false,
    ),
    LedgerEntry(
      type: LedgerType.debit,
      amount: 8200,
      description: 'Hydraulic pump pressure issue repair',
      partsName: 'Pressure Relief Valve',
      date: '18/08/2025',
      resolvedBy: 'Mechanic',
      month: 'August 2025',
      receiptPath: null,
      isSettled: false,
    ),
    LedgerEntry(
      type: LedgerType.credit,
      amount: 90000,
      description: 'Rental income - Sunrise Constructions',
      partsName: '',
      date: '01/07/2025',
      resolvedBy: '',
      month: 'July 2025',
      receiptPath: null,
      isSettled: false,
    ),
    LedgerEntry(
      type: LedgerType.debit,
      amount: 3500,
      description: 'Air filter replacement',
      partsName: 'Air Filter Element',
      date: '15/07/2025',
      resolvedBy: 'Self',
      month: 'July 2025',
      receiptPath: null,
      isSettled: false,
    ),
  ];

  static void addEntry(LedgerEntry e) => entries.insert(0, e);
  static void removeAt(int i) => entries.removeAt(i);
  static void replaceAt(int i, LedgerEntry e) => entries[i] = e;

  static String currentMonthLabel() {
    final now = DateTime.now();
    const months = [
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
    return '${months[now.month - 1]} ${now.year}';
  }
}

enum LedgerType { credit, debit }

class LedgerEntry {
  LedgerType type;
  double amount;
  String description;
  String partsName;
  String date;
  String resolvedBy;
  String month;
  String? receiptPath;
  bool isSettled;

  LedgerEntry({
    required this.type,
    required this.amount,
    required this.description,
    required this.partsName,
    required this.date,
    required this.resolvedBy,
    required this.month,
    this.receiptPath,
    this.isSettled = false,
  });
}

// ─── Screen ──────────────────────────────────────────────────────────────────
class PartnerLedgerScreen extends StatefulWidget {
  const PartnerLedgerScreen({super.key});

  @override
  State<PartnerLedgerScreen> createState() => _PartnerLedgerScreenState();
}

class _PartnerLedgerScreenState extends State<PartnerLedgerScreen>
    with SingleTickerProviderStateMixin {
  final LanguageService _lang = LanguageService();
  final ImagePicker _picker = ImagePicker();
  late TabController _tabController;

  late String _selectedMonth;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _lang.addListener(_onLangChange);
    // Auto-default to current month
    _selectedMonth = LedgerStore.currentMonthLabel();
    // If no entries for current month, fall back to first available
    if (_filteredEntries.isEmpty && _months.isNotEmpty) {
      _selectedMonth = _months.first;
    }
  }

  void _onLangChange() => setState(() {});

  @override
  void dispose() {
    _tabController.dispose();
    _lang.removeListener(_onLangChange);
    super.dispose();
  }

  bool get _isGu => _lang.isGujarati;

  List<String> get _months {
    final months = LedgerStore.entries.map((e) => e.month).toSet().toList();
    months.sort((a, b) => b.compareTo(a));
    // Always include current month
    final cur = LedgerStore.currentMonthLabel();
    if (!months.contains(cur)) months.insert(0, cur);
    return months;
  }

  List<LedgerEntry> get _filteredEntries =>
      LedgerStore.entries.where((e) => e.month == _selectedMonth).toList();

  double get _totalCredit => _filteredEntries
      .where((e) => e.type == LedgerType.credit)
      .fold(0, (sum, e) => sum + e.amount);

  double get _totalDebit => _filteredEntries
      .where((e) => e.type == LedgerType.debit)
      .fold(0, (sum, e) => sum + e.amount);

  double get _netBalance => _totalCredit - _totalDebit;

  // ── Month picker ────────────────────────────────────────────────────────────
  Future<void> _pickMonth() async {
    final now = DateTime.now();
    DateTime picked = DateTime(now.year, now.month);

    // Parse current selection
    final parts = _selectedMonth.split(' ');
    if (parts.length == 2) {
      const monthNames = [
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
      final mIdx = monthNames.indexOf(parts[0]);
      final yr = int.tryParse(parts[1]);
      if (mIdx >= 0 && yr != null) picked = DateTime(yr, mIdx + 1);
    }

    await showDialog(
      context: context,
      builder: (ctx) {
        int selYear = picked.year;
        int selMonth = picked.month;
        return StatefulBuilder(
          builder: (ctx, setS) {
            const monthNames = [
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
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(
                _isGu ? 'મહિનો પસંદ કરો' : 'Select Month',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Year row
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
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          childAspectRatio: 2.2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                    itemCount: 12,
                    itemBuilder: (_, i) {
                      final isSelected = selMonth == i + 1;
                      return GestureDetector(
                        onTap: () => setS(() => selMonth = i + 1),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppTheme.primary
                                : AppTheme.backgroundLight,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.primary
                                  : AppTheme.outlineLight,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              monthNames[i].substring(0, 3),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? Colors.white
                                    : Theme.of(ctx).colorScheme.onSurface,
                              ),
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
                  child: Text(_isGu ? 'રદ કરો' : 'Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    const monthNames = [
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
                    setState(() {
                      _selectedMonth = '${monthNames[selMonth - 1]} $selYear';
                    });
                    Navigator.pop(ctx);
                  },
                  child: Text(_isGu ? 'ઓ.કે.' : 'OK'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ── Calendar date picker ────────────────────────────────────────────────────
  Future<String?> _pickDate(BuildContext ctx, String current) async {
    DateTime initial = DateTime.now();
    if (current.isNotEmpty) {
      final parts = current.split('/');
      if (parts.length == 3) {
        final d = int.tryParse(parts[0]);
        final m = int.tryParse(parts[1]);
        final y = int.tryParse(parts[2]);
        if (d != null && m != null && y != null) {
          initial = DateTime(y, m, d);
        }
      }
    }
    final picked = await showDatePicker(
      context: ctx,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked == null) return null;
    return '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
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
          _isGu ? 'ભાગીદારી ખાતાવહી' : 'Partner Ledger',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: () => _showAddEntryDialog(theme),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.add_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _isGu ? 'ઉમેરો' : 'Add',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppTheme.primary,
          tabs: [
            Tab(text: _isGu ? 'બધા' : 'All'),
            Tab(text: _isGu ? 'જમા' : 'Credit'),
            Tab(text: _isGu ? 'ઉધાર' : 'Debit'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Month selector with edit button
          Container(
            color: AppTheme.surfaceLight,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_month_rounded,
                  size: 18,
                  color: AppTheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  _isGu ? 'મહિનો:' : 'Month:',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _months
                          .map(
                            (m) => GestureDetector(
                              onTap: () => setState(() => _selectedMonth = m),
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: _selectedMonth == m
                                      ? AppTheme.primary
                                      : AppTheme.backgroundLight,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: _selectedMonth == m
                                        ? AppTheme.primary
                                        : AppTheme.outlineLight,
                                  ),
                                ),
                                child: Text(
                                  m,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: _selectedMonth == m
                                        ? Colors.white
                                        : theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
                // Edit month button
                GestureDetector(
                  onTap: _pickMonth,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.edit_calendar_rounded,
                      size: 18,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Monthly summary
          _buildMonthlySummary(theme),
          // Entries list
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildEntryList(theme, _filteredEntries),
                _buildEntryList(
                  theme,
                  _filteredEntries
                      .where((e) => e.type == LedgerType.credit)
                      .toList(),
                ),
                _buildEntryList(
                  theme,
                  _filteredEntries
                      .where((e) => e.type == LedgerType.debit)
                      .toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlySummary(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primary, AppTheme.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(
            _isGu ? 'માસિક સારાંશ' : 'Monthly Summary',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _summaryItem(
                  _isGu ? 'કુલ જમા' : 'Total Credit',
                  _totalCredit,
                  AppTheme.success,
                  Icons.arrow_downward_rounded,
                ),
              ),
              Container(width: 1, height: 50, color: Colors.white24),
              Expanded(
                child: _summaryItem(
                  _isGu ? 'કુલ ઉધાર' : 'Total Debit',
                  _totalDebit,
                  Colors.redAccent,
                  Icons.arrow_upward_rounded,
                ),
              ),
              Container(width: 1, height: 50, color: Colors.white24),
              Expanded(
                child: _summaryItem(
                  _isGu ? 'ચોખ્ખો' : 'Net Balance',
                  _netBalance,
                  _netBalance >= 0 ? AppTheme.success : Colors.redAccent,
                  Icons.account_balance_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(30),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_rounded, size: 16, color: Colors.white70),
                const SizedBox(width: 6),
                Text(
                  '${_isGu ? 'પ્રત્યેક ભાગીદારનો હિસ્સો' : 'Each partner share'}: ₹${_formatAmount(_netBalance / 2)}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(String label, double amount, Color color, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(height: 4),
        Text(
          '₹${_formatAmount(amount.abs())}',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.white70),
        ),
      ],
    );
  }

  Widget _buildEntryList(ThemeData theme, List<LedgerEntry> entries) {
    if (entries.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 56,
              color: AppTheme.primary.withAlpha(100),
            ),
            const SizedBox(height: 12),
            Text(
              _isGu ? 'કોઈ નોંધ નથી' : 'No entries',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
      physics: const BouncingScrollPhysics(),
      itemCount: entries.length,
      itemBuilder: (ctx, i) => _buildEntryCard(theme, entries[i]),
    );
  }

  Widget _buildEntryCard(ThemeData theme, LedgerEntry entry) {
    final isCredit = entry.type == LedgerType.credit;
    final color = isCredit ? AppTheme.success : AppTheme.error;
    final globalIndex = LedgerStore.entries.indexOf(entry);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withAlpha(50), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withAlpha(25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isCredit
                      ? Icons.arrow_downward_rounded
                      : Icons.arrow_upward_rounded,
                  size: 22,
                  color: color,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.description,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 11,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          entry.date,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (entry.partsName.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Icon(
                            Icons.build_rounded,
                            size: 11,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              entry.partsName,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (entry.resolvedBy.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            Icons.person_rounded,
                            size: 11,
                            color: AppTheme.primary,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${_isGu ? 'ઉકેલ' : 'By'}: ${entry.resolvedBy}',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                    // Receipt indicator
                    if (entry.receiptPath != null &&
                        entry.receiptPath!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.attach_file_rounded,
                            size: 11,
                            color: AppTheme.primary,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            _isGu ? 'રસીદ જોડેલ' : 'Receipt attached',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${isCredit ? '+' : '-'}₹${_formatAmount(entry.amount)}',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => _showAddEntryDialog(
                          theme,
                          existing: entry,
                          index: globalIndex,
                        ),
                        child: Icon(
                          Icons.edit_rounded,
                          size: 16,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => _confirmDeleteEntry(globalIndex),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          size: 16,
                          color: AppTheme.error,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmDeleteEntry(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          _isGu ? 'નોંધ કાઢી નાખો?' : 'Delete Entry?',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_isGu ? 'રદ કરો' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => LedgerStore.removeAt(index));
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: Text(_isGu ? 'કાઢી નાખો' : 'Delete'),
          ),
        ],
      ),
    );
  }

  void _showAddEntryDialog(
    ThemeData theme, {
    LedgerEntry? existing,
    int? index,
  }) {
    LedgerType selectedType = existing?.type ?? LedgerType.debit;
    final amountCtrl = TextEditingController(
      text: existing?.amount.toStringAsFixed(0) ?? '',
    );
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final partsCtrl = TextEditingController(text: existing?.partsName ?? '');
    final dateCtrl = TextEditingController(text: existing?.date ?? '');
    final resolvedByCtrl = TextEditingController(
      text: existing?.resolvedBy ?? '',
    );
    String resolvedByOption = existing?.resolvedBy.isNotEmpty == true
        ? existing!.resolvedBy
        : 'Mechanic';
    String? receiptNote = existing?.receiptPath;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            existing == null
                ? (_isGu ? 'નોંધ ઉમેરો' : 'Add Entry')
                : (_isGu ? 'નોંધ સંપાદિત કરો' : 'Edit Entry'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Type selector
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setDialogState(
                          () => selectedType = LedgerType.credit,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: selectedType == LedgerType.credit
                                ? AppTheme.success
                                : AppTheme.backgroundLight,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: selectedType == LedgerType.credit
                                  ? AppTheme.success
                                  : AppTheme.outlineLight,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              _isGu ? '✅ જમા' : '✅ Credit',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: selectedType == LedgerType.credit
                                    ? Colors.white
                                    : theme.colorScheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setDialogState(
                          () => selectedType = LedgerType.debit,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: selectedType == LedgerType.debit
                                ? AppTheme.error
                                : AppTheme.backgroundLight,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: selectedType == LedgerType.debit
                                  ? AppTheme.error
                                  : AppTheme.outlineLight,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              _isGu ? '❌ ઉધાર' : '❌ Debit',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: selectedType == LedgerType.debit
                                    ? Colors.white
                                    : theme.colorScheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _dialogField(
                  amountCtrl,
                  _isGu ? 'રકમ (₹)' : 'Amount (₹)',
                  isNumber: true,
                ),
                const SizedBox(height: 10),
                _dialogField(
                  descCtrl,
                  _isGu ? 'કારણ / વર્ણન' : 'Reason / Description',
                ),
                const SizedBox(height: 10),
                // Date field with calendar picker
                _dateField(ctx, dateCtrl, setDialogState),
                const SizedBox(height: 10),
                if (selectedType == LedgerType.debit) ...[
                  _dialogField(partsCtrl, _isGu ? 'ભાગ નામ' : 'Parts Name'),
                  const SizedBox(height: 10),
                  Text(
                    _isGu ? 'ઉકેલ કોણે કર્યો?' : 'Resolved By?',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: ['Mechanic', 'Self', 'Other']
                        .map(
                          (opt) => GestureDetector(
                            onTap: () {
                              setDialogState(() {
                                resolvedByOption = opt;
                                resolvedByCtrl.text = opt;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: resolvedByOption == opt
                                    ? AppTheme.primary
                                    : AppTheme.backgroundLight,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: resolvedByOption == opt
                                      ? AppTheme.primary
                                      : AppTheme.outlineLight,
                                ),
                              ),
                              child: Text(
                                _isGu
                                    ? (opt == 'Mechanic'
                                          ? 'મિકેનિક'
                                          : opt == 'Self'
                                          ? 'જાતે'
                                          : 'અન્ય')
                                    : opt,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: resolvedByOption == opt
                                      ? Colors.white
                                      : theme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 8),
                  _dialogField(
                    resolvedByCtrl,
                    _isGu ? 'અથવા કસ્ટમ નામ' : 'Or custom name',
                  ),
                ],
                const SizedBox(height: 14),
                // Receipt upload section
                Text(
                  _isGu ? 'રસીદ / પ્રૂફ' : 'Receipt / Proof',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () {
                    _showReceiptOptions(ctx, (val) {
                      setDialogState(() => receiptNote = val);
                    });
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: receiptNote != null
                          ? AppTheme.success.withAlpha(20)
                          : AppTheme.backgroundLight,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: receiptNote != null
                            ? AppTheme.success
                            : AppTheme.outlineLight,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          receiptNote != null
                              ? Icons.check_circle_rounded
                              : Icons.upload_file_rounded,
                          size: 18,
                          color: receiptNote != null
                              ? AppTheme.success
                              : AppTheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            receiptNote != null
                                ? receiptNote!
                                : (_isGu
                                      ? 'રસીદ ઉમેરો (ફોટો / PDF / લિંક)'
                                      : 'Add receipt (Photo / PDF / Link)'),
                            style: TextStyle(
                              fontSize: 12,
                              color: receiptNote != null
                                  ? AppTheme.success
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (receiptNote != null)
                          GestureDetector(
                            onTap: () =>
                                setDialogState(() => receiptNote = null),
                            child: Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: AppTheme.error,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(_isGu ? 'રદ કરો' : 'Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(amountCtrl.text);
                if (amount != null &&
                    descCtrl.text.isNotEmpty &&
                    dateCtrl.text.isNotEmpty) {
                  final newEntry = LedgerEntry(
                    type: selectedType,
                    amount: amount,
                    description: descCtrl.text,
                    partsName: partsCtrl.text,
                    date: dateCtrl.text,
                    resolvedBy: resolvedByCtrl.text,
                    month: _selectedMonth,
                    receiptPath: receiptNote,
                    isSettled: existing?.isSettled ?? false,
                  );
                  setState(() {
                    if (index != null) {
                      LedgerStore.replaceAt(index, newEntry);
                    } else {
                      LedgerStore.addEntry(newEntry);
                    }
                  });
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(_isGu ? 'નોંધ સાચવાઈ' : 'Entry saved'),
                      backgroundColor: AppTheme.success,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                }
              },
              child: Text(_isGu ? 'સાચવો' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dateField(
    BuildContext ctx,
    TextEditingController ctrl,
    StateSetter setDialogState,
  ) {
    return GestureDetector(
      onTap: () async {
        final picked = await _pickDate(ctx, ctrl.text);
        if (picked != null) setDialogState(() => ctrl.text = picked);
      },
      child: AbsorbPointer(
        child: TextField(
          controller: ctrl,
          decoration: InputDecoration(
            labelText: _isGu ? 'તારીખ' : 'Date',
            suffixIcon: const Icon(Icons.calendar_today_rounded, size: 18),
          ),
        ),
      ),
    );
  }

  void _showReceiptOptions(BuildContext ctx, Function(String) onSelected) {
    showModalBottomSheet(
      context: ctx,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.outlineLight,
                borderRadius: BorderRadius.circular(100),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _isGu ? 'રસીદ ઉમેરો' : 'Add Receipt',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            _receiptOption(
              Icons.camera_alt_rounded,
              _isGu ? 'કેમેરા ફોટો' : 'Camera Photo',
              Colors.blue,
              () async {
                Navigator.pop(ctx);
                try {
                  final XFile? file = await _picker.pickImage(
                    source: ImageSource.camera,
                    maxWidth: 1920,
                    maxHeight: 1920,
                    imageQuality: 85,
                  );
                  if (file != null) onSelected(file.path);
                } catch (_) {}
              },
            ),
            _receiptOption(
              Icons.photo_library_rounded,
              _isGu ? 'ગેલેરી ફોટો' : 'Gallery Photo',
              Colors.purple,
              () async {
                Navigator.pop(ctx);
                try {
                  final XFile? file = await _picker.pickImage(
                    source: ImageSource.gallery,
                    maxWidth: 1920,
                    maxHeight: 1920,
                    imageQuality: 85,
                  );
                  if (file != null) onSelected(file.path);
                } catch (_) {}
              },
            ),
            _receiptOption(Icons.picture_as_pdf_rounded, 'PDF', Colors.red, () {
              Navigator.pop(ctx);
              _showTextInputReceipt(
                _isGu ? 'PDF ફાઇલ' : 'PDF file',
                onSelected,
              );
            }),
            _receiptOption(
              Icons.link_rounded,
              _isGu ? 'વેબ લિંક' : 'Web Link',
              Colors.teal,
              () {
                Navigator.pop(ctx);
                _showTextInputReceipt(
                  _isGu ? 'URL લિંક' : 'URL link',
                  onSelected,
                );
              },
            ),
            _receiptOption(
              Icons.note_alt_rounded,
              _isGu ? 'નોંધ' : 'Note',
              Colors.orange,
              () {
                Navigator.pop(ctx);
                _showTextInputReceipt(_isGu ? 'નોંધ' : 'Note', onSelected);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _receiptOption(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withAlpha(30),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        label,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      onTap: onTap,
    );
  }

  void _showTextInputReceipt(String hint, Function(String) onSave) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          _isGu ? 'વિગત દાખલ કરો' : 'Enter Details',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        content: TextField(
          controller: ctrl,
          decoration: InputDecoration(hintText: hint),
          maxLines: 2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_isGu ? 'રદ' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.isNotEmpty) {
                onSave(ctrl.text);
                Navigator.pop(ctx);
              }
            },
            child: Text(_isGu ? 'સાચવો' : 'Save'),
          ),
        ],
      ),
    );
  }

  Widget _dialogField(
    TextEditingController ctrl,
    String label, {
    bool isNumber = false,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(labelText: label),
    );
  }

  String _formatAmount(double amount) {
    if (amount >= 100000) return '${(amount / 100000).toStringAsFixed(1)}L';
    if (amount >= 1000) return '${(amount / 1000).toStringAsFixed(0)}K';
    return amount.toStringAsFixed(0);
  }
}
