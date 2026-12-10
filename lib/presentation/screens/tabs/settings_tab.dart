import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:siaheh/core/theme/app_colors.dart';
import 'package:siaheh/core/theme/app_fonts.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';
import 'package:siaheh/core/utils/persian_format.dart';
import 'package:siaheh/domain/entities/pro_entitlement.dart';
import 'package:siaheh/presentation/bloc/budget/budget_bloc.dart';
import 'package:siaheh/presentation/bloc/finance/finance_bloc.dart';
import 'package:siaheh/presentation/bloc/finance/finance_event.dart';
import 'package:siaheh/presentation/bloc/finance/finance_mapper.dart';
import 'package:siaheh/presentation/bloc/finance/finance_state.dart';
import 'package:siaheh/presentation/bloc/finance/finance_ui_models.dart';
import 'package:siaheh/presentation/bloc/home_widget/home_widget_bloc.dart';
import 'package:siaheh/presentation/bloc/obligation/obligation_bloc.dart';
import 'package:siaheh/presentation/bloc/pro/pro_bloc.dart';
import 'package:siaheh/presentation/bloc/security/security_bloc.dart';
import 'package:siaheh/presentation/bloc/theme/theme_bloc.dart';
import 'package:siaheh/presentation/screens/onboarding_screen.dart';
import 'package:siaheh/presentation/widgets/budget_manage_sheet.dart';
import 'package:siaheh/presentation/widgets/pro_paywall_sheet.dart';
import 'package:siaheh/presentation/widgets/section_header.dart';

/// Liquid Glass Settings tab centralizing appearance, security & privacy mode,
/// offline finance/SMS tools, and about information.
class SettingsTab extends StatelessWidget {
  const SettingsTab({
    super.key,
    required this.onOpenSenders,
    required this.onOpenMessages,
    required this.onOpenObligations,
    required this.onOpenComparison,
  });

  final VoidCallback onOpenSenders;
  final VoidCallback onOpenMessages;
  final VoidCallback onOpenObligations;
  final VoidCallback onOpenComparison;

  static const String _repoUrl = 'https://github.com/Lilfibonacci/siaheh';

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
    final bool isDark = brightness == Brightness.dark;

    final ThemeState themeState = context.watch<ThemeBloc>().state;
    final SecurityState securityState = context.watch<SecurityBloc>().state;
    final FinanceState financeState = context.watch<FinanceBloc>().state;
    final FinanceMapper mapper = FinanceMapper.of(financeState);
    final int budgetCount = context.watch<BudgetBloc>().state.budgets.length;
    final int unpaidObligationsCount =
        context.watch<ObligationBloc>().state.unpaidObligations.length;
    final ProState proState = context.watch<ProBloc>().state;
    final bool isPro = proState.isPro;

    final List<UiSender> senders = mapper.senders;
    final int enabledSenders = senders.where((s) => s.enabled).length;
    final int themeSegmentIndex = switch (themeState.mode) {
      ThemeMode.system => 0,
      ThemeMode.light => 1,
      ThemeMode.dark => 2,
    };

