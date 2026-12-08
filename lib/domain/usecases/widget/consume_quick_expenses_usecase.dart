import 'package:siaheh/domain/entities/quick_expense_entry.dart';
import 'package:siaheh/domain/repositories/home_widget_repository.dart';

class ConsumeQuickExpensesUseCase {
  const ConsumeQuickExpensesUseCase(this._repository);

  final HomeWidgetRepository _repository;

  Future<List<QuickExpenseEntry>> call() =>
      _repository.consumePendingQuickExpenses();
}
