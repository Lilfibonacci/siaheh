import 'package:get_it/get_it.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:siaheh/data/datasources/biometric_data_source.dart';
import 'package:siaheh/data/datasources/biometric_data_source_impl.dart';
import 'package:siaheh/data/datasources/budget_local_data_source.dart';
import 'package:siaheh/data/datasources/budget_local_data_source_impl.dart';
import 'package:siaheh/data/datasources/home_widget_data_source.dart';
import 'package:siaheh/data/datasources/home_widget_data_source_impl.dart';
import 'package:siaheh/data/datasources/obligation_local_data_source.dart';
import 'package:siaheh/data/datasources/obligation_local_data_source_impl.dart';
import 'package:siaheh/data/datasources/onboarding_local_data_source.dart';
import 'package:siaheh/data/datasources/onboarding_local_data_source_impl.dart';
import 'package:siaheh/data/datasources/pro_billing_data_source.dart';
import 'package:siaheh/data/datasources/pro_billing_data_source_impl.dart';
import 'package:siaheh/data/datasources/pro_local_data_source.dart';
import 'package:siaheh/data/datasources/pro_local_data_source_impl.dart';
import 'package:siaheh/data/datasources/reminder_data_source.dart';
import 'package:siaheh/data/datasources/reminder_data_source_impl.dart';
import 'package:siaheh/data/datasources/security_local_data_source.dart';
import 'package:siaheh/data/datasources/security_local_data_source_impl.dart';
import 'package:siaheh/data/datasources/sms_inbox_data_source.dart';
import 'package:siaheh/data/datasources/sms_inbox_data_source_impl.dart';
import 'package:siaheh/data/datasources/sms_local_data_source.dart';
import 'package:siaheh/data/datasources/sms_local_data_source_impl.dart';
import 'package:siaheh/data/datasources/theme_local_data_source.dart';
import 'package:siaheh/data/datasources/theme_local_data_source_impl.dart';
import 'package:siaheh/data/parsers/bank_detector.dart';
import 'package:siaheh/data/parsers/expense_categorizer.dart';
import 'package:siaheh/data/parsers/generic_sms_parser.dart';
import 'package:siaheh/data/parsers/internal_transfer_detector.dart';
import 'package:siaheh/data/parsers/sms_parser_pipeline.dart';
import 'package:siaheh/data/repositories/budget_repository_impl.dart';
import 'package:siaheh/data/repositories/home_widget_repository_impl.dart';
import 'package:siaheh/data/repositories/obligation_repository_impl.dart';
import 'package:siaheh/data/repositories/onboarding_repository_impl.dart';
import 'package:siaheh/data/repositories/pro_repository_impl.dart';
import 'package:siaheh/data/repositories/security_repository_impl.dart';
import 'package:siaheh/data/repositories/sms_repository_impl.dart';
import 'package:siaheh/data/repositories/theme_repository_impl.dart';
import 'package:siaheh/domain/repositories/budget_repository.dart';
import 'package:siaheh/domain/repositories/home_widget_repository.dart';
import 'package:siaheh/domain/repositories/obligation_repository.dart';
import 'package:siaheh/domain/repositories/onboarding_repository.dart';
import 'package:siaheh/domain/repositories/pro_repository.dart';
import 'package:siaheh/domain/repositories/security_repository.dart';
import 'package:siaheh/domain/repositories/sms_repository.dart';
import 'package:siaheh/domain/repositories/theme_repository.dart';
import 'package:siaheh/domain/usecases/budget/delete_budget_usecase.dart';
import 'package:siaheh/domain/usecases/budget/get_budgets_usecase.dart';
import 'package:siaheh/domain/usecases/budget/save_budget_usecase.dart';
import 'package:siaheh/domain/usecases/finance/add_transaction_usecase.dart';
import 'package:siaheh/domain/usecases/finance/delete_custom_category_usecase.dart';
import 'package:siaheh/domain/usecases/finance/delete_sender_usecase.dart';
import 'package:siaheh/domain/usecases/finance/delete_transaction_usecase.dart';
import 'package:siaheh/domain/usecases/finance/get_bank_messages_usecase.dart';
import 'package:siaheh/domain/usecases/finance/get_category_rules_usecase.dart';
import 'package:siaheh/domain/usecases/finance/get_custom_categories_usecase.dart';
import 'package:siaheh/domain/usecases/finance/get_senders_usecase.dart';
import 'package:siaheh/domain/usecases/finance/get_transactions_usecase.dart';
import 'package:siaheh/domain/usecases/finance/has_sms_permission_usecase.dart';
import 'package:siaheh/domain/usecases/finance/request_sms_permission_usecase.dart';
import 'package:siaheh/domain/usecases/finance/save_custom_category_usecase.dart';
import 'package:siaheh/domain/usecases/finance/save_sender_usecase.dart';
import 'package:siaheh/domain/usecases/finance/sync_inbox_usecase.dart';
import 'package:siaheh/domain/usecases/finance/update_transaction_usecase.dart';
import 'package:siaheh/domain/usecases/finance/watch_incoming_messages_usecase.dart';
import 'package:siaheh/domain/usecases/obligation/delete_obligation_group_usecase.dart';
import 'package:siaheh/domain/usecases/obligation/delete_obligation_usecase.dart';
import 'package:siaheh/domain/usecases/obligation/get_obligations_usecase.dart';
import 'package:siaheh/domain/usecases/obligation/save_obligations_usecase.dart';
import 'package:siaheh/domain/usecases/obligation/sync_obligation_reminders_usecase.dart';
import 'package:siaheh/domain/usecases/onboarding/get_onboarding_completed_usecase.dart';
import 'package:siaheh/domain/usecases/onboarding/set_onboarding_completed_usecase.dart';
import 'package:siaheh/domain/usecases/pro/get_pro_entitlement_usecase.dart';
import 'package:siaheh/domain/usecases/pro/purchase_pro_usecase.dart';
import 'package:siaheh/domain/usecases/pro/restore_pro_purchases_usecase.dart';
import 'package:siaheh/domain/usecases/pro/set_debug_pro_override_usecase.dart';
import 'package:siaheh/domain/usecases/security/authenticate_user_usecase.dart';
import 'package:siaheh/domain/usecases/security/can_authenticate_usecase.dart';
import 'package:siaheh/domain/usecases/security/get_app_lock_enabled_usecase.dart';
import 'package:siaheh/domain/usecases/security/get_privacy_mode_enabled_usecase.dart';
import 'package:siaheh/domain/usecases/security/set_app_lock_enabled_usecase.dart';
import 'package:siaheh/domain/usecases/security/set_privacy_mode_enabled_usecase.dart';
import 'package:siaheh/domain/usecases/theme/get_theme_preference_usecase.dart';
import 'package:siaheh/domain/usecases/theme/set_theme_preference_usecase.dart';
import 'package:siaheh/domain/usecases/widget/consume_quick_expenses_usecase.dart';
import 'package:siaheh/domain/usecases/widget/request_pin_home_widget_usecase.dart';
import 'package:siaheh/domain/usecases/widget/sync_home_widget_usecase.dart';
import 'package:siaheh/presentation/bloc/budget/budget_bloc.dart';
import 'package:siaheh/presentation/bloc/finance/finance_bloc.dart';
import 'package:siaheh/presentation/bloc/home_widget/home_widget_bloc.dart';
import 'package:siaheh/presentation/bloc/obligation/obligation_bloc.dart';
import 'package:siaheh/presentation/bloc/onboarding/onboarding_bloc.dart';
import 'package:siaheh/presentation/bloc/pro/pro_bloc.dart';
import 'package:siaheh/presentation/bloc/security/security_bloc.dart';
import 'package:siaheh/presentation/bloc/theme/theme_bloc.dart';

