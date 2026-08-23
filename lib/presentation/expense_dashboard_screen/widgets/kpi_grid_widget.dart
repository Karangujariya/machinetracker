import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class KpiGridWidget extends StatelessWidget {
  final double totalSpent;
  final double petrolCost;
  final double repairCost;
  final double emiPaid;

  const KpiGridWidget({
    super.key,
    required this.totalSpent,
    required this.petrolCost,
    required this.repairCost,
    required this.emiPaid,
  });

  @override
  Widget build(BuildContext context) {
    final total = totalSpent;
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.55,
      children: [
        _KpiCell(
          label: 'TOTAL SPENT',
          icon: Icons.receipt_long_rounded,
          value: '₹${_formatAmount(totalSpent)}',
          subLabel: 'All categories',
          iconColor: AppTheme.primary,
        ),
        _KpiCell(
          label: 'EMI PAID',
          icon: Icons.account_balance_rounded,
          value: '₹${_formatAmount(emiPaid)}',
          subLabel: emiPaid > 0 ? '1 payment this period' : 'None this period',
          iconColor: AppTheme.emiColor,
          isAlert: emiPaid == 0,
        ),
        _KpiCell(
          label: 'PETROL',
          icon: Icons.local_gas_station_rounded,
          value: '₹${_formatAmount(petrolCost)}',
          subLabel: total > 0
              ? '${(petrolCost / total * 100).toStringAsFixed(1)}% of total'
              : '0%',
          iconColor: AppTheme.petrolColor,
        ),
        _KpiCell(
          label: 'REPAIR',
          icon: Icons.build_rounded,
          value: '₹${_formatAmount(repairCost)}',
          subLabel: repairCost > 15000 ? '⚠ High this period' : 'Normal range',
          iconColor: AppTheme.repairColor,
          isAlert: repairCost > 15000,
        ),
      ],
    );
  }

  String _formatAmount(double v) {
    if (v >= 100000) return '${(v / 100000).toStringAsFixed(1)}L';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}k';
    return v.toStringAsFixed(0);
  }
}

class _KpiCell extends StatelessWidget {
  final String label;
  final IconData icon;
  final String value;
  final String subLabel;
  final Color iconColor;
  final bool isAlert;

  const _KpiCell({
    required this.label,
    required this.icon,
    required this.value,
    required this.subLabel,
    required this.iconColor,
    this.isAlert = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isAlert ? AppTheme.warning.withAlpha(15) : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: isAlert
            ? Border.all(color: AppTheme.warning.withAlpha(77), width: 1)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurfaceVariant,
                  letterSpacing: 0.4,
                ),
              ),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: iconColor.withAlpha(31),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 15, color: iconColor),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: isAlert
                      ? AppTheme.warning
                      : theme.colorScheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subLabel,
                style: TextStyle(
                  fontSize: 10,
                  color: isAlert
                      ? AppTheme.warning
                      : theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
