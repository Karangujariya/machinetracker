import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/language_service.dart';
import '../../theme/app_theme.dart';
import '../partner_ledger_screen/partner_ledger_screen.dart';

class SettlementScreen extends StatefulWidget {
  const SettlementScreen({super.key});

  @override
  State<SettlementScreen> createState() => _SettlementScreenState();
}

class _SettlementScreenState extends State<SettlementScreen> {
  final LanguageService _lang = LanguageService();
  final ImagePicker _picker = ImagePicker();
  String _filterStatus = 'ALL'; // ALL, PENDING, SETTLED
  String _filterType = 'ALL'; // ALL, CREDIT, DEBIT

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

  bool get _isGu => _lang.isGujarati;

  List<LedgerEntry> get _filteredEntries {
    var list = List<LedgerEntry>.from(LedgerStore.entries);
    if (_filterStatus == 'PENDING') {
      list = list.where((e) => !e.isSettled).toList();
    } else if (_filterStatus == 'SETTLED') {
      list = list.where((e) => e.isSettled).toList();
    }
    if (_filterType == 'CREDIT') {
      list = list.where((e) => e.type == LedgerType.credit).toList();
    } else if (_filterType == 'DEBIT') {
      list = list.where((e) => e.type == LedgerType.debit).toList();
    }
    // Sort: pending first, then by date desc
    list.sort((a, b) {
      if (a.isSettled != b.isSettled) return a.isSettled ? 1 : -1;
      return b.date.compareTo(a.date);
    });
    return list;
  }

  int get _pendingCount =>
      LedgerStore.entries.where((e) => !e.isSettled).length;
  int get _settledCount => LedgerStore.entries.where((e) => e.isSettled).length;
  double get _pendingAmount => LedgerStore.entries
      .where((e) => !e.isSettled)
      .fold(0.0, (s, e) => s + e.amount);
  double get _settledAmount => LedgerStore.entries
      .where((e) => e.isSettled)
      .fold(0.0, (s, e) => s + e.amount);

