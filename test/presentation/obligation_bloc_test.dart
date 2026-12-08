import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:siaheh/core/error/failure.dart';
import 'package:siaheh/data/dtos/financial_obligation_dto.dart';
import 'package:siaheh/data/mappers/financial_obligation_mapper.dart';
import 'package:siaheh/domain/entities/bank_transaction.dart';
import 'package:siaheh/domain/entities/category_ids.dart';
import 'package:siaheh/domain/entities/financial_obligation.dart';
import 'package:siaheh/domain/repositories/obligation_repository.dart';
import 'package:siaheh/domain/usecases/obligation/delete_obligation_group_usecase.dart';
import 'package:siaheh/domain/usecases/obligation/delete_obligation_usecase.dart';
import 'package:siaheh/domain/usecases/obligation/get_obligations_usecase.dart';
import 'package:siaheh/domain/usecases/obligation/save_obligations_usecase.dart';
import 'package:siaheh/domain/usecases/obligation/sync_obligation_reminders_usecase.dart';
import 'package:siaheh/presentation/bloc/obligation/obligation_bloc.dart';

class _FakeObligationRepository implements ObligationRepository {
  final Map<String, FinancialObligation> _store = {};
  int syncCalls = 0;
  List<FinancialObligation> lastSynced = const [];

  void seed(Iterable<FinancialObligation> items) {
    for (final item in items) {
      _store[item.id] = item;
    }
  }

  @override
  Future<Either<Failure, List<FinancialObligation>>> getObligations() async =>
      Right(_store.values.toList(growable: false));

