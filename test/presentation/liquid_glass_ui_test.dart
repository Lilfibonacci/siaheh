import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:siaheh/core/error/failure.dart';
import 'package:siaheh/core/theme/app_theme.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';
import 'package:siaheh/domain/entities/bank_sms_message.dart';
import 'package:siaheh/domain/entities/bank_transaction.dart';
import 'package:siaheh/domain/entities/category_budget.dart';
import 'package:siaheh/domain/entities/category_ids.dart';
import 'package:siaheh/domain/entities/category_rule.dart';
import 'package:siaheh/domain/entities/custom_category.dart';
import 'package:siaheh/domain/entities/financial_obligation.dart';
import 'package:siaheh/domain/entities/jalali_date_filter.dart';
import 'package:siaheh/domain/entities/pro_entitlement.dart';
import 'package:siaheh/domain/entities/sms_sender.dart';
import 'package:siaheh/domain/entities/sync_result.dart';
import 'package:siaheh/domain/repositories/security_repository.dart';
import 'package:siaheh/domain/repositories/sms_repository.dart';
import 'package:siaheh/domain/usecases/security/authenticate_user_usecase.dart';
import 'package:siaheh/domain/usecases/security/can_authenticate_usecase.dart';
import 'package:siaheh/domain/usecases/security/get_app_lock_enabled_usecase.dart';
import 'package:siaheh/domain/usecases/security/get_privacy_mode_enabled_usecase.dart';
import 'package:siaheh/domain/usecases/security/set_app_lock_enabled_usecase.dart';
import 'package:siaheh/domain/usecases/security/set_privacy_mode_enabled_usecase.dart';
import 'package:siaheh/presentation/bloc/budget/budget_bloc.dart';
import 'package:siaheh/presentation/bloc/finance/finance_bloc.dart';
import 'package:siaheh/presentation/bloc/finance/finance_event.dart';
import 'package:siaheh/presentation/bloc/home_widget/home_widget_bloc.dart';
import 'package:siaheh/presentation/bloc/obligation/obligation_bloc.dart';
import 'package:siaheh/presentation/bloc/onboarding/onboarding_bloc.dart';
import 'package:siaheh/presentation/bloc/pro/pro_bloc.dart';
import 'package:siaheh/presentation/bloc/security/security_bloc.dart';
import 'package:siaheh/presentation/bloc/theme/theme_bloc.dart';
import 'package:siaheh/presentation/screens/dashboard_screen.dart';
import 'package:siaheh/presentation/screens/monthly_comparison_screen.dart';
import 'package:siaheh/presentation/screens/obligations_screen.dart';
import 'package:siaheh/presentation/widgets/account_card.dart';
import 'package:siaheh/presentation/widgets/app_lock_overlay.dart';
import 'package:siaheh/presentation/widgets/monthly_comparison_preview_card.dart';
import 'package:siaheh/presentation/widgets/upcoming_obligations_card.dart';
import 'package:siaheh/presentation/widgets/balance_header_card.dart';
import 'package:siaheh/presentation/widgets/budget_bar_chart_card.dart';
import 'package:siaheh/presentation/widgets/expense_donut.dart';
import 'package:siaheh/presentation/widgets/transaction_tile.dart';

import '../helpers/finance_bloc_test_helper.dart';

class _TestSmsRepository implements SmsRepository {
  final StreamController<BankSmsMessage> _incoming =
      StreamController<BankSmsMessage>.broadcast();

  final DateTime now = DateTime.now();

  late final List<SmsSender> _senders = const [
    SmsSender(number: '+9830007100', bankKey: 'blubank', autoDetected: true),
  ];

  late final List<BankSmsMessage> _messages = [
    BankSmsMessage(
      id: 'm1',
      senderAddress: '+9830007100',
      bankKey: 'blubank',
      body: 'برداشت از حساب ۱۲۳۴ مبلغ ۲۵۰,۰۰۰ ریال اسنپ\nموجودی: ۴,۵۰۰,۰۰۰ ریال',
      receivedAt: now,
      kind: BankSmsKind.transaction,
      transactionId: 't1',
    ),
  ];

  late final List<BankTransaction> _txs = [
    BankTransaction(
      id: 't1',
      smsId: 'm1',
      bankKey: 'blubank',
      senderNumber: '+9830007100',
      accountNumber: '1234',
      type: TransactionType.expense,
      amountRial: 250000,
      balanceRial: 4500000,
      occurredAt: now,
      rawBody: 'برداشت از حساب ۱۲۳۴ مبلغ ۲۵۰,۰۰۰ ریال اسنپ',
      title: 'اسنپ',
      merchantName: 'اسنپ',
      categoryId: 'حمل‌ونقل',
    ),
  ];

