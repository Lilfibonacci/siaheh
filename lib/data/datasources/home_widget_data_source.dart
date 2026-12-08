import 'package:siaheh/domain/entities/home_widget_snapshot.dart';
import 'package:siaheh/domain/entities/quick_expense_entry.dart';

abstract class HomeWidgetDataSource {
  Future<void> updateWidget(HomeWidgetSnapshot snapshot);
  Future<List<QuickExpenseEntry>> consumePendingQuickExpenses();
  Future<bool> requestPinWidget();
}
