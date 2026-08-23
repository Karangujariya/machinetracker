import 'package:flutter/material.dart';
import '../../../services/partnership_service.dart';
import '../../../services/language_service.dart';
import '../../../theme/app_theme.dart';

class PartnershipBalanceWidget extends StatelessWidget {
  final VoidCallback onViewSplits;

  const PartnershipBalanceWidget({super.key, required this.onViewSplits});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final service = PartnershipService();
    final lang = LanguageService();
    final net = service.netBalance;
    final isAOwesB = net < 0;
    final netAbs = net.abs();
    final isSettledUp = netAbs < 1;

    final Color accentColor = isSettledUp
        ? AppTheme.success
        : isAOwesB
        ? AppTheme.warning
        : AppTheme.primary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withAlpha(77)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accentColor.withAlpha(26),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.handshake_rounded,
                  size: 18,
                  color: accentColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lang.t('PARTNERSHIP BALANCE', 'ભાગીદારી બેલેન્સ'),
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurfaceVariant,
                        letterSpacing: 0.8,
                      ),
                    ),
                    Text(
                      isSettledUp
                          ? lang.t('All settled up!', 'બધું સેટલ!')
                          : isAOwesB
                          ? lang.t(
                              'You owe Partner B',
                              'તમે ભાગીદાર B ને આપવાના',
                            )
                          : lang.t(
                              'Partner B owes you',
                              'ભાગીદાર B તમને આપવાના',
                            ),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: accentColor,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onViewSplits,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    lang.t('VIEW ALL', 'બધા જુઓ'),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Balance amount
          if (!isSettledUp) ...[
            Text(
              '₹${netAbs.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: accentColor,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Two partner rows
          Row(
            children: [
              Expanded(
                child: _PartnerBalanceRow(
                  partner: PartnershipService.partnerA,
                  owesAmount: service.partnerAOwesB,
                  label: lang.t('A owes B', 'A, B ને આપવાના'),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 1,
                height: 40,
                color: theme.colorScheme.outlineVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _PartnerBalanceRow(
                  partner: PartnershipService.partnerB,
                  owesAmount: service.partnerBOwesA,
                  label: lang.t('B owes A', 'B, A ને આપવાના'),
                ),
              ),
            ],
          ),

          if (service.pendingCount > 0) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.warning.withAlpha(15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.pending_actions_rounded,
                    size: 14,
                    color: AppTheme.warning,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    lang.t(
                      '${service.pendingCount} split${service.pendingCount > 1 ? 's' : ''} pending settlement',
                      '${service.pendingCount} વહેંચ બાકી',
                    ),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.warning,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: onViewSplits,
                    child: Text(
                      lang.t('Settle →', 'સેટલ →'),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.warning,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PartnerBalanceRow extends StatelessWidget {
  final Partner partner;
  final double owesAmount;
  final String label;

  const _PartnerBalanceRow({
    required this.partner,
    required this.owesAmount,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasDebt = owesAmount > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(partner.icon, size: 14, color: partner.color),
            const SizedBox(width: 4),
            Text(
              label.toUpperCase(),
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurfaceVariant,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          hasDebt ? '₹${owesAmount.toStringAsFixed(0)}' : '₹0',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: hasDebt ? AppTheme.warning : AppTheme.success,
          ),
        ),
        Text(
          hasDebt ? 'pending' : 'clear',
          style: TextStyle(
            fontSize: 10,
            color: hasDebt ? AppTheme.warning : AppTheme.success,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