final GetIt sl = GetIt.instance;

/// Composition root wiring data sources, parsers, repositories, use cases,
/// and presentation BLoCs.
Future<void> configureDependencies() async {
  await Hive.initFlutter();

  await _initDataSources();
  _initParsers();
  _initRepositories();
  _initUseCases();
  _initBlocs();
}

Future<void> _initDataSources() async {
  final syncMetaBox = await Hive.openBox<dynamic>(
    SmsLocalDataSourceImpl.syncMetaBox,
  );
  final smsLocalDataSource = await SmsLocalDataSourceImpl.open(
    syncMeta: syncMetaBox,
  );
  final themeLocalDataSource = ThemeLocalDataSourceImpl(syncMetaBox);
  final securityLocalDataSource = SecurityLocalDataSourceImpl(syncMetaBox);
  final onboardingLocalDataSource = OnboardingLocalDataSourceImpl(syncMetaBox);
  final proLocalDataSource = ProLocalDataSourceImpl(syncMetaBox);
  final budgetLocalDataSource = await BudgetLocalDataSourceImpl.open();
  final obligationLocalDataSource = await ObligationLocalDataSourceImpl.open();

  sl
    ..registerSingleton<SmsLocalDataSource>(smsLocalDataSource)
    ..registerSingleton<ThemeLocalDataSource>(themeLocalDataSource)
    ..registerSingleton<SecurityLocalDataSource>(securityLocalDataSource)
    ..registerSingleton<OnboardingLocalDataSource>(onboardingLocalDataSource)
    ..registerSingleton<ProLocalDataSource>(proLocalDataSource)
    ..registerSingleton<BudgetLocalDataSource>(budgetLocalDataSource)
    ..registerSingleton<ObligationLocalDataSource>(obligationLocalDataSource)
    ..registerLazySingleton<SmsInboxDataSource>(SmsInboxDataSourceImpl.new)
    ..registerLazySingleton<BiometricDataSource>(BiometricDataSourceImpl.new)
    ..registerLazySingleton<ReminderDataSource>(ReminderDataSourceImpl.new)
    ..registerLazySingleton<HomeWidgetDataSource>(HomeWidgetDataSourceImpl.new)
    ..registerLazySingleton<ProBillingDataSource>(ProBillingDataSourceImpl.new);
}

