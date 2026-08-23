import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/language_service.dart';
import '../../theme/app_theme.dart';
import '../partner_ledger_screen/partner_ledger_screen.dart';

class RentManagementScreen extends StatefulWidget {
  const RentManagementScreen({super.key});

  @override
  State<RentManagementScreen> createState() => _RentManagementScreenState();
}

class _RentManagementScreenState extends State<RentManagementScreen> {
  final LanguageService _lang = LanguageService();
  final ImagePicker _picker = ImagePicker();

  late String _selectedMonth;

  // Rent records: month → list of company records
  final Map<String, List<_RentRecord>> _rentData = {
    'August 2025': [
      _RentRecord(
        company: 'Sunrise Constructions',
        totalRent: 180000,
        payments: [
          _Payment(
            amount: 100000,
            date: '05/08/2025',
            note: 'First instalment',
            receipt: null,
          ),
          _Payment(
            amount: 80000,
            date: '15/08/2025',
            note: 'Balance',
            receipt: null,
          ),
        ],
      ),
      _RentRecord(
        company: 'Bharat Infra Ltd',
        totalRent: 165000,
        payments: [
          _Payment(
            amount: 100000,
            date: '12/08/2025',
            note: 'Partial',
            receipt: null,
          ),
        ],
      ),
    ],
    'July 2025': [
      _RentRecord(
        company: 'Sunrise Constructions',
        totalRent: 180000,
        payments: [
          _Payment(
            amount: 180000,
            date: '07/07/2025',
            note: 'Full payment',
            receipt: null,
          ),
        ],
      ),
      _RentRecord(
        company: 'Bharat Infra Ltd',
        totalRent: 165000,
        payments: [
          _Payment(
            amount: 165000,
            date: '10/07/2025',
            note: 'Full payment',
            receipt: null,
          ),
        ],
      ),
    ],
  };

