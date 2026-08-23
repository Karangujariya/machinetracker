import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class HeroBalanceWidget extends StatelessWidget {
  final double totalSpent;
  final String period;
  final VoidCallback onViewHistory;

  const HeroBalanceWidget({
    super.key,
    required this.totalSpent,
    required this.period,
    required this.onViewHistory,
  });

  String get _periodLabel {
    switch (period) {
      case 'DAY':
        return 'Today';
      case 'WEEK':
        return 'This Week';
      case 'YEAR':
        return 'This Year';
      default:
        return 'This Month';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final parts = totalSpent.toStringAsFixed(2).split('.');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primary, AppTheme.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withAlpha(77),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'TOTAL MACHINE EXPENSE',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withAlpha(191),
                  letterSpacing: 0.8,
                ),
              ),
              Text(
                _periodLabel.toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withAlpha(191),
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '₹${parts[0]}',
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontFeatures: [FontFeature.tabularFigures()],
                    letterSpacing: -0.5,
                  ),
                ),
                TextSpan(
                  text: '.${parts[1]}',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withAlpha(179),
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _ActionButton(
                label: 'Add Expense',
                icon: Icons.add_rounded,
                filled: true,
                onTap: () {},
              ),
              const SizedBox(width: 12),
              _ActionButton(
                label: 'View History',
                icon: Icons.history_rounded,
                filled: false,
                onTap: onViewHistory,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.filled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: filled ? Colors.white : Colors.white.withAlpha(46),
          borderRadius: BorderRadius.circular(100),
          border: filled
              ? null
              : Border.all(color: Colors.white.withAlpha(102), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: filled ? AppTheme.primary : Colors.white,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: filled ? AppTheme.primary : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