void _initParsers() {
  sl
    ..registerLazySingleton<BankDetector>(() => const BankDetector())
    ..registerLazySingleton<GenericSmsParser>(() => const GenericSmsParser())
    ..registerLazySingleton<SmsParserPipeline>(
      () => SmsParserPipeline(detector: sl(), genericParser: sl()),
    )
    ..registerLazySingleton<InternalTransferDetector>(
      () => const InternalTransferDetector(),
    )
    ..registerLazySingleton<ExpenseCategorizer>(
      () => const ExpenseCategorizer(),
    );
}

void _initRepositories() {
  sl
    ..registerLazySingleton<SmsRepository>(
      () => SmsRepositoryImpl(sl(), sl(), sl(), sl(), sl()),
    )
    ..registerLazySingleton<ThemeRepository>(
      () => ThemeRepositoryImpl(sl()),
    )
    ..registerLazySingleton<SecurityRepository>(
      () => SecurityRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton<BudgetRepository>(
      () => BudgetRepositoryImpl(sl()),
    )
    ..registerLazySingleton<ObligationRepository>(
      () => ObligationRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton<HomeWidgetRepository>(
      () => HomeWidgetRepositoryImpl(sl()),
    )
    ..registerLazySingleton<OnboardingRepository>(
      () => OnboardingRepositoryImpl(sl()),
    )
    ..registerLazySingleton<ProRepository>(
      () => ProRepositoryImpl(sl(), sl()),
    );
}

void _initUseCases() {
  sl
    ..registerLazySingleton(() => GetTransactionsUseCase(sl()))
    ..registerLazySingleton(() => GetBankMessagesUseCase(sl()))
    ..registerLazySingleton(() => GetSendersUseCase(sl()))
    ..registerLazySingleton(() => GetCustomCategoriesUseCase(sl()))
    ..registerLazySingleton(() => GetCategoryRulesUseCase(sl()))
    ..registerLazySingleton(() => SyncInboxUseCase(sl()))
    ..registerLazySingleton(() => SaveSenderUseCase(sl()))
    ..registerLazySingleton(() => DeleteSenderUseCase(sl()))
    ..registerLazySingleton(() => UpdateTransactionUseCase(sl()))
    ..registerLazySingleton(() => AddTransactionUseCase(sl()))
    ..registerLazySingleton(() => DeleteTransactionUseCase(sl()))
    ..registerLazySingleton(() => SaveCustomCategoryUseCase(sl()))
    ..registerLazySingleton(() => DeleteCustomCategoryUseCase(sl()))
    ..registerLazySingleton(() => WatchIncomingMessagesUseCase(sl()))
    ..registerLazySingleton(() => HasSmsPermissionUseCase(sl()))
    ..registerLazySingleton(() => RequestSmsPermissionUseCase(sl()))
    ..registerLazySingleton(() => GetThemePreferenceUseCase(sl()))
    ..registerLazySingleton(() => SetThemePreferenceUseCase(sl()))
    ..registerLazySingleton(() => GetAppLockEnabledUseCase(sl()))
    ..registerLazySingleton(() => SetAppLockEnabledUseCase(sl()))
    ..registerLazySingleton(() => GetPrivacyModeEnabledUseCase(sl()))
    ..registerLazySingleton(() => SetPrivacyModeEnabledUseCase(sl()))
    ..registerLazySingleton(() => CanAuthenticateUseCase(sl()))
    ..registerLazySingleton(() => AuthenticateUserUseCase(sl()))
    ..registerLazySingleton(() => GetBudgetsUseCase(sl()))
    ..registerLazySingleton(() => SaveBudgetUseCase(sl()))
    ..registerLazySingleton(() => DeleteBudgetUseCase(sl()))
    ..registerLazySingleton(() => GetObligationsUseCase(sl()))
    ..registerLazySingleton(() => SaveObligationsUseCase(sl()))
    ..registerLazySingleton(() => DeleteObligationUseCase(sl()))
    ..registerLazySingleton(() => DeleteObligationGroupUseCase(sl()))
    ..registerLazySingleton(() => SyncObligationRemindersUseCase(sl()))
    ..registerLazySingleton(() => SyncHomeWidgetUseCase(sl()))
    ..registerLazySingleton(() => ConsumeQuickExpensesUseCase(sl()))
    ..registerLazySingleton(() => RequestPinHomeWidgetUseCase(sl()))
    ..registerLazySingleton(() => GetOnboardingCompletedUseCase(sl()))
    ..registerLazySingleton(() => SetOnboardingCompletedUseCase(sl()))
    ..registerLazySingleton(() => GetProEntitlementUseCase(sl()))
    ..registerLazySingleton(() => PurchaseProUseCase(sl()))
    ..registerLazySingleton(() => RestoreProPurchasesUseCase(sl()))
    ..registerLazySingleton(() => SetDebugProOverrideUseCase(sl()));
}

void _initBlocs() {
  sl
    ..registerLazySingleton<FinanceBloc>(
      () => FinanceBloc(
        getTransactions: sl(),
        getBankMessages: sl(),
        getSenders: sl(),
        getCustomCategories: sl(),
        getCategoryRules: sl(),
        syncInbox: sl(),
        saveSender: sl(),
        deleteSender: sl(),
        updateTransaction: sl(),
        addTransaction: sl(),
        deleteTransaction: sl(),
        saveCustomCategory: sl(),
        deleteCustomCategory: sl(),
        watchIncomingMessages: sl(),
        hasSmsPermission: sl(),
        requestSmsPermission: sl(),
        consumeQuickExpenses: sl(),
      ),
    )
    ..registerLazySingleton<ThemeBloc>(
      () => ThemeBloc(
        getThemePreference: sl(),
        setThemePreference: sl(),
      ),
    )
    ..registerLazySingleton<SecurityBloc>(
      () => SecurityBloc(
        getAppLockEnabled: sl(),
        setAppLockEnabled: sl(),
        getPrivacyModeEnabled: sl(),
        setPrivacyModeEnabled: sl(),
        canAuthenticate: sl(),
        authenticateUser: sl(),
      ),
    )
    ..registerLazySingleton<BudgetBloc>(
      () => BudgetBloc(
        getBudgets: sl(),
        saveBudget: sl(),
        deleteBudget: sl(),
      ),
    )
    ..registerLazySingleton<ObligationBloc>(
      () => ObligationBloc(
        getObligations: sl(),
        saveObligations: sl(),
        deleteObligation: sl(),
        deleteObligationGroup: sl(),
        syncReminders: sl(),
      ),
    )
    ..registerLazySingleton<HomeWidgetBloc>(
      () => HomeWidgetBloc(
        syncHomeWidget: sl(),
        requestPinHomeWidget: sl(),
      ),
    )
    ..registerLazySingleton<OnboardingBloc>(
      () => OnboardingBloc(
        getOnboardingCompleted: sl(),
        setOnboardingCompleted: sl(),
      ),
    )
    ..registerLazySingleton<ProBloc>(
      () => ProBloc(
        getEntitlement: sl(),
        purchasePro: sl(),
        restorePurchases: sl(),
        setDebugOverride: sl(),
      ),
    );
}