    final Color dividerColor = AppColors.hairline(brightness);
    final Color mutedColor = AppColors.textSecondary(brightness);
    final Color switchAccent = isDark
        ? AppColors.lime
        : AppColors.limeInkLight;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(
          bottom: SiahehGlass.floatingNavBottomInset,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                SiahehGlassCard(
                  width: 40,
                  height: 40,
                  shape: const LiquidOval(),
                  borderColor: dividerColor,
                  child: Center(
                    child: Icon(
                      Icons.settings_rounded,
                      color: mutedColor,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'تنظیمات',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'شخصی‌سازی، امنیت و اطلاعات سیاهه',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: mutedColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SectionHeader(title: 'ظاهر و نمایش'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: RepaintBoundary(
              child: GlassSegmentedControl(
                useOwnLayer: true,
                quality: GlassQuality.standard,
                maskingQuality: MaskingQuality.off,
                interactionBehavior: GlassInteractionBehavior.scaleOnly,
                height: 44,
                borderRadius: 16,
                selectedIndex: themeSegmentIndex,
                onSegmentSelected: (idx) {
                  final mode = switch (idx) {
                    0 => ThemeMode.system,
                    1 => ThemeMode.light,
                    _ => ThemeMode.dark,
                  };
                  context.read<ThemeBloc>().add(ThemeSelected(mode));
                },
                backgroundColor: isDark
                    ? AppColors.pureWhite.withValues(alpha: 0.06)
                    : AppColors.obsidian.withValues(alpha: 0.05),
                indicatorColor: AppColors.lime.withValues(
                  alpha: isDark ? 0.90 : 0.92,
                ),
                selectedTextStyle: const TextStyle(
                  fontFamily: AppFonts.family,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                  color: AppColors.obsidian,
                ),
                unselectedTextStyle: TextStyle(
                  fontFamily: AppFonts.family,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0,
                  color: mutedColor,
                ),
                segments: const [
                  GlassSegment(label: 'سیستم'),
                  GlassSegment(label: 'روشن'),
                  GlassSegment(label: 'تیره'),
                ],
              ),
            ),
          ),
          const SectionHeader(title: 'امنیت و حریم خصوصی'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SiahehGlassCard(
              radius: 20,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(
                children: [
                  _SettingsRow(
                    icon: securityState.isEnabled
                        ? Icons.lock_rounded
                        : Icons.fingerprint_rounded,
                    title: 'قفل امنیتی برنامه',
                    subtitle: securityState.isEnabled
                        ? 'فعال • قفل هنگام بازگشت به برنامه'
                        : 'غیرفعال • ورود با اثرانگشت یا پین گوشی',
                    trailing: _CompactGlassSwitch(
                      value: securityState.isEnabled,
                      semanticLabel: 'قفل امنیتی برنامه',
                      activeColor: switchAccent,
                      onChanged: (_) => context.read<SecurityBloc>().add(
                        const SecurityLockToggled(),
                      ),
                    ),
                    onTap: () => context.read<SecurityBloc>().add(
                      const SecurityLockToggled(),
                    ),
                  ),
                  Divider(height: 1, color: dividerColor),
                  _SettingsRow(
                    icon: securityState.privacyModeEnabled
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    title: 'حالت حریم خصوصی',
                    subtitle: 'مخفی کردن موجودی‌ها و مبالغ در تمام صفحات',
                    trailing: _CompactGlassSwitch(
                      value: securityState.privacyModeEnabled,
                      semanticLabel: 'حالت حریم خصوصی',
                      activeColor: switchAccent,
                      onChanged: (_) => context.read<SecurityBloc>().add(
                        const SecurityPrivacyModeToggled(),
                      ),
                    ),
                    onTap: () => context.read<SecurityBloc>().add(
                      const SecurityPrivacyModeToggled(),
                    ),
                  ),
                  Divider(height: 1, color: dividerColor),
                  _SettingsRow(
                    icon: Icons.shield_outlined,
                    title: 'ضمانت ۱۰۰٪ آفلاین',
                    subtitle:
                        'بدون مجوز اینترنت • ذخیره فقط روی حافظه دستگاه',
                    trailing: SiahehGlassCard(
                      radius: 8,
                      tintColor: AppColors.lime,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Text(
                        'آفلاین',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isDark ? AppColors.lime : AppColors.obsidian,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SectionHeader(title: 'مدیریت مالی و پیامک‌ها'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SiahehGlassCard(
              radius: 20,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(
                children: [
                  _SettingsRow(
                    icon: Icons.workspace_premium_outlined,
                    title: 'سیاهه پرو',
                    subtitle: isPro
                        ? (proState.entitlement.plan == ProPlan.annual
                              ? 'فعال • اشتراک سالانه'
                              : 'فعال • نسخه دائمی')
                        : 'ارتقا برای اقساط چندماهه، مقایسه ماهانه و ویجت',
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isPro)
                          Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: Text(
                              'فعال',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isDark
                                    ? AppColors.lime
                                    : AppColors.limeInkLight,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        Icon(
                          Icons.chevron_left_rounded,
                          size: 18,
                          color: AppColors.textMuted(brightness),
                        ),
                      ],
                    ),
                    onTap: () => showProPaywallSheet(context),
                  ),
                  Divider(height: 1, color: dividerColor),
                  _SettingsRow(
                    icon: Icons.bar_chart_rounded,
                    title: 'بودجه ماهانه',
                    subtitle: budgetCount == 0
                        ? 'تنظیم سقف خرج دسته‌ها و هشدار ۸۰٪'
                        : PersianFormat.digits('$budgetCount سقف فعال'),
                    trailing: Icon(
                      Icons.chevron_left_rounded,
                      size: 18,
                      color: AppColors.textMuted(brightness),
                    ),
                    onTap: () => showBudgetManageSheet(context),
                  ),
                  Divider(height: 1, color: dividerColor),
                  _SettingsRow(
                    icon: Icons.event_repeat_rounded,
                    title: 'اقساط و چک‌ها',
                    subtitle: unpaidObligationsCount == 0
                        ? 'ثبت سررسید قسط و چک با یادآور محلی'
                        : PersianFormat.digits(
                            '$unpaidObligationsCount تعهد باز ثبت‌شده',
                          ),
                    trailing: Icon(
                      Icons.chevron_left_rounded,
                      size: 18,
                      color: AppColors.textMuted(brightness),
                    ),
                    onTap: onOpenObligations,
                  ),
                  Divider(height: 1, color: dividerColor),
                  _SettingsRow(
                    icon: Icons.compare_arrows_rounded,
                    title: 'مقایسه و روند ماهانه',
                    subtitle: 'مقایسه مخارج دو ماه و نمودار ۶ تا ۱۲ ماهه',
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!isPro)
                          Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: Text(
                              'پرو',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isDark
                                    ? AppColors.lime
                                    : AppColors.limeInkLight,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        Icon(
                          Icons.chevron_left_rounded,
                          size: 18,
                          color: AppColors.textMuted(brightness),
                        ),
                      ],
                    ),
                    onTap: onOpenComparison,
                  ),
                  Divider(height: 1, color: dividerColor),
                  _SettingsRow(
                    icon: Icons.widgets_outlined,
                    title: 'ویجت صفحه اصلی',
                    subtitle: 'ثبت سریع هزینه بدون باز کردن برنامه',
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!isPro)
                          Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: Text(
                              'پرو',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isDark
                                    ? AppColors.lime
                                    : AppColors.limeInkLight,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        Icon(
                          Icons.chevron_left_rounded,
                          size: 18,
                          color: AppColors.textMuted(brightness),
                        ),
                      ],
                    ),
                    onTap: () {
                      if (isPro) {
                        context.read<HomeWidgetBloc>().add(
                          const HomeWidgetPinRequested(),
                        );
                      } else {
                        showProPaywallSheet(
                          context,
                          highlightFeature: ProFeature.homeWidgetQuickAdd,
                        );
                      }
                    },
                  ),
                  Divider(height: 1, color: dividerColor),
                  _SettingsRow(
                    icon: Icons.tune_rounded,
                    title: 'منابع پیامک بانکی',
                    subtitle: PersianFormat.digits(
                      '$enabledSenders از ${senders.length} سرشماره فعال',
                    ),
                    trailing: Icon(
                      Icons.chevron_left_rounded,
                      size: 18,
                      color: AppColors.textMuted(brightness),
                    ),
                    onTap: onOpenSenders,
                  ),
                  Divider(height: 1, color: dividerColor),
                  _SettingsRow(
                    icon: Icons.mark_email_unread_outlined,
                    title: 'پیامک‌های بانکی',
                    subtitle: PersianFormat.digits(
                      '${mapper.activeBankMessages.length} پیامک شناسایی‌شده از بانک‌ها',
                    ),
                    trailing: Icon(
                      Icons.chevron_left_rounded,
                      size: 18,
                      color: AppColors.textMuted(brightness),
                    ),
                    onTap: onOpenMessages,
                  ),
                  Divider(height: 1, color: dividerColor),
                  _SettingsRow(
                    icon: financeState.hasPermission
                        ? Icons.radar_rounded
                        : Icons.lock_open_rounded,
                    title: financeState.hasPermission
                        ? 'بازاسکن کامل پیامک‌ها'
                        : 'دادن دسترسی پیامک',
                    subtitle: financeState.hasPermission
                        ? PersianFormat.digits(
                            '${mapper.activeTransactions.length} تراکنش • ${mapper.activeBankMessages.length} پیامک بانکی',
                          )
                        : 'برای شناسایی خودکار تراکنش‌ها دسترسی پیامک را فعال کنید',
                    trailing: financeState.syncing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            Icons.chevron_left_rounded,
                            size: 18,
                            color: AppColors.textMuted(brightness),
                          ),
                    onTap: financeState.syncing
                        ? null
                        : () {
                            if (financeState.hasPermission) {
                              context.read<FinanceBloc>().add(
                                const FinanceSyncRequested(fullRescan: true),
                              );
                            } else {
                              context.read<FinanceBloc>().add(
                                const FinancePermissionRequested(),
                              );
                            }
                          },
                  ),
                ],
              ),
            ),
          ),
          const SectionHeader(title: 'درباره سیاهه'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SiahehGlassCard(
              radius: 20,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(
                children: [
                  _SettingsRow(
                    icon: Icons.explore_outlined,
                    title: 'راهنمای آشنایی با سیاهه',
                    subtitle: 'پیش‌نمایش تعاملی بخش‌های مختلف برنامه',
                    trailing: Icon(
                      Icons.chevron_left_rounded,
                      size: 18,
                      color: AppColors.textMuted(brightness),
                    ),
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => const OnboardingScreen(isReplay: true),
                      ),
                    ),
                  ),
                  Divider(height: 1, color: dividerColor),
                  _SettingsRow(
                    icon: Icons.info_outline_rounded,
                    title: 'درباره ما و مجوز منبع‌باز',
                    subtitle: 'نسخه ۱.۰.۰ • متن‌باز (MIT) • کاملاً آفلاین',
                    trailing: Icon(
                      Icons.chevron_left_rounded,
                      size: 18,
                      color: AppColors.textMuted(brightness),
                    ),
                    onTap: () => _showAboutSheet(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAboutSheet(BuildContext context) {
    final ThemeData capturedTheme = Theme.of(context);
    final ColorScheme scheme = capturedTheme.colorScheme;
    final bool isDark = capturedTheme.brightness == Brightness.dark;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);

    return GlassSheet.show<void>(
      context: context,
      settings: SiahehGlass.sheetSettings(capturedTheme.brightness),
      topBorderRadius: 24,
      margin: const EdgeInsets.all(8),
      isScrollable: false,
      interactionScale: 1.0,
      stretch: 0.10,
      enableInteractionGlow: false,
      enableSaturationGlow: false,
      suppressInteractionOnChildren: true,
      dragIndicatorColor: scheme.onSurface.withValues(alpha: 0.28),
      builder: (sheetContext) => Theme(
        data: capturedTheme,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Material(
            type: MaterialType.transparency,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.65,
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        SiahehGlassCard(
                          width: 44,
                          height: 44,
                          shape: const LiquidOval(),
                          borderColor: AppColors.hairline(
                            capturedTheme.brightness,
                          ),
                          child: Center(
                            child: Icon(
                              Icons.account_balance_wallet_rounded,
                              color: scheme.primary,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'سیاهه (Siaheh)',
                                style: capturedTheme.textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                'نسخه ۱.۰.۰ • متن‌باز تحت مجوز MIT',
                                style: capturedTheme.textTheme.bodySmall
                                    ?.copyWith(
                                      color: AppColors.textSecondary(
                                        capturedTheme.brightness,
                                      ),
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
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'سیاهه یک دستیار مدیریت مخارج روزانه با تقویم شمسی است که پیامک‌های بانکی شما را با دسته‌بندی هوشمند و نمودارهای شفاف روی گوشی خودتان تحلیل می‌کند.\n\nاین برنامه هیچ دسترسی اینترنتی ندارد و تمام اطلاعات مالی شما منحصراً در حافظه محلی دستگاه ذخیره می‌شوند.',
                        style: capturedTheme.textTheme.bodySmall?.copyWith(
                          height: 1.65,
                          color: scheme.onSurface.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SiahehGlassCard(
                      radius: 16,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.code_rounded,
                            size: 18,
                            color: isDark ? scheme.primary : scheme.onSurface,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _repoUrl,
                              textDirection: TextDirection.ltr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: capturedTheme.textTheme.labelSmall
                                  ?.copyWith(
                                    color: scheme.onSurface,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SiahehPrimaryGlassButton(
                      label: 'کپی لینک گیت‌هاب',
                      icon: Icons.copy_rounded,
                      onTap: () {
                        Clipboard.setData(const ClipboardData(text: _repoUrl));
                        Navigator.of(sheetContext).pop();
                        messenger
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            const SnackBar(
                              content: Text('لینک گیت‌هاب سیاهه کپی شد'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    return SiahehGlassCard(
      width: 36,
      height: 36,
      radius: 10,
      child: Center(
        child: Icon(icon, size: 18, color: AppColors.textSecondary(brightness)),
      ),
    );
  }
}

class _CompactGlassSwitch extends StatelessWidget {
  const _CompactGlassSwitch({
    required this.value,
    required this.semanticLabel,
    required this.activeColor,
    required this.onChanged,
  });

  final bool value;
  final String semanticLabel;
  final Color activeColor;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return GlassInteractionSilence(
      child: GlassSwitch(
        useOwnLayer: true,
        quality: GlassQuality.standard,
        value: value,
        onChanged: onChanged,
        width: 42,
        height: 21,
        activeColor: activeColor,
        inactiveColor: isDark
            ? Colors.white.withValues(alpha: 0.16)
            : Colors.black.withValues(alpha: 0.14),
        semanticLabel: semanticLabel,
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color secondary = AppColors.textSecondary(theme.brightness);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            _IconBadge(icon: icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      height: 1.5,
                      color: secondary,
                      fontFeatures: AppFonts.tabularNumbers,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 12), trailing!],
          ],
        ),
      ),
    );
  }
}
