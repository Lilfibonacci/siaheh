import 'package:flutter/material.dart';
import 'package:siaheh/core/theme/app_colors.dart';
import 'package:siaheh/core/theme/app_fonts.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';
import 'package:siaheh/core/utils/persian_format.dart';
import 'package:siaheh/presentation/bloc/finance/finance_ui_models.dart';
import 'package:siaheh/presentation/widgets/bank_logo.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    this.onTap,
    this.hideAmounts = false,
  });

  final UiTransaction transaction;
  final VoidCallback? onTap;
  final bool hideAmounts;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final UiTransaction tx = transaction;
    final Color mutedColor = AppColors.textSecondary(theme.brightness);

    final (Color color, String sign) = switch (tx.type) {
      UiTxType.income => (scheme.secondary, '+'),
      UiTxType.expense => (scheme.error, '-'),
      UiTxType.transfer => (AppColors.transfer(theme.brightness), ''),
    };

    return SiahehGlassCard(
      radius: 16,
      borderColor: tx.needsReview
          ? scheme.primary.withValues(alpha: 0.36)
          : null,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: tx.category.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: tx.category.color.withValues(alpha: 0.20),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Icon(tx.category.icon, size: 18, color: tx.category.color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tx.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          BankLogo(bankKey: tx.account.bank.key, size: 16),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              '${tx.account.bank.name} • ${tx.category.name} • ${tx.timeLabel}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: mutedColor,
                                fontFeatures: AppFonts.tabularNumbers,
                              ),
                            ),
                          ),
                          if (tx.needsReview) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.primary.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'نیازمند بررسی',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w500,
                                ),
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
                      hideAmounts
                          ? '••••'
                          : '$sign${PersianFormat.toman(tx.amountRial)}',
                      textDirection: TextDirection.ltr,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                        fontFeatures: AppFonts.tabularNumbers,
                      ),
                    ),
                    Text(
                      'تومان',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.textMuted(theme.brightness),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
