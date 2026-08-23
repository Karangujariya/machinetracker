import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StatusBadgeWidget extends StatelessWidget {
  final String label;
  final Color? color;
  final double fontSize;

  const StatusBadgeWidget({
    super.key,
    required this.label,
    this.color,
    this.fontSize = 11,
  });

  @override
  Widget build(BuildContext context) {
    final badgeColor = color ?? AppTheme.categoryColor(label);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: badgeColor.withAlpha(31),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: badgeColor.withAlpha(77), width: 1),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          color: badgeColor,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
