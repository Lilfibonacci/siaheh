import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:siaheh/domain/entities/category_budget.dart';
import 'package:siaheh/domain/usecases/budget/delete_budget_usecase.dart';
import 'package:siaheh/domain/usecases/budget/get_budgets_usecase.dart';
import 'package:siaheh/domain/usecases/budget/save_budget_usecase.dart';
import 'package:siaheh/domain/usecases/usecase.dart';
import 'package:siaheh/presentation/bloc/budget/budget_event.dart';
import 'package:siaheh/presentation/bloc/budget/budget_state.dart';

export 'budget_event.dart';
export 'budget_state.dart';

/// Standard [Bloc] managing recurring monthly category & overall budgets.
class BudgetBloc extends Bloc<BudgetEvent, BudgetState> {
  BudgetBloc({
    this._getBudgets,
    this._saveBudget,
    this._deleteBudget,
    List<CategoryBudget> initialBudgets = const [],
  }) : super(BudgetState(budgets: _sortBudgets(initialBudgets))) {
    on<BudgetStarted>(_onStarted);
    on<BudgetSaved>(_onSaved);
    on<BudgetDeleted>(_onDeleted);
  }

  final GetBudgetsUseCase? _getBudgets;
  final SaveBudgetUseCase? _saveBudget;
  final DeleteBudgetUseCase? _deleteBudget;

  static List<CategoryBudget> _sortBudgets(Iterable<CategoryBudget> items) {
    final list = List<CategoryBudget>.of(items)
      ..sort((a, b) {
        if (a.isOverall != b.isOverall) {
          return a.isOverall ? -1 : 1;
        }
        return b.updatedAt.compareTo(a.updatedAt);
      });
    return List<CategoryBudget>.unmodifiable(list);
  }

  Future<void> _onStarted(
    BudgetStarted event,
    Emitter<BudgetState> emit,
  ) async {
    final getBudgets = _getBudgets;
    if (getBudgets == null) return;

    emit(state.copyWith(isLoading: true, clearError: true));
    final result = await getBudgets(const NoParams());
    result.fold(
      (failure) =>
          emit(state.copyWith(isLoading: false, errorMessage: failure.message)),
      (items) => emit(
        state.copyWith(
          budgets: _sortBudgets(items),
          isLoading: false,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onSaved(
    BudgetSaved event,
    Emitter<BudgetState> emit,
  ) async {
    if (event.limitRial <= 0) return;

    final budget = CategoryBudget(
      categoryId: event.categoryId,
      limitRial: event.limitRial,
      updatedAt: DateTime.now(),
    );

    final saveBudget = _saveBudget;
    if (saveBudget != null) {
      final result = await saveBudget(budget);
      final failed = result.fold<String?>((f) => f.message, (_) => null);
      if (failed != null) {
        emit(state.copyWith(errorMessage: failed));
        return;
      }
    }

    final updated = state.budgets
        .where((b) => b.categoryId != budget.categoryId)
        .followedBy([budget]);
    emit(state.copyWith(budgets: _sortBudgets(updated), clearError: true));
  }

  Future<void> _onDeleted(
    BudgetDeleted event,
    Emitter<BudgetState> emit,
  ) async {
    final deleteBudget = _deleteBudget;
    if (deleteBudget != null) {
      final result = await deleteBudget(event.categoryId);
      final failed = result.fold<String?>((f) => f.message, (_) => null);
      if (failed != null) {
        emit(state.copyWith(errorMessage: failed));
        return;
      }
    }

    final remaining = state.budgets.where(
      (b) => b.categoryId != event.categoryId,
    );
    emit(state.copyWith(budgets: _sortBudgets(remaining), clearError: true));
  }
}
