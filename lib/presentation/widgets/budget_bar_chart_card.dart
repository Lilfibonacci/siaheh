import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:siaheh/core/theme/app_colors.dart';
import 'package:siaheh/core/theme/app_fonts.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';
import 'package:siaheh/core/utils/persian_format.dart';
import 'package:siaheh/presentation/bloc/finance/finance_ui_models.dart';

/// Liquid Glass monthly budget card featuring:
/// - High-visibility warning banner when any budget reaches >= 80% or >= 100%
/// - Percentage [BarChart] (`fl_chart`) with 80% amber threshold dashed line
///   and color-coded bars (emerald < 80%, amber 80-99%, crimson >= 100%)
/// - Interactive drill-down to category/monthly transactions and quick edit
class BudgetBarChartCard extends StatelessWidget {
  const BudgetBarChartCard({
    super.key,
    required this.selectedMonth,
    required this.items,
    required this.onManageTap,
    required this.onEditBudget,
    required this.onBudgetTap,
    this.hideAmounts = false,
  });

  final JalaliDateFilter selectedMonth;
  final List<BudgetProgressItem> items;
  final VoidCallback onManageTap;
  final ValueChanged<String> onEditBudget;
  final ValueChanged<BudgetProgressItem> onBudgetTap;
  final bool hideAmounts;

  static const Color _warningAmber = Color(0xFFF59E0B);

  Color _statusColor(BudgetStatus status, Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    return switch (status) {
      BudgetStatus.safe =>
        isDark ? AppColors.emeraldDark : AppColors.emeraldLight,
      BudgetStatus.warning => _warningAmber,
      BudgetStatus.exceeded =>
        isDark ? AppColors.crimsonDark : AppColors.crimsonLight,
    };
  }

