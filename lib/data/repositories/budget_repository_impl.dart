import 'package:dartz/dartz.dart';
import 'package:siaheh/core/error/failure.dart';
import 'package:siaheh/data/datasources/budget_local_data_source.dart';
import 'package:siaheh/data/mappers/category_budget_mapper.dart';
import 'package:siaheh/domain/entities/category_budget.dart';
import 'package:siaheh/domain/repositories/budget_repository.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  BudgetRepositoryImpl(this._localDataSource);

  final BudgetLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, List<CategoryBudget>>> getBudgets() async {
    try {
      final entities = _localDataSource
          .budgets()
          .map(CategoryBudgetMapper.toEntity)
          .toList(growable: false);
      return Right(entities);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> saveBudget(CategoryBudget budget) async {
    try {
      await _localDataSource.putBudget(CategoryBudgetMapper.toDto(budget));
      return const Right(unit);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteBudget(String categoryId) async {
    try {
      await _localDataSource.deleteBudget(categoryId);
      return const Right(unit);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}
