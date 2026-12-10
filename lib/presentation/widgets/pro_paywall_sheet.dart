import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:siaheh/core/theme/app_colors.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';
import 'package:siaheh/domain/entities/pro_entitlement.dart';
import 'package:siaheh/presentation/bloc/pro/pro_bloc.dart';

/// Opens a bounded Liquid Glass paywall sheet showcasing Siaheh Pro plans and
/// feature entitlements without leaving offline boundaries.
Future<void> showProPaywallSheet(
  BuildContext context, {
  ProFeature? highlightFeature,
}) {
  final ThemeData capturedTheme = Theme.of(context);
  final ProBloc capturedBloc = context.read<ProBloc>();

  return GlassSheet.show<void>(
    context: context,
    settings: SiahehGlass.sheetSettings(capturedTheme.brightness),
    topBorderRadius: 24,
    margin: const EdgeInsets.all(8),
    isScrollable: false,
    interactionScale: 1.0,
    stretch: 0.12,
    enableInteractionGlow: false,
    enableSaturationGlow: false,
    suppressInteractionOnChildren: true,
    dragIndicatorColor: capturedTheme.colorScheme.onSurface.withValues(
      alpha: 0.28,
    ),
    builder: (_) => BlocProvider.value(
      value: capturedBloc,
      child: Theme(
        data: capturedTheme,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Material(
            type: MaterialType.transparency,
            child: _ProPaywallSheet(highlightFeature: highlightFeature),
          ),
        ),
      ),
    ),
  );
}

class _ProPaywallSheet extends StatefulWidget {
  const _ProPaywallSheet({this.highlightFeature});

  final ProFeature? highlightFeature;

  @override
  State<_ProPaywallSheet> createState() => _ProPaywallSheetState();
}

class _ProPaywallSheetState extends State<_ProPaywallSheet> {
  ProPlan _selectedPlan = ProPlan.lifetime;

  String get _contextSubtitle => switch (widget.highlightFeature) {
    ProFeature.unlimitedObligations =>
      'برای ثبت سری اقساط چندماهه یا بیش از ۲ تعهد باز، سیاهه پرو را فعال کنید',
    ProFeature.monthlyComparison =>
      'تحلیل مقایسه دو ماه شمسی و نمودار روند ۶ تا ۱۲ ماهه ویژه سیاهه پرو است',
    ProFeature.homeWidgetQuickAdd =>
      'ویجت صفحه اصلی اندروید و ثبت سریع هزینه ویژه سیاهه پرو است',
    ProFeature.excelExport =>
      'خروجی فایل اکسل تراکنش‌ها ویژه نسخه پرو است',
    null =>
      'ابزارهای کامل برنامه‌ریزی مالی، بدون نیاز به اینترنت و اشتراک ابری',
  };

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
    final bool isDark = brightness == Brightness.dark;
    final Color dividerColor = AppColors.hairline(brightness);
    final double maxHeight = MediaQuery.sizeOf(context).height * 0.84;