  @override
  Future<bool> hasSmsPermission() async => true;

  @override
  Future<bool> requestSmsPermission() async => true;

  @override
  Stream<BankSmsMessage> get incomingMessages => _incoming.stream;

  @override
  Future<Either<Failure, List<BankSmsMessage>>> getBankMessages() async =>
      Right(_messages);

  @override
  Future<Either<Failure, List<SmsSender>>> getSenders() async =>
      Right(_senders);

  @override
  Future<Either<Failure, List<BankTransaction>>> getTransactions() async =>
      Right(List.of(_txs));

  @override
  Future<Either<Failure, List<CustomCategory>>> getCustomCategories() async =>
      const Right([]);

  @override
  Future<Either<Failure, Unit>> saveCustomCategory(
    CustomCategory category,
  ) async => const Right(unit);

  @override
  Future<Either<Failure, Unit>> deleteCustomCategory(String name) async =>
      const Right(unit);

  @override
  Future<Either<Failure, List<CategoryRule>>> getCategoryRules() async =>
      const Right([]);

  @override
  Future<Either<Failure, Unit>> saveSender(SmsSender sender) async =>
      const Right(unit);

  @override
  Future<Either<Failure, Unit>> deleteSender(String number) async =>
      const Right(unit);

  @override
  Future<Either<Failure, Unit>> updateTransaction(
    BankTransaction tx, {
    bool applyToSimilar = false,
  }) async {
    final idx = _txs.indexWhere((t) => t.id == tx.id);
    if (idx >= 0) {
      _txs[idx] = tx;
    } else {
      _txs.insert(0, tx);
    }
    _txs.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> deleteTransaction(String id) async =>
      const Right(unit);

  @override
  Future<Either<Failure, SyncResult>> syncInbox({bool fullRescan = false}) async =>
      const Right(SyncResult(newMessages: 0, newTransactions: 0));

  void dispose() => _incoming.close();
}

class _FakeTestSecurityRepository implements SecurityRepository {
  _FakeTestSecurityRepository({
    this.enabled = true,
    this.authResult = false,
  });

  bool enabled;
  bool privacyEnabled = false;
  bool authResult;

  @override
  bool isAppLockEnabled() => enabled;

  @override
  Future<void> setAppLockEnabled(bool value) async {
    enabled = value;
  }

  @override
  bool isPrivacyModeEnabled() => privacyEnabled;

  @override
  Future<void> setPrivacyModeEnabled(bool value) async {
    privacyEnabled = value;
  }

  @override
  Future<bool> canAuthenticate() async => true;

