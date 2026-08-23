import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../services/language_service.dart';

class CategorySelectorWidget extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const CategorySelectorWidget({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  static const List<Map<String, dynamic>> _categories = [
    {
      'label': 'Petrol',
      'labelGu': 'પેટ્રોલ',
      'icon': Icons.local_gas_station_rounded,
    },
    {'label': 'Repair', 'labelGu': 'સમારકામ', 'icon': Icons.build_rounded},
    {
      'label': 'EMI',
      'labelGu': 'ઈ.એમ.આઈ.',
      'icon': Icons.account_balance_rounded,
    },
    {'label': 'Other', 'labelGu': 'અન્ય', 'icon': Icons.receipt_long_rounded},
    {
      'label': 'Miscellaneous',
      'labelGu': 'વિવિધ',
      'icon': Icons.category_rounded,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final lang = LanguageService();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _categories.map((cat) {
        final label = cat['label'] as String;
        final labelGu = cat['labelGu'] as String;
        final icon = cat['icon'] as IconData;
        final isSelected = selected == label;
        final color = AppTheme.categoryColor(label);
        final displayLabel = lang.isGujarati ? labelGu : label;

        return GestureDetector(
          onTap: () => onChanged(label),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? color : AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(100),
              border: Border.all(
                color: isSelected ? color : AppTheme.outlineLight,
                width: 1.5,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: color.withAlpha(64),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : [],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: isSelected ? Colors.white : color),
                const SizedBox(width: 6),
                Text(
                  displayLabel,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : color,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
