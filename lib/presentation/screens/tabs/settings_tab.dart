import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:siaheh/core/theme/app_colors.dart';
import 'package:siaheh/core/theme/app_fonts.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';
import 'package:siaheh/core/utils/persian_format.dart';
import 'package:siaheh/presentation/bloc/budget/budget_bloc.dart';
import 'package:siaheh/presentation/bloc/finance/finance_bloc.dart';
import 'package:siaheh/presentation/bloc/finance/finance_event.dart';
import 'package:siaheh/presentation/bloc/finance/finance_mapper.dart';
import 'package:siaheh/presentation/bloc/finance/finance_state.dart';
import 'package:siaheh/presentation/bloc/finance/finance_ui_models.dart';
import 'package:siaheh/presentation/bloc/security/security_bloc.dart';
import 'package:siaheh/presentation/bloc/theme/theme_bloc.dart';
import 'package:siaheh/presentation/widgets/budget_manage_sheet.dart';
import 'package:siaheh/presentation/widgets/section_header.dart';

/// Liquid Glass Settings tab centralizing appearance, security & privacy mode,
/// offline finance/SMS tools, and about information.
class SettingsTab extends StatelessWidget {
  const SettingsTab({
    super.key,
    required this.onOpenSenders,
    required this.onOpenMessages,
  });

  final VoidCallback onOpenSenders;
  final VoidCallback onOpenMessages;

  static const String _repoUrl = 'https://github.com/Lilfibonacci/siaheh';

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;

    final ThemeState themeState = context.watch<ThemeBloc>().state;
    final SecurityState securityState = context.watch<SecurityBloc>().state;
    final FinanceState financeState = context.watch<FinanceBloc>().state;
    final FinanceMapper mapper = FinanceMapper.of(financeState);
    final int budgetCount = context.watch<BudgetBloc>().state.budgets.length;

    final List<UiSender> senders = mapper.senders;
    final int enabledSenders = senders.where((s) => s.enabled).length;
    final int themeSegmentIndex = switch (themeState.mode) {
      ThemeMode.system => 0,
      ThemeMode.light => 1,
      ThemeMode.dark => 2,
    };
    final String themeModeLabel = switch (themeState.mode) {
      ThemeMode.system => 'پیروی از سیستم',
      ThemeMode.light => 'روشن',
      ThemeMode.dark => 'تیره',
    };

