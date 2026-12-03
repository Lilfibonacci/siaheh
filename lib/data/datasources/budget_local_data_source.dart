import 'package:siaheh/data/dtos/category_budget_dto.dart';

/// Local storage contract for monthly category & overall budgets.
abstract interface class BudgetLocalDataSource {
  List<CategoryBudgetDto> budgets();

  Future<void> putBudget(CategoryBudgetDto dto);

  Future<void> deleteBudget(String categoryId);
}
