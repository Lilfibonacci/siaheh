import 'package:flutter/material.dart';
import 'package:siaheh/core/theme/app_colors.dart';
import 'package:siaheh/core/theme/app_fonts.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';
import 'package:siaheh/core/utils/persian_format.dart';
import 'package:siaheh/presentation/bloc/finance/finance_ui_models.dart';

/// Compact Liquid Glass preview card on HomeTab summarizing the current month vs
/// previous month spending delta and opening [MonthlyComparisonScreen].
class MonthlyComparisonPreviewCard extends StatelessWidget {
  const MonthlyComparisonPreviewCard({
    super.key,
    required this.comparison,
    required this.onOpenComparison,
    this.hideAmounts = false,
  });

  final UiMonthComparison comparison;
  final VoidCallback onOpenComparison;
  final bool hideAmounts;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
    final bool isDark = brightness == Brightness.dark;
    final double? pct = comparison.expenseDeltaPercent;
    final int deltaRial = comparison.expenseDeltaRial;
    final bool increased = deltaRial > 0;
    final Color deltaColor = deltaRial == 0
        ? AppColors.textSecondary(brightness)
        : (increased
              ? (isDark ? AppColors.crimsonDark : AppColors.crimsonLight)
              : (isDark ? AppColors.emeraldDark : AppColors.emeraldLight));

    final String deltaBadge = pct == null
        ? (hideAmounts ? '••••' : '${PersianFormat.toman(deltaRial.abs())} ت')
        : '${increased ? '+' : (deltaRial < 0 ? '-' : '')}${PersianFormat.digits('${pct.abs().round()}%')}';

    final String headlineInsight = comparison.insights.isNotEmpty
        ? comparison.insights.first
        : 'مقایسه روند مخارج و درآمد ماه‌های شمسی به صورت کاملاً آفلاین';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SiahehGlassCard(
        radius: 20,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SiahehGlassCard(
                  width: 36,
                  height: 36,
                  radius: 10,
                  child: Center(
                    child: Icon(
                      Icons.compare_arrows_rounded,
                      size: 18,
                      color: AppColors.textSecondary(brightness),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'مقایسه و روند ماهانه',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${comparison.monthA.compactLabel()} در برابر ${comparison.monthB.compactLabel()}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.textSecondary(brightness),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: deltaColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    deltaBadge,
                    textDirection: TextDirection.ltr,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: deltaColor,
                      fontWeight: FontWeight.w700,
                      fontFeatures: AppFonts.tabularNumbers,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              hideAmounts && deltaRial != 0
                  ? 'جزئیات مبالغ در حالت حریم خصوصی مخفی است'
                  : headlineInsight,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary(brightness),
                height: 1.55,
                fontFeatures: AppFonts.tabularNumbers,
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: SiahehGlassPillButton(
                icon: Icons.bar_chart_rounded,
                label: 'مشاهده مقایسه و نمودار روند',
                accentLime: true,
                onTap: onOpenComparison,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