    final Color dividerColor = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : scheme.outline.withValues(alpha: 0.50);
    final Color emerald = isDark
        ? AppColors.emeraldDark
        : AppColors.emeraldLight;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(
          bottom: SiahehGlass.floatingNavBottomInset,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              children: [
                SiahehGlassCard(
                  width: 44,
                  height: 44,
                  shape: const LiquidOval(),
                  borderColor: scheme.primary.withValues(alpha: 0.35),
                  child: Center(
                    child: Icon(
                      Icons.settings_rounded,
                      color: scheme.primary,
                      size: 22,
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
                          color: scheme.onSurface.withValues(alpha: 0.62),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SiahehGlassCard(
                  radius: 22,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      _IconBadge(
                        icon: Icons.palette_outlined,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'تم برنامه',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              themeModeLabel,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurface.withValues(alpha: 0.62),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                RepaintBoundary(
                  child: GlassSegmentedControl(
                    useOwnLayer: true,
                    quality: GlassQuality.standard,
                    maskingQuality: MaskingQuality.off,
                    interactionBehavior: GlassInteractionBehavior.scaleOnly,
                    height: 44,
                    borderRadius: 22,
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
                        ? Colors.white.withValues(alpha: 0.07)
                        : Colors.black.withValues(alpha: 0.05),
                    indicatorColor: isDark
                        ? scheme.primary.withValues(alpha: 0.28)
                        : Colors.white.withValues(alpha: 0.94),
                    selectedTextStyle: TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isDark ? scheme.primary : scheme.onSurface,
                    ),
                    unselectedTextStyle: TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: scheme.onSurface.withValues(alpha: 0.68),
                    ),
                    segments: const [
                      GlassSegment(label: 'سیستم'),
                      GlassSegment(label: 'روشن'),
                      GlassSegment(label: 'تیره'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SectionHeader(title: 'امنیت و حریم خصوصی'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SiahehGlassCard(
              radius: 24,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Column(
                children: [
                  _SettingsRow(
                    icon: securityState.isEnabled
                        ? Icons.lock_rounded
                        : Icons.fingerprint_rounded,
                    iconColor: scheme.primary,
                    title: 'قفل امنیتی برنامه',
                    subtitle: securityState.isEnabled
                        ? 'فعال — قفل هنگام بازگشت به برنامه'
                        : 'غیرفعال — ورود با اثرانگشت یا پین گوشی',
                    trailing: _CompactGlassSwitch(
                      value: securityState.isEnabled,
                      semanticLabel: 'قفل امنیتی برنامه',
                      activeColor: scheme.primary,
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
                    iconColor: scheme.secondary,
                    title: 'حالت حریم خصوصی',
                    subtitle: 'مخفی کردن موجودی‌ها و مبالغ در تمام صفحات',
                    trailing: _CompactGlassSwitch(
                      value: securityState.privacyModeEnabled,
                      semanticLabel: 'حالت حریم خصوصی',
                      activeColor: scheme.secondary,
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
                    iconColor: emerald,
                    title: 'ضمانت ۱۰۰٪ آفلاین',
                    subtitle:
                        'بدون مجوز اینترنت • تمام داده‌ها فقط روی دستگاه شما ذخیره می‌شوند',
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: emerald.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'آفلاین',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: emerald,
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
              radius: 24,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Column(
                children: [
                  _SettingsRow(
                    icon: Icons.bar_chart_rounded,
                    iconColor: scheme.primary,
                    title: 'بودجه ماهانه',
                    subtitle: budgetCount == 0
                        ? 'تنظیم سقف خرج دسته‌ها و هشدار ۸۰٪'
                        : PersianFormat.digits('$budgetCount سقف فعال'),
                    trailing: Icon(
                      Icons.chevron_left_rounded,
                      color: scheme.onSurface.withValues(alpha: 0.48),
                    ),
                    onTap: () => showBudgetManageSheet(context),
                  ),
                  Divider(height: 1, color: dividerColor),
                  _SettingsRow(
                    icon: Icons.tune_rounded,
                    iconColor: AppColors.transfer(theme.brightness),
                    title: 'منابع پیامک بانکی',
                    subtitle: PersianFormat.digits(
                      '$enabledSenders از ${senders.length} سرشماره فعال',
                    ),
                    trailing: Icon(
                      Icons.chevron_left_rounded,
                      color: scheme.onSurface.withValues(alpha: 0.48),
                    ),
                    onTap: onOpenSenders,
                  ),
                  Divider(height: 1, color: dividerColor),
                  _SettingsRow(
                    icon: Icons.mark_email_unread_outlined,
                    iconColor: scheme.primary,
                    title: 'پیامک‌های بانکی',
                    subtitle: PersianFormat.digits(
                      '${mapper.activeBankMessages.length} پیامک شناسایی‌شده از بانک‌ها',
                    ),
                    trailing: Icon(
                      Icons.chevron_left_rounded,
                      color: scheme.onSurface.withValues(alpha: 0.48),
                    ),
                    onTap: onOpenMessages,
                  ),
                  Divider(height: 1, color: dividerColor),
                  _SettingsRow(
                    icon: financeState.hasPermission
                        ? Icons.radar_rounded
                        : Icons.lock_open_rounded,
                    iconColor: scheme.secondary,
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
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            Icons.chevron_left_rounded,
                            color: scheme.onSurface.withValues(alpha: 0.48),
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
              radius: 24,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: _SettingsRow(
                icon: Icons.info_outline_rounded,
                iconColor: scheme.primary,
                title: 'درباره ما و مجوز منبع‌باز',
                subtitle: 'نسخه ۱.۰.۰ • متن‌باز (MIT) • کاملاً آفلاین',
                trailing: Icon(
                  Icons.chevron_left_rounded,
                  color: scheme.onSurface.withValues(alpha: 0.48),
                ),
                onTap: () => _showAboutSheet(context),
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
      topBorderRadius: 34,
      margin: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      isScrollable: false,
      interactionScale: 1.0,
      stretch: 0.12,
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
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        SiahehGlassCard(
                          width: 48,
                          height: 48,
                          shape: const LiquidOval(),
                          borderColor: scheme.primary.withValues(alpha: 0.35),
                          child: Center(
                            child: Icon(
                              Icons.account_balance_wallet_rounded,
                              color: scheme.primary,
                              size: 24,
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
                                      color: scheme.onSurface.withValues(
                                        alpha: 0.65,
                                      ),
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SiahehGlassCard(
                      radius: 18,
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        'سیاهه یک دستیار مدیریت مخارج روزانه با تقویم شمسی است که پیامک‌های بانکی شما را با دسته‌بندی هوشمند و نمودارهای شفاف روی گوشی خودتان تحلیل می‌کند.\n\nاین برنامه هیچ دسترسی اینترنتی ندارد و تمام اطلاعات مالی شما منحصراً در حافظه محلی دستگاه ذخیره می‌شوند.',
                        style: capturedTheme.textTheme.bodySmall?.copyWith(
                          height: 1.7,
                          color: scheme.onSurface.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SiahehGlassCard(
                      radius: 16,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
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
                          const Expanded(
                            child: Text(
                              _repoUrl,
                              textDirection: TextDirection.ltr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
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
  const _IconBadge({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 20, color: color),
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
            ? Colors.white.withValues(alpha: 0.18)
            : Colors.black.withValues(alpha: 0.14),
        semanticLabel: semanticLabel,
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
        child: Row(
          children: [
            _IconBadge(icon: icon, color: iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      height: 1.45,
                      color: scheme.onSurface.withValues(alpha: 0.62),
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 10), trailing!],
          ],
        ),
      ),
    );
  }
}
