import 'package:siaheh/domain/entities/home_widget_snapshot.dart';
import 'package:siaheh/domain/repositories/home_widget_repository.dart';

class SyncHomeWidgetUseCase {
  const SyncHomeWidgetUseCase(this._repository);

  final HomeWidgetRepository _repository;

  Future<void> call(HomeWidgetSnapshot snapshot) =>
      _repository.syncSnapshot(snapshot);
}