  @override
  Future<bool> authenticate({required String localizedReason}) async =>
      authResult;
}

Widget _buildHarness(
  FinanceBloc bloc,
  ThemeMode mode, {
  ThemeBloc? themeBloc,
  SecurityBloc? securityBloc,
  BudgetBloc? budgetBloc,
  ObligationBloc? obligationBloc,
  HomeWidgetBloc? homeWidgetBloc,
  OnboardingBloc? onboardingBloc,
  ProBloc? proBloc,
}) {
  final effectiveThemeBloc = themeBloc ?? ThemeBloc(initialMode: mode);
  final effectiveSecurityBloc = securityBloc ?? SecurityBloc();
  final effectiveBudgetBloc = budgetBloc ?? BudgetBloc();
  final effectiveObligationBloc = obligationBloc ?? ObligationBloc();
  final effectiveHomeWidgetBloc = homeWidgetBloc ?? HomeWidgetBloc();
  final effectiveOnboardingBloc =
      onboardingBloc ?? OnboardingBloc(initialCompleted: true);
  final effectiveProBloc =
      proBloc ?? ProBloc(initialEntitlement: ProEntitlement.free);
  return LiquidGlassWidgets.wrap(
    brightnessResolver: Theme.maybeBrightnessOf,
    theme: SiahehGlass.themeData,
    child: MultiBlocProvider(
      providers: [
        BlocProvider.value(value: bloc),
        BlocProvider.value(value: effectiveThemeBloc),
        BlocProvider.value(value: effectiveSecurityBloc),
        BlocProvider.value(value: effectiveBudgetBloc),
        BlocProvider.value(value: effectiveObligationBloc),
        BlocProvider.value(value: effectiveHomeWidgetBloc),
        BlocProvider.value(value: effectiveOnboardingBloc),
        BlocProvider.value(value: effectiveProBloc),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) => MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeState.mode,
          themeAnimationDuration: Duration.zero,
          builder: (context, child) =>
              Directionality(textDirection: TextDirection.rtl, child: child!),
          home: const DashboardScreen(),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('Liquid Glass Dashboard renders all tabs and sheets in Dark mode', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = _TestSmsRepository();
    final bloc = createFinanceBloc(repo)..add(const FinanceStarted());
    addTearDown(() {
      bloc.close();
      repo.dispose();
    });

    await tester.pumpWidget(_buildHarness(bloc, ThemeMode.dark));
    await tester.pumpAndSettle();

    expect(find.byType(GlassTabBar), findsOneWidget);
    expect(find.text('تنظیمات'), findsOneWidget);
    expect(find.text('آخرین تراکنش‌ها'), findsNothing);
    expect(find.text('پیامک‌ها'), findsNothing);
    expect(find.byType(BalanceHeaderCard), findsOneWidget);
    expect(find.byType(AccountCard), findsOneWidget);
    expect(find.byType(ExpenseDonut), findsOneWidget);
    expect(find.byType(GlassSegmentedControl), findsOneWidget);
    expect(find.text('انتخاب ماه'), findsOneWidget);
    expect(find.text('کل'), findsNothing);

    // Open custom month picker from ExpenseDonut and verify it renders cleanly.
    await tester.tap(find.text('انتخاب ماه'));
    await tester.pumpAndSettle();
    expect(find.text('انتخاب ماه و سال'), findsOneWidget);
    await tester.tap(find.text('فروردین'));
    await tester.pumpAndSettle();
    expect(find.text('انتخاب ماه و سال'), findsNothing);

    // Navigate via Settings -> Senders sub-page, verify GlassSwitch & AddSender sheet.
    await tester.tap(find.text('تنظیمات').last, warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('منابع پیامک بانکی'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('منابع پیامک بانکی'));
    await tester.pumpAndSettle();

    final GlassSwitch senderSwitch = tester.widget<GlassSwitch>(
      find.byType(GlassSwitch),
    );
    expect(senderSwitch.width, 42);
    expect(senderSwitch.height, 21);

    await tester.tap(find.text('افزودن سرشماره'));
    await tester.pumpAndSettle();
    expect(find.byType(GlassSheet), findsOneWidget);
    expect(find.byType(GlassTextField), findsNWidgets(2));
    expect(find.text('افزودن سرشماره بانک'), findsOneWidget);
    Navigator.of(tester.element(find.text('افزودن سرشماره بانک'))).pop();
    await tester.pumpAndSettle();

    // Return to Settings and open Bank Messages sub-page.
    await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('پیامک‌های بانکی'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('پیامک‌های بانکی'));
    await tester.pumpAndSettle();
    expect(find.text('پیامک‌های بانکی'), findsOneWidget);
    expect(find.byType(GlassChip), findsNothing);
    expect(find.text('همه زمان‌ها'), findsNothing);

    await tester.tap(find.byIcon(Icons.search_rounded).last);
    await tester.pumpAndSettle();
    expect(find.byType(GlassSearchBar), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.filter_alt_outlined).last);
    await tester.pumpAndSettle();
    expect(find.text('فیلتر پیامک‌های بانکی'), findsOneWidget);
    expect(tester.getSize(find.byType(GlassSheet)).height, lessThan(780 * 0.80));
    await tester.tap(find.text('تراکنش').last);
    await tester.tap(find.text('امروز'));
    await tester.ensureVisible(find.text('اعمال فیلتر'));
    await tester.tap(find.text('اعمال فیلتر'));
    await tester.pumpAndSettle();
    expect(find.text('فیلتر پیامک‌های بانکی'), findsNothing);

    // Active GlassChip must use a single uniform glass tint (transparent
    // selectedColor prevents two-tone nested pill inside horizontal lists).
    final GlassChip selectedMsgChip = tester.widget<GlassChip>(
      find.byType(GlassChip).first,
    );
    expect(selectedMsgChip.selected, isTrue);
    expect(selectedMsgChip.selectedColor, Colors.transparent);
    expect(selectedMsgChip.settings?.glassColor.a ?? 0, greaterThan(0.15));
    expect(
      selectedMsgChip.labelStyle?.color != selectedMsgChip.settings?.glassColor,
      isTrue,
    );
    expect(find.text('امروز'), findsWidgets);
    await tester.drag(find.text('امروز').last, const Offset(180, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('پاک کردن همه'));
    await tester.pumpAndSettle();
    expect(find.byType(GlassChip), findsNothing);

    // Pop Bank Messages sub-page back to Settings, then switch to Transactions tab.
    await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
    await tester.pumpAndSettle();

    // Switch to Transactions tab: clean header with FilterActionButton and unified GlassSheet.
    await tester.tap(find.text('تراکنش‌ها').last, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(TransactionTile), findsOneWidget);
    expect(find.byType(GlassChip), findsNothing);
    expect(find.text('همه زمان‌ها'), findsNothing);

    await tester.tap(find.byIcon(Icons.filter_alt_outlined).last);
    await tester.pumpAndSettle();
    expect(find.text('فیلتر تراکنش‌ها'), findsOneWidget);
    expect(tester.getSize(find.byType(GlassSheet)).height, lessThan(780 * 0.80));

    // Custom Jalali period picker switches in-place inside the same GlassSheet.
    await tester.ensureVisible(find.text('انتخاب ماه یا سال شمسی'));
    await tester.tap(find.text('انتخاب ماه یا سال شمسی'));
    await tester.pumpAndSettle();
    expect(find.byType(GlassSheet), findsOneWidget);
    expect(find.text('فیلتر زمانی تراکنش‌ها'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
    await tester.pumpAndSettle();
    expect(find.text('فیلتر تراکنش‌ها'), findsOneWidget);

    await tester.ensureVisible(find.text('این ماه').last);
    await tester.tap(find.text('این ماه').last);
    await tester.ensureVisible(find.text('حمل‌ونقل').last);
    await tester.tap(find.text('حمل‌ونقل').last);
    await tester.ensureVisible(find.text('اعمال فیلتر'));
    await tester.tap(find.text('اعمال فیلتر'));
    await tester.pumpAndSettle();
    expect(find.text('فیلتر تراکنش‌ها'), findsNothing);

    final GlassChip selectedTxChip = tester.widget<GlassChip>(
      find.byType(GlassChip).first,
    );
    expect(selectedTxChip.selected, isTrue);
    expect(selectedTxChip.selectedColor, Colors.transparent);
    expect(selectedTxChip.settings?.glassColor.a ?? 0, greaterThan(0.15));
    expect(
      selectedTxChip.labelStyle?.color != selectedTxChip.settings?.glassColor,
      isTrue,
    );
    expect(find.byType(TransactionTile), findsOneWidget);

    await tester.tap(find.byType(TransactionTile));
    await tester.pumpAndSettle();
    expect(find.byType(GlassSheet), findsOneWidget);
    expect(find.byType(GlassTextField), findsNWidgets(2));
    expect(find.text('ویرایش تراکنش'), findsOneWidget);
    expect(find.text('دسته جدید'), findsOneWidget);
    expect(tester.getSize(find.byType(GlassSheet)).height, lessThan(780 * 0.80));
  });

  testWidgets('Liquid Glass Dashboard renders cleanly in Light mode', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = _TestSmsRepository();
    final bloc = createFinanceBloc(repo)..add(const FinanceStarted());
    final themeBloc = ThemeBloc(initialMode: ThemeMode.light);
    addTearDown(() {
      bloc.close();
      themeBloc.close();
      repo.dispose();
    });

    await tester.pumpWidget(
      _buildHarness(bloc, ThemeMode.light, themeBloc: themeBloc),
    );
    await tester.pumpAndSettle();

    expect(find.byType(GlassTabBar), findsOneWidget);
    expect(find.text('تنظیمات'), findsOneWidget);
    expect(find.text('آخرین تراکنش‌ها'), findsNothing);
    expect(find.text('پیامک‌ها'), findsNothing);
    expect(find.byType(BalanceHeaderCard), findsOneWidget);
    expect(find.byType(ExpenseDonut), findsOneWidget);

    // BalanceHeaderCard should be genuinely light in Light mode (dark label ink).
    final Text lightLabel = tester.widget<Text>(find.text('موجودی کل'));
    expect(lightLabel.style?.color?.computeLuminance(), lessThan(0.25));

    // Theme toggle button has been removed from HomeTab header.
    expect(find.byIcon(Icons.dark_mode_rounded), findsNothing);
    expect(find.byIcon(Icons.light_mode_rounded), findsNothing);

    // Switch Light -> Dark via SettingsTab segmented control and verify Home updates.
    await tester.tap(find.text('تنظیمات').last, warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.tap(find.text('تیره'));
    await tester.pumpAndSettle();
    expect(themeBloc.state.mode, ThemeMode.dark);

    await tester.tap(find.text('خانه').last, warnIfMissed: false);
    await tester.pumpAndSettle();
    final Text darkLabel = tester.widget<Text>(find.text('موجودی کل'));
    expect(darkLabel.style?.color?.computeLuminance(), greaterThan(0.75));

    // Switch back Dark -> Light via SettingsTab.
    await tester.tap(find.text('تنظیمات').last, warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.tap(find.text('روشن'));
    await tester.pumpAndSettle();
    expect(themeBloc.state.mode, ThemeMode.light);
  });

  testWidgets('AppLockOverlay obscures dashboard when enabled and unlocks on auth', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = _TestSmsRepository();
    final secRepo = _FakeTestSecurityRepository(enabled: true, authResult: false);
    final bloc = createFinanceBloc(repo)..add(const FinanceStarted());
    final secBloc = SecurityBloc(
      getAppLockEnabled: GetAppLockEnabledUseCase(secRepo),
      setAppLockEnabled: SetAppLockEnabledUseCase(secRepo),
      canAuthenticate: CanAuthenticateUseCase(secRepo),
      authenticateUser: AuthenticateUserUseCase(secRepo),
    );
    addTearDown(() {
      bloc.close();
      secBloc.close();
      repo.dispose();
    });

    await tester.pumpWidget(
      _buildHarness(bloc, ThemeMode.dark, securityBloc: secBloc),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppLockOverlay), findsOneWidget);
    expect(find.text('سیاهه قفل است'), findsOneWidget);
    expect(find.text('باز کردن قفل'), findsOneWidget);

    secRepo.authResult = true;
    await tester.tap(find.text('باز کردن قفل'));
    await tester.pumpAndSettle();

    expect(find.byType(AppLockOverlay), findsNothing);
    expect(find.byType(BalanceHeaderCard), findsOneWidget);
  });

  testWidgets('Monthly budget BarChart renders 80% warning and allows creating limits', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = _TestSmsRepository();
    final bloc = createFinanceBloc(repo)..add(const FinanceStarted());
    // Sample tx has 250,000 Rials (25,000 Toman) in حمل‌ونقل.
    // Setting a 300,000 Rials (30,000 Toman) budget puts spending at 83% -> >= 80% warning.
    final budgetBloc = BudgetBloc(
      initialBudgets: [
        CategoryBudget(
          categoryId: CategoryIds.transport,
          limitRial: 300000,
          updatedAt: DateTime.now(),
        ),
      ],
    );
    addTearDown(() {
      bloc.close();
      budgetBloc.close();
      repo.dispose();
    });

    await tester.pumpWidget(
      _buildHarness(bloc, ThemeMode.dark, budgetBloc: budgetBloc),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('بودجه ماهانه'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.byType(BudgetBarChartCard), findsOneWidget);
    expect(find.byType(BarChart), findsOneWidget);
    expect(find.text('اخطار رسیدن به ۸۰٪ سقف بودجه'), findsOneWidget);

    // Open budget management sheet via the single 'ویرایش' button and add an overall limit.
    expect(find.text('مدیریت بودجه'), findsNothing);
    await tester.tap(find.text('ویرایش'));
    await tester.pumpAndSettle();
    expect(find.byType(GlassSheet), findsOneWidget);
    expect(find.text('مدیریت بودجه ماهانه'), findsOneWidget);
    expect(find.text('سایر'), findsNothing);
    expect(find.text('دسته جدید'), findsOneWidget);
    expect(tester.getSize(find.byType(GlassSheet)).height, lessThan(780 * 0.80));

    await tester.tap(find.text('سقف کل ماه'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(EditableText), '20000');
    await tester.pumpAndSettle();

    await tester.tap(find.text('ذخیره بودجه'));
    await tester.pumpAndSettle();

    expect(find.text('مدیریت بودجه ماهانه'), findsNothing);
    expect(find.text('اخطار عبور از سقف بودجه ماهانه'), findsOneWidget);
  });

  testWidgets('Monthly budget empty state renders cleanly in Light mode', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = _TestSmsRepository();
    final bloc = createFinanceBloc(repo)..add(const FinanceStarted());
    final budgetBloc = BudgetBloc();
    addTearDown(() {
      bloc.close();
      budgetBloc.close();
      repo.dispose();
    });

    await tester.pumpWidget(
      _buildHarness(bloc, ThemeMode.light, budgetBloc: budgetBloc),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('تعریف اولین بودجه'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('هنوز بودجه ماهانه‌ای تعریف نشده است'), findsOneWidget);
    expect(find.text('افزودن سقف'), findsNothing);
    expect(find.text('مدیریت بودجه'), findsNothing);
    expect(find.text('تعریف اولین بودجه'), findsOneWidget);
  });

  testWidgets('SettingsTab switches theme, toggles privacy mode globally, and opens About sheet', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = _TestSmsRepository();
    final secRepo = _FakeTestSecurityRepository(enabled: false);
    final bloc = createFinanceBloc(repo)..add(const FinanceStarted());
    final themeBloc = ThemeBloc(initialMode: ThemeMode.dark);
    final secBloc = SecurityBloc(
      getAppLockEnabled: GetAppLockEnabledUseCase(secRepo),
      setAppLockEnabled: SetAppLockEnabledUseCase(secRepo),
      getPrivacyModeEnabled: GetPrivacyModeEnabledUseCase(secRepo),
      setPrivacyModeEnabled: SetPrivacyModeEnabledUseCase(secRepo),
      canAuthenticate: CanAuthenticateUseCase(secRepo),
      authenticateUser: AuthenticateUserUseCase(secRepo),
    );
    addTearDown(() {
      bloc.close();
      themeBloc.close();
      secBloc.close();
      repo.dispose();
    });

    await tester.pumpWidget(
      _buildHarness(
        bloc,
        ThemeMode.dark,
        themeBloc: themeBloc,
        securityBloc: secBloc,
      ),
    );
    await tester.pumpAndSettle();

    // Open Settings tab
    await tester.tap(find.text('تنظیمات').last, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.text('ظاهر و نمایش'), findsOneWidget);
    expect(find.text('امنیت و حریم خصوصی'), findsOneWidget);
    expect(find.text('قفل امنیتی برنامه'), findsOneWidget);
    expect(find.text('حالت حریم خصوصی'), findsOneWidget);

    // Switch theme to Light via 3-way segmented control
    await tester.tap(find.text('روشن'));
    await tester.pumpAndSettle();
    expect(themeBloc.state.mode, ThemeMode.light);

    // Toggle global Privacy Mode
    await tester.tap(find.text('حالت حریم خصوصی'));
    await tester.pumpAndSettle();
    expect(secBloc.state.privacyModeEnabled, isTrue);
    expect(secRepo.privacyEnabled, isTrue);

    // Verify About sheet opens cleanly within screen bounds
    await tester.scrollUntilVisible(
      find.text('درباره ما و مجوز منبع‌باز'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('درباره ما و مجوز منبع‌باز'));
    await tester.pumpAndSettle();
    expect(find.text('سیاهه (Siaheh)'), findsOneWidget);
    expect(find.text('کپی لینک گیت‌هاب'), findsOneWidget);
    expect(tester.getSize(find.byType(GlassSheet)).height, lessThan(780 * 0.80));
    Navigator.of(tester.element(find.text('سیاهه (Siaheh)'))).pop();
    await tester.pumpAndSettle();

    // Return to HomeTab and verify amounts are masked
    await tester.tap(find.text('خانه').last, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('••••••••'), findsOneWidget);
  });

  testWidgets('Manual transaction sheet adds cash expense from TransactionsTab cleanly', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = _TestSmsRepository();
    final bloc = createFinanceBloc(repo)..add(const FinanceStarted());
    addTearDown(() {
      bloc.close();
      repo.dispose();
    });

    await tester.pumpWidget(_buildHarness(bloc, ThemeMode.dark));
    await tester.pumpAndSettle();

    // Switch to Transactions tab and tap '+' manual entry button
    await tester.tap(find.text('تراکنش‌ها').last, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.add_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    expect(find.text('ثبت تراکنش دستی'), findsOneWidget);
    expect(tester.getSize(find.byType(GlassSheet)).height, lessThan(780 * 0.85));

    // Check inline Jalali date picker switches cleanly inside the same sheet
    await tester.ensureVisible(find.text('انتخاب تاریخ'));
    await tester.tap(find.text('انتخاب تاریخ'));
    await tester.pumpAndSettle();
    expect(find.text('انتخاب تاریخ شمسی'), findsOneWidget);
    await tester.tap(find.text('تأیید تاریخ'));
    await tester.pumpAndSettle();
    expect(find.text('ثبت تراکنش دستی'), findsOneWidget);

    // Switch back to امروز and enter Persian digits amount + title
    await tester.ensureVisible(find.text('امروز').last);
    await tester.tap(find.text('امروز').last);
    await tester.pumpAndSettle();

    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), '۸۵٬۰۰۰');
    await tester.enterText(fields.at(1), 'نانوایی');
    await tester.pumpAndSettle();

    await tester.tap(find.text('ثبت تراکنش'));
    await tester.pumpAndSettle();

    expect(find.text('ثبت تراکنش دستی'), findsNothing);
    expect(find.text('نانوایی'), findsOneWidget);

    // Verify HomeTab keeps only the original SMS AccountCard (no extra cash account card)
    await tester.tap(find.text('خانه').last, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(AccountCard), findsOneWidget);
  });

  testWidgets(
    'Phase 1: Safe-to-Spend strip in BalanceHeaderCard respects obligations and privacy mode',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final DateTime now = DateTime.now();
      final repo = _TestSmsRepository();
      final bloc = createFinanceBloc(repo)..add(const FinanceStarted());
      final secRepo = _FakeTestSecurityRepository();
      final securityBloc = SecurityBloc(
        getAppLockEnabled: GetAppLockEnabledUseCase(secRepo),
        setAppLockEnabled: SetAppLockEnabledUseCase(secRepo),
        getPrivacyModeEnabled: GetPrivacyModeEnabledUseCase(secRepo),
        setPrivacyModeEnabled: SetPrivacyModeEnabledUseCase(secRepo),
        canAuthenticate: CanAuthenticateUseCase(secRepo),
        authenticateUser: AuthenticateUserUseCase(secRepo),
      );
      final obligationBloc = ObligationBloc(
        initialObligations: [
          FinancialObligation(
            id: 'ui-ob-1',
            title: 'قسط آزمایشی',
            kind: ObligationKind.installment,
            amountRial: 30000000,
            dueDate: now,
            createdAt: now,
          ),
        ],
      );
      addTearDown(() async {
        await bloc.close();
        await securityBloc.close();
        await obligationBloc.close();
        repo.dispose();
      });

      await tester.pumpWidget(
        _buildHarness(
          bloc,
          ThemeMode.dark,
          securityBloc: securityBloc,
          obligationBloc: obligationBloc,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('پول آزاد قابل خرج'), findsOneWidget);
      expect(find.textContaining('سقف روزانه'), findsOneWidget);

      // Toggle Privacy Mode ON -> Safe-to-Spend & header amounts mask cleanly.
      securityBloc.add(const SecurityPrivacyModeToggled());
      await tester.pumpAndSettle();
      expect(find.text('•••• تومان'), findsWidgets);
    },
  );

  testWidgets(
    'Phase 1: UpcomingObligationsCard opens ObligationsScreen and AddObligationSheet creates installment',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = _TestSmsRepository();
      final bloc = createFinanceBloc(repo)..add(const FinanceStarted());
      final obligationBloc = ObligationBloc();
      addTearDown(() async {
        await bloc.close();
        await obligationBloc.close();
        repo.dispose();
      });

      await tester.pumpWidget(
        _buildHarness(bloc, ThemeMode.dark, obligationBloc: obligationBloc),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byType(UpcomingObligationsCard),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      // Empty state CTA on UpcomingObligationsCard opens AddObligationSheet.
      await tester.tap(find.widgetWithText(SiahehGlassPillButton, 'ثبت'));
      await tester.pumpAndSettle();
      expect(find.text('ثبت قسط یا سررسید چک'), findsOneWidget);

      final fields = find.byType(EditableText);
      await tester.enterText(fields.at(0), 'قسط لپ‌تاپ');
      await tester.enterText(fields.at(1), '۲٬۵۰۰٬۰۰۰');
      await tester.pumpAndSettle();

      await tester.tap(find.text('ذخیره تعهد'));
      await tester.pumpAndSettle();

      expect(find.text('ثبت قسط یا سررسید چک'), findsNothing);
      expect(obligationBloc.state.obligations, hasLength(1));
      expect(find.text('قسط لپ‌تاپ'), findsOneWidget);

      // Tap 'همه' to open ObligationsScreen and verify item renders without overflow.
      await tester.tap(find.widgetWithText(SiahehGlassPillButton, 'همه'));
      await tester.pumpAndSettle();
      expect(find.byType(ObligationsScreen), findsOneWidget);
      expect(find.text('اقساط و چک‌ها'), findsOneWidget);
      expect(find.text('قسط لپ‌تاپ'), findsOneWidget);
    },
  );

  testWidgets(
    'Phase 2: MonthlyComparisonPreviewCard opens MonthlyComparisonScreen with 6/12-month toggle & category deltas',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final Jalali cur = Jalali.now();
      final JalaliDateFilter prev = JalaliDateFilter.month(
        year: cur.year,
        month: cur.month,
      ).previousMonth();

      final repo = _TestSmsRepository();
      await repo.updateTransaction(
        BankTransaction(
          id: 'prev-food',
          bankKey: 'melli',
          accountNumber: '1234',
          senderNumber: 'BANK',
          amountRial: 15000000,
          type: TransactionType.expense,
          occurredAt: Jalali(prev.year!, prev.month!, 5).toDateTime(),
          rawBody: 'خرید ماه قبل',
          categoryId: CategoryIds.food,
        ),
      );
      final bloc = createFinanceBloc(repo)..add(const FinanceStarted());
      final proBloc = ProBloc(
        initialEntitlement: const ProEntitlement(
          isPro: true,
          plan: ProPlan.lifetime,
        ),
      );
      addTearDown(() async {
        await bloc.close();
        await proBloc.close();
        repo.dispose();
      });

      await tester.pumpWidget(_buildHarness(bloc, ThemeMode.dark, proBloc: proBloc));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byType(MonthlyComparisonPreviewCard),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(MonthlyComparisonPreviewCard),
          matching: find.byType(SiahehGlassPillButton),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MonthlyComparisonScreen), findsOneWidget);
      expect(find.text('۶ ماهه'), findsOneWidget);
      expect(find.text('۱۲ ماهه'), findsOneWidget);

      await tester.tap(find.text('۱۲ ماهه'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('تغییرات بر اساس دسته'),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('تغییرات بر اساس دسته'), findsOneWidget);
    },
  );

  testWidgets(
    'Phase 4: SettingsTab shows Pro rows (Obligations, Comparison, Home Widget) alongside SMS settings',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = _TestSmsRepository();
      final bloc = createFinanceBloc(repo)..add(const FinanceStarted());
      final proBloc = ProBloc(
        initialEntitlement: const ProEntitlement(
          isPro: true,
          plan: ProPlan.lifetime,
        ),
      );
      addTearDown(() async {
        await bloc.close();
        await proBloc.close();
        repo.dispose();
      });

      await tester.pumpWidget(_buildHarness(bloc, ThemeMode.dark, proBloc: proBloc));
      await tester.pumpAndSettle();

      await tester.tap(find.text('تنظیمات').last, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.text('اقساط و چک‌ها'), findsOneWidget);
      expect(find.text('مقایسه و روند ماهانه'), findsOneWidget);
      expect(find.text('ویجت صفحه اصلی'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('منابع پیامک بانکی'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('منابع پیامک بانکی'), findsOneWidget);
      expect(find.text('پیامک‌های بانکی'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('راهنمای آشنایی با سیاهه'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('راهنمای آشنایی با سیاهه'), findsOneWidget);
    },
  );

  testWidgets(
    'Pro Freemium gating: free user sees ProPaywallSheet on Phase 2 comparison & Phase 4 widget',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = _TestSmsRepository();
      final bloc = createFinanceBloc(repo)..add(const FinanceStarted());
      final freeProBloc = ProBloc(initialEntitlement: ProEntitlement.free);
      addTearDown(() async {
        await bloc.close();
        await freeProBloc.close();
        repo.dispose();
      });

      await tester.pumpWidget(
        _buildHarness(bloc, ThemeMode.dark, proBloc: freeProBloc),
      );
      await tester.pumpAndSettle();

      // Phase 2 comparison preview opens ProPaywallSheet when user is free.
      final Finder comparisonPill = find.descendant(
        of: find.byType(MonthlyComparisonPreviewCard),
        matching: find.byType(SiahehGlassPillButton),
      );
      await tester.scrollUntilVisible(
        comparisonPill,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -140));
      await tester.pumpAndSettle();

      await tester.tap(comparisonPill);
      await tester.pumpAndSettle();
      expect(find.text('سیاهه پرو'), findsOneWidget);
      expect(find.text('فعال‌سازی سیاهه پرو'), findsOneWidget);

      await tester.tap(find.byTooltip('بستن'));
      await tester.pumpAndSettle();

      // Switch to SettingsTab -> tapping ویجت صفحه اصلی opens ProPaywallSheet when free.
      await tester.tap(find.text('تنظیمات').last, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('سیاهه پرو'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('ویجت صفحه اصلی'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -120));
      await tester.pumpAndSettle();

      await tester.tap(find.text('ویجت صفحه اصلی'));
      await tester.pumpAndSettle();
      expect(find.text('فعال‌سازی سیاهه پرو'), findsOneWidget);
    },
  );
}
