import 'package:siaheh/data/datasources/home_widget_data_source.dart';
import 'package:siaheh/domain/entities/home_widget_snapshot.dart';
import 'package:siaheh/domain/entities/quick_expense_entry.dart';
import 'package:siaheh/domain/repositories/home_widget_repository.dart';

class HomeWidgetRepositoryImpl implements HomeWidgetRepository {
  HomeWidgetRepositoryImpl(this._dataSource);

  final HomeWidgetDataSource _dataSource;

  @override
  Future<void> syncSnapshot(HomeWidgetSnapshot snapshot) =>
      _dataSource.updateWidget(snapshot);

  @override
  Future<List<QuickExpenseEntry>> consumePendingQuickExpenses() =>
      _dataSource.consumePendingQuickExpenses();

  @override
  Future<bool> requestPinWidget() => _dataSource.requestPinWidget();
}
