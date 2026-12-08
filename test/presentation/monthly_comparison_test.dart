import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:siaheh/core/error/failure.dart';
import 'package:siaheh/domain/entities/bank_sms_message.dart';
import 'package:siaheh/domain/entities/bank_transaction.dart';
import 'package:siaheh/domain/entities/category_ids.dart';
import 'package:siaheh/domain/entities/category_rule.dart';
import 'package:siaheh/domain/entities/custom_category.dart';
import 'package:siaheh/domain/entities/home_widget_snapshot.dart';
import 'package:siaheh/domain/entities/quick_expense_entry.dart';
import 'package:siaheh/domain/entities/sms_sender.dart';
import 'package:siaheh/domain/entities/sync_result.dart';
import 'package:siaheh/domain/repositories/home_widget_repository.dart';
import 'package:siaheh/domain/repositories/sms_repository.dart';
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
import 'package:siaheh/domain/usecases/widget/consume_quick_expenses_usecase.dart';
import 'package:siaheh/domain/usecases/widget/request_pin_home_widget_usecase.dart';
import 'package:siaheh/domain/usecases/widget/sync_home_widget_usecase.dart';
import 'package:siaheh/presentation/bloc/finance/finance_bloc.dart';
import 'package:siaheh/presentation/bloc/finance/finance_event.dart';
import 'package:siaheh/presentation/bloc/finance/finance_mapper.dart';
import 'package:siaheh/presentation/bloc/finance/finance_state.dart';
import 'package:siaheh/presentation/bloc/finance/finance_ui_models.dart';
import 'package:siaheh/presentation/bloc/home_widget/home_widget_bloc.dart';

class _FakeHomeWidgetRepository implements HomeWidgetRepository {
  final List<HomeWidgetSnapshot> synced = [];
  final List<QuickExpenseEntry> pending = [];
  bool pinResult = true;

  @override
  Future<void> syncSnapshot(HomeWidgetSnapshot snapshot) async {
    synced.add(snapshot);
  }

  @override
  Future<List<QuickExpenseEntry>> consumePendingQuickExpenses() async {
    final drained = List<QuickExpenseEntry>.of(pending);
    pending.clear();
    return drained;
  }

  @override
  Future<bool> requestPinWidget() async => pinResult;
}

class _FakeSmsRepository implements SmsRepository {
  final List<BankTransaction> store = [];
  final StreamController<BankSmsMessage> _incoming =
      StreamController<BankSmsMessage>.broadcast();

  void dispose() => _incoming.close();

  @override
  Future<Either<Failure, Unit>> deleteCustomCategory(String name) async =>
      const Right(unit);

  @override
  Future<Either<Failure, Unit>> deleteSender(String number) async =>
      const Right(unit);

