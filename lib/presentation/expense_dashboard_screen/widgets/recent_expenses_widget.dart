import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/status_badge_widget.dart';

class RecentExpensesWidget extends StatelessWidget {
  final Function(Map<String, dynamic>) onEditExpense;

  const RecentExpensesWidget({super.key, required this.onEditExpense});

  static final List<Map<String, dynamic>> _recentExpenses = [
    {
      'id': '001',
      'category': 'Petrol',
      'description': 'Diesel fill-up at HP pump',
      'amount': 2840.0,
      'date': '23 Aug 2026',
      'time': '08:14 AM',
      'photoCount': 1,
      'imageUrl':
          'https://images.pexels.com/photos/1633578/pexels-photo-1633578.jpeg',
      'semanticLabel':
          'Fuel station pump with diesel nozzle being used at HP petrol station',
    },
    {
      'id': '002',
      'category': 'Repair',
      'description': 'Hydraulic pump seal replacement',
      'amount': 8400.0,
      'date': '22 Aug 2026',
      'time': '02:30 PM',
      'photoCount': 3,
      'imageUrl':
          'https://images.pixabay.com/photo/2016/11/29/06/17/black-1868432_1280.jpg',
      'semanticLabel':
          'Mechanic repairing hydraulic pump components in workshop',
    },
    {
      'id': '003',
      'category': 'EMI',
      'description': 'August EMI payment — SBI loan',
      'amount': 22000.0,
      'date': '20 Aug 2026',
      'time': '10:00 AM',
      'photoCount': 1,
      'imageUrl': '',
      'semanticLabel': 'Bank receipt for EMI payment',
    },
    {
      'id': '004',
      'category': 'Other',
      'description': 'Operator daily wages',
      'amount': 900.0,
      'date': '19 Aug 2026',
      'time': '06:00 PM',
      'photoCount': 0,
      'imageUrl': '',
      'semanticLabel': '',
    },
    {
      'id': '005',
      'category': 'Petrol',
      'description': 'Diesel fill-up — Bharat Petroleum',
      'amount': 3120.0,
      'date': '18 Aug 2026',
      'time': '07:45 AM',
      'photoCount': 1,
      'imageUrl':
          'https://images.pexels.com/photos/2199293/pexels-photo-2199293.jpeg',
      'semanticLabel': 'Bharat Petroleum fuel station exterior with pumps',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final item = _recentExpenses[index];
        return _RecentExpenseItem(data: item, onTap: () => onEditExpense(item));
      }, childCount: _recentExpenses.length),
    );
  }
}

class _RecentExpenseItem extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback onTap;

  const _RecentExpenseItem({required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final category = data['category'] as String;
    final color = AppTheme.categoryColor(category);
    final icon = AppTheme.categoryIcon(category);
    final photoCount = data['photoCount'] as int;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(13),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withAlpha(31),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 22, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data['description'] as String,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      StatusBadgeWidget(label: category, color: color),
                      const SizedBox(width: 8),
                      if (photoCount > 0) ...[
                        Icon(
                          Icons.photo_camera_rounded,
                          size: 11,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '$photoCount photo${photoCount > 1 ? 's' : ''}',
                          style: TextStyle(
                            fontSize: 10,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '₹${_fmt(data['amount'] as double)}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  data['time'] as String,
                  style: TextStyle(
                    fontSize: 10,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(double v) {
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}k';
    return v.toStringAsFixed(0);
  }
}
