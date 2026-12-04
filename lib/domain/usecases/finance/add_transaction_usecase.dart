import 'package:dartz/dartz.dart';
import 'package:siaheh/core/error/failure.dart';
import 'package:siaheh/domain/entities/bank_transaction.dart';
import 'package:siaheh/domain/repositories/sms_repository.dart';
import 'package:siaheh/domain/usecases/usecase.dart';

class AddTransactionUseCase implements UseCase<Unit, BankTransaction> {
  const AddTransactionUseCase(this._repository);

  final SmsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(BankTransaction params) =>
      _repository.updateTransaction(
        params.copyWith(userEdited: true),
        applyToSimilar: false,
      );
}