  @override
  Future<Either<Failure, Unit>> deleteTransaction(String id) async {
    store.removeWhere((t) => t.id == id);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, List<BankSmsMessage>>> getBankMessages() async =>
      const Right([]);

  @override
  Future<Either<Failure, List<CategoryRule>>> getCategoryRules() async =>
      const Right([]);

  @override
  Future<Either<Failure, List<CustomCategory>>> getCustomCategories() async =>
      const Right([]);

  @override
  Future<Either<Failure, List<SmsSender>>> getSenders() async =>
      const Right([]);

  @override
  Future<Either<Failure, List<BankTransaction>>> getTransactions() async =>
      Right(List<BankTransaction>.unmodifiable(store));

  @override
  Future<bool> hasSmsPermission() async => true;

  @override
  Stream<BankSmsMessage> get incomingMessages => _incoming.stream;

  @override
  Future<bool> requestSmsPermission() async => true;

  @override
  Future<Either<Failure, Unit>> saveCustomCategory(
    CustomCategory category,
  ) async => const Right(unit);

  @override
  Future<Either<Failure, Unit>> saveSender(SmsSender sender) async =>
      const Right(unit);

  @override
  Future<Either<Failure, SyncResult>> syncInbox({
    bool fullRescan = false,
  }) async => const Right(SyncResult());

  @override
  Future<Either<Failure, Unit>> updateTransaction(
    BankTransaction tx, {
    bool applyToSimilar = false,
  }) async {
    final idx = store.indexWhere((t) => t.id == tx.id);
    if (idx >= 0) {
      store[idx] = tx;
    } else {
      store.add(tx);
    }
    return const Right(unit);
  }
}

void main() {
  group('FinanceMapper monthly trend & comparison analytics', () {
    test('computes 6/12-month trend and excludes internal transfers', () {
      final Jalali current = Jalali.now();
      final JalaliDateFilter curFilter = JalaliDateFilter.month(
        year: current.year,
        month: current.month,
      );
      final JalaliDateFilter prevFilter = curFilter.previousMonth();
      final JalaliDateFilter twoAgoFilter = prevFilter.previousMonth();
      final int prevYear = prevFilter.year!;
      final int prevMonth = prevFilter.month!;
      final int twoAgoYear = twoAgoFilter.year!;
      final int twoAgoMonth = twoAgoFilter.month!;

      final mapper = FinanceMapper(
        FinanceState(
          transactions: [
            BankTransaction(
              id: 't-cur-in',
              bankKey: 'melli',
              accountNumber: '1111',
              senderNumber: 'BANK',
              amountRial: 100000000,
              type: TransactionType.income,
              occurredAt: Jalali(current.year, current.month, 3).toDateTime(),
              rawBody: 'حقوق',
            ),
            BankTransaction(
              id: 't-cur-exp',
              bankKey: 'melli',
              accountNumber: '1111',
              senderNumber: 'BANK',
              amountRial: 40000000,
              type: TransactionType.expense,
              occurredAt: Jalali(current.year, current.month, 5).toDateTime(),
              rawBody: 'خرید',
              categoryId: CategoryIds.food,
            ),
            BankTransaction(
              id: 't-cur-xfer',
              bankKey: 'melli',
              accountNumber: '1111',
              senderNumber: 'BANK',
              amountRial: 20000000,
              type: TransactionType.transfer,
              occurredAt: Jalali(current.year, current.month, 6).toDateTime(),
              rawBody: 'کارت به کارت داخلی',
            ),
            BankTransaction(
              id: 't-prev-exp',
              bankKey: 'melli',
              accountNumber: '1111',
              senderNumber: 'BANK',
              amountRial: 25000000,
              type: TransactionType.expense,
              occurredAt: Jalali(prevYear, prevMonth, 4).toDateTime(),
              rawBody: 'رستوران',
              categoryId: CategoryIds.food,
            ),
            BankTransaction(
              id: 't-2ago-in',
              bankKey: 'melli',
              accountNumber: '1111',
              senderNumber: 'BANK',
              amountRial: 80000000,
              type: TransactionType.income,
              occurredAt: Jalali(twoAgoYear, twoAgoMonth, 2).toDateTime(),
              rawBody: 'واریز',
            ),
          ],
        ),
      );

      final trend6 = mapper.monthlyTrend(months: 6);
      expect(trend6, hasLength(6));
      expect(trend6.last.year, current.year);
      expect(trend6.last.month, current.month);
      expect(trend6.last.incomeRial, 100000000);
      expect(trend6.last.expenseRial, 40000000);
      expect(trend6.last.netRial, 60000000);
      expect(trend6.last.savingsRatePercent, closeTo(60.0, 0.01));

      expect(trend6[4].year, prevYear);
      expect(trend6[4].month, prevMonth);
      expect(trend6[4].expenseRial, 25000000);

      expect(trend6[3].incomeRial, 80000000);

      final trend12 = mapper.monthlyTrend(months: 12);
      expect(trend12, hasLength(12));
    });

    test('compares two Jalali months with category deltas and insights', () {
      const monthA = JalaliDateFilter.month(year: 1405, month: 6);
      const monthB = JalaliDateFilter.month(year: 1405, month: 5);

      final mapper = FinanceMapper(
        FinanceState(
          transactions: [
            BankTransaction(
              id: 'a-in',
              bankKey: 'blubank',
              accountNumber: '2222',
              senderNumber: 'BANK',
              amountRial: 120000000,
              type: TransactionType.income,
              occurredAt: Jalali(1405, 6, 1).toDateTime(),
              rawBody: 'درآمد شهریور',
            ),
            BankTransaction(
              id: 'a-food',
              bankKey: 'blubank',
              accountNumber: '2222',
              senderNumber: 'BANK',
              amountRial: 30000000,
              type: TransactionType.expense,
              occurredAt: Jalali(1405, 6, 4).toDateTime(),
              rawBody: 'غذا',
              categoryId: CategoryIds.food,
            ),
            BankTransaction(
              id: 'a-shop',
              bankKey: 'blubank',
              accountNumber: '2222',
              senderNumber: 'BANK',
              amountRial: 10000000,
              type: TransactionType.expense,
              occurredAt: Jalali(1405, 6, 9).toDateTime(),
              rawBody: 'خرید',
              categoryId: CategoryIds.shopping,
            ),
            BankTransaction(
              id: 'b-in',
              bankKey: 'blubank',
              accountNumber: '2222',
              senderNumber: 'BANK',
              amountRial: 100000000,
              type: TransactionType.income,
              occurredAt: Jalali(1405, 5, 1).toDateTime(),
              rawBody: 'درآمد مرداد',
            ),
            BankTransaction(
              id: 'b-food',
              bankKey: 'blubank',
              accountNumber: '2222',
              senderNumber: 'BANK',
              amountRial: 20000000,
              type: TransactionType.expense,
              occurredAt: Jalali(1405, 5, 7).toDateTime(),
              rawBody: 'غذا',
              categoryId: CategoryIds.food,
            ),
          ],
        ),
      );

      final cmp = mapper.compareMonths(monthA, monthB);

      expect(cmp.summaryA.expenseRial, 40000000);
      expect(cmp.summaryB.expenseRial, 20000000);
      expect(cmp.expenseDeltaRial, 20000000);
      expect(cmp.expenseDeltaPercent, closeTo(100.0, 0.01));

      expect(cmp.incomeDeltaRial, 20000000);
      expect(cmp.incomeDeltaPercent, closeTo(20.0, 0.01));

      final foodDelta = cmp.categoryDeltas.firstWhere(
        (d) => d.category.name == CategoryIds.food,
      );
      expect(foodDelta.currentRial, 30000000);
      expect(foodDelta.previousRial, 20000000);
      expect(foodDelta.deltaRial, 10000000);
      expect(foodDelta.deltaPercent, closeTo(50.0, 0.01));

      expect(cmp.insights, isNotEmpty);
    });
  });

  group('HomeWidgetBloc & FinanceBloc quick-expense drain', () {
    test('dedupes snapshots and emits feedback on pin request', () async {
      final repo = _FakeHomeWidgetRepository();
      final bloc = HomeWidgetBloc(
        syncHomeWidget: SyncHomeWidgetUseCase(repo),
        requestPinHomeWidget: RequestPinHomeWidgetUseCase(repo),
      );
      addTearDown(bloc.close);

      const snapshot = HomeWidgetSnapshot(
        totalBalanceLabel: '۵٬۰۰۰٬۰۰۰ تومان',
        monthExpenseLabel: '۱٬۲۰۰٬۰۰۰ تومان',
        safeToSpendLabel: '۴٬۰۰۰٬۰۰۰ تومان',
        monthLabel: 'شهریور ۱۴۰۵',
        themeMode: 'dark',
        hideAmounts: false,
      );

      bloc.add(const HomeWidgetSyncRequested(snapshot));
      bloc.add(const HomeWidgetSyncRequested(snapshot));
      await Future<void>.delayed(Duration.zero);
      expect(repo.synced, hasLength(1));

      bloc.add(const HomeWidgetPinRequested());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.feedbackMessage, isNotEmpty);
      expect(bloc.state.feedbackVersion, 1);

      repo.pinResult = false;
      bloc.add(const HomeWidgetPinRequested());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.feedbackVersion, 2);

      bloc.add(const HomeWidgetFeedbackCleared());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.feedbackMessage, isNull);
    });

