import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:siaheh/core/theme/app_colors.dart';
import 'package:siaheh/core/theme/app_fonts.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';
import 'package:siaheh/core/utils/persian_format.dart';

/// Total balance Liquid Glass hero card with calm tonal glass surface
/// focusing attention on the gold balance figure and monthly flow summary.
class BalanceHeaderCard extends StatefulWidget {
  const BalanceHeaderCard({
    super.key,
    required this.totalRial,
    required this.incomeRial,
    required this.expenseRial,
    this.hidden,
    this.onToggleHidden,
  });

  final int totalRial;
  final int incomeRial;
  final int expenseRial;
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
    final Color gold = dark ? AppColors.goldDarkTheme : AppColors.goldLightTheme;
    final Color income = dark ? AppColors.emeraldDark : AppColors.emeraldLight;
    final Color expense = dark ? AppColors.crimsonDark : AppColors.crimsonLight;
    final Color labelColor = dark
        ? AppColors.darkTextPrimary.withValues(alpha: 0.76)
        : AppColors.lightTextSecondary;
    final Color valueColor = theme.colorScheme.onSurface;
    final Color hairline = AppColors.hairline(brightness);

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
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: dark
                    ? [
                        const Color(0xFF23211D).withValues(alpha: 0.42),
                        const Color(0xFF171614).withValues(alpha: 0.34),
                      ]
                    : [
                        const Color(0xFFFFFFFF).withValues(alpha: 0.86),
                        const Color(0xFFF6F2EA).withValues(alpha: 0.72),
                      ],
              ),
              border: Border.all(color: hairline, width: 1),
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
                    Material(
                      color: dark
                          ? AppColors.darkTextPrimary.withValues(alpha: 0.07)
                          : AppColors.lightTextPrimary.withValues(alpha: 0.05),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: _toggleHidden,
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Icon(
                            _isHidden
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_rounded,
                            color: labelColor,
                            size: 18,
                          ),
                        ),
                      ),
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
                            color: gold,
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
                        hairline: hairline,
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
                        hairline: hairline,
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

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    required this.isDark,
    required this.valueColor,
    required this.labelColor,
    required this.hairline,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;
  final bool isDark;
  final Color valueColor;
  final Color labelColor;
  final Color hairline;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkTextPrimary.withValues(alpha: 0.05)
            : AppColors.lightSurface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: hairline),
      ),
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
