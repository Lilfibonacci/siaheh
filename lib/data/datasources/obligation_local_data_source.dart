import 'package:siaheh/data/dtos/financial_obligation_dto.dart';

abstract class ObligationLocalDataSource {
  List<FinancialObligationDto> obligations();
  Future<void> putObligations(List<FinancialObligationDto> items);
  Future<void> deleteObligation(String id);
  Future<void> deleteObligationGroup(String groupId);
}
