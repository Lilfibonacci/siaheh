import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:siaheh/core/theme/app_colors.dart';
import 'package:siaheh/core/theme/app_fonts.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';
import 'package:siaheh/core/utils/persian_format.dart';
import 'package:siaheh/presentation/bloc/finance/finance_bloc.dart';
import 'package:siaheh/presentation/bloc/finance/finance_mapper.dart';
import 'package:siaheh/presentation/bloc/finance/finance_ui_models.dart';
import 'package:siaheh/presentation/bloc/security/security_bloc.dart';
import 'package:siaheh/presentation/widgets/jalali_period_picker.dart';

/// Full-screen sub-page comparing two chosen Jalali months, rendering a 6/12
/// month income vs. expense trend chart, and listing deterministic offline
/// spending insights and category deltas.
class MonthlyComparisonScreen extends StatefulWidget {
  const MonthlyComparisonScreen({
    super.key,
    this.onCategorySelected,
  });

  final void Function(String? categoryName, JalaliDateFilter monthFilter)?
      onCategorySelected;

  @override
  State<MonthlyComparisonScreen> createState() =>
      _MonthlyComparisonScreenState();
}

class _MonthlyComparisonScreenState extends State<MonthlyComparisonScreen> {
  JalaliDateFilter _monthA = JalaliDateFilter.thisMonth();
  JalaliDateFilter _monthB = JalaliDateFilter.lastMonth();
  int _trendMonths = 6;

