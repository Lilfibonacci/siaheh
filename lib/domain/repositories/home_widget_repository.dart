import 'package:siaheh/domain/entities/home_widget_snapshot.dart';
import 'package:siaheh/domain/entities/quick_expense_entry.dart';

abstract class HomeWidgetRepository {
  Future<void> syncSnapshot(HomeWidgetSnapshot snapshot);
  Future<List<QuickExpenseEntry>> consumePendingQuickExpenses();
  Future<bool> requestPinWidget();
}