    test('drains pending widget quick expenses into SmsRepository on startup', () async {
      final widgetRepo = _FakeHomeWidgetRepository()
        ..pending.add(
          QuickExpenseEntry(
            id: 'qe-1',
            amountRial: 850000,
            title: 'قهوه',
            categoryId: CategoryIds.food,
            occurredAt: DateTime(2026, 9, 1, 10, 30),
          ),
        );
      final smsRepo = _FakeSmsRepository();
      addTearDown(smsRepo.dispose);

      final financeBloc = FinanceBloc(
        getTransactions: GetTransactionsUseCase(smsRepo),
        getBankMessages: GetBankMessagesUseCase(smsRepo),
        getSenders: GetSendersUseCase(smsRepo),
        getCustomCategories: GetCustomCategoriesUseCase(smsRepo),
        getCategoryRules: GetCategoryRulesUseCase(smsRepo),
        syncInbox: SyncInboxUseCase(smsRepo),
        saveSender: SaveSenderUseCase(smsRepo),
        deleteSender: DeleteSenderUseCase(smsRepo),
        updateTransaction: UpdateTransactionUseCase(smsRepo),
        addTransaction: AddTransactionUseCase(smsRepo),
        deleteTransaction: DeleteTransactionUseCase(smsRepo),
        saveCustomCategory: SaveCustomCategoryUseCase(smsRepo),
        deleteCustomCategory: DeleteCustomCategoryUseCase(smsRepo),
        watchIncomingMessages: WatchIncomingMessagesUseCase(smsRepo),
        hasSmsPermission: HasSmsPermissionUseCase(smsRepo),
        requestSmsPermission: RequestSmsPermissionUseCase(smsRepo),
        consumeQuickExpenses: ConsumeQuickExpensesUseCase(widgetRepo),
      );
      addTearDown(financeBloc.close);

      financeBloc.add(const FinanceStarted());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(widgetRepo.pending, isEmpty);
      expect(smsRepo.store, hasLength(1));
      expect(smsRepo.store.single.amountRial, 850000);
      expect(smsRepo.store.single.title, 'قهوه');
      expect(smsRepo.store.single.categoryId, CategoryIds.food);
      expect(financeBloc.state.transactions, hasLength(1));
    });
  });
}