  Future<void> _pickMonth(
    FinanceMapper mapper, {
    required bool isPrimary,
  }) async {
    final JalaliDateFilter? picked = await showJalaliPeriodPickerSheet(
      context: context,
      title: isPrimary ? 'انتخاب ماه اول (مقایسه)' : 'انتخاب ماه مبنا',
      initialFilter: isPrimary ? _monthA : _monthB,
      countsByYearMonth: mapper.transactionCountsByYearMonth,
      allowAll: false,
      allowWholeYear: false,
      allowQuickRanges: false,
      itemUnitLabel: 'تراکنش',
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isPrimary) {
        _monthA = picked;
      } else {
        _monthB = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
    final bool isDark = brightness == Brightness.dark;
    final FinanceMapper mapper = FinanceMapper.of(
      context.watch<FinanceBloc>().state,
    );
    final bool hideAmounts = context.select<SecurityBloc, bool>(
      (b) => b.state.privacyModeEnabled,
    );

    final UiMonthComparison comparison = mapper.compareMonths(_monthA, _monthB);
    final List<UiMonthlySummary> trend = mapper.monthlyTrend(
      months: _trendMonths,
    );
    final double bottomInset = MediaQuery.paddingOf(context).bottom;

    return SiahehAmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 24 + bottomInset),
            children: [
              Row(
                children: [
                  SiahehGlassIconButton(
                    icon: Icons.arrow_forward_rounded,
                    label: 'بازگشت',
                    size: 40,
                    iconSize: 20,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'مقایسه و روند ماهانه',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'تحلیل اختلاف مخارج، درآمد و روند ماه‌های شمسی',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary(brightness),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SiahehGlassCard(
                radius: 16,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ماه اول',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.textMuted(brightness),
                            ),
                          ),
                          const SizedBox(height: 4),
                          SiahehGlassPillButton(
                            icon: Icons.calendar_month_rounded,
                            label: _monthA.label,
                            accentLime: true,
                            onTap: () => _pickMonth(mapper, isPrimary: true),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(
                        Icons.compare_arrows_rounded,
                        size: 20,
                        color: AppColors.textSecondary(brightness),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ماه مبنا',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.textMuted(brightness),
                            ),
                          ),
                          const SizedBox(height: 4),
                          SiahehGlassPillButton(
                            icon: Icons.calendar_month_rounded,
                            label: _monthB.label,
                            onTap: () => _pickMonth(mapper, isPrimary: false),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _ComparisonKpiCard(
                      title: 'هزینه ${comparison.monthA.compactLabel()}',
                      compareLabel: comparison.monthB.compactLabel(),
                      amountRial: comparison.summaryA.expenseRial,
                      deltaRial: comparison.expenseDeltaRial,
                      deltaPercent: comparison.expenseDeltaPercent,
                      positiveIsGood: false,
                      hideAmounts: hideAmounts,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ComparisonKpiCard(
                      title: 'درآمد ${comparison.monthA.compactLabel()}',
                      compareLabel: comparison.monthB.compactLabel(),
                      amountRial: comparison.summaryA.incomeRial,
                      deltaRial: comparison.incomeDeltaRial,
                      deltaPercent: comparison.incomeDeltaPercent,
                      positiveIsGood: true,
                      hideAmounts: hideAmounts,
                    ),
                  ),
                ],
              ),
              if (comparison.insights.isNotEmpty) ...[
                const SizedBox(height: 12),
                SiahehGlassCard(
                  radius: 16,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.insights_rounded,
                            size: 18,
                            color: AppColors.textSecondary(brightness),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'خلاصه تحلیل آفلاین',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      for (final insight in comparison.insights)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Container(
                                  width: 4,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: AppColors.textMuted(brightness),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  hideAmounts && insight.contains('تومان')
                                      ? 'جزئیات عددی در حالت حریم خصوصی پنهان است'
                                      : insight,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppColors.textSecondary(brightness),
                                    height: 1.6,
                                    fontFeatures: AppFonts.tabularNumbers,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SiahehGlassCard(
                radius: 20,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'روند درآمد و هزینه',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 152,
                          child: GlassSegmentedControl(
                            useOwnLayer: true,
                            quality: GlassQuality.standard,
                            height: 36,
                            borderRadius: 12,
                            selectedIndex: _trendMonths == 6 ? 0 : 1,
                            onSegmentSelected: (idx) => setState(
                              () => _trendMonths = idx == 0 ? 6 : 12,
                            ),
                            backgroundColor: isDark
                                ? AppColors.pureWhite.withValues(alpha: 0.06)
                                : AppColors.obsidian.withValues(alpha: 0.05),
                            indicatorColor: AppColors.lime.withValues(
                              alpha: isDark ? 0.90 : 0.92,
                            ),
                            selectedTextStyle: const TextStyle(
                              fontFamily: AppFonts.family,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0,
                              color: AppColors.obsidian,
                            ),
                            unselectedTextStyle: TextStyle(
                              fontFamily: AppFonts.family,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0,
                              color: AppColors.textSecondary(brightness),
                            ),
                            segments: const [
                              GlassSegment(label: '۶ ماهه'),
                              GlassSegment(label: '۱۲ ماهه'),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _TrendLegendDot(
                          color: isDark
                              ? AppColors.emeraldDark
                              : AppColors.emeraldLight,
                          label: 'درآمد',
                        ),
                        const SizedBox(width: 16),
                        _TrendLegendDot(
                          color: isDark
                              ? AppColors.lime
                              : AppColors.crimsonLight,
                          label: 'هزینه',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final double chartWidth = math.max(
                          constraints.maxWidth,
                          trend.length * 46.0,
                        );
                        final Widget chart = SizedBox(
                          width: chartWidth,
                          height: 184,
                          child: _TrendBarChart(
                            items: trend,
                            isDark: isDark,
                            hideAmounts: hideAmounts,
                          ),
                        );
                        if (trend.length <= 6) {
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
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SiahehGlassCard(
                radius: 20,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'تغییرات بر اساس دسته',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (comparison.categoryDeltas.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'در دو ماه انتخاب‌شده هزینه‌ای ثبت نشده است',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary(brightness),
                          ),
                        ),
                      )
                    else
                      for (final delta in comparison.categoryDeltas)
                        _CategoryDeltaRow(
                          delta: delta,
                          monthALabel: comparison.monthA.compactLabel(),
                          monthBLabel: comparison.monthB.compactLabel(),
                          hideAmounts: hideAmounts,
                          onTap: widget.onCategorySelected == null
                              ? null
                              : () {
                                  Navigator.of(context).pop();
                                  widget.onCategorySelected!(
                                    delta.category.name,
                                    comparison.monthA,
                                  );
                                },
                        ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComparisonKpiCard extends StatelessWidget {
  const _ComparisonKpiCard({
    required this.title,
    required this.compareLabel,
    required this.amountRial,
    required this.deltaRial,
    required this.deltaPercent,
    required this.positiveIsGood,
    required this.hideAmounts,
  });

  final String title;
  final String compareLabel;
  final int amountRial;
  final int deltaRial;
  final double? deltaPercent;
  final bool positiveIsGood;
  final bool hideAmounts;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
    final bool isDark = brightness == Brightness.dark;
    final bool isGood = positiveIsGood ? deltaRial >= 0 : deltaRial <= 0;
    final Color badgeColor = deltaRial == 0
        ? AppColors.textSecondary(brightness)
        : (isGood
              ? (isDark ? AppColors.emeraldDark : AppColors.emeraldLight)
              : (isDark ? AppColors.crimsonDark : AppColors.crimsonLight));
    final String sign = deltaRial > 0 ? '+' : (deltaRial < 0 ? '-' : '');
    final String deltaText = deltaPercent == null
        ? (hideAmounts
              ? '••••'
              : '${sign.isEmpty ? '' : '\u200E$sign'}${PersianFormat.toman(deltaRial.abs())} تومان')
        : '$sign${PersianFormat.digits('${deltaPercent!.abs().round()}%')}';

    return SiahehGlassCard(
      radius: 16,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppColors.textSecondary(brightness),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              hideAmounts
                  ? '•••• تومان'
                  : '${PersianFormat.toman(amountRial)} تومان',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                fontFeatures: AppFonts.tabularNumbers,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  deltaText,
                  textDirection:
                      deltaPercent == null ? null : TextDirection.ltr,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: badgeColor,
                    fontWeight: FontWeight.w600,
                    fontFeatures: AppFonts.tabularNumbers,
                  ),
                ),
              ),
              Text(
                'نسبت به $compareLabel',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.textMuted(brightness),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TrendLegendDot extends StatelessWidget {
  const _TrendLegendDot({required this.color, required this.label});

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
          ),
        ),
      ],
    );
  }
}

class _TrendBarChart extends StatelessWidget {
  const _TrendBarChart({
    required this.items,
    required this.isDark,
    required this.hideAmounts,
  });

  final List<UiMonthlySummary> items;
  final bool isDark;
  final bool hideAmounts;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color incomeColor = isDark
        ? AppColors.emeraldDark
        : AppColors.emeraldLight;
    final Color expenseColor = isDark ? AppColors.lime : AppColors.crimsonLight;

    var maxToman = 1000.0;
    for (final m in items) {
      final double inc = m.incomeRial / 10.0;
      final double exp = m.expenseRial / 10.0;
      if (inc > maxToman) maxToman = inc;
      if (exp > maxToman) maxToman = exp;
    }

    return BarChart(
      BarChartData(
        minY: 0,
        maxY: maxToman * 1.15,
        alignment: BarChartAlignment.spaceAround,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: AppColors.hairline(
              isDark ? Brightness.dark : Brightness.light,
            ),
            strokeWidth: 0.8,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final int idx = value.round();
                if (idx < 0 || idx >= items.length) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  meta: meta,
                  space: 6,
                  child: Text(
                    items[idx].shortMonthName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 11,
                      letterSpacing: 0,
                      color: scheme.onSurface.withValues(alpha: 0.72),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipColor: (_) =>
                isDark ? AppColors.darkSurfaceLight : AppColors.obsidian,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              if (group.x < 0 || group.x >= items.length) return null;
              final item = items[group.x];
              return BarTooltipItem(
                '${item.label}\n'
                'درآمد: ${hideAmounts ? '••••' : PersianFormat.toman(item.incomeRial)} ت\n'
                'هزینه: ${hideAmounts ? '••••' : PersianFormat.toman(item.expenseRial)} ت',
                const TextStyle(
                  fontFamily: AppFonts.family,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.pureWhite,
                  height: 1.5,
                ),
              );
            },
          ),
        ),
        barGroups: [
          for (var i = 0; i < items.length; i++)
            BarChartGroupData(
              x: i,
              barsSpace: 4,
              barRods: [
                BarChartRodData(
                  toY: items[i].incomeRial / 10.0,
                  width: 10,
                  color: incomeColor,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
                BarChartRodData(
                  toY: items[i].expenseRial / 10.0,
                  width: 10,
                  color: expenseColor,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
              ],
            ),
        ],
      ),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }
}

class _CategoryDeltaRow extends StatelessWidget {
  const _CategoryDeltaRow({
    required this.delta,
    required this.monthALabel,
    required this.monthBLabel,
    required this.hideAmounts,
    this.onTap,
  });

  final UiCategoryDelta delta;
  final String monthALabel;
  final String monthBLabel;
  final bool hideAmounts;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
    final bool isDark = brightness == Brightness.dark;
    final bool increased = delta.deltaRial > 0;
    final Color deltaColor = delta.deltaRial == 0
        ? AppColors.textSecondary(brightness)
        : (increased
              ? (isDark ? AppColors.crimsonDark : AppColors.crimsonLight)
              : (isDark ? AppColors.emeraldDark : AppColors.emeraldLight));
    final String sign = increased ? '+' : (delta.deltaRial < 0 ? '-' : '');
    final String deltaText = delta.deltaPercent == null
        ? (hideAmounts
              ? '••••'
              : '$sign${PersianFormat.toman(delta.deltaRial.abs())} ت')
        : '$sign${PersianFormat.digits('${delta.deltaPercent!.abs().round()}%')}';

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: delta.category.color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Icon(
                delta.category.icon,
                size: 18,
                color: delta.category.color,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    delta.category.name,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    hideAmounts
                        ? '$monthALabel: •••• | $monthBLabel: ••••'
                        : '$monthALabel: ${PersianFormat.toman(delta.currentRial)} ت • $monthBLabel: ${PersianFormat.toman(delta.previousRial)} ت',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.textSecondary(brightness),
                      fontFeatures: AppFonts.tabularNumbers,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: deltaColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                deltaText,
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
      ),
    );
  }
}
