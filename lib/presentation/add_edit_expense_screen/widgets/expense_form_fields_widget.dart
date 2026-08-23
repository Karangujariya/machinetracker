import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../theme/app_theme.dart';
import '../../../services/language_service.dart';

class ExpenseFormFieldsWidget extends StatelessWidget {
  final TextEditingController amountController;
  final TextEditingController descriptionController;
  final TextEditingController notesController;
  final DateTime selectedDate;
  final String category;
  final VoidCallback onDateTap;

  const ExpenseFormFieldsWidget({
    super.key,
    required this.amountController,
    required this.descriptionController,
    required this.notesController,
    required this.selectedDate,
    required this.category,
    required this.onDateTap,
  });

  String _getDescriptionHint(LanguageService lang) {
    switch (category.toLowerCase()) {
      case 'petrol':
        return lang.t(
          'e.g. Diesel fill-up at HP pump, Site Road',
          'દા.ત. HP પંપ પર ડીઝલ ભર્યું',
        );
      case 'repair':
        return lang.t(
          'e.g. Hydraulic pump seal replacement',
          'દા.ત. હાઇડ્રોલિક પંપ સીલ બદલ્યો',
        );
      case 'emi':
        return lang.t(
          'e.g. August EMI — SBI loan account',
          'દા.ત. ઓગસ્ટ ઈ.એમ.આઈ. — SBI',
        );
      case 'miscellaneous':
        return lang.t(
          'e.g. Operator daily wages, transport charges',
          'દા.ત. ઓપરેટર વેતન, ટ્રાન્સપોર્ટ',
        );
      default:
        return lang.t('Describe the expense briefly', 'ખર્ચ ટૂંકમાં વર્ણવો');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = AppTheme.categoryColor(category);
    final lang = LanguageService();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Date field
          _FieldLabel(
            label: lang.t('Date', 'તારીખ'),
            icon: Icons.calendar_today_rounded,
          ),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: onDateTap,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: AppTheme.surfaceVariantLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.outlineLight, width: 1),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 18,
                    color: AppTheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    DateFormat('dd MMM yyyy').format(selectedDate),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_drop_down_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Amount field
          _FieldLabel(
            label: lang.t('Amount (₹)', 'રકમ (₹)'),
            icon: Icons.currency_rupee_rounded,
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
            ],
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            decoration: InputDecoration(
              prefixIcon: Icon(
                Icons.currency_rupee_rounded,
                size: 18,
                color: color,
              ),
              hintText: '0.00',
              hintStyle: TextStyle(color: theme.colorScheme.outline),
              filled: true,
              fillColor: AppTheme.surfaceVariantLight,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppTheme.outlineLight),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppTheme.outlineLight),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: color, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppTheme.error),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) {
                return lang.t('Enter the expense amount', 'ખર્ચ રકમ દાખલ કરો');
              }
              final amount = double.tryParse(v);
              if (amount == null || amount <= 0) {
                return lang.t('Enter a valid amount', 'માન્ય રકમ દાખલ કરો');
              }
              if (amount > 500000) {
                return lang.t(
                  'Amount seems too high — verify',
                  'રકમ ઘણી વધારે — ચકાસો',
                );
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Description field
          _FieldLabel(
            label: lang.t('Description', 'વર્ણન'),
            icon: Icons.notes_rounded,
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: descriptionController,
            maxLength: 120,
            style: TextStyle(fontSize: 14, color: theme.colorScheme.onSurface),
            decoration: InputDecoration(
              hintText: _getDescriptionHint(lang),
              hintStyle: TextStyle(
                color: theme.colorScheme.outline,
                fontSize: 13,
              ),
              filled: true,
              fillColor: AppTheme.surfaceVariantLight,
              counterText: '',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppTheme.outlineLight),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppTheme.outlineLight),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: color, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppTheme.error),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return lang.t(
                  'Add a brief description of this expense',
                  'ટૂંકું વર્ણન ઉમેરો',
                );
              }
              if (v.trim().length < 5) {
                return lang.t('Description too short', 'વર્ણન ઘણું ટૂંકું');
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Notes field (optional)
          _FieldLabel(
            label: lang.t(
              'Additional Notes (optional)',
              'વધારાની નોંધ (વૈકલ્પિક)',
            ),
            icon: Icons.sticky_note_2_rounded,
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: notesController,
            maxLines: 3,
            maxLength: 300,
            style: TextStyle(fontSize: 13, color: theme.colorScheme.onSurface),
            decoration: InputDecoration(
              hintText: lang.t(
                'Any additional details — mechanic name, vendor, remarks...',
                'વધારાની વિગત — મિકેનિક, વેન્ડર, ટિપ્પણી...',
              ),
              hintStyle: TextStyle(
                color: theme.colorScheme.outline,
                fontSize: 12,
              ),
              filled: true,
              fillColor: AppTheme.surfaceVariantLight,
              counterText: '',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppTheme.outlineLight),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppTheme.outlineLight),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: color, width: 2),
              ),
              contentPadding: const EdgeInsets.all(14),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  final IconData icon;

  const _FieldLabel({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 14, color: AppTheme.primary),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
