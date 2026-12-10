import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:siaheh/core/theme/app_colors.dart';
import 'package:siaheh/core/theme/app_fonts.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';
import 'package:siaheh/core/utils/persian_format.dart';
import 'package:siaheh/domain/entities/home_widget_snapshot.dart';
import 'package:siaheh/domain/entities/pro_entitlement.dart';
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
import 'package:siaheh/presentation/screens/monthly_comparison_screen.dart';
import 'package:siaheh/presentation/screens/obligations_screen.dart';
import 'package:siaheh/presentation/screens/tabs/bank_messages_tab.dart';
import 'package:siaheh/presentation/screens/tabs/home_tab.dart';
import 'package:siaheh/presentation/screens/tabs/senders_tab.dart';
import 'package:siaheh/presentation/screens/tabs/settings_tab.dart';
import 'package:siaheh/presentation/screens/tabs/transactions_tab.dart';
import 'package:siaheh/presentation/widgets/app_lock_overlay.dart';
import 'package:siaheh/presentation/widgets/pro_paywall_sheet.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();

  static String get routeName => '/DashboardScreen';
}

class _DashboardScreenState extends State<DashboardScreen>
    with WidgetsBindingObserver {
  int _index = 0;
  final Set<int> _mountedTabs = {0};
  String? _selectedCategoryFilter;
  JalaliDateFilter? _selectedDateFilter;
  int _dateFilterVersion = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<SecurityBloc>().add(const SecurityStarted());
        _syncHomeWidget();
      }
    });
  }

  void _syncHomeWidget() {
    if (!mounted) return;
    final FinanceState financeState = context.read<FinanceBloc>().state;
    final ThemeState themeState = context.read<ThemeBloc>().state;
    final SecurityState securityState = context.read<SecurityBloc>().state;
    final ObligationState obligationState = context.read<ObligationBloc>().state;
    final ProState proState = context.read<ProBloc>().state;

    final FinanceMapper m = FinanceMapper.of(financeState);
    final int totalBalance = m.accounts.fold(0, (s, a) => s + a.balanceRial);
    final DateTime now = DateTime.now();
    final int safeToSpend = obligationState.safeToSpendRial(totalBalance, now);

    final String themeModeStr = switch (themeState.mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
    };

    context.read<HomeWidgetBloc>().add(
      HomeWidgetSyncRequested(
        HomeWidgetSnapshot(
          totalBalanceLabel: '${PersianFormat.toman(totalBalance)} تومان',
          monthExpenseLabel: '${PersianFormat.toman(m.monthExpense)} تومان',
          safeToSpendLabel:
              'پول آزاد: ${safeToSpend < 0 ? '-' : ''}${PersianFormat.toman(safeToSpend.abs())} تومان',
          monthLabel: m.currentJalaliMonthLabel,
          themeMode: themeModeStr,
          hideAmounts: securityState.privacyModeEnabled,
          isPro: proState.isPro,
        ),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    if (state == AppLifecycleState.paused) {
      context.read<SecurityBloc>().add(const SecurityAppPaused());
    } else if (state == AppLifecycleState.resumed) {
      context.read<FinanceBloc>().add(const FinanceAppResumed());
      context.read<SecurityBloc>().add(const SecurityAppResumed());
    }
  }

  void _selectTab(int index) {
    setState(() {
      _index = index;
      _mountedTabs.add(index);
    });
  }

  void _openSubPage(Widget page) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => SiahehAmbientBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: page,
          ),
        ),
      ),
    );
  }

  void _openComparisonOrPaywall() {
    final ProState proState = context.read<ProBloc>().state;
    if (proState.hasFeature(ProFeature.monthlyComparison)) {
      _openSubPage(
        MonthlyComparisonScreen(onCategorySelected: _openCategoryTransactions),
      );
    } else {
      showProPaywallSheet(
        context,
        highlightFeature: ProFeature.monthlyComparison,
      );
    }
  }

  void _openCategoryTransactions(
    String? categoryName,
    JalaliDateFilter monthFilter,
  ) {
    setState(() {
      _selectedCategoryFilter = categoryName;
      _selectedDateFilter = monthFilter;
      _dateFilterVersion++;
      _index = 1;
      _mountedTabs.add(1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color activeForeground = AppColors.obsidian;
    final Color unselectedColor = isDark
        ? AppColors.pureWhite.withValues(alpha: 0.68)
        : AppColors.obsidian.withValues(alpha: 0.62);
    final bool showLockOverlay = context.select<SecurityBloc, bool>(
      (bloc) => bloc.state.isEnabled && bloc.state.isLocked,
    );

    return SiahehAmbientBackground(
      child: Stack(
        children: [
          AbsorbPointer(
            absorbing: showLockOverlay,
            child: ExcludeSemantics(
              excluding: showLockOverlay,
              child: MultiBlocListener(
                listeners: [
                  BlocListener<SecurityBloc, SecurityState>(
                    listenWhen: (prev, curr) =>
                        prev.feedbackVersion != curr.feedbackVersion &&
                        curr.feedbackMessage != null &&
                        !curr.isLocked,
                    listener: (context, state) {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(state.feedbackMessage!),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                    },
                  ),
                  BlocListener<HomeWidgetBloc, HomeWidgetState>(
                    listenWhen: (prev, curr) =>
                        prev.feedbackVersion != curr.feedbackVersion &&
                        curr.feedbackMessage != null,
                    listener: (context, state) {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(state.feedbackMessage!),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                    },
                  ),
                  BlocListener<FinanceBloc, FinanceState>(
                    listener: (_, _) => _syncHomeWidget(),
                  ),
                  BlocListener<ThemeBloc, ThemeState>(
                    listener: (_, _) => _syncHomeWidget(),
                  ),
                  BlocListener<SecurityBloc, SecurityState>(
                    listenWhen: (prev, curr) =>
                        prev.privacyModeEnabled != curr.privacyModeEnabled,
                    listener: (_, _) => _syncHomeWidget(),
                  ),
                  BlocListener<ObligationBloc, ObligationState>(
                    listener: (_, _) => _syncHomeWidget(),
                  ),
                  BlocListener<ProBloc, ProState>(
                    listenWhen: (prev, curr) =>
                        prev.isPro != curr.isPro ||
                        (prev.feedbackVersion != curr.feedbackVersion &&
                            curr.feedbackMessage != null),
                    listener: (context, state) {
                      _syncHomeWidget();
                      if (state.feedbackMessage != null) {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(state.feedbackMessage!),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                      }
                    },
                  ),
                ],
                child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: IndexedStack(
          index: _index,
          children: [
            TickerMode(
              enabled: _index == 0,
              child: HomeTab(
                onCategorySelected: _openCategoryTransactions,
                onOpenObligations: () => _openSubPage(
                  const ObligationsScreen(),
                ),
                onOpenComparison: _openComparisonOrPaywall,
              ),
            ),
            TickerMode(
              enabled: _index == 1,
              child: _mountedTabs.contains(1)
                  ? TransactionsTab(
                      categoryFilter: _selectedCategoryFilter,
                      externalDateFilter: _selectedDateFilter,
                      externalDateFilterVersion: _dateFilterVersion,
                      onCategoryFilterChanged: (category) =>
                          setState(() => _selectedCategoryFilter = category),
                    )
                  : const SizedBox.shrink(),
            ),
            TickerMode(
              enabled: _index == 2,
              child: _mountedTabs.contains(2)
                  ? SettingsTab(
                      onOpenSenders: () =>
                          _openSubPage(const SendersTab(showBackButton: true)),
                      onOpenMessages: () => _openSubPage(
                        const BankMessagesTab(showBackButton: true),
                      ),
                      onOpenObligations: () => _openSubPage(
                        const ObligationsScreen(),
                      ),
                      onOpenComparison: _openComparisonOrPaywall,
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
        bottomNavigationBar: RepaintBoundary(
          child: GlassTabBar.bottom(
          selectedIndex: _index,
          onTabSelected: _selectTab,
          barHeight: 64,
          horizontalPadding: 16,
          verticalPadding: 12,
          settings: SiahehGlass.tabBarSettings(theme.brightness),
          interactionBehavior: GlassInteractionBehavior.scaleOnly,
          selectedIconColor: activeForeground,
          unselectedIconColor: unselectedColor,
          selectedLabelColor: activeForeground,
          unselectedLabelColor: unselectedColor,
          selectedLabelStyle: const TextStyle(
            fontFamily: AppFonts.family,
            fontSize: 12,
            letterSpacing: 0,
            fontWeight: FontWeight.w700,
          ),
          unselectedLabelStyle: const TextStyle(
            fontFamily: AppFonts.family,
            fontSize: 12,
            letterSpacing: 0,
            fontWeight: FontWeight.w500,
          ),
          indicatorColor: AppColors.lime.withValues(alpha: isDark ? 0.92 : 0.94),
          tabs: const [
            GlassTab(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'خانه',
            ),
            GlassTab(
              icon: Icon(Icons.receipt_long_outlined),
              activeIcon: Icon(Icons.receipt_long_rounded),
              label: 'تراکنش‌ها',
            ),
            GlassTab(
              icon: Icon(Icons.settings_outlined),
              activeIcon: Icon(Icons.settings_rounded),
              label: 'تنظیمات',
            ),
          ],
        ),
        ),
      ),
              ),
            ),
          ),
          if (showLockOverlay) const Positioned.fill(child: AppLockOverlay()),
        ],
      ),
    );
  }
}
