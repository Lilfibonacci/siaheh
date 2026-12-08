import 'package:siaheh/domain/entities/financial_obligation.dart';

abstract class ReminderDataSource {
  Future<void> syncReminders(List<FinancialObligation> items);
}
