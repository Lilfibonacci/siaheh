import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_screenshot/golden_screenshot.dart';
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
import 'package:siaheh/domain/entities/iranian_bank_registry.dart';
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
import 'package:siaheh/presentation/bloc/finance/finance_event.dart';
import 'package:siaheh/presentation/bloc/home_widget/home_widget_bloc.dart';
import 'package:siaheh/presentation/bloc/obligation/obligation_bloc.dart';
import 'package:siaheh/presentation/bloc/onboarding/onboarding_bloc.dart';
import 'package:siaheh/presentation/bloc/pro/pro_bloc.dart';
import 'package:siaheh/presentation/bloc/security/security_bloc.dart';
import 'package:siaheh/presentation/bloc/theme/theme_bloc.dart';
import 'package:siaheh/presentation/screens/dashboard_screen.dart';
import 'package:siaheh/presentation/widgets/budget_bar_chart_card.dart';

import 'helpers/finance_bloc_test_helper.dart';

DateTime _inCurrentJalaliMonth(DateTime now, int daysAgo, int hourOffset) {
  final Jalali today = Jalali.fromDateTime(now);
  if (today.day > daysAgo && daysAgo > 0) {
    final DateTime d = now.subtract(Duration(days: daysAgo));
    return DateTime(d.year, d.month, d.day, 10 + (hourOffset % 10), 15);
  }
  return DateTime(now.year, now.month, now.day, 8, 30).add(
    Duration(minutes: hourOffset * 25),
  );
}

