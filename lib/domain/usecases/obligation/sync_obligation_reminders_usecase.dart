import 'package:siaheh/domain/entities/financial_obligation.dart';
import 'package:siaheh/domain/repositories/obligation_repository.dart';

class SyncObligationRemindersUseCase {
  const SyncObligationRemindersUseCase(this._repository);

  final ObligationRepository _repository;

  Future<void> call(List<FinancialObligation> items) =>
      _repository.syncReminders(items);
}
