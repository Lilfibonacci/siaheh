/// Local persistence DTO for a monthly budget stored in Hive.
class CategoryBudgetDto {
  const CategoryBudgetDto({
    required this.categoryId,
    required this.limitRial,
    required this.updatedAtMs,
  });

  final String categoryId;
  final int limitRial;
  final int updatedAtMs;

  Map<String, dynamic> toMap() => {
    'categoryId': categoryId,
    'limitRial': limitRial,
    'updatedAtMs': updatedAtMs,
  };

  factory CategoryBudgetDto.fromMap(Map<dynamic, dynamic> map) =>
      CategoryBudgetDto(
        categoryId: map['categoryId'] as String,
        limitRial: (map['limitRial'] as num).toInt(),
        updatedAtMs: (map['updatedAtMs'] as num).toInt(),
      );
}