class _ScreenshotSmsRepository implements SmsRepository {
  _ScreenshotSmsRepository() : now = DateTime.now() {
    _senders = const [
      SmsSender(number: '+9830007100', bankKey: 'blubank', autoDetected: true),
      SmsSender(number: '+9820001414', bankKey: 'melli', autoDetected: true),
      SmsSender(number: '+9820008800', bankKey: 'saman', autoDetected: true),
    ];

    final DateTime d1 = _inCurrentJalaliMonth(now, 1, 1);
    final DateTime d2 = _inCurrentJalaliMonth(now, 2, 2);
    final DateTime d3 = _inCurrentJalaliMonth(now, 2, 5);
    final DateTime d4 = _inCurrentJalaliMonth(now, 3, 2);
    final DateTime d5 = _inCurrentJalaliMonth(now, 4, 3);
    final DateTime d6 = _inCurrentJalaliMonth(now, 5, 1);
    final DateTime d7 = _inCurrentJalaliMonth(now, 6, 4);
    final DateTime d8 = _inCurrentJalaliMonth(now, 7, 2);
    final DateTime d9 = _inCurrentJalaliMonth(now, 8, 1);

    _messages = [
      BankSmsMessage(
        id: 'm1',
        senderAddress: '+9830007100',
        bankKey: 'blubank',
        body:
            'خرید ۳,۸۵۰,۰۰۰ تومان از هایپراستار\nمانده حساب ۱۲۳۴: ۴۲,۸۵۰,۰۰۰ تومان',
        receivedAt: d1,
        kind: BankSmsKind.transaction,
        transactionId: 't1',
      ),
      BankSmsMessage(
        id: 'm2',
        senderAddress: '+9820008800',
        bankKey: 'saman',
        body:
            'برداشت مبلغ ۱۹,۵۰۰,۰۰۰ ریال رستوران شاندیز\nموجودی: ۱۵۲,۰۰۰,۰۰۰ ریال',
        receivedAt: d2,
        kind: BankSmsKind.transaction,
        transactionId: 't2',
      ),
      BankSmsMessage(
        id: 'm3',
        senderAddress: '+9830007100',
        bankKey: 'blubank',
        body:
            'برداشت ۱۴,۱۰۰,۰۰۰ ریال • اسنپ\nکارت ۶۲۱۹****۸۶۱۹\nمانده: ۴۶۷,۰۰۰,۰۰۰ ریال',
        receivedAt: d4,
        kind: BankSmsKind.transaction,
        transactionId: 't4',
      ),
      BankSmsMessage(
        id: 'm4',
        senderAddress: '+9820001414',
        bankKey: 'melli',
        body:
            'رمز پویا: ۴۸۹۲۱۷\nمبلغ: ۴۲,۰۰۰,۰۰۰ ریال • پذیرنده: دیجی‌کالا\nمدت اعتبار ۲ دقیقه',
        receivedAt: d6.subtract(const Duration(minutes: 1)),
        kind: BankSmsKind.otp,
      ),
      BankSmsMessage(
        id: 'm5',
        senderAddress: '+9820001414',
        bankKey: 'melli',
        body:
            'واریز حقوق ماهانه مبلغ ۳۸۰,۰۰۰,۰۰۰ ریال به حساب ۰۱۰۹-۴۴۱۲\nموجودی: ۲۸۴,۰۰۰,۰۰۰ ریال',
        receivedAt: d9,
        kind: BankSmsKind.transaction,
        transactionId: 't9',
      ),
    ];

    _txs = [
      // خوراک: 64,500,000 ریال -> 107% of 60M (قرمز عبور از سقف)
      BankTransaction(
        id: 't1',
        smsId: 'm1',
        bankKey: 'blubank',
        senderNumber: '+9830007100',
        accountNumber: '6219-8619',
        type: TransactionType.expense,
        amountRial: 38500000,
        balanceRial: 428500000,
        occurredAt: d1,
        rawBody: 'خرید هایپراستار مبلغ ۳۸,۵۰۰,۰۰۰ ریال',
        title: 'هایپراستار',
        merchantName: 'هایپراستار',
        categoryId: CategoryIds.food,
      ),
      BankTransaction(
        id: 't2',
        smsId: 'm2',
        bankKey: 'saman',
        senderNumber: '+9820008800',
        accountNumber: '8820-3104',
        type: TransactionType.expense,
        amountRial: 19500000,
        balanceRial: 152000000,
        occurredAt: d2,
        rawBody: 'رستوران شاندیز مبلغ ۱۹,۵۰۰,۰۰۰ ریال',
        title: 'رستوران شاندیز',
        merchantName: 'رستوران شاندیز',
        categoryId: CategoryIds.food,
      ),
      BankTransaction(
        id: 't3',
        smsId: 'manual_cash_1',
        bankKey: IranianBankRegistry.cashKey,
        senderNumber: BankTransaction.manualSenderId,
        accountNumber: '',
        type: TransactionType.expense,
        amountRial: 6500000,
        balanceRial: null,
        occurredAt: d3,
        rawBody: 'ثبت دستی نقدی',
        title: 'کافه لمیز',
        merchantName: 'کافه لمیز',
        categoryId: CategoryIds.food,
      ),
      // حمل‌ونقل: 26,100,000 ریال -> 87% of 30M (نارنجی هشدار 80%)
      BankTransaction(
        id: 't4',
        smsId: 'm3',
        bankKey: 'blubank',
        senderNumber: '+9830007100',
        accountNumber: '6219-8619',
        type: TransactionType.expense,
        amountRial: 14100000,
        balanceRial: null,
        occurredAt: d4,
        rawBody: 'اسنپ مبلغ ۱۴,۱۰۰,۰۰۰ ریال',
        title: 'اسنپ',
        merchantName: 'اسنپ',
        categoryId: CategoryIds.transport,
      ),
      BankTransaction(
        id: 't5',
        smsId: 'm_fuel',
        bankKey: 'melli',
        senderNumber: '+9820001414',
        accountNumber: '0109-4412',
        type: TransactionType.expense,
        amountRial: 12000000,
        balanceRial: null,
        occurredAt: d5,
        rawBody: 'جایگاه سوخت مبلغ ۱۲,۰۰۰,۰۰۰ ریال',
        title: 'جایگاه سوخت',
        merchantName: 'جایگاه سوخت',
        categoryId: CategoryIds.transport,
      ),
      // خرید: 42,000,000 ریال -> 52% of 80M (سبز عادی)
      BankTransaction(
        id: 't6',
        smsId: 'm_digi',
        bankKey: 'blubank',
        senderNumber: '+9830007100',
        accountNumber: '6219-8619',
        type: TransactionType.expense,
        amountRial: 42000000,
        balanceRial: null,
        occurredAt: d6,
        rawBody: 'خرید دیجی‌کالا مبلغ ۴۲,۰۰۰,۰۰۰ ریال',
        title: 'دیجی‌کالا',
        merchantName: 'دیجی‌کالا',
        categoryId: CategoryIds.shopping,
      ),
      // قبض و خدمات: 16,500,000 ریال
      BankTransaction(
        id: 't7',
        smsId: 'm_net',
        bankKey: 'saman',
        senderNumber: '+9820008800',
        accountNumber: '8820-3104',
        type: TransactionType.expense,
        amountRial: 8500000,
        balanceRial: null,
        occurredAt: d7,
        rawBody: 'اینترنت همراه اول مبلغ ۸,۵۰۰,۰۰۰ ریال',
        title: 'اینترنت همراه اول',
        merchantName: 'همراه اول',
        categoryId: CategoryIds.bills,
      ),
      BankTransaction(
        id: 't8',
        smsId: 'm_elec',
        bankKey: 'melli',
        senderNumber: '+9820001414',
        accountNumber: '0109-4412',
        type: TransactionType.expense,
        amountRial: 8000000,
        balanceRial: null,
        occurredAt: d8,
        rawBody: 'پرداخت قبض برق مبلغ ۸,۰۰۰,۰۰۰ ریال',
        title: 'قبض برق',
        merchantName: 'قبض برق',
        categoryId: CategoryIds.bills,
      ),
      // درآمد
      BankTransaction(
        id: 't9',
        smsId: 'm5',
        bankKey: 'melli',
        senderNumber: '+9820001414',
        accountNumber: '0109-4412',
        type: TransactionType.income,
        amountRial: 380000000,
        balanceRial: 284000000,
        occurredAt: d9,
        rawBody: 'واریز حقوق ماهانه مبلغ ۳۸۰,۰۰۰,۰۰۰ ریال',
        title: 'واریز حقوق ماهانه',
        categoryId: CategoryIds.salary,
      ),
    ];
  }

