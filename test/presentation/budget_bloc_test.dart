import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siaheh/core/error/failure.dart';
import 'package:siaheh/data/dtos/category_budget_dto.dart';
import 'package:siaheh/data/mappers/category_budget_mapper.dart';
import 'package:siaheh/domain/entities/bank_transaction.dart';
import 'package:siaheh/domain/entities/category_budget.dart';
import 'package:siaheh/domain/entities/category_ids.dart';
import 'package:siaheh/domain/repositories/budget_repository.dart';
import 'package:siaheh/domain/usecases/budget/delete_budget_usecase.dart';
import 'package:siaheh/domain/usecases/budget/get_budgets_usecase.dart';
import 'package:siaheh/domain/usecases/budget/save_budget_usecase.dart';
import 'package:siaheh/presentation/bloc/budget/budget_bloc.dart';
import 'package:siaheh/presentation/bloc/finance/finance_mapper.dart';
import 'package:siaheh/presentation/bloc/finance/finance_state.dart';
import 'package:siaheh/presentation/bloc/finance/finance_ui_models.dart';

class _FakeBudgetRepository implements BudgetRepository {
  final Map<String, CategoryBudget> _store = {};

  @override
  Future<Either<Failure, List<CategoryBudget>>> getBudgets() async =>
      Right(_store.values.toList(growable: false));

