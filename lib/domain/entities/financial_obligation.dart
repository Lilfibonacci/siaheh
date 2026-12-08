import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:shamsi_date/shamsi_date.dart';

/// Type of scheduled financial commitment tracked offline by Siaheh.
enum ObligationKind { installment, cheque }

/// Time-sensitive status derived relative to the current local calendar day.
enum ObligationStatus { upcoming, dueSoon, overdue, paid }

/// Recurring loan installment or cheque maturity commitment with Jalali calendar
/// due date and offline local reminder configuration.
class FinancialObligation extends Equatable {
  const FinancialObligation({
    required this.id,
    this.groupId,
    required this.title,
    required this.kind,
    required this.amountRial,
    required this.dueDate,
    this.reminderDaysBefore = 2,
    this.isPaid = false,
    this.paidAt,
    this.linkedTransactionId,
    this.installmentNumber,
    this.totalInstallments,
    this.chequeNumber,
    this.payee,
    this.note,
    required this.createdAt,
  });

  final String id;
  final String? groupId;
  final String title;
  final ObligationKind kind;
  final int amountRial;
  final DateTime dueDate;
  final int reminderDaysBefore;
  final bool isPaid;
  final DateTime? paidAt;
  final String? linkedTransactionId;
  final int? installmentNumber;
  final int? totalInstallments;
  final String? chequeNumber;
  final String? payee;
  final String? note;
  final DateTime createdAt;

  /// Calendar day difference `(dueDay - today)` in local days.
  int daysUntilDue(DateTime now) {
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime dueDay = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return dueDay.difference(today).inDays;
  }

  /// Derives current status against [now] using calendar dates only.
  ObligationStatus statusAt(DateTime now) {
    if (isPaid) return ObligationStatus.paid;
    final int diffDays = daysUntilDue(now);
    if (diffDays < 0) return ObligationStatus.overdue;
    if (diffDays <= math.max(reminderDaysBefore, 3)) {
      return ObligationStatus.dueSoon;
    }
    return ObligationStatus.upcoming;
  }

  FinancialObligation copyWith({
    String? id,
    String? groupId,
    String? title,
    ObligationKind? kind,
    int? amountRial,
    DateTime? dueDate,
    int? reminderDaysBefore,
    bool? isPaid,
    DateTime? paidAt,
    bool clearPaidAt = false,
    String? linkedTransactionId,
    bool clearLinkedTransactionId = false,
    int? installmentNumber,
    int? totalInstallments,
    String? chequeNumber,
    String? payee,
    String? note,
    DateTime? createdAt,
  }) => FinancialObligation(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    title: title ?? this.title,
    kind: kind ?? this.kind,
    amountRial: amountRial ?? this.amountRial,
    dueDate: dueDate ?? this.dueDate,
    reminderDaysBefore: reminderDaysBefore ?? this.reminderDaysBefore,
    isPaid: isPaid ?? this.isPaid,
    paidAt: clearPaidAt ? null : (paidAt ?? this.paidAt),
    linkedTransactionId: clearLinkedTransactionId
        ? null
        : (linkedTransactionId ?? this.linkedTransactionId),
    installmentNumber: installmentNumber ?? this.installmentNumber,
    totalInstallments: totalInstallments ?? this.totalInstallments,
    chequeNumber: chequeNumber ?? this.chequeNumber,
    payee: payee ?? this.payee,
    note: note ?? this.note,
    createdAt: createdAt ?? this.createdAt,
  );

  /// Generates a complete Jalali monthly installment schedule starting at
  /// [firstDueJalali], safely clamping day numbers (e.g. 31 -> 30 or 29) for
  /// shorter autumn/winter/Esfand Jalali months.
  static List<FinancialObligation> generateInstallmentSeries({
    required String groupId,
    required String title,
    required int amountRial,
    required Jalali firstDueJalali,
    required int count,
    int reminderDaysBefore = 2,
    String? note,
    DateTime? createdAt,
  }) {
    final DateTime created = createdAt ?? DateTime.now();
    final int safeCount = count.clamp(1, 120);
    final List<FinancialObligation> list = <FinancialObligation>[];

    for (var i = 1; i <= safeCount; i++) {
      final int zeroBasedMonth = (firstDueJalali.month - 1) + (i - 1);
      final int year = firstDueJalali.year + (zeroBasedMonth ~/ 12);
      final int month = (zeroBasedMonth % 12) + 1;
      final int monthLength = Jalali(year, month, 1).monthLength;
      final int clampedDay = math.min(firstDueJalali.day, monthLength);
      final DateTime gregorianDue = Jalali(year, month, clampedDay).toDateTime();

      list.add(
        FinancialObligation(
          id: '${groupId}_$i',
          groupId: safeCount > 1 ? groupId : null,
          title: title,
          kind: ObligationKind.installment,
          amountRial: amountRial,
          dueDate: DateTime(
            gregorianDue.year,
            gregorianDue.month,
            gregorianDue.day,
            9,
          ),
          reminderDaysBefore: reminderDaysBefore,
          installmentNumber: safeCount > 1 ? i : null,
          totalInstallments: safeCount > 1 ? safeCount : null,
          note: note,
          createdAt: created,
        ),
      );
    }

    return List<FinancialObligation>.unmodifiable(list);
  }

  @override
  List<Object?> get props => [
    id,
    groupId,
    title,
    kind,
    amountRial,
    dueDate,
    reminderDaysBefore,
    isPaid,
    paidAt,
    linkedTransactionId,
    installmentNumber,
    totalInstallments,
    chequeNumber,
    payee,
    note,
    createdAt,
  ];
}