  @override
  void initState() {
    super.initState();
    _lang.addListener(_onLangChange);
    // Auto-default to current month
    _selectedMonth = _currentMonthLabel();
    if (!_rentData.containsKey(_selectedMonth)) {
      _rentData[_selectedMonth] = [];
    }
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

  List<String> get _months {
    final keys = _rentData.keys.toList();
    keys.sort((a, b) => b.compareTo(a));
    final cur = _currentMonthLabel();
    if (!keys.contains(cur)) keys.insert(0, cur);
    return keys;
  }

  List<_RentRecord> get _currentRecords => _rentData[_selectedMonth] ?? [];

  double get _totalExpected =>
      _currentRecords.fold(0, (sum, r) => sum + r.totalRent);
  double get _totalReceived =>
      _currentRecords.fold(0, (sum, r) => sum + r.paidAmount);
  double get _totalPending => _totalExpected - _totalReceived;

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

  // ── Month picker ────────────────────────────────────────────────────────────
  Future<void> _pickMonth() async {
    final now = DateTime.now();
    int selYear = now.year;
    int selMonth = now.month;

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
      if (mIdx >= 0 && yr != null) {
        selYear = yr;
        selMonth = mIdx + 1;
      }
    }

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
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
                child: Text(_isGu ? 'રદ' : 'Cancel'),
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
                  final newMonth = '${monthNames[selMonth - 1]} $selYear';
                  setState(() {
                    _selectedMonth = newMonth;
                    if (!_rentData.containsKey(newMonth)) {
                      _rentData[newMonth] = [];
                    }
                  });
                  Navigator.pop(ctx);
                },
                child: Text(_isGu ? 'ઓ.કે.' : 'OK'),
              ),
            ],
          );
        },
      ),
    );
  }

  // ── Add payment to ledger as credit ────────────────────────────────────────
  void _addCreditToLedger(
    String company,
    double amount,
    String date,
    String month,
  ) {
    LedgerStore.addEntry(
      LedgerEntry(
        type: LedgerType.credit,
        amount: amount,
        description: 'Rental income - $company',
        partsName: '',
        date: date,
        resolvedBy: '',
        month: month,
        receiptPath: null,
        isSettled: false,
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
          _isGu ? 'ભાડા વ્યવસ્થાપન' : 'Rent Management',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: () => _showAddCompanyDialog(theme),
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
      ),
      body: Column(
        children: [
          // Month selector
          Container(
            color: AppTheme.surfaceLight,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _months
                          .map(
                            (m) => GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedMonth = m;
                                  if (!_rentData.containsKey(m)) {
                                    _rentData[m] = [];
                                  }
                                });
                              },
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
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
          // Summary card
          _buildSummaryCard(theme),
          // Records list
          Expanded(
            child: _currentRecords.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.home_work_outlined,
                          size: 56,
                          color: AppTheme.primary.withAlpha(100),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _isGu
                              ? 'કોઈ રેકોર્ડ નથી'
                              : 'No records for this month',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => _showAddCompanyDialog(theme),
                          icon: const Icon(Icons.add_rounded, size: 16),
                          label: Text(_isGu ? 'કંપની ઉમેરો' : 'Add Company'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                    physics: const BouncingScrollPhysics(),
                    itemCount: _currentRecords.length,
                    itemBuilder: (ctx, i) =>
                        _buildRentCard(theme, _currentRecords[i], i),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(ThemeData theme) {
    final fullyPaid = _currentRecords
        .where((r) => r.status == RentStatus.fullPaid)
        .length;
    final partial = _currentRecords
        .where((r) => r.status == RentStatus.partialPaid)
        .length;
    final unpaid = _currentRecords
        .where((r) => r.status == RentStatus.unpaid)
        .length;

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
            '$_selectedMonth ${_isGu ? 'ભાડા સારાંશ' : 'Rent Summary'}',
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
                  _isGu ? 'અપેક્ષિત' : 'Expected',
                  _totalExpected,
                  Colors.white70,
                ),
              ),
              Container(width: 1, height: 40, color: Colors.white24),
              Expanded(
                child: _summaryItem(
                  _isGu ? 'પ્રાપ્ત' : 'Received',
                  _totalReceived,
                  Colors.greenAccent,
                ),
              ),
              Container(width: 1, height: 40, color: Colors.white24),
              Expanded(
                child: _summaryItem(
                  _isGu ? 'બાકી' : 'Pending',
                  _totalPending,
                  _totalPending > 0 ? Colors.orangeAccent : Colors.greenAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _statusChip(
                _isGu ? 'સંપૂર્ણ' : 'Fully Paid',
                fullyPaid,
                AppTheme.success,
              ),
              const SizedBox(width: 8),
              _statusChip(
                _isGu ? 'આંશિક' : 'Partial',
                partial,
                AppTheme.warning,
              ),
              const SizedBox(width: 8),
              _statusChip(
                _isGu ? 'ન ચૂકવ્યું' : 'Unpaid',
                unpaid,
                AppTheme.error,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(String label, double amount, Color color) {
    return Column(
      children: [
        Text(
          '₹${_formatAmount(amount)}',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.white70),
        ),
      ],
    );
  }

  Widget _statusChip(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(50),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$count $label',
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildRentCard(ThemeData theme, _RentRecord record, int index) {
    final statusColor = record.status == RentStatus.fullPaid
        ? AppTheme.success
        : record.status == RentStatus.partialPaid
        ? AppTheme.warning
        : AppTheme.error;

    final statusLabel = record.status == RentStatus.fullPaid
        ? (_isGu ? 'સંપૂર્ણ ચૂકવ્યું' : 'FULLY PAID')
        : record.status == RentStatus.partialPaid
        ? (_isGu ? 'આંશિક ચૂકવ્યું' : 'PARTIAL')
        : (_isGu ? 'ન ચૂકવ્યું' : 'UNPAID');

    final outstanding = record.totalRent - record.paidAmount;
    final paidPercent = record.totalRent > 0
        ? (record.paidAmount / record.totalRent).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withAlpha(60), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withAlpha(25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.business_rounded,
                  size: 20,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.company,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${_isGu ? 'ભાડું' : 'Rent'}: ₹${_formatAmount(record.totalRent)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      statusLabel,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: LinearProgressIndicator(
              value: paidPercent,
              minHeight: 8,
              backgroundColor: statusColor.withAlpha(31),
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${_isGu ? 'ચૂકવ્યું' : 'Paid'}: ₹${_formatAmount(record.paidAmount)}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.success,
                ),
              ),
              if (outstanding > 0)
                Text(
                  '${_isGu ? 'બાકી' : 'Outstanding'}: ₹${_formatAmount(outstanding)}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.error,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Payment history
          if (record.payments.isNotEmpty) ...[
            Row(
              children: [
                Icon(Icons.history_rounded, size: 14, color: AppTheme.primary),
                const SizedBox(width: 6),
                Text(
                  '${_isGu ? 'ચૂકવણી ઇતિહાસ' : 'Payment History'} (${record.payments.length})',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...record.payments.asMap().entries.map((entry) {
              final pIdx = entry.key;
              final p = entry.value;
              return Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.backgroundLight,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.success.withAlpha(50)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppTheme.success.withAlpha(25),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${pIdx + 1}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.success,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '₹${_formatAmount(p.amount)}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.success,
                            ),
                          ),
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today_rounded,
                                size: 10,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                p.date,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              if (p.note.isNotEmpty) ...[
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    p.note,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontStyle: FontStyle.italic,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (p.receipt != null)
                            Row(
                              children: [
                                Icon(
                                  Icons.attach_file_rounded,
                                  size: 10,
                                  color: AppTheme.primary,
                                ),
                                const SizedBox(width: 3),
                                Expanded(
                                  child: Text(
                                    p.receipt!,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: AppTheme.primary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _confirmDeletePayment(index, pIdx),
                      child: Icon(
                        Icons.delete_outline_rounded,
                        size: 16,
                        color: AppTheme.error,
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 8),
          ],

          // Action buttons
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _showAddPaymentDialog(theme, record, index),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withAlpha(20),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_rounded,
                          size: 14,
                          color: AppTheme.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _isGu ? 'ચૂકવણી ઉમેરો' : 'Add Payment',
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
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _showEditCompanyDialog(theme, record, index),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.edit_rounded,
                    size: 16,
                    color: AppTheme.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _confirmDeleteRecord(index),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppTheme.error.withAlpha(20),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.delete_outline_rounded,
                    size: 16,
                    color: AppTheme.error,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAddPaymentDialog(
    ThemeData theme,
    _RentRecord record,
    int recordIndex,
  ) {
    final amountCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: _todayDate());
    final noteCtrl = TextEditingController();
    String? receiptNote;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            _isGu ? 'ચૂકવણી ઉમેરો' : 'Add Payment',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: _isGu ? 'રકમ (₹)' : 'Amount (₹)',
                  ),
                ),
                const SizedBox(height: 10),
                // Date with calendar picker
                GestureDetector(
                  onTap: () async {
                    final picked = await _pickDate(ctx, dateCtrl.text);
                    if (picked != null) {
                      setS(() => dateCtrl.text = picked);
                    }
                  },
                  child: AbsorbPointer(
                    child: TextField(
                      controller: dateCtrl,
                      decoration: InputDecoration(
                        labelText: _isGu ? 'તારીખ' : 'Date',
                        suffixIcon: const Icon(
                          Icons.calendar_today_rounded,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noteCtrl,
                  decoration: InputDecoration(
                    labelText: _isGu ? 'નોંધ' : 'Note',
                  ),
                ),
                const SizedBox(height: 14),
                // Receipt upload
                Text(
                  _isGu ? 'રસીદ' : 'Receipt',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () {
                    _showReceiptOptions(ctx, (val) {
                      setS(() => receiptNote = val);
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
                            receiptNote ??
                                (_isGu ? 'રસીદ ઉમેરો' : 'Add Receipt'),
                            style: TextStyle(
                              fontSize: 12,
                              color: receiptNote != null
                                  ? AppTheme.success
                                  : Theme.of(ctx).colorScheme.onSurfaceVariant,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (receiptNote != null)
                          GestureDetector(
                            onTap: () => setS(() => receiptNote = null),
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
              child: Text(_isGu ? 'રદ' : 'Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(amountCtrl.text);
                if (amount != null && amount > 0 && dateCtrl.text.isNotEmpty) {
                  final newPayment = _Payment(
                    amount: amount,
                    date: dateCtrl.text,
                    note: noteCtrl.text,
                    receipt: receiptNote,
                  );
                  final records = List<_RentRecord>.from(_currentRecords);
                  final updatedPayments = List<_Payment>.from(record.payments)
                    ..add(newPayment);
                  records[recordIndex] = _RentRecord(
                    company: record.company,
                    totalRent: record.totalRent,
                    payments: updatedPayments,
                  );
                  setState(() => _rentData[_selectedMonth] = records);

                  // Auto-add credit to Partner Ledger
                  _addCreditToLedger(
                    record.company,
                    amount,
                    dateCtrl.text,
                    _selectedMonth,
                  );

                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        _isGu
                            ? 'ચૂકવણી ઉમેરાઈ + ખાતાવહીમાં જમા'
                            : 'Payment added + credited to Ledger',
                      ),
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
                _showTextInputReceipt(_isGu ? 'URL' : 'URL link', onSelected);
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

  void _showAddCompanyDialog(ThemeData theme) {
    final companyCtrl = TextEditingController();
    final rentCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          _isGu ? 'કંપની ઉમેરો' : 'Add Company',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: companyCtrl,
              decoration: InputDecoration(
                labelText: _isGu ? 'કંપની નામ' : 'Company Name',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: rentCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: _isGu ? 'કુલ ભાડું (₹)' : 'Total Rent (₹)',
              ),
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
              if (companyCtrl.text.isNotEmpty) {
                final records = List<_RentRecord>.from(_currentRecords);
                records.add(
                  _RentRecord(
                    company: companyCtrl.text,
                    totalRent: double.tryParse(rentCtrl.text) ?? 0,
                    payments: [],
                  ),
                );
                setState(() => _rentData[_selectedMonth] = records);
                Navigator.pop(ctx);
              }
            },
            child: Text(_isGu ? 'ઉમેરો' : 'Add'),
          ),
        ],
      ),
    );
  }

  void _showEditCompanyDialog(ThemeData theme, _RentRecord record, int index) {
    final companyCtrl = TextEditingController(text: record.company);
    final rentCtrl = TextEditingController(
      text: record.totalRent.toStringAsFixed(0),
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          _isGu ? 'કંપની સંપાદિત' : 'Edit Company',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: companyCtrl,
              decoration: InputDecoration(
                labelText: _isGu ? 'કંપની નામ' : 'Company Name',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: rentCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: _isGu ? 'કુલ ભાડું (₹)' : 'Total Rent (₹)',
              ),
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
              final records = List<_RentRecord>.from(_currentRecords);
              records[index] = _RentRecord(
                company: companyCtrl.text,
                totalRent: double.tryParse(rentCtrl.text) ?? record.totalRent,
                payments: record.payments,
              );
              setState(() => _rentData[_selectedMonth] = records);
              Navigator.pop(ctx);
            },
            child: Text(_isGu ? 'સાચવો' : 'Save'),
          ),
        ],
      ),
    );
  }

  void _confirmDeletePayment(int recordIndex, int paymentIndex) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          _isGu ? 'ચૂકવણી કાઢો?' : 'Delete Payment?',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_isGu ? 'રદ' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final records = List<_RentRecord>.from(_currentRecords);
              final updatedPayments = List<_Payment>.from(
                records[recordIndex].payments,
              )..removeAt(paymentIndex);
              records[recordIndex] = _RentRecord(
                company: records[recordIndex].company,
                totalRent: records[recordIndex].totalRent,
                payments: updatedPayments,
              );
              setState(() => _rentData[_selectedMonth] = records);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: Text(_isGu ? 'કાઢો' : 'Delete'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteRecord(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          _isGu ? 'રેકોર્ડ કાઢો?' : 'Delete Record?',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_isGu ? 'રદ' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final records = List<_RentRecord>.from(_currentRecords);
              records.removeAt(index);
              setState(() => _rentData[_selectedMonth] = records);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: Text(_isGu ? 'કાઢો' : 'Delete'),
          ),
        ],
      ),
    );
  }

  String _formatAmount(double amount) {
    if (amount >= 100000) return '${(amount / 100000).toStringAsFixed(1)}L';
    if (amount >= 1000) return '${(amount / 1000).toStringAsFixed(0)}K';
    return amount.toStringAsFixed(0);
  }

  String _todayDate() {
    final now = DateTime.now();
    return '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
  }
}

// ─── Data models ─────────────────────────────────────────────────────────────
enum RentStatus { fullPaid, partialPaid, unpaid }

class _Payment {
  final double amount;
  final String date;
  final String note;
  final String? receipt;

  const _Payment({
    required this.amount,
    required this.date,
    required this.note,
    this.receipt,
  });
}

class _RentRecord {
  final String company;
  final double totalRent;
  final List<_Payment> payments;

  const _RentRecord({
    required this.company,
    required this.totalRent,
    required this.payments,
  });

  double get paidAmount => payments.fold(0, (sum, p) => sum + p.amount);

  RentStatus get status {
    if (payments.isEmpty) return RentStatus.unpaid;
    if (paidAmount >= totalRent) return RentStatus.fullPaid;
    return RentStatus.partialPaid;
  }
}