  @override
  Future<Either<Failure, Unit>> saveBudget(CategoryBudget budget) async {
    _store[budget.categoryId] = budget;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> deleteBudget(String categoryId) async {
    _store.remove(categoryId);
    return const Right(unit);
  }
}

void main() {
  group('CategoryBudget DTO & Mapper', () {
    test('round-trips Persian category and overall budget keys cleanly', () {
      final now = DateTime(2026, 6, 15, 14, 30);
      final entities = [
        CategoryBudget(
          categoryId: CategoryIds.transport,
          limitRial: 30000000,
          updatedAt: now,
        ),
        CategoryBudget(
          categoryId: CategoryBudget.overallCategoryKey,
          limitRial: 150000000,
          updatedAt: now,
        ),
      ];

      for (final entity in entities) {
        final dto = CategoryBudgetMapper.toDto(entity);
        final decoded = CategoryBudgetDto.fromMap(dto.toMap());
        final restored = CategoryBudgetMapper.toEntity(decoded);
        expect(restored, equals(entity));
      }
    });
  });

  group('BudgetBloc', () {
    test('loads, saves, updates, and deletes budgets keeping overall first', () async {
      final repo = _FakeBudgetRepository();
      final initialTransport = CategoryBudget(
        categoryId: CategoryIds.transport,
        limitRial: 10000000,
        updatedAt: DateTime(2026, 1, 1),
      );
      await repo.saveBudget(initialTransport);

      final bloc = BudgetBloc(
        getBudgets: GetBudgetsUseCase(repo),
        saveBudget: SaveBudgetUseCase(repo),
        deleteBudget: DeleteBudgetUseCase(repo),
      );
      addTearDown(bloc.close);

      bloc.add(const BudgetStarted());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.budgets.length, 1);
      expect(bloc.state.budgetFor(CategoryIds.transport)?.limitRial, 10000000);

      // Save overall budget -> sorted before category budgets
      bloc.add(
        const BudgetSaved(
          categoryId: CategoryBudget.overallCategoryKey,
          limitRial: 50000000,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.budgets.length, 2);
      expect(bloc.state.budgets.first.isOverall, isTrue);

      // Update transport budget limit
      bloc.add(
        const BudgetSaved(
          categoryId: CategoryIds.transport,
          limitRial: 15000000,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.budgets.length, 2);
      expect(bloc.state.budgetFor(CategoryIds.transport)?.limitRial, 15000000);

      // Delete transport budget
      bloc.add(const BudgetDeleted(CategoryIds.transport));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.budgets.length, 1);
      expect(bloc.state.budgetFor(CategoryIds.transport), isNull);
    });
  });

  group('FinanceMapper.budgetProgress', () {
    test('computes safe (<80%), warning (80-99%), exceeded (>=100%), and month scoping', () {
      final thisMonth = JalaliDateFilter.thisMonth();
      final (start, _) = thisMonth.bounds();
      final inMonthDate = start!.add(const Duration(hours: 12));
      final prevMonthDate = start.subtract(const Duration(days: 5));

      final txs = [
        // Transport: 85% of 1,000,000 -> warning
        BankTransaction(
          id: 't1',
          smsId: 'm1',
          bankKey: 'blubank',
          senderNumber: '+9830007100',
          accountNumber: '1234',
          type: TransactionType.expense,
          amountRial: 850000,
          occurredAt: inMonthDate,
          rawBody: 'اسنپ',
          categoryId: CategoryIds.transport,
        ),
        // Food: 120% of 1,000,000 -> exceeded
        BankTransaction(
          id: 't2',
          smsId: 'm2',
          bankKey: 'blubank',
          senderNumber: '+9830007100',
          accountNumber: '1234',
          type: TransactionType.expense,
          amountRial: 1200000,
          occurredAt: inMonthDate,
          rawBody: 'رستوران',
          categoryId: CategoryIds.food,
        ),
        // Shopping: 40% of 1,000,000 -> safe
        BankTransaction(
          id: 't3',
          smsId: 'm3',
          bankKey: 'blubank',
          senderNumber: '+9830007100',
          accountNumber: '1234',
          type: TransactionType.expense,
          amountRial: 400000,
          occurredAt: inMonthDate,
          rawBody: 'فروشگاه',
          categoryId: CategoryIds.shopping,
        ),
        // Previous month transport expense must be excluded for thisMonth!
        BankTransaction(
          id: 't4',
          smsId: 'm4',
          bankKey: 'blubank',
          senderNumber: '+9830007100',
          accountNumber: '1234',
          type: TransactionType.expense,
          amountRial: 9000000,
          occurredAt: prevMonthDate,
          rawBody: 'اسنپ ماه قبل',
          categoryId: CategoryIds.transport,
        ),
      ];

      final mapper = FinanceMapper.of(FinanceState(transactions: txs));
      final now = DateTime.now();
      final budgets = [
        CategoryBudget(
          categoryId: CategoryIds.shopping,
          limitRial: 1000000,
          updatedAt: now,
        ),
        CategoryBudget(
          categoryId: CategoryIds.transport,
          limitRial: 1000000,
          updatedAt: now,
        ),
        CategoryBudget(
          categoryId: CategoryIds.food,
          limitRial: 1000000,
          updatedAt: now,
        ),
        CategoryBudget(
          categoryId: CategoryIds.health,
          limitRial: 1000000,
          updatedAt: now,
        ),
        CategoryBudget(
          categoryId: CategoryBudget.overallCategoryKey,
          limitRial: 3000000, // 2,450,000 / 3,000,000 = 81.6% -> warning
          updatedAt: now,
        ),
      ];

      final progress = mapper.budgetProgress(budgets, thisMonth);
      expect(progress.length, 5);

      // Overall budget must appear first
      expect(progress[0].isOverall, isTrue);
      expect(progress[0].spentRial, 2450000);
      expect(progress[0].percent, 82);
      expect(progress[0].status, BudgetStatus.warning);
      expect(progress[0].needsAlert, isTrue);

      // Next categories ordered by highest ratio first: food (120%), transport (85%), shopping (40%), health (0%)
      expect(progress[1].categoryId, CategoryIds.food);
      expect(progress[1].status, BudgetStatus.exceeded);
      expect(progress[1].percent, 120);

      expect(progress[2].categoryId, CategoryIds.transport);
      expect(progress[2].status, BudgetStatus.warning);
      expect(progress[2].percent, 85);

      expect(progress[3].categoryId, CategoryIds.shopping);
      expect(progress[3].status, BudgetStatus.safe);
      expect(progress[3].percent, 40);

      expect(progress[4].categoryId, CategoryIds.health);
      expect(progress[4].status, BudgetStatus.safe);
      expect(progress[4].spentRial, 0);
    });
  });
}
