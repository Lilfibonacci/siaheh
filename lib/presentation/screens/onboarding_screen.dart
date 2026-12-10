import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:siaheh/core/theme/app_colors.dart';
import 'package:siaheh/core/theme/app_fonts.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';
import 'package:siaheh/core/utils/persian_format.dart';
import 'package:siaheh/presentation/bloc/onboarding/onboarding_bloc.dart';
import 'package:siaheh/presentation/screens/dashboard_screen.dart';

/// Interactive Liquid Glass walkthrough introducing Siaheh's offline capabilities
/// on first launch or when replayed from Settings.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    this.isReplay = false,
    this.onCompleted,
  });

  final bool isReplay;
  final VoidCallback? onCompleted;

  static String get routeName => '/OnboardingScreen';

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const int _slideCount = 5;

  final PageController _pageController = PageController();
  int _currentPage = 0;

  bool _installmentPaid = false;
  bool _previewHidden = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextOrFinish() {
    if (_currentPage < _slideCount - 1) {
      _pageController.animateToPage(
        _currentPage + 1,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  void _previousPage() {
    if (_currentPage <= 0) return;
    _pageController.animateToPage(
      _currentPage - 1,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  void _finish() {
    if (widget.onCompleted != null) {
      widget.onCompleted!();
      return;
    }
    if (widget.isReplay) {
      Navigator.of(context).pop();
      return;
    }
    context.read<OnboardingBloc>().add(const OnboardingCompleted());
    context.goNamed(DashboardScreen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
    final bool isDark = brightness == Brightness.dark;
    final bool isLast = _currentPage == _slideCount - 1;
    final Color trackColor = AppColors.hairline(brightness);
    final Color progressFillColor = isDark
        ? AppColors.lime
        : AppColors.obsidian;

    return SiahehAmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    Text(
                      PersianFormat.digits('${_currentPage + 1} از $_slideCount'),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.textSecondary(brightness),
                        fontWeight: FontWeight.w500,
                        fontFeatures: AppFonts.tabularNumbers,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Container(
                          height: 4,
                          color: trackColor,
                          alignment: AlignmentDirectional.centerStart,
                          child: AnimatedFractionallySizedBox(
                            duration: const Duration(milliseconds: 240),
                            curve: Curves.easeOutCubic,
                            alignment: AlignmentDirectional.centerStart,
                            widthFactor: (_currentPage + 1) / _slideCount,
                            child: Container(
                              decoration: BoxDecoration(
                                color: progressFillColor,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SiahehGlassPillButton(
                      label: widget.isReplay ? 'بستن' : 'رد کردن',
                      onTap: _finish,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slideCount,
                  onPageChanged: (index) =>
                      setState(() => _currentPage = index),
                  itemBuilder: (context, index) => LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: (constraints.maxHeight - 28).clamp(
                            0.0,
                            double.infinity,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildPreviewForIndex(index, isDark),
                            const SizedBox(height: 24),
                            _SlideCopyBlock(
                              title: _slideMeta[index].title,
                              description: _slideMeta[index].description,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Row(
                  children: [
                    if (_currentPage > 0) ...[
                      SiahehGlassPillButton(
                        label: 'قبلی',
                        icon: Icons.arrow_forward_rounded,
                        height: 48,
                        onTap: _previousPage,
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: SiahehPrimaryGlassButton(
                        label: isLast
                            ? (widget.isReplay
                                  ? 'پایان راهنما'
                                  : 'شروع استفاده از سیاهه')
                            : 'بعدی',
                        icon: isLast
                            ? Icons.check_rounded
                            : Icons.arrow_back_rounded,
                        onTap: _nextOrFinish,
                      ),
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

  Widget _buildPreviewForIndex(int index, bool isDark) => switch (index) {
    0 => _SmsPipelinePreview(isDark: isDark),
    1 => _ObligationsSafeSpendPreview(
      isDark: isDark,
      installmentPaid: _installmentPaid,
      onTogglePaid: () =>
          setState(() => _installmentPaid = !_installmentPaid),
    ),
    2 => _BudgetAlertPreview(isDark: isDark),
    3 => _MonthlyComparisonPreview(isDark: isDark),
    _ => _HomeWidgetPrivacyPreview(
      isDark: isDark,
      hidden: _previewHidden,
      onToggleHidden: () =>
          setState(() => _previewHidden = !_previewHidden),
    ),
  };
}

class _SlideCopy {
  const _SlideCopy({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;
}

const List<_SlideCopy> _slideMeta = [
  _SlideCopy(
    title: 'پیامک‌های بانکی، ۱۰۰٪ آفلاین',
    description:
        'سیاهه پیامک‌های بانکی شما را روی خود گوشی دسته‌بندی می‌کند، انتقال‌های بین‌حسابی را جفت می‌کند و هیچ مجوز اینترنتی نمی‌گیرد',
  ),
  _SlideCopy(
    title: 'اقساط، چک‌ها و پول آزاد قابل خرج',
    description:
        'قسط‌ها و چک‌های پیش‌رو را با یادآور محلی ثبت کنید تا موجودی واقعی قابل خرج و سقف روزانه تا پایان ماه محاسبه شود',
  ),
  _SlideCopy(
    title: 'بودجه ماهانه و هشدار ۸۰٪',
    description:
        'برای کل ماه یا هر دسته سقف خرج بگذارید تا نمودار درصدی قبل از اتمام بودجه در مرز ۸۰٪ هشدار دهد',
  ),
  _SlideCopy(
    title: 'مقایسه ماه‌ها و روند ۶ تا ۱۲ ماهه',
    description:
        'تغییر هزینه و درآمد دو ماه شمسی را کنار هم مقایسه کنید و روند پس‌انداز هر دسته را کاملاً آفلاین ببینید',
  ),
  _SlideCopy(
    title: 'ویجت صفحه اصلی و حریم خصوصی',
    description:
        'هزینه‌های نقدی را بدون باز کردن برنامه از روی هوم‌اسکرین ثبت کنید و با یک لمس همه مبالغ را در جمع بپوشانید',
  ),
];

class _SlideCopyBlock extends StatelessWidget {
  const _SlideCopyBlock({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          description,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary(brightness),
            height: 1.65,
          ),
        ),
      ],
    );
  }
}

class _SmsPipelinePreview extends StatelessWidget {
  const _SmsPipelinePreview({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
    final Color accentColor = isDark ? AppColors.lime : AppColors.limeInkLight;

    return SiahehGlassCard(
      radius: 20,
      quality: null,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: accentColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '۱۰۰٪ آفلاین • بدون مجوز اینترنت',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: isDark
                              ? AppColors.pureWhite
                              : AppColors.obsidian,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'پردازش محلی',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.textMuted(brightness),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SiahehGlassCard(
            radius: 12,
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'پیامک دریافتی • بلوبانک',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.textSecondary(brightness),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'برداشت ۴۸۰٬۰۰۰ تومان • اسنپ‌فود • موجودی ۴۲٬۶۵۰٬۰۰۰ تومان',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w400,
                    height: 1.55,
                    fontFeatures: AppFonts.tabularNumbers,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Center(
              child: Icon(
                Icons.arrow_downward_rounded,
                size: 16,
                color: AppColors.textMuted(brightness),
              ),
            ),
          ),
          SiahehGlassCard(
            radius: 12,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(
                  Icons.restaurant_rounded,
                  size: 18,
                  color: AppColors.textSecondary(brightness),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'اسنپ‌فود',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'دسته خوراک • تشخیص خودکار',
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
                Text(
                  '۴۸۰٬۰۰۰ تومان',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.crimsonDark
                        : AppColors.crimsonLight,
                    fontFeatures: AppFonts.tabularNumbers,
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

class _ObligationsSafeSpendPreview extends StatelessWidget {
  const _ObligationsSafeSpendPreview({
    required this.isDark,
    required this.installmentPaid,
    required this.onTogglePaid,
  });

  final bool isDark;
  final bool installmentPaid;
  final VoidCallback onTogglePaid;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
    final int safeRial = installmentPaid ? 664500000 : 619500000;
    final int dailyRial = safeRial ~/ 14;

    return SiahehGlassCard(
      radius: 20,
      quality: null,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'موجودی کل',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppColors.textSecondary(brightness),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(
                    '۶۶٬۴۵۰٬۰۰۰ تومان',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontFeatures: AppFonts.tabularNumbers,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SiahehGlassCard(
            radius: 12,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: 18,
                  color: isDark ? AppColors.lime : AppColors.limeInkLight,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'پول آزاد قابل خرج',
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
                          '${PersianFormat.toman(safeRial)} تومان',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: isDark
                                ? AppColors.lime
                                : AppColors.obsidian,
                            fontWeight: FontWeight.w700,
                            fontFeatures: AppFonts.tabularNumbers,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        PersianFormat.digits('۱۴ روز تا پایان ماه'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.textMuted(brightness),
                          fontFeatures: AppFonts.tabularNumbers,
                        ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(
                          'سقف روزانه: ${PersianFormat.toman(dailyRial)} تومان',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.textSecondary(brightness),
                            fontWeight: FontWeight.w500,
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
          const SizedBox(height: 12),
          SiahehGlassCard(
            radius: 12,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(
                  installmentPaid
                      ? Icons.check_circle_rounded
                      : Icons.event_repeat_rounded,
                  size: 18,
                  color: AppColors.textSecondary(brightness),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'قسط مسکن (۴ از ۱۲)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        installmentPaid
                            ? 'تسویه‌شده • آزادسازی ۴٬۵۰۰٬۰۰۰ تومان'
                            : '۴٬۵۰۰٬۰۰۰ تومان • یادآور ۲ روز قبل',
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
                SiahehGlassPillButton(
                  label: installmentPaid ? 'پرداخت شد' : 'تست پرداخت',
                  accentLime: !installmentPaid,
                  onTap: onTogglePaid,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetAlertPreview extends StatelessWidget {
  const _BudgetAlertPreview({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
    final Color warnColor = isDark
        ? AppColors.amberDark
        : AppColors.amberLight;
    final Color dangerColor = isDark
        ? AppColors.crimsonDark
        : AppColors.crimsonLight;
    final Color okColor = isDark
        ? AppColors.emeraldDark
        : AppColors.emeraldLight;

    return SiahehGlassCard(
      radius: 20,
      quality: null,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.bar_chart_rounded, size: 18, color: AppColors.textSecondary(brightness)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'مصرف بودجه آذر ۱۴۰۵',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                'خوراک ۱۰۸٪',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: dangerColor,
                  fontWeight: FontWeight.w600,
                  fontFeatures: AppFonts.tabularNumbers,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 112,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 24 + (64 * 0.8),
                  child: Container(
                    height: 1,
                    color: warnColor.withValues(alpha: 0.55),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: _MiniBudgetBar(
                        label: 'کل ماه',
                        percentLabel: '۵۸٪',
                        fraction: 0.58,
                        color: okColor,
                      ),
                    ),
                    Expanded(
                      child: _MiniBudgetBar(
                        label: 'حمل‌ونقل',
                        percentLabel: '۸۷٪',
                        fraction: 0.87,
                        color: warnColor,
                      ),
                    ),
                    Expanded(
                      child: _MiniBudgetBar(
                        label: 'خوراک',
                        percentLabel: '۱۰۸٪',
                        fraction: 1.0,
                        color: dangerColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 16, height: 2, color: warnColor),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'خط هشدار ۸۰٪ مصرف ماهانه',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.textSecondary(brightness),
                    fontFeatures: AppFonts.tabularNumbers,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniBudgetBar extends StatelessWidget {
  const _MiniBudgetBar({
    required this.label,
    required this.percentLabel,
    required this.fraction,
    required this.color,
  });

  final String label;
  final String percentLabel;
  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          percentLabel,
          style: theme.textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
            fontFeatures: AppFonts.tabularNumbers,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 28,
          height: 64,
          alignment: Alignment.bottomCenter,
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.pureWhite.withValues(alpha: 0.06)
                : AppColors.obsidian.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Container(
            width: 28,
            height: 64 * fraction,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall,
        ),
      ],
    );
  }
}

class _MonthlyComparisonPreview extends StatelessWidget {
  const _MonthlyComparisonPreview({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
    final Color okColor = isDark
        ? AppColors.emeraldDark
        : AppColors.emeraldLight;

    return SiahehGlassCard(
      radius: 20,
      quality: null,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'آذر در برابر آبان ۱۴۰۵',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'هزینه کل: ۱۴٬۹۱۰٬۰۰۰ تومان',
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: okColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '-۱۲٪',
                  textDirection: TextDirection.ltr,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: okColor,
                    fontWeight: FontWeight.w600,
                    fontFeatures: AppFonts.tabularNumbers,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const SizedBox(
            height: 72,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: _MiniTrendPair(month: 'تیر', inc: 0.72, exp: 0.45)),
                Expanded(child: _MiniTrendPair(month: 'مرداد', inc: 0.80, exp: 0.58)),
                Expanded(child: _MiniTrendPair(month: 'شهریور', inc: 0.68, exp: 0.50)),
                Expanded(child: _MiniTrendPair(month: 'مهر', inc: 0.88, exp: 0.62)),
                Expanded(child: _MiniTrendPair(month: 'آبان', inc: 0.82, exp: 0.70)),
                Expanded(
                  child: _MiniTrendPair(
                    month: 'آذر',
                    inc: 0.94,
                    exp: 0.46,
                    isCurrent: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'نرخ پس‌انداز ۵۸٪ و بیشترین صرفه‌جویی در دسته خوراک بوده است',
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppColors.textSecondary(brightness),
              height: 1.55,
              fontFeatures: AppFonts.tabularNumbers,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniTrendPair extends StatelessWidget {
  const _MiniTrendPair({
    required this.month,
    required this.inc,
    required this.exp,
    this.isCurrent = false,
  });

  final String month;
  final double inc;
  final double exp;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
    final bool isDark = brightness == Brightness.dark;
    final Color incColor = isCurrent
        ? (isDark ? AppColors.emeraldDark : AppColors.emeraldLight)
        : AppColors.textMuted(brightness).withValues(alpha: 0.45);
    final Color expColor = isCurrent
        ? (isDark ? AppColors.lime : AppColors.obsidian)
        : AppColors.textSecondary(brightness).withValues(alpha: 0.40);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              width: 8,
              height: 44 * inc,
              decoration: BoxDecoration(
                color: incColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 4),
            Container(
              width: 8,
              height: 44 * exp,
              decoration: BoxDecoration(
                color: expColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          month,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            color: isCurrent
                ? theme.colorScheme.onSurface
                : AppColors.textMuted(brightness),
            fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

class _HomeWidgetPrivacyPreview extends StatelessWidget {
  const _HomeWidgetPrivacyPreview({
    required this.isDark,
    required this.hidden,
    required this.onToggleHidden,
  });

  final bool isDark;
  final bool hidden;
  final VoidCallback onToggleHidden;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;

    return SiahehGlassCard(
      radius: 20,
      quality: null,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'ویجت صفحه اصلی اندروید',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SiahehGlassIconButton(
                icon: hidden
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                label: 'تست حریم خصوصی',
                size: 32,
                iconSize: 16,
                onTap: onToggleHidden,
              ),
            ],
          ),
          const SizedBox(height: 12),
          SiahehGlassCard(
            radius: 12,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'پول آزاد: ${hidden ? '•••• تومان' : '۶۱٬۹۵۰٬۰۰۰ تومان'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.lime
                              : AppColors.obsidian,
                          fontFeatures: AppFonts.tabularNumbers,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'خرج آذر: ${hidden ? '•••• تومان' : '۱۴٬۹۱۰٬۰۰۰ تومان'}',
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lime,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.add_rounded,
                        size: 16,
                        color: AppColors.obsidian,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'ثبت سریع',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.obsidian,
                          fontWeight: FontWeight.w700,
                        ),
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
              Icon(
                Icons.fingerprint_rounded,
                size: 16,
                color: AppColors.textSecondary(brightness),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'آیکون چشم بالا را بزنید تا مخفی‌سازی فوری مبالغ را ببینید',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.textSecondary(brightness),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