  @override
  Future<Either<Failure, Unit>> saveObligations(
    List<FinancialObligation> items,
  ) async {
    for (final item in items) {
      _store[item.id] = item;
    }
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> deleteObligation(String id) async {
    _store.remove(id);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> deleteObligationGroup(String groupId) async {
    _store.removeWhere((_, value) => value.groupId == groupId);
    return const Right(unit);
  }

  @override
  Future<void> syncReminders(List<FinancialObligation> items) async {
    syncCalls += 1;
    lastSynced = List<FinancialObligation>.unmodifiable(items);
  }
}

void main() {
  group('FinancialObligation.generateInstallmentSeries', () {
    test('handles Jalali month/year rollover and Esfand day clamping', () {
      final created = DateTime(2027, 1, 20);
      final series = FinancialObligation.generateInstallmentSeries(
        groupId: 'loan-home',
        title: 'قسط مسکن',
        amountRial: 35000000,
        firstDueJalali: Jalali(1405, 10, 30),
        count: 4,
        reminderDaysBefore: 3,
        note: 'بانک مسکن',
        createdAt: created,
      );

      expect(series.length, 4);
      final jalaliDates = series
          .map((e) => Jalali.fromDateTime(e.dueDate))
          .toList(growable: false);

      expect(jalaliDates[0].year, 1405);
      expect(jalaliDates[0].month, 10);
      expect(jalaliDates[0].day, 30);

      expect(jalaliDates[1].year, 1405);
      expect(jalaliDates[1].month, 11);
      expect(jalaliDates[1].day, 30);

      // 1405 is non-leap -> Esfand has 29 days, so 30 is clamped to 29.
      expect(jalaliDates[2].year, 1405);
      expect(jalaliDates[2].month, 12);
      expect(jalaliDates[2].day, Jalali(1405, 12, 1).monthLength);
      expect(jalaliDates[2].day, 29);

      // Rolls over cleanly into Farvardin 1406 day 30.
      expect(jalaliDates[3].year, 1406);
      expect(jalaliDates[3].month, 1);
      expect(jalaliDates[3].day, 30);

      expect(series.map((e) => e.installmentNumber).toList(), [1, 2, 3, 4]);
      expect(series.every((e) => e.totalInstallments == 4), isTrue);
      expect(series.every((e) => e.groupId == 'loan-home'), isTrue);
      expect(series.every((e) => e.reminderDaysBefore == 3), isTrue);
    });

    test('leaves groupId and installment numbers null for single item', () {
      final series = FinancialObligation.generateInstallmentSeries(
        groupId: 'single-1',
        title: 'قسط تکی',
        amountRial: 10000000,
        firstDueJalali: Jalali(1405, 5, 10),
        count: 1,
      );

      expect(series, hasLength(1));
      expect(series.single.groupId, isNull);
      expect(series.single.installmentNumber, isNull);
      expect(series.single.totalInstallments, isNull);
    });
  });

  group('FinancialObligationDto & Mapper', () {
    test('round-trips installment and cheque items through Hive map', () {
      final now = DateTime(2026, 8, 12, 9, 0);
      final items = [
        FinancialObligation(
          id: 'inst-1',
          groupId: 'grp-car',
          title: 'قسط خودرو',
          kind: ObligationKind.installment,
          amountRial: 42000000,
          dueDate: DateTime(2026, 9, 1, 9, 0),
          reminderDaysBefore: 2,
          isPaid: true,
          paidAt: DateTime(2026, 8, 31, 16, 0),
          linkedTransactionId: 'tx-99',
          installmentNumber: 2,
          totalInstallments: 12,
          note: 'خودرو',
          createdAt: now,
        ),
        FinancialObligation(
          id: 'chq-1',
          title: 'چک رهن',
          kind: ObligationKind.cheque,
          amountRial: 150000000,
          dueDate: DateTime(2026, 10, 5, 9, 0),
          reminderDaysBefore: 5,
          chequeNumber: '778899',
          payee: 'مالک',
          createdAt: now,
        ),
      ];

      final roundTripped = items
          .map(FinancialObligationMapper.toDto)
          .map((dto) => dto.toMap())
          .map(FinancialObligationDto.fromMap)
          .map(FinancialObligationMapper.toEntity)
          .toList(growable: false);

      expect(roundTripped, equals(items));
    });
  });

  group('ObligationBloc & Safe-to-Spend analytics', () {
    test('loads, saves, toggles paid, deletes single & group, syncs reminders', () async {
      final repo = _FakeObligationRepository();
      final seedItem = FinancialObligation(
        id: 'seed-1',
        title: 'چک قبلی',
        kind: ObligationKind.cheque,
        amountRial: 12000000,
        dueDate: DateTime(2026, 9, 10, 9),
        chequeNumber: '1122',
        createdAt: DateTime(2026, 8, 1),
      );
      repo.seed([seedItem]);

      final bloc = ObligationBloc(
        getObligations: GetObligationsUseCase(repo),
        saveObligations: SaveObligationsUseCase(repo),
        deleteObligation: DeleteObligationUseCase(repo),
        deleteObligationGroup: DeleteObligationGroupUseCase(repo),
        syncReminders: SyncObligationRemindersUseCase(repo),
      );
      addTearDown(bloc.close);

      bloc.add(const ObligationStarted());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.obligations, hasLength(1));
      expect(repo.syncCalls, 1);

      final series = FinancialObligation.generateInstallmentSeries(
        groupId: 'grp-phone',
        title: 'قسط موبایل',
        amountRial: 8000000,
        firstDueJalali: Jalali(1405, 6, 15),
        count: 3,
      );
      bloc.add(ObligationsSaved(series));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.obligations, hasLength(4));
      expect(repo.syncCalls, 2);

      // Mark paid with linked transaction, then unmark.
      bloc.add(
        const ObligationPaidToggled(
          id: 'seed-1',
          isPaid: true,
          linkedTransactionId: 'tx-match',
        ),
      );
      await Future<void>.delayed(Duration.zero);
      final paid = bloc.state.obligations.firstWhere((e) => e.id == 'seed-1');
      expect(paid.isPaid, isTrue);
      expect(paid.linkedTransactionId, 'tx-match');
      expect(paid.paidAt, isNotNull);
      expect(repo.syncCalls, 3);

      bloc.add(const ObligationPaidToggled(id: 'seed-1', isPaid: false));
      await Future<void>.delayed(Duration.zero);
      final unpaidAgain = bloc.state.obligations.firstWhere(
        (e) => e.id == 'seed-1',
      );
      expect(unpaidAgain.isPaid, isFalse);
      expect(unpaidAgain.linkedTransactionId, isNull);
      expect(unpaidAgain.paidAt, isNull);
      expect(repo.syncCalls, 4);

      // Delete single item.
      bloc.add(const ObligationDeleted('seed-1'));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.obligations, hasLength(3));
      expect(repo.syncCalls, 5);

      // Delete whole installment group.
      bloc.add(const ObligationGroupDeleted('grp-phone'));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.obligations, isEmpty);
      expect(repo.syncCalls, 6);
    });

