import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class CategoryFilterChipsWidget extends StatelessWidget {
  final String? selected;
  final ValueChanged<String?> onChanged;

  const CategoryFilterChipsWidget({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  static const List<Map<String, dynamic>> _categories = [
    {'label': 'All', 'icon': Icons.apps_rounded},
    {'label': 'Petrol', 'icon': Icons.local_gas_station_rounded},
    {'label': 'Repair', 'icon': Icons.build_rounded},
    {'label': 'EMI', 'icon': Icons.account_balance_rounded},
    {'label': 'Other', 'icon': Icons.receipt_long_rounded},
    {'label': 'Miscellaneous', 'icon': Icons.category_rounded},
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final cat = _categories[i];
          final label = cat['label'] as String;
          final icon = cat['icon'] as IconData;
          final isAll = label == 'All';
          final isActive = isAll ? selected == null : selected == label;
          final color = isAll
              ? AppTheme.primary
              : AppTheme.categoryColor(label);

          return GestureDetector(
            onTap: () => onChanged(isAll ? null : label),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isActive ? color : AppTheme.surfaceLight,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(
                  color: isActive ? color : AppTheme.outlineLight,
                  width: 1.5,
                ),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: color.withAlpha(51),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : [],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 13, color: isActive ? Colors.white : color),
                  const SizedBox(width: 5),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isActive ? Colors.white : color,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
