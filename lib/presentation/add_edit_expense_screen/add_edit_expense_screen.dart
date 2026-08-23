import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';

import '../../services/partnership_service.dart';
import '../../services/language_service.dart';
import '../../theme/app_theme.dart';
import './widgets/category_selector_widget.dart';
import './widgets/expense_form_fields_widget.dart';
import './widgets/partner_payer_selector_widget.dart';
import './widgets/photo_proof_widget.dart';
import './widgets/submit_button_widget.dart';

class AddEditExpenseScreen extends StatefulWidget {
  final Map<String, dynamic>? expenseData;

  const AddEditExpenseScreen({super.key, this.expenseData});

  @override
  State<AddEditExpenseScreen> createState() => _AddEditExpenseScreenState();
}

class _AddEditExpenseScreenState extends State<AddEditExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final LanguageService _lang = LanguageService();
  late String _selectedCategory;
  late TextEditingController _amountController;
  late TextEditingController _descriptionController;
  late TextEditingController _notesController;
  late DateTime _selectedDate;
  List<String> _photoPaths = [];
  bool _isSubmitting = false;

  // Partnership split state
  bool _isSplitEnabled = false;
  String? _selectedPayerPartnerId;

  bool get _isEditMode => widget.expenseData != null;

  @override
  void initState() {
    super.initState();
    _lang.addListener(_onLangChange);
    final data = widget.expenseData;
    _selectedCategory = data?['category'] as String? ?? 'Petrol';
    _amountController = TextEditingController(
      text: data?['amount'] != null
          ? (data!['amount'] as double).toStringAsFixed(0)
          : '',
    );
    _descriptionController = TextEditingController(
      text: data?['description'] as String? ?? '',
    );
    _notesController = TextEditingController(
      text: data?['notes'] as String? ?? '',
    );
    _selectedDate = DateTime(2026, 8, 23);
    _photoPaths = List<String>.from(data?['photos'] as List<String>? ?? []);
  }

  void _onLangChange() => setState(() {});

  @override
  void dispose() {
    _lang.removeListener(_onLangChange);
    _amountController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2027),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(
            context,
          ).colorScheme.copyWith(primary: AppTheme.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isSplitEnabled && _selectedPayerPartnerId == null) {
      Fluttertoast.showToast(
        msg: _lang.t(
          'Please select who paid the full amount',
          'કૃપા કરીને પસંદ કરો કે કોણે ચૂકવ્યું',
        ),
        backgroundColor: AppTheme.warning,
        textColor: Colors.white,
      );
      return;
    }
    setState(() => _isSubmitting = true);

    await Future.delayed(const Duration(milliseconds: 1200));

    if (mounted) {
      if (_isSplitEnabled && _selectedPayerPartnerId != null) {
        final amount = double.tryParse(_amountController.text) ?? 0;
        final newId = 'E${DateTime.now().millisecondsSinceEpoch}';
        PartnershipService().addSplit(
          ExpenseSplit(
            expenseId: newId,
            payerPartnerId: _selectedPayerPartnerId!,
            totalAmount: amount,
          ),
        );
      }

      setState(() => _isSubmitting = false);
      Fluttertoast.showToast(
        msg: _isEditMode
            ? _lang.t('Expense updated successfully', 'ખર્ચ સફળતાપૂર્વક અપડેટ')
            : _isSplitEnabled
            ? _lang.t(
                'Expense logged & split 50/50 ✓',
                'ખર્ચ નોંધ્યો & 50/50 વહેંચ્યો ✓',
              )
            : _lang.t(
                'Expense logged successfully',
                'ખર્ચ સફળતાપૂર્વક નોંધ્યો',
              ),
        backgroundColor: AppTheme.success,
        textColor: Colors.white,
        fontSize: 13,
      );
      context.pop();
    }
  }

  void _deleteExpense() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(_lang.t('Delete Expense?', 'ખર્ચ કાઢી નાખો?')),
        content: Text(
          _lang.t(
            'This expense entry and its photo proofs will be permanently removed.',
            'આ ખર્ચ નોંધ અને ફોટો પ્રૂફ કાયમ માટે દૂર થઈ જશે.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_lang.t('Cancel', 'રદ કરો')),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Fluttertoast.showToast(
                msg: _lang.t('Expense deleted', 'ખર્ચ કાઢી નાખ્યો'),
                backgroundColor: AppTheme.error,
                textColor: Colors.white,
              );
              context.pop();
            },
            child: Text(
              _lang.t('Delete', 'કાઢી નાખો'),
              style: TextStyle(color: AppTheme.error),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isTablet = MediaQuery.of(context).size.width >= 600;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(theme),
            Expanded(
              child: Form(
                key: _formKey,
                child: isTablet
                    ? _buildTabletLayout(theme)
                    : _buildPhoneLayout(theme),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(ThemeData theme) {
    return Padding(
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
            _isEditMode
                ? _lang.t('Edit Expense', 'ખર્ચ સંપાદિત')
                : _lang.t('Add Expense', 'ખર્ચ ઉમેરો'),
            style: theme.textTheme.titleMedium,
          ),
          const Spacer(),
          if (_isEditMode)
            GestureDetector(
              onTap: _deleteExpense,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.error.withAlpha(26),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Icon(
                  Icons.delete_rounded,
                  size: 20,
                  color: AppTheme.error,
                ),
              ),
            )
          else
            const SizedBox(width: 40),
        ],
      ),
    );
  }

  Widget _buildPhoneLayout(ThemeData theme) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionLabel(theme, _lang.t('Category', 'શ્રેણી')),
          const SizedBox(height: 10),
          CategorySelectorWidget(
            selected: _selectedCategory,
            onChanged: (c) => setState(() => _selectedCategory = c),
          ),
          const SizedBox(height: 20),
          _buildSectionLabel(theme, _lang.t('Expense Details', 'ખર્ચ વિગત')),
          const SizedBox(height: 10),
          ExpenseFormFieldsWidget(
            amountController: _amountController,
            descriptionController: _descriptionController,
            notesController: _notesController,
            selectedDate: _selectedDate,
            category: _selectedCategory,
            onDateTap: _pickDate,
          ),
          const SizedBox(height: 20),
          _buildSectionLabel(
            theme,
            _lang.t('Partnership Split', 'ભાગીદારી વહેંચ'),
          ),
          const SizedBox(height: 10),
          PartnerPayerSelectorWidget(
            selectedPartnerId: _selectedPayerPartnerId,
            isSplitEnabled: _isSplitEnabled,
            onSplitToggled: (val) => setState(() {
              _isSplitEnabled = val;
              if (!val) _selectedPayerPartnerId = null;
            }),
            onPartnerSelected: (id) =>
                setState(() => _selectedPayerPartnerId = id),
          ),
          const SizedBox(height: 20),
          _buildSectionLabel(
            theme,
            _lang.t('Proof Attachments', 'પ્રૂફ જોડાણ'),
          ),
          const SizedBox(height: 4),
          Text(
            _lang.t(
              'Attach photos, PDFs, links, screenshots or notes as proof',
              'ફોટો, PDF, લિંક, સ્ક્રીનશોટ અથવા નોંધ જોડો',
            ),
            style: TextStyle(
              fontSize: 11,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          PhotoProofWidget(
            photos: _photoPaths,
            onPhotosChanged: (photos) => setState(() => _photoPaths = photos),
          ),
          const SizedBox(height: 28),
          if (_isSplitEnabled &&
              _selectedPayerPartnerId != null &&
              _amountController.text.isNotEmpty) ...[
            _buildSplitPreview(theme),
            const SizedBox(height: 20),
          ],
          SubmitButtonWidget(
            isLoading: _isSubmitting,
            isEdit: _isEditMode,
            onSubmit: _submit,
          ),
        ],
      ),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionLabel(theme, _lang.t('Category', 'શ્રેણી')),
                  const SizedBox(height: 10),
                  CategorySelectorWidget(
                    selected: _selectedCategory,
                    onChanged: (c) => setState(() => _selectedCategory = c),
                  ),
                  const SizedBox(height: 20),
                  _buildSectionLabel(
                    theme,
                    _lang.t('Expense Details', 'ખર્ચ વિગત'),
                  ),
                  const SizedBox(height: 10),
                  ExpenseFormFieldsWidget(
                    amountController: _amountController,
                    descriptionController: _descriptionController,
                    notesController: _notesController,
                    selectedDate: _selectedDate,
                    category: _selectedCategory,
                    onDateTap: _pickDate,
                  ),
                  const SizedBox(height: 20),
                  _buildSectionLabel(
                    theme,
                    _lang.t('Partnership Split', 'ભાગીદારી વહેંચ'),
                  ),
                  const SizedBox(height: 10),
                  PartnerPayerSelectorWidget(
                    selectedPartnerId: _selectedPayerPartnerId,
                    isSplitEnabled: _isSplitEnabled,
                    onSplitToggled: (val) => setState(() {
                      _isSplitEnabled = val;
                      if (!val) _selectedPayerPartnerId = null;
                    }),
                    onPartnerSelected: (id) =>
                        setState(() => _selectedPayerPartnerId = id),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionLabel(
                    theme,
                    _lang.t('Proof Attachments', 'પ્રૂફ જોડાણ'),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _lang.t(
                      'Attach photos, PDFs, links, screenshots or notes as proof',
                      'ફોટો, PDF, લિંક, સ્ક્રીનશોટ અથવા નોંધ જોડો',
                    ),
                    style: TextStyle(
                      fontSize: 11,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  PhotoProofWidget(
                    photos: _photoPaths,
                    onPhotosChanged: (photos) =>
                        setState(() => _photoPaths = photos),
                  ),
                  const SizedBox(height: 28),
                  if (_isSplitEnabled &&
                      _selectedPayerPartnerId != null &&
                      _amountController.text.isNotEmpty) ...[
                    _buildSplitPreview(theme),
                    const SizedBox(height: 20),
                  ],
                  SubmitButtonWidget(
                    isLoading: _isSubmitting,
                    isEdit: _isEditMode,
                    onSubmit: _submit,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSplitPreview(ThemeData theme) {
    final amount = double.tryParse(_amountController.text) ?? 0;
    final half = amount / 2;
    final payer = PartnershipService().getPartner(_selectedPayerPartnerId!);
    final other = PartnershipService().getOtherPartner(
      _selectedPayerPartnerId!,
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.primary.withAlpha(15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primary.withAlpha(51)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _lang.t('SPLIT PREVIEW', 'વહેંચ ઝાંખી'),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppTheme.primary,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(payer.icon, size: 16, color: payer.color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _lang.t('${payer.name} paid', '${payer.name} ચૂકવ્યું'),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                '₹${amount.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: payer.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(other.icon, size: 16, color: other.color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _lang.t('${other.name} owes', '${other.name} આપવાના'),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                '₹${half.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.warning,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(ThemeData theme, String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: theme.colorScheme.onSurfaceVariant,
        letterSpacing: 0.3,
      ),
    );
  }
}