    test('computes Safe-to-Spend, Daily Allowance, and SMS match', () {
      // Today: 1405/06/21 (Shahrivar has 31 days -> 11 remaining days inclusive).
      final now = Jalali(1405, 6, 21).toDateTime();
      final overdueDue = Jalali(1405, 6, 18).toDateTime();
      final thisMonthDue = Jalali(1405, 6, 28).toDateTime();
      final nextMonthDue = Jalali(1405, 7, 5).toDateTime();

      final oOverdue = FinancialObligation(
        id: 'o-overdue',
        title: 'قسط معوق',
        kind: ObligationKind.installment,
        amountRial: 10000000,
        dueDate: overdueDue,
        createdAt: now,
      );
      final oThisMonth = FinancialObligation(
        id: 'o-month',
        title: 'چک پایان ماه',
        kind: ObligationKind.cheque,
        amountRial: 25000000,
        dueDate: thisMonthDue,
        createdAt: now,
      );
      final oPaid = FinancialObligation(
        id: 'o-paid',
        title: 'قسط پرداخت‌شده',
        kind: ObligationKind.installment,
        amountRial: 50000000,
        dueDate: thisMonthDue,
        isPaid: true,
        linkedTransactionId: 'tx-already',
        createdAt: now,
      );
      final oNextMonth = FinancialObligation(
        id: 'o-next',
        title: 'قسط ماه بعد',
        kind: ObligationKind.installment,
        amountRial: 40000000,
        dueDate: nextMonthDue,
        createdAt: now,
      );

      final state = ObligationState(
        obligations: [oOverdue, oThisMonth, oPaid, oNextMonth],
      );

      expect(state.overdueCount(now), 1);
      // Only unpaid items <= end of Shahrivar (10M + 25M = 35M) are reserved.
      expect(state.unpaidThroughCurrentJalaliMonthRial(now), 35000000);
      expect(ObligationState.remainingJalaliDaysInMonth(now), 11);

      expect(state.safeToSpendRial(100000000, now), 65000000);
      expect(state.dailySafeAllowanceRial(100000000, now), 65000000 ~/ 11);

      // Deficit clamps daily allowance to 0 instead of negative.
      expect(state.safeToSpendRial(20000000, now), -15000000);
      expect(state.dailySafeAllowanceRial(20000000, now), 0);

      // Suggested SMS transaction match (+/- 4 days, expense only, unlinked).
      final txs = [
        BankTransaction(
          id: 'tx-income',
          bankKey: 'melli',
          accountNumber: '1234',
          senderNumber: 'BANK',
          amountRial: 25000000,
          type: TransactionType.income,
          occurredAt: thisMonthDue,
          rawBody: 'واریز',
        ),
        BankTransaction(
          id: 'tx-already',
          bankKey: 'melli',
          accountNumber: '1234',
          senderNumber: 'BANK',
          amountRial: 25000000,
          type: TransactionType.expense,
          occurredAt: thisMonthDue,
          rawBody: 'برداشت تکراری',
        ),
        BankTransaction(
          id: 'tx-far',
          bankKey: 'melli',
          accountNumber: '1234',
          senderNumber: 'BANK',
          amountRial: 25000000,
          type: TransactionType.expense,
          occurredAt: thisMonthDue.add(const Duration(days: 6)),
          rawBody: 'برداشت دور',
        ),
        BankTransaction(
          id: 'tx-exact',
          bankKey: 'melli',
          accountNumber: '1234',
          senderNumber: 'BANK',
          amountRial: 25000000,
          type: TransactionType.expense,
          occurredAt: thisMonthDue.subtract(const Duration(days: 1)),
          rawBody: 'برداشت چک',
          categoryId: CategoryIds.bills,
        ),
      ];

      final match = state.findSuggestedTransaction(oThisMonth, txs);
      expect(match?.id, 'tx-exact');
    });
  });
}
