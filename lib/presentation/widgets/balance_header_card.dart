import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:siaheh/core/theme/app_colors.dart';
import 'package:siaheh/core/theme/app_fonts.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';
import 'package:siaheh/core/utils/persian_format.dart';

/// Total balance Liquid Glass hero card built around `#0B0B0C`, `#FFFFFF`,
/// and `#C6F432`, with nested Liquid Glass stat cards and privacy toggle.
class BalanceHeaderCard extends StatefulWidget {
  const BalanceHeaderCard({
    super.key,
    required this.totalRial,
    required this.incomeRial,
    required this.expenseRial,
    this.upcomingObligationsRial = 0,
    this.remainingDaysInMonth = 1,
    this.hidden,
    this.onToggleHidden,
  });

  final int totalRial;
  final int incomeRial;
  final int expenseRial;
  final int upcomingObligationsRial;
  final int remainingDaysInMonth;
  final bool? hidden;
  final VoidCallback? onToggleHidden;

  @override
  State<BalanceHeaderCard> createState() => _BalanceHeaderCardState();
}

class _BalanceHeaderCardState extends State<BalanceHeaderCard> {
  bool _localHidden = false;

  bool get _isHidden => widget.hidden ?? _localHidden;

  void _toggleHidden() {
    final onToggle = widget.onToggleHidden;
    if (onToggle != null) {
      onToggle();
    } else {
      setState(() => _localHidden = !_localHidden);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
    final bool dark = brightness == Brightness.dark;
    final Color balanceColor = dark ? AppColors.lime : AppColors.obsidian;
    final Color income = dark ? AppColors.emeraldDark : AppColors.emeraldLight;
    final Color expense = dark ? AppColors.crimsonDark : AppColors.crimsonLight;
    final Color labelColor = dark
        ? AppColors.pureWhite.withValues(alpha: 0.76)
        : AppColors.lightTextSecondary;
    final Color valueColor = theme.colorScheme.onSurface;
    final Color border = dark
        ? AppColors.lime.withValues(alpha: 0.22)
        : AppColors.hairline(brightness);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: RepaintBoundary(
        child: GlassContainer(
          useOwnLayer: true,
          shape: const LiquidRoundedSuperellipse(borderRadius: 24),
          settings: SiahehGlass.heroCardSettings(brightness),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: dark
                    ? [
                        AppColors.lime.withValues(alpha: 0.08),
                        const Color(0xFF161619).withValues(alpha: 0.36),
                        AppColors.obsidian.withValues(alpha: 0.44),
                      ]
                    : [
                        AppColors.pureWhite.withValues(alpha: 0.88),
                        AppColors.lime.withValues(alpha: 0.14),
                      ],
              ),
              border: Border.all(color: border, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'موجودی کل',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: labelColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    SiahehGlassIconButton(
                      icon: _isHidden
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      label: _isHidden ? 'نمایش موجودی' : 'مخفی کردن موجودی',
                      size: 36,
                      iconSize: 18,
                      iconColor: labelColor,
                      onTap: _toggleHidden,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          _isHidden
                              ? '••••••••'
                              : PersianFormat.toman(widget.totalRial),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: balanceColor,
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                            fontFeatures: AppFonts.tabularNumbers,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        'تومان',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: labelColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _MiniStat(
                        label: 'درآمد این ماه',
                        value: _isHidden
                            ? '•••'
                            : PersianFormat.toman(widget.incomeRial),
                        color: income,
                        icon: Icons.south_west_rounded,
                        isDark: dark,
                        valueColor: valueColor,
                        labelColor: labelColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MiniStat(
                        label: 'هزینه این ماه',
                        value: _isHidden
                            ? '•••'
                            : PersianFormat.toman(widget.expenseRial),
                        color: expense,
                        icon: Icons.north_east_rounded,
                        isDark: dark,
                        valueColor: valueColor,
                        labelColor: labelColor,
                      ),
                    ),
                  ],
                ),
                if (widget.upcomingObligationsRial > 0) ...[
                  const SizedBox(height: 12),
                  _SafeToSpendStrip(
                    totalRial: widget.totalRial,
                    obligationsRial: widget.upcomingObligationsRial,
                    remainingDays: widget.remainingDaysInMonth,
                    hidden: _isHidden,
                    isDark: dark,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    required this.isDark,
    required this.valueColor,
    required this.labelColor,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;
  final bool isDark;
  final Color valueColor;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return SiahehGlassCard(
      radius: 14,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.16 : 0.12),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: labelColor,
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    value,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: valueColor,
                      fontWeight: FontWeight.w700,
                      fontFeatures: AppFonts.tabularNumbers,
                    ),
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

class _SafeToSpendStrip extends StatelessWidget {
  const _SafeToSpendStrip({
    required this.totalRial,
    required this.obligationsRial,
    required this.remainingDays,
    required this.hidden,
    required this.isDark,
  });

  final int totalRial;
  final int obligationsRial;
  final int remainingDays;
  final bool hidden;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final int safeRial = totalRial - obligationsRial;
    final int days = remainingDays <= 0 ? 1 : remainingDays;
    final int dailyRial = safeRial > 0 ? safeRial ~/ days : 0;
    final bool deficit = safeRial < 0;
    final Color statusColor = deficit
        ? (isDark ? AppColors.crimsonDark : AppColors.crimsonLight)
        : (isDark ? AppColors.lime : AppColors.obsidian);

    return SiahehGlassCard(
      radius: 14,
      tintColor: deficit ? statusColor : AppColors.lime,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          Icon(
            deficit
                ? Icons.warning_amber_rounded
                : Icons.verified_user_outlined,
            size: 18,
            color: statusColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'پول آزاد قابل خرج',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.textSecondary(theme.brightness),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hidden
                      ? '•••• تومان'
                      : '${deficit ? '\u200E-' : ''}${PersianFormat.toman(safeRial.abs())} تومان',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                    fontFeatures: AppFonts.tabularNumbers,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                PersianFormat.digits('$days روز تا پایان ماه'),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.textMuted(theme.brightness),
                  fontFeatures: AppFonts.tabularNumbers,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                hidden
                    ? 'سقف روزانه: ••••'
                    : 'سقف روزانه: ${PersianFormat.toman(dailyRial)} ت',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w500,
                  fontFeatures: AppFonts.tabularNumbers,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