    return BlocBuilder<ProBloc, ProState>(
      builder: (context, proState) {
        final bool isPro = proState.isPro;

        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'سیاهه پرو',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isPro
                                ? 'دسترسی کامل به همه امکانات پیشرفته فعال است'
                                : _contextSubtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary(brightness),
                              height: 1.55,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    SiahehGlassIconButton(
                      icon: Icons.close_rounded,
                      label: 'بستن',
                      size: 36,
                      iconSize: 18,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: dividerColor),
              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _ProFeatureRow(
                        icon: Icons.event_repeat_rounded,
                        title: 'اقساط چندماهه و چک نامحدود',
                        subtitle:
                            'ساخت خودکار اقساط ۶ تا ۲۴ ماهه همراه با یادآور آفلاین',
                      ),
                      const SizedBox(height: 12),
                      const _ProFeatureRow(
                        icon: Icons.compare_arrows_rounded,
                        title: 'مقایسه ماهانه و روند ۶ تا ۱۲ ماهه',
                        subtitle:
                            'مقایسه دو ماه شمسی، تغییرات دسته‌ها و نرخ پس‌انداز',
                      ),
                      const SizedBox(height: 12),
                      const _ProFeatureRow(
                        icon: Icons.widgets_outlined,
                        title: 'ویجت صفحه اصلی و ثبت سریع',
                        subtitle:
                            'ثبت فوری هزینه نقدی از هوم‌اسکرین بدون باز کردن اپ',
                      ),
                      const SizedBox(height: 12),
                      const _ProFeatureRow(
                        icon: Icons.table_view_outlined,
                        title: 'خروجی اکسل تراکنش‌ها (به‌زودی)',
                        subtitle:
                            'تهیه فایل اکسل کامل حساب‌ها و هزینه‌های ماهانه',
                      ),
                      const SizedBox(height: 20),
                      if (isPro)
                        SiahehGlassCard(
                          radius: 16,
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Icon(
                                Icons.verified_outlined,
                                size: 20,
                                color: isDark
                                    ? AppColors.lime
                                    : AppColors.limeInkLight,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'سیاهه پرو فعال است',
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      proState.entitlement.plan == ProPlan.annual
                                          ? 'طرح اشتراک سالانه'
                                          : 'طرح دائمی بدون تمدید',
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: AppColors.textSecondary(
                                              brightness,
                                            ),
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )
                      else ...[
                        Text(
                          'انتخاب طرح',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.textSecondary(brightness),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _PlanCard(
                                title: 'اشتراک سالانه',
                                subtitle: 'تمدید هر سال',
                                selected: _selectedPlan == ProPlan.annual,
                                onTap: () => setState(
                                  () => _selectedPlan = ProPlan.annual,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _PlanCard(
                                title: 'نسخه دائمی',
                                subtitle: 'یک‌بار خرید همیشگی',
                                selected: _selectedPlan == ProPlan.lifetime,
                                onTap: () => setState(
                                  () => _selectedPlan = ProPlan.lifetime,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (kDebugMode) ...[
                        const SizedBox(height: 16),
                        SiahehGlassCard(
                          radius: 14,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'حالت تست توسعه‌دهنده (Debug)',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: AppColors.textSecondary(brightness),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              SiahehGlassPillButton(
                                label: isPro ? 'غیرفعال‌سازی' : 'تست پرو',
                                accentLime: !isPro,
                                onTap: () => context.read<ProBloc>().add(
                                  ProDebugOverrideRequested(
                                    isPro ? null : _selectedPlan,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Divider(height: 1, color: dividerColor),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (proState.feedbackMessage != null) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          proState.feedbackMessage!,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.textSecondary(brightness),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                    if (isPro)
                      SiahehPrimaryGlassButton(
                        label: 'بستن',
                        icon: Icons.check_rounded,
                        onTap: () => Navigator.of(context).pop(),
                      )
                    else ...[
                      SiahehPrimaryGlassButton(
                        label: proState.isBusy
                            ? 'در حال اتصال به فروشگاه...'
                            : 'فعال‌سازی سیاهه پرو',
                        icon: Icons.workspace_premium_outlined,
                        enabled: !proState.isBusy,
                        onTap: () => context.read<ProBloc>().add(
                          ProPurchaseRequested(_selectedPlan),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: SiahehGlassPillButton(
                          label: 'بازیابی خرید قبلی',
                          onTap: () {
                            if (!proState.isBusy) {
                              context.read<ProBloc>().add(
                                const ProRestoreRequested(),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProFeatureRow extends StatelessWidget {
  const _ProFeatureRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(
            icon,
            size: 18,
            color: AppColors.textSecondary(brightness),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.textSecondary(brightness),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
    final bool isDark = brightness == Brightness.dark;
    final Color activeBorder = isDark ? AppColors.lime : AppColors.obsidian;

    return GestureDetector(
      onTap: onTap,
      child: SiahehGlassCard(
        radius: 16,
        padding: const EdgeInsets.all(16),
        borderColor: selected ? activeBorder : AppColors.hairline(brightness),
        tintColor: selected ? AppColors.lime : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  size: 18,
                  color: selected
                      ? (isDark ? AppColors.lime : AppColors.obsidian)
                      : AppColors.textMuted(brightness),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.textSecondary(brightness),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
