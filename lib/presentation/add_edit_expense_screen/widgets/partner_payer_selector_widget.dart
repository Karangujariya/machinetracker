import 'package:flutter/material.dart';
import '../../../services/partnership_service.dart';
import '../../../services/language_service.dart';
import '../../../theme/app_theme.dart';

/// Widget shown in Add/Edit Expense to select which partner paid
class PartnerPayerSelectorWidget extends StatelessWidget {
  final String? selectedPartnerId;
  final bool isSplitEnabled;
  final ValueChanged<bool> onSplitToggled;
  final ValueChanged<String> onPartnerSelected;

  const PartnerPayerSelectorWidget({
    super.key,
    required this.selectedPartnerId,
    required this.isSplitEnabled,
    required this.onSplitToggled,
    required this.onPartnerSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = LanguageService();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSplitEnabled
              ? AppTheme.primary.withAlpha(102)
              : theme.colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Toggle row
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withAlpha(26),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.handshake_rounded,
                  size: 18,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lang.t('Partnership Split', 'ભાગીદારી વહેંચ'),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      lang.t('Split this expense 50/50', 'આ ખર્ચ 50/50 વહેંચો'),
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: isSplitEnabled,
                onChanged: onSplitToggled,
                activeThumbColor: AppTheme.primary,
              ),
            ],
          ),

          // Partner selector (shown when split is enabled)
          if (isSplitEnabled) ...[
            const SizedBox(height: 14),
            Text(
              lang.t('WHO PAID THE FULL AMOUNT?', 'કોણે સંપૂર્ણ ચૂકવ્યું?'),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurfaceVariant,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: PartnershipService.partners.map((partner) {
                final isSelected = selectedPartnerId == partner.id;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: partner.id == 'partner_a' ? 8 : 0,
                    ),
                    child: GestureDetector(
                      onTap: () => onPartnerSelected(partner.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? partner.color.withAlpha(26)
                              : theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? partner.color
                                : theme.colorScheme.outlineVariant,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              partner.icon,
                              size: 18,
                              color: isSelected
                                  ? partner.color
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                partner.name,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? partner.color
                                      : theme.colorScheme.onSurface,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isSelected)
                              Icon(
                                Icons.check_circle_rounded,
                                size: 16,
                                color: partner.color,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            // Info banner
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.primary.withAlpha(15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 14,
                    color: AppTheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      lang.t(
                        'Each partner owes 50% of this expense. The other partner\'s share will be tracked as pending.',
                        'દરેક ભાગીદાર 50% ચૂકવે. બીજા ભાગીદારની રકમ બાકી તરીકે ટ્રેક થશે.',
                      ),
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.primary,
                        height: 1.4,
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
