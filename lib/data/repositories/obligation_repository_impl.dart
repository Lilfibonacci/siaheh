import 'package:dartz/dartz.dart';
import 'package:siaheh/core/error/failure.dart';
import 'package:siaheh/data/datasources/obligation_local_data_source.dart';
import 'package:siaheh/data/datasources/reminder_data_source.dart';
import 'package:siaheh/data/mappers/financial_obligation_mapper.dart';
import 'package:siaheh/domain/entities/financial_obligation.dart';
import 'package:siaheh/domain/repositories/obligation_repository.dart';

class ObligationRepositoryImpl implements ObligationRepository {
  ObligationRepositoryImpl(this._localDataSource, this._reminderDataSource);

  final ObligationLocalDataSource _localDataSource;
  final ReminderDataSource _reminderDataSource;

  @override
  Future<Either<Failure, List<FinancialObligation>>> getObligations() async {
    try {
      final list = _localDataSource
          .obligations()
          .map(FinancialObligationMapper.toEntity)
          .toList(growable: false);
      return Right(list);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> saveObligations(
    List<FinancialObligation> items,
  ) async {
    try {
      await _localDataSource.putObligations(
        items.map(FinancialObligationMapper.toDto).toList(growable: false),
      );
      return const Right(unit);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteObligation(String id) async {
    try {
      await _localDataSource.deleteObligation(id);
      return const Right(unit);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteObligationGroup(String groupId) async {
    try {
      await _localDataSource.deleteObligationGroup(groupId);
      return const Right(unit);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<void> syncReminders(List<FinancialObligation> items) =>
      _reminderDataSource.syncReminders(items);
}
