import 'package:siaheh/data/dtos/category_budget_dto.dart';
import 'package:siaheh/domain/entities/category_budget.dart';

class CategoryBudgetMapper {
  const CategoryBudgetMapper._();

  static CategoryBudget toEntity(CategoryBudgetDto dto) => CategoryBudget(
    categoryId: dto.categoryId,
    limitRial: dto.limitRial,
    updatedAt: DateTime.fromMillisecondsSinceEpoch(dto.updatedAtMs),
  );

  static CategoryBudgetDto toDto(CategoryBudget entity) => CategoryBudgetDto(
    categoryId: entity.categoryId,
    limitRial: entity.limitRial,
    updatedAtMs: entity.updatedAt.millisecondsSinceEpoch,
  );
}