  String _shortAxisLabel(String label) {
    if (label == 'سقف کل ماه') return 'کل ماه';
    const int maxChars = 10;
    if (label.length <= maxChars) return label;
    return '${label.substring(0, maxChars - 1)}…';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Brightness brightness = theme.brightness;
    final bool isDark = brightness == Brightness.dark;
    final List<BudgetProgressItem> alertItems = items
        .where((item) => item.needsAlert)
        .toList(growable: false);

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
                Icon(
                  Icons.pie_chart_outline_rounded,
                  size: 16,
                  color: AppColors.textSecondary(brightness),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    items.isEmpty
                        ? 'محدودیت مخارج ${selectedMonth.label}'
                        : PersianFormat.digits(
                            '${selectedMonth.label} • ${items.length} سقف فعال',
                          ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.textSecondary(brightness),
                      fontWeight: FontWeight.w500,
                      fontFeatures: AppFonts.tabularNumbers,
                    ),
                  ),
                ),
                GlassInteractionSilence(
                  child: SiahehGlassChip(
                    selected: false,
                    accentColor: scheme.primary,
                    icon: Icon(
                      items.isEmpty ? Icons.add_rounded : Icons.tune_rounded,
                      size: 16,
                      color: scheme.primary,
                    ),
                    label: items.isEmpty ? 'افزودن سقف' : 'ویرایش',
                    onTap: onManageTap,
                  ),
                ),
              ],
            ),
            if (items.isEmpty) ...[
              const SizedBox(height: 16),
              Icon(
                Icons.bar_chart_rounded,
                size: 40,
                color: scheme.onSurface.withValues(alpha: 0.34),
              ),
              const SizedBox(height: 8),
              Text(
                'هنوز بودجه ماهانه‌ای تعریف نشده است',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'برای دسته‌بندی‌ها (مثل حمل‌ونقل یا خوراک) و کل مخارج ماه سقف بگذارید تا با رسیدن به ۸۰٪ هشدار بگیرید.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  height: 1.6,
                  color: AppColors.textSecondary(brightness),
                ),
              ),
              const SizedBox(height: 16),
              SiahehPrimaryGlassButton(
                label: 'تعریف اولین بودجه',
                icon: Icons.add_rounded,
                onTap: onManageTap,
              ),
            ] else ...[
              if (alertItems.isNotEmpty) ...[
                const SizedBox(height: 12),
                _BudgetAlertBanner(
                  alertItems: alertItems,
                  brightness: brightness,
                ),
              ],
              const SizedBox(height: 12),
              _BudgetChartLegend(brightness: brightness),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final double minChartWidth = items.length * 68.0;
                  final double chartWidth = math.max(
                    constraints.maxWidth,
                    minChartWidth,
                  );
                  final Widget chart = SizedBox(
                    width: chartWidth,
                    height: 208,
                    child: _buildBarChart(context, theme, scheme, isDark),
                  );
                  if (items.length <= 5) {
                    return RepaintBoundary(child: chart);
                  }
                  return RepaintBoundary(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: chart,
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              Divider(
                color: AppColors.hairline(brightness),
                height: 1,
              ),
              const SizedBox(height: 8),
              for (final item in items)
                _BudgetProgressRow(
                  item: item,
                  statusColor: _statusColor(item.status, brightness),
                  hideAmounts: hideAmounts,
                  onTap: () => onBudgetTap(item),
                  onEditTap: () => onEditBudget(item.categoryId),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBarChart(
    BuildContext context,
    ThemeData theme,
    ColorScheme scheme,
    bool isDark,
  ) {
    final Color gridColor = scheme.outline.withValues(
      alpha: isDark ? 0.35 : 0.45,
    );
    final Color crimson = isDark
        ? AppColors.crimsonDark
        : AppColors.crimsonLight;

    return BarChart(
      BarChartData(
        minY: 0,
        maxY: 120,
        alignment: BarChartAlignment.spaceAround,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 20,
          getDrawingHorizontalLine: (value) {
            if (value == 80 || value == 100) {
              return const FlLine(strokeWidth: 0);
            }
            return FlLine(color: gridColor, strokeWidth: 0.8);
          },
        ),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: 80,
              color: _warningAmber.withValues(alpha: 0.88),
              strokeWidth: 1.6,
              dashArray: [6, 4],
            ),
            HorizontalLine(
              y: 100,
              color: crimson.withValues(alpha: 0.62),
              strokeWidth: 1.3,
              dashArray: [4, 4],
            ),
          ],
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 38,
              interval: 20,
              getTitlesWidget: (value, meta) {
                final int v = value.round();
                if (v != 0 && v != 40 && v != 80 && v != 100) {
                  return const SizedBox.shrink();
                }
                final Color labelColor = v == 80
                    ? _warningAmber
                    : (v == 100
                          ? crimson
                          : scheme.onSurface.withValues(alpha: 0.52));
                return SideTitleWidget(
                  meta: meta,
                  space: 6,
                  child: Text(
                    PersianFormat.digits('$v%'),
                    style: TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 12,
                      letterSpacing: 0,
                      fontFeatures: AppFonts.tabularNumbers,
                      fontWeight: (v == 80 || v == 100)
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: labelColor,
                    ),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              getTitlesWidget: (value, meta) {
                final int idx = value.round();
                if (idx < 0 || idx >= items.length) {
                  return const SizedBox.shrink();
                }
                final BudgetProgressItem item = items[idx];
                return SideTitleWidget(
                  meta: meta,
                  space: 6,
                  child: Text(
                    _shortAxisLabel(item.label),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 12,
                      letterSpacing: 0,
                      fontWeight: item.needsAlert
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: item.needsAlert
                          ? _statusColor(item.status, theme.brightness)
                          : scheme.onSurface.withValues(alpha: 0.78),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barTouchData: BarTouchData(
          enabled: true,
          handleBuiltInTouches: true,
          touchTooltipData: BarTouchTooltipData(
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipColor: (_) => isDark
                ? const Color(0xFF1D2428)
                : const Color(0xFF1A1F24),
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              if (group.x < 0 || group.x >= items.length) return null;
              final BudgetProgressItem item = items[group.x];
              return BarTooltipItem(
                '${item.label}\n'
                '${PersianFormat.digits('${item.percent}%')}\n'
                '${hideAmounts ? '•••• / ••••' : '${PersianFormat.toman(item.spentRial)} / ${PersianFormat.toman(item.limitRial)}'} ت',
                const TextStyle(
                  fontFamily: AppFonts.family,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  height: 1.5,
                ),
              );
            },
          ),
          touchCallback: (event, response) {
            if (event is! FlTapUpEvent) return;
            final int? idx = response?.spot?.touchedBarGroupIndex;
            if (idx == null || idx < 0 || idx >= items.length) return;
            onBudgetTap(items[idx]);
          },
        ),
        barGroups: [
          for (var i = 0; i < items.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: (items[i].ratio * 100.0).clamp(0.0, 120.0),
                  width: 22,
                  color: _statusColor(items[i].status, theme.brightness),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(8),
                  ),
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: 100,
                    color: scheme.onSurface.withValues(
                      alpha: isDark ? 0.08 : 0.06,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }
}

class _BudgetAlertBanner extends StatelessWidget {
  const _BudgetAlertBanner({
    required this.alertItems,
    required this.brightness,
  });

  final List<BudgetProgressItem> alertItems;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = brightness == Brightness.dark;
    final bool hasExceeded = alertItems.any(
      (i) => i.status == BudgetStatus.exceeded,
    );
    final Color accent = hasExceeded
        ? (isDark ? AppColors.crimsonDark : AppColors.crimsonLight)
        : BudgetBarChartCard._warningAmber;

    final String summary = alertItems
        .map((i) => '${i.label} (${PersianFormat.digits('${i.percent}%')})')
        .join(' • ');

    return SiahehGlassCard(
      radius: 12,
      tintColor: accent,
      borderColor: accent.withValues(alpha: 0.36),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, color: accent, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasExceeded
                      ? 'اخطار عبور از سقف بودجه ماهانه'
                      : 'اخطار رسیدن به ۸۰٪ سقف بودجه',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  summary,
                  style: theme.textTheme.bodySmall?.copyWith(
                    height: 1.5,
                    fontFeatures: AppFonts.tabularNumbers,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.84),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetChartLegend extends StatelessWidget {
  const _BudgetChartLegend({required this.brightness});

  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    final bool isDark = brightness == Brightness.dark;
    final Color emerald = isDark
        ? AppColors.emeraldDark
        : AppColors.emeraldLight;
    final Color crimson = isDark
        ? AppColors.crimsonDark
        : AppColors.crimsonLight;

    return Wrap(
      spacing: 12,
      runSpacing: 6,
      children: [
        _LegendDot(color: emerald, label: 'عادی (>۸۰٪)'),
        const _LegendDot(
          color: BudgetBarChartCard._warningAmber,
          label: 'اخطار (۸۰ تا ۹۹٪)',
        ),
        _LegendDot(color: crimson, label: 'عبور از سقف (≤۱۰۰٪)'),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: AppColors.textSecondary(theme.brightness),
            fontFeatures: AppFonts.tabularNumbers,
          ),
        ),
      ],
    );
  }
}

class _BudgetProgressRow extends StatelessWidget {
  const _BudgetProgressRow({
    required this.item,
    required this.statusColor,
    required this.hideAmounts,
    required this.onTap,
    required this.onEditTap,
  });

  final BudgetProgressItem item;
  final Color statusColor;
  final bool hideAmounts;
  final VoidCallback onTap;
  final VoidCallback onEditTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final UiCategory? cat = item.category;
    final IconData icon = item.isOverall
        ? Icons.account_balance_wallet_rounded
        : (cat?.icon ?? Icons.category_rounded);
    final Color iconColor = item.isOverall
        ? scheme.primary
        : (cat?.color ?? scheme.primary);
    final double barRatio = item.ratio.clamp(0.02, 1.0);
    final String statusText = switch (item.status) {
      BudgetStatus.exceeded =>
        'عبور از سقف • ${PersianFormat.digits('${item.percent}%')}',
      BudgetStatus.warning =>
        'هشدار • ${PersianFormat.digits('${item.percent}%')}',
      BudgetStatus.safe => PersianFormat.digits('${item.percent}%'),
    };

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          statusText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: statusColor,
                            fontWeight: FontWeight.w700,
                            fontFeatures: AppFonts.tabularNumbers,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: SizedBox(
                      height: 4,
                      child: Stack(
                        children: [
                          Container(
                            color: scheme.outline.withValues(alpha: 0.45),
                          ),
                          FractionallySizedBox(
                            widthFactor: barRatio,
                            child: Container(
                              decoration: BoxDecoration(
                                color: statusColor,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    hideAmounts
                        ? '•••• از •••• تومان'
                        : '${PersianFormat.toman(item.spentRial)} از ${PersianFormat.toman(item.limitRial)} تومان',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.textSecondary(theme.brightness),
                      fontFeatures: AppFonts.tabularNumbers,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'ویرایش سقف',
              constraints: const BoxConstraints.tightFor(width: 36, height: 36),
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              onPressed: onEditTap,
              icon: Icon(
                Icons.edit_outlined,
                size: 18,
                color: AppColors.textMuted(theme.brightness),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
