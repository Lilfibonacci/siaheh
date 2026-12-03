import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:siaheh/data/datasources/budget_local_data_source.dart';
import 'package:siaheh/data/dtos/category_budget_dto.dart';

/// Hive-backed implementation of [BudgetLocalDataSource].
///
/// Stores budgets in the `category_budgets` box using FNV-1a hashed ASCII keys
/// for Persian category names so non-ASCII characters never trigger [HiveError].
class BudgetLocalDataSourceImpl implements BudgetLocalDataSource {
  BudgetLocalDataSourceImpl(this._budgets);

  static const String budgetsBox = 'category_budgets';

  final Box<Map<dynamic, dynamic>> _budgets;

  static Future<BudgetLocalDataSourceImpl> open() async {
    final box = await Hive.openBox<Map<dynamic, dynamic>>(budgetsBox);
    return BudgetLocalDataSourceImpl(box);
  }

  /// Ensures every Hive key is printable ASCII and at most 200 chars so
  /// Persian category names like `'حمل‌ونقل'` never throw [HiveError].
  static String _safeKey(String raw) {
    if (raw.isNotEmpty && raw.length <= 200) {
      var printableAscii = true;
      for (final unit in raw.codeUnits) {
        if (unit < 0x20 || unit > 0x7E) {
          printableAscii = false;
          break;
        }
      }
      if (printableAscii) return raw;
    }
    return 'k_${_fnv1aHex(raw)}';
  }

  static String _fnv1aHex(String s) {
    var h = 0x811c9dc5;
    for (final c in s.codeUnits) {
      h = ((h ^ c) * 0x01000193) & 0xFFFFFFFF;
    }
    return h.toRadixString(16).padLeft(8, '0');
  }

  @override
  List<CategoryBudgetDto> budgets() =>
      _budgets.values.map(CategoryBudgetDto.fromMap).toList()
        ..sort((a, b) => b.updatedAtMs.compareTo(a.updatedAtMs));

  @override
  Future<void> putBudget(CategoryBudgetDto dto) =>
      _budgets.put(_safeKey(dto.categoryId), dto.toMap());

  @override
  Future<void> deleteBudget(String categoryId) =>
      _budgets.delete(_safeKey(categoryId));
}
