import 'package:siaheh/domain/entities/financial_obligation.dart';

class FinancialObligationDto {
  const FinancialObligationDto({
    required this.id,
    this.groupId,
    required this.title,
    required this.kindName,
    required this.amountRial,
    required this.dueDateMs,
    required this.reminderDaysBefore,
    required this.isPaid,
    this.paidAtMs,
    this.linkedTransactionId,
    this.installmentNumber,
    this.totalInstallments,
    this.chequeNumber,
    this.payee,
    this.note,
    required this.createdAtMs,
  });

  final String id;
  final String? groupId;
  final String title;
  final String kindName;
  final int amountRial;
  final int dueDateMs;
  final int reminderDaysBefore;
  final bool isPaid;
  final int? paidAtMs;
  final String? linkedTransactionId;
  final int? installmentNumber;
  final int? totalInstallments;
  final String? chequeNumber;
  final String? payee;
  final String? note;
  final int createdAtMs;

  Map<String, dynamic> toMap() => {
    'id': id,
    'groupId': groupId,
    'title': title,
    'kind': kindName,
    'amountRial': amountRial,
    'dueDateMs': dueDateMs,
    'reminderDaysBefore': reminderDaysBefore,
    'isPaid': isPaid,
    'paidAtMs': paidAtMs,
    'linkedTransactionId': linkedTransactionId,
    'installmentNumber': installmentNumber,
    'totalInstallments': totalInstallments,
    'chequeNumber': chequeNumber,
    'payee': payee,
    'note': note,
    'createdAtMs': createdAtMs,
  };

  factory FinancialObligationDto.fromMap(Map<dynamic, dynamic> map) {
    final int? rawAmount = (map['amountRial'] as num?)?.toInt();
    final int? rawDueMs = (map['dueDateMs'] as num?)?.toInt();
    return FinancialObligationDto(
      id: (map['id'] as String?) ?? '',
      groupId: map['groupId'] as String?,
      title: (map['title'] as String?) ?? '',
      kindName: (map['kind'] as String?) ?? ObligationKind.installment.name,
      amountRial: rawAmount ?? 0,
      dueDateMs: rawDueMs ?? 0,
      reminderDaysBefore: (map['reminderDaysBefore'] as num?)?.toInt() ?? 2,
      isPaid: (map['isPaid'] as bool?) ?? false,
      paidAtMs: (map['paidAtMs'] as num?)?.toInt(),
      linkedTransactionId: map['linkedTransactionId'] as String?,
      installmentNumber: (map['installmentNumber'] as num?)?.toInt(),
      totalInstallments: (map['totalInstallments'] as num?)?.toInt(),
      chequeNumber: map['chequeNumber'] as String?,
      payee: map['payee'] as String?,
      note: map['note'] as String?,
      createdAtMs: (map['createdAtMs'] as num?)?.toInt() ?? 0,
    );
  }
}
