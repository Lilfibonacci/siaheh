import 'package:siaheh/data/dtos/financial_obligation_dto.dart';
import 'package:siaheh/domain/entities/financial_obligation.dart';

class FinancialObligationMapper {
  FinancialObligationMapper._();

  static ObligationKind _kindFromName(String name) =>
      ObligationKind.values.firstWhere(
        (k) => k.name == name,
        orElse: () => ObligationKind.installment,
      );

  static FinancialObligation toEntity(FinancialObligationDto dto) =>
      FinancialObligation(
        id: dto.id,
        groupId: dto.groupId,
        title: dto.title,
        kind: _kindFromName(dto.kindName),
        amountRial: dto.amountRial,
        dueDate: DateTime.fromMillisecondsSinceEpoch(dto.dueDateMs),
        reminderDaysBefore: dto.reminderDaysBefore,
        isPaid: dto.isPaid,
        paidAt: dto.paidAtMs == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(dto.paidAtMs!),
        linkedTransactionId: dto.linkedTransactionId,
        installmentNumber: dto.installmentNumber,
        totalInstallments: dto.totalInstallments,
        chequeNumber: dto.chequeNumber,
        payee: dto.payee,
        note: dto.note,
        createdAt: DateTime.fromMillisecondsSinceEpoch(dto.createdAtMs),
      );

  static FinancialObligationDto toDto(FinancialObligation entity) =>
      FinancialObligationDto(
        id: entity.id,
        groupId: entity.groupId,
        title: entity.title,
        kindName: entity.kind.name,
        amountRial: entity.amountRial,
        dueDateMs: entity.dueDate.millisecondsSinceEpoch,
        reminderDaysBefore: entity.reminderDaysBefore,
        isPaid: entity.isPaid,
        paidAtMs: entity.paidAt?.millisecondsSinceEpoch,
        linkedTransactionId: entity.linkedTransactionId,
        installmentNumber: entity.installmentNumber,
        totalInstallments: entity.totalInstallments,
        chequeNumber: entity.chequeNumber,
        payee: entity.payee,
        note: entity.note,
        createdAtMs: entity.createdAt.millisecondsSinceEpoch,
      );
}
