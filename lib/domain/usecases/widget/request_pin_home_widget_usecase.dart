import 'package:siaheh/domain/repositories/home_widget_repository.dart';

class RequestPinHomeWidgetUseCase {
  const RequestPinHomeWidgetUseCase(this._repository);

  final HomeWidgetRepository _repository;

  Future<bool> call() => _repository.requestPinWidget();
}