  final DateTime now;
  late final List<SmsSender> _senders;
  late final List<BankSmsMessage> _messages;
  late final List<BankTransaction> _txs;
  final StreamController<BankSmsMessage> _incoming =
      StreamController<BankSmsMessage>.broadcast();

  @override
  Future<bool> hasSmsPermission() async => true;

  @override
  Future<bool> requestSmsPermission() async => true;

  @override
  Stream<BankSmsMessage> get incomingMessages => _incoming.stream;

  @override
  Future<Either<Failure, List<BankSmsMessage>>> getBankMessages() async =>
      Right(List.of(_messages));

  @override
  Future<Either<Failure, List<SmsSender>>> getSenders() async =>
      Right(List.of(_senders));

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
  }) async => const Right(unit);

  @override
  Future<Either<Failure, Unit>> deleteTransaction(String id) async =>
      const Right(unit);

  @override
  Future<Either<Failure, SyncResult>> syncInbox({
    bool fullRescan = false,
  }) async => const Right(SyncResult(newMessages: 0, newTransactions: 0));

  void dispose() => _incoming.close();
}

class _ScreenshotSecurityRepository implements SecurityRepository {
  bool _appLockEnabled = false;
  bool _privacyEnabled = false;

  @override
  bool isAppLockEnabled() => _appLockEnabled;

  @override
  Future<void> setAppLockEnabled(bool value) async {
    _appLockEnabled = value;
  }

  @override
  bool isPrivacyModeEnabled() => _privacyEnabled;

  @override
  Future<void> setPrivacyModeEnabled(bool value) async {
    _privacyEnabled = value;
  }