  void _showSettleDialog(LedgerEntry entry) {
    final proofController = TextEditingController(
      text: entry.receiptPath ?? '',
    );
    String? receiptNote = entry.receiptPath;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.outlineLight,
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  _isGu ? 'સેટલ ચિહ્નિત કરો' : 'Mark as Settled',
                  style: Theme.of(ctx).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  '${entry.description} — ₹${entry.amount.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                // Amount card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.success.withAlpha(20),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.success.withAlpha(51)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppTheme.success.withAlpha(31),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          entry.type == LedgerType.credit
                              ? Icons.arrow_downward_rounded
                              : Icons.arrow_upward_rounded,
                          color: AppTheme.success,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.type == LedgerType.credit
                                ? (_isGu ? 'જમા' : 'CREDIT')
                                : (_isGu ? 'ઉધાર' : 'DEBIT'),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.success,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            '₹${entry.amount.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.success,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _isGu
                      ? 'સેટલમેન્ટ પ્રૂફ (વૈકલ્પિક)'
                      : 'Settlement Proof (Optional)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(ctx).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: proofController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: _isGu
                        ? 'UPI, રોકડ, બેંક ટ્રાન્સફર...'
                        : 'e.g. Paid via UPI, Cash, Bank transfer...',
                    hintStyle: TextStyle(
                      fontSize: 12,
                      color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                    ),
                    prefixIcon: const Icon(
                      Icons.receipt_long_rounded,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Receipt upload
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
                                (_isGu ? 'રસીદ અપલોડ કરો' : 'Upload Receipt'),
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
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(_isGu ? 'રદ' : 'Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          final idx = LedgerStore.entries.indexOf(entry);
                          if (idx >= 0) {
                            setState(() {
                              LedgerStore.entries[idx].isSettled = true;
                              LedgerStore.entries[idx].receiptPath =
                                  receiptNote ??
                                  (proofController.text.trim().isEmpty
                                      ? null
                                      : proofController.text.trim());
                            });
                          }
                          Fluttertoast.showToast(
                            msg: _isGu ? 'સેટલ ✓' : 'Settlement recorded ✓',
                            backgroundColor: AppTheme.success,
                            textColor: Colors.white,
                          );
                        },
                        icon: const Icon(Icons.check_circle_rounded, size: 18),
                        label: Text(
                          _isGu ? 'સેટલ ચિહ્નિત' : 'Confirm Settlement',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.success,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entries = _filteredEntries;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            // App bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Icon(
                        Icons.arrow_back_rounded,
                        size: 20,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _isGu ? 'સેટલમેન્ટ' : 'Settlements',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  // Sync indicator
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.success.withAlpha(25),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.sync_rounded,
                          size: 13,
                          color: AppTheme.success,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _isGu ? 'સિંક' : 'Synced',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Summary card
                    _buildSummaryCard(theme),
                    const SizedBox(height: 16),

                    // Stats row
                    _buildStatsRow(theme),
                    const SizedBox(height: 20),

                    // Filter chips
                    _buildFilterChips(theme),
                    const SizedBox(height: 16),

                    // Entries list
                    Row(
                      children: [
                        Text(
                          _isGu ? 'ખાતાવહી નોંધો' : 'LEDGER ENTRIES',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onSurfaceVariant,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${entries.length} ${_isGu ? 'નોંધ' : 'entries'}',
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (entries.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            children: [
                              Icon(
                                Icons.receipt_long_outlined,
                                size: 56,
                                color: AppTheme.primary.withAlpha(100),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _isGu ? 'કોઈ નોંધ નથી' : 'No entries found',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...entries.map((e) => _buildEntryCard(theme, e)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(ThemeData theme) {
    final totalEntries = LedgerStore.entries.length;
    final allSettled = totalEntries > 0 && _pendingCount == 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: allSettled
              ? [AppTheme.success, AppTheme.success.withAlpha(200)]
              : [AppTheme.primary, AppTheme.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withAlpha(77),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                allSettled
                    ? Icons.check_circle_rounded
                    : Icons.account_balance_wallet_rounded,
                color: Colors.white.withAlpha(200),
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(
                _isGu ? 'સેટલમેન્ટ સ્થિતિ' : 'SETTLEMENT STATUS',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withAlpha(191),
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            allSettled
                ? (_isGu ? 'બધું સેટલ!' : 'All Settled!')
                : '₹${_formatAmount(_pendingAmount)} ${_isGu ? 'બાકી' : 'Pending'}',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$_pendingCount ${_isGu ? 'બાકી' : 'pending'} · $_settledCount ${_isGu ? 'સેટલ' : 'settled'} · $totalEntries ${_isGu ? 'કુલ' : 'total'}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.white.withAlpha(220),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(40),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.sync_rounded, size: 13, color: Colors.white70),
                const SizedBox(width: 6),
                Text(
                  _isGu
                      ? 'ભાગીદારી ખાતાવહીથી સ્વ-સિંક'
                      : 'Auto-synced from Partner Ledger',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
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

  Widget _buildStatsRow(ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: _isGu ? 'બાકી' : 'Pending',
            value: '₹${_formatAmount(_pendingAmount)}',
            count: '$_pendingCount ${_isGu ? 'નોંધ' : 'entries'}',
            color: AppTheme.warning,
            icon: Icons.pending_actions_rounded,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            label: _isGu ? 'સેટલ' : 'Settled',
            value: '₹${_formatAmount(_settledAmount)}',
            count: '$_settledCount ${_isGu ? 'નોંધ' : 'entries'}',
            color: AppTheme.success,
            icon: Icons.check_circle_rounded,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChips(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Status filter
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _filterChip(theme, 'ALL', _isGu ? 'બધા' : 'All', _filterStatus, (
                v,
              ) {
                setState(() => _filterStatus = v);
              }),
              const SizedBox(width: 8),
              _filterChip(
                theme,
                'PENDING',
                _isGu ? 'બાકી' : 'Pending',
                _filterStatus,
                (v) {
                  setState(() => _filterStatus = v);
                },
              ),
              const SizedBox(width: 8),
              _filterChip(
                theme,
                'SETTLED',
                _isGu ? 'સેટલ' : 'Settled',
                _filterStatus,
                (v) {
                  setState(() => _filterStatus = v);
                },
              ),
              const SizedBox(width: 16),
              Container(width: 1, height: 24, color: AppTheme.outlineLight),
              const SizedBox(width: 16),
              _filterChip(
                theme,
                'ALL',
                _isGu ? 'બધા' : 'All Types',
                _filterType,
                (v) {
                  setState(() => _filterType = v);
                },
              ),
              const SizedBox(width: 8),
              _filterChip(
                theme,
                'CREDIT',
                _isGu ? 'જમા' : 'Credit',
                _filterType,
                (v) {
                  setState(() => _filterType = v);
                },
              ),
              const SizedBox(width: 8),
              _filterChip(
                theme,
                'DEBIT',
                _isGu ? 'ઉધાર' : 'Debit',
                _filterType,
                (v) {
                  setState(() => _filterType = v);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _filterChip(
    ThemeData theme,
    String value,
    String label,
    String current,
    Function(String) onTap,
  ) {
    final isSelected = current == value;
    return GestureDetector(
      onTap: () => onTap(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primary
              : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: isSelected ? AppTheme.primary : theme.colorScheme.outline,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }

  Widget _buildEntryCard(ThemeData theme, LedgerEntry entry) {
    final isCredit = entry.type == LedgerType.credit;
    final isSettled = entry.isSettled;
    final typeColor = isCredit ? AppTheme.success : AppTheme.error;
    final statusColor = isSettled ? AppTheme.success : AppTheme.warning;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withAlpha(51)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Type icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: typeColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isCredit
                      ? Icons.arrow_downward_rounded
                      : Icons.arrow_upward_rounded,
                  size: 20,
                  color: typeColor,
                ),
              ),
              const SizedBox(width: 10),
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
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: typeColor.withAlpha(20),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isCredit
                                ? (_isGu ? 'જમા' : 'CREDIT')
                                : (_isGu ? 'ઉધાર' : 'DEBIT'),
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: typeColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (entry.month.isNotEmpty)
                      Text(
                        entry.month,
                        style: TextStyle(
                          fontSize: 11,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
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
                      color: typeColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withAlpha(26),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isSettled
                              ? Icons.check_circle_rounded
                              : Icons.schedule_rounded,
                          size: 10,
                          color: statusColor,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          isSettled
                              ? (_isGu ? 'સેટલ' : 'SETTLED')
                              : (_isGu ? 'બાકી' : 'PENDING'),
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Parts / resolved by
          if (entry.partsName.isNotEmpty || entry.resolvedBy.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  if (entry.partsName.isNotEmpty) ...[
                    Icon(
                      Icons.build_rounded,
                      size: 12,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      entry.partsName,
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  if (entry.resolvedBy.isNotEmpty) ...[
                    Icon(
                      Icons.person_rounded,
                      size: 12,
                      color: AppTheme.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      entry.resolvedBy,
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],

          // Receipt / proof
          if (isSettled && entry.receiptPath != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.receipt_rounded, size: 13, color: AppTheme.success),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    entry.receiptPath!,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.success,
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],

          // Action buttons
          const SizedBox(height: 12),
          Row(
            children: [
              if (!isSettled)
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showSettleDialog(entry),
                    icon: const Icon(Icons.handshake_rounded, size: 16),
                    label: Text(_isGu ? 'સેટલ ચિહ્નિત' : 'Mark Settled'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.success,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
              else
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      final idx = LedgerStore.entries.indexOf(entry);
                      if (idx >= 0) {
                        setState(() {
                          LedgerStore.entries[idx].isSettled = false;
                          LedgerStore.entries[idx].receiptPath = null;
                        });
                      }
                    },
                    icon: const Icon(Icons.undo_rounded, size: 16),
                    label: Text(_isGu ? 'અનસેટલ' : 'Unsettle'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
            ],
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
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String count;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withAlpha(51)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: color,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
          Text(
            count,
            style: TextStyle(
              fontSize: 10,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
