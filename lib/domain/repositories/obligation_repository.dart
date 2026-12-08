import 'package:dartz/dartz.dart';
import 'package:siaheh/core/error/failure.dart';
import 'package:siaheh/domain/entities/financial_obligation.dart';

abstract class ObligationRepository {
  Future<Either<Failure, List<FinancialObligation>>> getObligations();
  Future<Either<Failure, Unit>> saveObligations(
    List<FinancialObligation> items,
  );
  Future<Either<Failure, Unit>> deleteObligation(String id);
  Future<Either<Failure, Unit>> deleteObligationGroup(String groupId);
  Future<void> syncReminders(List<FinancialObligation> items);
}
