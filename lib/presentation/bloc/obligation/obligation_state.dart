import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:siaheh/domain/entities/bank_transaction.dart';
import 'package:siaheh/domain/entities/financial_obligation.dart';

class ObligationState extends Equatable {
  const ObligationState({
    this.obligations = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final List<FinancialObligation> obligations;
  final bool isLoading;
  final String? errorMessage;

  List<FinancialObligation> get unpaidObligations =>
      obligations.where((o) => !o.isPaid).toList(growable: false);

  List<FinancialObligation> get paidObligations =>
      obligations.where((o) => o.isPaid).toList(growable: false);

  int overdueCount(DateTime now) => obligations
      .where((o) => o.statusAt(now) == ObligationStatus.overdue)
      .length;

  int dueSoonCount(DateTime now) => obligations
      .where((o) => o.statusAt(now) == ObligationStatus.dueSoon)
      .length;

  /// Sum of all unpaid installments & cheques due up to the end of the current
  /// Jalali month (including overdue items that still need payment).
  int unpaidThroughCurrentJalaliMonthRial(DateTime now) {
    final Jalali j = Jalali.fromDateTime(now);
    final DateTime monthEnd = Jalali(j.year, j.month, j.monthLength).toDateTime();
    final DateTime monthEndLimit = DateTime(
      monthEnd.year,
      monthEnd.month,
      monthEnd.day,
      23,
      59,
      59,
    );
    var total = 0;
    for (final item in obligations) {
      if (item.isPaid) continue;
      if (!item.dueDate.isAfter(monthEndLimit)) {
        total += item.amountRial;
      }
    }
    return total;
  }

  /// Remaining calendar days in the current Jalali month inclusive of today.
  static int remainingJalaliDaysInMonth(DateTime now) {
    final Jalali j = Jalali.fromDateTime(now);
    return math.max(1, (j.monthLength - j.day) + 1);
  }

  /// Balance available to spend after reserving upcoming/overdue commitments
  /// due through the end of the current Jalali month.
  int safeToSpendRial(int totalBalanceRial, DateTime now) =>
      totalBalanceRial - unpaidThroughCurrentJalaliMonthRial(now);

  /// Suggested daily spending allowance over the remaining days of this Jalali
  /// month based on [safeToSpendRial]. Returns `0` when non-positive.
  int dailySafeAllowanceRial(int totalBalanceRial, DateTime now) {
    final int safe = safeToSpendRial(totalBalanceRial, now);
    if (safe <= 0) return 0;
    return safe ~/ remainingJalaliDaysInMonth(now);
  }

  /// Finds the closest unlinked expense [BankTransaction] whose amount matches
  /// [item.amountRial] within ±4 calendar days of [item.dueDate].
  BankTransaction? findSuggestedTransaction(
    FinancialObligation item,
    List<BankTransaction> activeTransactions,
  ) {
    if (item.isPaid) return null;
    final Set<String> alreadyLinked = obligations
        .where((o) => o.linkedTransactionId != null)
        .map((o) => o.linkedTransactionId!)
        .toSet();

    BankTransaction? best;
    var bestDiff = 999999;
    final DateTime target = DateTime(
      item.dueDate.year,
      item.dueDate.month,
      item.dueDate.day,
    );

    for (final tx in activeTransactions) {
      if (tx.type != TransactionType.expense) continue;
      if (tx.amountRial != item.amountRial) continue;
      if (alreadyLinked.contains(tx.id)) continue;

      final DateTime txDay = DateTime(
        tx.occurredAt.year,
        tx.occurredAt.month,
        tx.occurredAt.day,
      );
      final int diff = (txDay.difference(target).inDays).abs();
      if (diff <= 4 && diff < bestDiff) {
        bestDiff = diff;
        best = tx;
      }
    }
    return best;
  }

  ObligationState copyWith({
    List<FinancialObligation>? obligations,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) => ObligationState(
    obligations: obligations ?? this.obligations,
    isLoading: isLoading ?? this.isLoading,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
  );

  @override
  List<Object?> get props => [obligations, isLoading, errorMessage];
}