  @override
  Future<bool> canAuthenticate() async => true;

  @override
  Future<bool> authenticate({required String localizedReason}) async => true;
}

Future<void> _settleAssetsAndFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.loadAssets(alsoLoadTheseFonts: const {'Morabba', 'MaterialIcons'});
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 120)),
  );
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  ScreenshotDevice.screenshotsFolder = '../docs/';

  final ScreenshotDevice phoneDevice = ScreenshotDevice(
    platform: GoldenScreenshotDevices.androidPhone.device.platform,
    resolution: GoldenScreenshotDevices.androidPhone.device.resolution,
    pixelRatio: GoldenScreenshotDevices.androidPhone.device.pixelRatio,
    goldenSubFolder: 'screenshots/',
    frameBuilder: GoldenScreenshotDevices.androidPhone.device.frameBuilder,
  );

  group(
    'README Golden Screenshots',
    skip: !autoUpdateGoldenFiles,
    () {
      testGoldens('capture framed README screenshots', (tester) async {
        final smsRepo = _ScreenshotSmsRepository();
        final secRepo = _ScreenshotSecurityRepository();
        final financeBloc = createFinanceBloc(smsRepo)
          ..add(const FinanceStarted());
        final themeBloc = ThemeBloc(initialMode: ThemeMode.dark);
        final securityBloc = SecurityBloc(
          getAppLockEnabled: GetAppLockEnabledUseCase(secRepo),
          setAppLockEnabled: SetAppLockEnabledUseCase(secRepo),
          getPrivacyModeEnabled: GetPrivacyModeEnabledUseCase(secRepo),
          setPrivacyModeEnabled: SetPrivacyModeEnabledUseCase(secRepo),
          canAuthenticate: CanAuthenticateUseCase(secRepo),
          authenticateUser: AuthenticateUserUseCase(secRepo),
        );
        final DateTime now = DateTime.now();
        final budgetBloc = BudgetBloc(
          initialBudgets: [
            CategoryBudget(
              categoryId: CategoryBudget.overallCategoryKey,
              limitRial: 250000000,
              updatedAt: now,
            ),
            CategoryBudget(
              categoryId: CategoryIds.food,
              limitRial: 60000000,
              updatedAt: now.subtract(const Duration(minutes: 1)),
            ),
            CategoryBudget(
              categoryId: CategoryIds.transport,
              limitRial: 30000000,
              updatedAt: now.subtract(const Duration(minutes: 2)),
            ),
            CategoryBudget(
              categoryId: CategoryIds.shopping,
              limitRial: 80000000,
              updatedAt: now.subtract(const Duration(minutes: 3)),
            ),
          ],
        );
        final obligationBloc = ObligationBloc(
          initialObligations: [
            FinancialObligation(
              id: 'ob-1',
              groupId: 'grp-1',
              title: 'قسط مسکن',
              kind: ObligationKind.installment,
              amountRial: 45000000,
              dueDate: now.add(const Duration(days: 2)),
              reminderDaysBefore: 2,
              installmentNumber: 4,
              totalInstallments: 12,
              createdAt: now.subtract(const Duration(days: 90)),
            ),
            FinancialObligation(
              id: 'ob-2',
              groupId: 'grp-2',
              title: 'چک بیمه خودرو',
              kind: ObligationKind.cheque,
              amountRial: 28000000,
              dueDate: now.add(const Duration(days: 6)),
              reminderDaysBefore: 3,
              chequeNumber: '۴۸۲۱۹۰',
              payee: 'بیمه ایران',
              createdAt: now.subtract(const Duration(days: 10)),
            ),
          ],
        );
        final homeWidgetBloc = HomeWidgetBloc();
        final onboardingBloc = OnboardingBloc(initialCompleted: true);
        final proBloc = ProBloc(
          initialEntitlement: const ProEntitlement(
            isPro: true,
            plan: ProPlan.lifetime,
          ),
        );

        addTearDown(() async {
          await financeBloc.close();
          await themeBloc.close();
          await securityBloc.close();
          await budgetBloc.close();
          await obligationBloc.close();
          await homeWidgetBloc.close();
          await onboardingBloc.close();
          await proBloc.close();
          smsRepo.dispose();
        });

        await tester.pumpWidget(
          LiquidGlassWidgets.wrap(
            adaptiveQuality: false,
            brightnessResolver: Theme.maybeBrightnessOf,
            theme: SiahehGlass.themeData,
            child: MultiBlocProvider(
              providers: [
                BlocProvider.value(value: financeBloc),
                BlocProvider.value(value: themeBloc),
                BlocProvider.value(value: securityBloc),
                BlocProvider.value(value: budgetBloc),
                BlocProvider.value(value: obligationBloc),
                BlocProvider.value(value: homeWidgetBloc),
                BlocProvider.value(value: onboardingBloc),
                BlocProvider.value(value: proBloc),
              ],
              child: BlocBuilder<ThemeBloc, ThemeState>(
                builder: (context, themeState) {
                  final bool isLight = themeState.mode == ThemeMode.light;
                  return ScreenshotApp(
                    device: phoneDevice,
                    title: 'siaheh',
                    frameColors: isLight
                        ? ScreenshotFrameColors.dark
                        : ScreenshotFrameColors.light,
                    home: MaterialApp(
                      title: 'siaheh',
                      debugShowCheckedModeBanner: false,
                      theme: AppTheme.lightTheme,
                      darkTheme: AppTheme.darkTheme,
                      themeMode: themeState.mode,
                      themeAnimationDuration: Duration.zero,
                      builder: (context, child) => Directionality(
                        textDirection: TextDirection.rtl,
                        child: child!,
                      ),
                      home: const DashboardScreen(),
                    ),
                  );
                },
              ),
            ),
          ),
        );

        await _settleAssetsAndFrames(tester);

        // 1. Home Dark Mode
        await tester.expectScreenshot(phoneDevice, 'home_dark');

        // 2. Budget BarChart Dark Mode (scrolled neatly into view)
        await tester.scrollUntilVisible(
          find.byType(BudgetBarChartCard),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(find.byType(BudgetBarChartCard));
        await _settleAssetsAndFrames(tester);
        await tester.expectScreenshot(phoneDevice, 'budget_dark');

        // Scroll Home back to top before capturing Light Mode
        await tester.drag(find.byType(ListView).first, const Offset(0, 900));
        await tester.pump(const Duration(milliseconds: 250));
        await tester.drag(find.byType(ListView).first, const Offset(0, 900));
        await tester.pump(const Duration(milliseconds: 250));

        // 3. Home Light Mode
        themeBloc.add(const ThemeSelected(ThemeMode.light));
        await _settleAssetsAndFrames(tester);
        await tester.expectScreenshot(phoneDevice, 'home_light');

        // Switch back to Dark Mode for remaining screens
        themeBloc.add(const ThemeSelected(ThemeMode.dark));
        await _settleAssetsAndFrames(tester);

        // 4. Transactions Tab Dark Mode
        await tester.tap(find.text('تراکنش‌ها').last, warnIfMissed: false);
        await _settleAssetsAndFrames(tester);
        await tester.expectScreenshot(phoneDevice, 'transactions_dark');

        // 5. Settings Tab Dark Mode
        await tester.tap(find.text('تنظیمات').last, warnIfMissed: false);
        await _settleAssetsAndFrames(tester);
        await tester.expectScreenshot(phoneDevice, 'settings_dark');

        // 6. Bank Messages Sub-Page Dark Mode
        await tester.drag(find.byType(ListView).last, const Offset(0, -320));
        await _settleAssetsAndFrames(tester);
        await tester.tap(find.text('پیامک‌های بانکی'));
        await _settleAssetsAndFrames(tester);
        await tester.expectScreenshot(phoneDevice, 'messages_dark');
      });
    },
  );
}
