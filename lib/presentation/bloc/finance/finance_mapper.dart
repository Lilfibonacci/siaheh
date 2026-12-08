import 'package:shamsi_date/shamsi_date.dart';
import 'package:siaheh/domain/entities/bank_sms_message.dart';
import 'package:siaheh/domain/entities/bank_transaction.dart';
import 'package:siaheh/domain/entities/category_budget.dart';
import 'package:siaheh/domain/entities/iranian_bank_registry.dart';
import 'package:siaheh/domain/entities/sms_sender.dart';
import 'package:siaheh/presentation/bloc/finance/finance_state.dart';
import 'package:siaheh/presentation/bloc/finance/finance_ui_models.dart';
import 'package:siaheh/core/utils/persian_format.dart';

/// O(N)-indexed mapper from [FinanceState] into presentation view models.
///
/// Automatically hides items belonging to user-disabled senders, folds
/// fallback `'اصلی'` accounts into a bank's real numbered account, merges
/// user custom categories, and caches derived lookups so widgets never perform
/// quadratic scans during build.
class FinanceMapper {
  FinanceMapper(this.state);

  static final Expando<FinanceMapper> _cache = Expando<FinanceMapper>();

  /// Returns a cached [FinanceMapper] for an immutable [FinanceState] instance
  /// so tab switches, search typing, filter taps, and chart interactions never
  /// recompute O(N) aggregations from scratch.
  static FinanceMapper of(FinanceState state) =>
      _cache[state] ??= FinanceMapper(state);

  final FinanceState state;
  final Map<JalaliDateFilter, List<CategoryExpenseSlice>> _breakdownCache = {};

  late final DateTime _now = DateTime.now();
  late final DateTime _dayStart = DateTime(_now.year, _now.month, _now.day);
  late final Jalali _nowJalali = Jalali.fromDateTime(_now);

  static UiBank bank(String key) {
    final info = IranianBankRegistry.byKey(key);
    return UiBank(key: info.key, name: info.name);
  }

  /// Built-in + user-created custom categories.
  late final List<UiCategory> allCategories =
      AppCategories.mergeWithCustom(state.customCategories);

  UiCategory categoryOf(String? id) =>
      AppCategories.byName(id, custom: state.customCategories);

  String get currentJalaliMonthLabel =>
      PersianFormat.digits('${_nowJalali.formatter.mN} ${_nowJalali.year}');

  late final List<SmsSender> _disabledSenders = state.senders
      .where((s) => !s.enabled)
      .toList(growable: false);

  /// Active (non-disabled) domain transactions, newest first.
  late final List<BankTransaction> activeTransactions = () {
    final disabled = _disabledSenders;
    if (disabled.isEmpty) return state.transactions;
    return state.transactions
        .where((t) => !disabled.any((s) => s.matchesAddress(t.senderNumber)))
        .toList(growable: false);
  }();

  /// Active (non-disabled) domain bank SMS messages, newest first.
  late final List<BankSmsMessage> activeBankMessages = () {
    final disabled = _disabledSenders;
    if (disabled.isEmpty) return state.bankMessages;
    return state.bankMessages
        .where((m) => !disabled.any((s) => s.matchesAddress(m.senderAddress)))
        .toList(growable: false);
  }();

  String resolveBankKey(BankTransaction tx) {
    if (tx.bankKey != IranianBankRegistry.unknownKey && tx.bankKey.isNotEmpty) {
      return tx.bankKey;
    }
    for (final s in state.senders) {
      if (s.matchesAddress(tx.senderNumber)) return s.bankKey;
    }
    return IranianBankRegistry.unknownKey;
  }

  /// Primary numbered account key per bank (newest first), used to fold
  /// fallback `'اصلی'` transactions into the bank's real account instead of
  /// showing a duplicate zero-balance `حساب اصلی` card.
  late final Map<String, String> _primaryNumberedAccountKeyByBank = () {
    final map = <String, String>{};
    for (final t in activeTransactions) {
      if (t.accountNumber == BankTransaction.defaultAccountLabel) continue;
      final bKey = resolveBankKey(t);
      map.putIfAbsent(bKey, () => t.accountKey);
    }
    return map;
  }();

  String _canonicalAccountKey(BankTransaction t) {
    if (t.accountNumber == BankTransaction.defaultAccountLabel) {
      final primary = _primaryNumberedAccountKeyByBank[resolveBankKey(t)];
      if (primary != null) return primary;
    }
    return t.accountKey;
  }

  /// Single O(N) pass building all accounts keyed by canonical account key.
  late final Map<String, UiAccount> _accountsByKey = () {
    final latestByKey = <String, BankTransaction>{};
    final balanceByKey = <String, int>{};

    for (final t in activeTransactions) {
      if (t.bankKey == IranianBankRegistry.cashKey) continue;
      final k = _canonicalAccountKey(t);
      final existing = latestByKey[k];
      if (existing == null ||
          (existing.accountNumber == BankTransaction.defaultAccountLabel &&
              t.accountNumber != BankTransaction.defaultAccountLabel)) {
        latestByKey[k] = t;
      }
      if (t.balanceRial != null && !balanceByKey.containsKey(k)) {
        balanceByKey[k] = t.balanceRial!;
      }
    }

    return {
      for (final e in latestByKey.entries)
        e.key: UiAccount(
          accountKey: e.key,
          bank: bank(resolveBankKey(e.value)),
          last4: e.value.accountDisplaySuffix,
          balanceRial: balanceByKey[e.key] ?? 0,
        ),
    };
  }();

  /// O(1) transaction lookup map for linking bank messages to transactions.
  late final Map<String, BankTransaction> _txById = {
    for (final t in activeTransactions) t.id: t,
  };

  /// Single O(M) pass counting active messages per bank key.
  late final Map<String, int> _messageCountsByBankKey = () {
    final counts = <String, int>{};
    for (final m in activeBankMessages) {
      counts[m.bankKey] = (counts[m.bankKey] ?? 0) + 1;
    }
    return counts;
  }();

  int messageCountForBank(String bankKey) =>
      _messageCountsByBankKey[bankKey] ?? 0;

  /// O(1) lookup returning the [UiTransaction] for [id], or `null`.
  UiTransaction? transactionUiById(String? id) {
    if (id == null) return null;
    final tx = _txById[id];
    return tx == null ? null : toUi(tx);
  }

  /// All distinct accounts across all banks, keyed by canonical account key.
  late final List<UiAccount> accounts =
      _accountsByKey.values.toList(growable: false);

  /// Distinct banks that appear in the user's detected bank SMS messages.
  late final List<UiBank> detectedBanks = () {
    final keys = <String>{
      ..._messageCountsByBankKey.keys,
      for (final a in accounts) a.bank.key,
    };
    return keys.map(bank).toList()..sort((a, b) => a.name.compareTo(b.name));
  }();

  /// Filter options for [TransactionsTab]: all detected banks plus `'نقدی / دستی'`
  /// whenever any manual cash transaction exists.
  late final List<UiBank> transactionFilterBanks = () {
    final hasCash = activeTransactions.any(
      (t) => t.bankKey == IranianBankRegistry.cashKey,
    );
    if (!hasCash) return detectedBanks;
    return List<UiBank>.unmodifiable([
      ...detectedBanks,
      bank(IranianBankRegistry.cashKey),
    ]);
  }();

  /// Converts only the first [limit] transactions (fast path for HomeTab).
  List<UiTransaction> recentTransactions(int limit) =>
      activeTransactions.take(limit).map(toUi).toList(growable: false);

  late final List<UiTransaction> transactions =
      activeTransactions.map(toUi).toList(growable: false);

  UiAccount _accountForTx(BankTransaction t) {
    final key = _canonicalAccountKey(t);
    return _accountsByKey[key] ??
        UiAccount(
          accountKey: key,
          bank: bank(resolveBankKey(t)),
          last4: t.accountDisplaySuffix,
          balanceRial: t.balanceRial ?? 0,
        );
  }

  UiTransaction toUi(BankTransaction t) {
    final (dateLabel, timeLabel) = _formatDateTime(t.occurredAt);
    final defaultTitle = switch (t.type) {
      TransactionType.income => 'واریز به حساب',
      TransactionType.expense => 'برداشت از حساب',
      TransactionType.transfer => 'انتقال بین حساب‌ها',
    };
    return UiTransaction(
      id: t.id,
      title: t.title ?? defaultTitle,
      amountRial: t.amountRial,
      type: switch (t.type) {
        TransactionType.income => UiTxType.income,
        TransactionType.expense => UiTxType.expense,
        TransactionType.transfer => UiTxType.transfer,
      },
      category: t.categoryId != null
          ? categoryOf(t.categoryId)
          : (t.type == TransactionType.transfer
              ? AppCategories.transfer
              : AppCategories.other),
      account: _accountForTx(t),
      dateLabel: dateLabel,
      timeLabel: timeLabel,
      rawBody: t.rawBody,
      merchantName: t.merchantName,
      needsReview: t.needsReview,
      isAutoTransfer: t.linkedTransferId != null,
    );
  }

  late final List<UiBankMessage> bankMessages =
      activeBankMessages.map(toUiMessage).toList(growable: false);

  UiBankMessage toUiMessage(BankSmsMessage m) {
    final (dateLabel, timeLabel) = _formatDateTime(m.receivedAt);
    return UiBankMessage(
      id: m.id,
      bank: bank(m.bankKey),
      senderAddress: m.senderAddress,
      body: m.body,
      kind: m.kind,
      dateLabel: dateLabel,
      timeLabel: timeLabel,
      transactionId: m.transactionId,
    );
  }

  List<BankTransaction> transactionsInFilter(JalaliDateFilter filter) {
    if (!filter.isActive) return activeTransactions;
    final (start, end) = filter.bounds(now: _now);
    final list = <BankTransaction>[];
    for (final t in activeTransactions) {
      if (start != null && t.occurredAt.isBefore(start)) continue;
      if (end != null && !t.occurredAt.isBefore(end)) continue;
      list.add(t);
    }
    return list;
  }

  /// Counts of active expense transactions grouped by Jalali `{year: {month: count}}`.
  late final Map<int, Map<int, int>> expenseCountsByYearMonth = () {
    final map = <int, Map<int, int>>{};
    for (final t in activeTransactions) {
      if (t.type != TransactionType.expense) continue;
      final j = Jalali.fromDateTime(t.occurredAt);
      final months = map.putIfAbsent(j.year, () => <int, int>{});
      months[j.month] = (months[j.month] ?? 0) + 1;
    }
    return map;
  }();

  /// Counts of all active transactions grouped by Jalali `{year: {month: count}}`.
  late final Map<int, Map<int, int>> transactionCountsByYearMonth = () {
    final map = <int, Map<int, int>>{};
    for (final t in activeTransactions) {
      final j = Jalali.fromDateTime(t.occurredAt);
      final months = map.putIfAbsent(j.year, () => <int, int>{});
      months[j.month] = (months[j.month] ?? 0) + 1;
    }
    return map;
  }();

  /// Counts of active bank messages grouped by Jalali `{year: {month: count}}`.
  late final Map<int, Map<int, int>> messageCountsByYearMonth = () {
    final map = <int, Map<int, int>>{};
    for (final m in activeBankMessages) {
      final j = Jalali.fromDateTime(m.receivedAt);
      final months = map.putIfAbsent(j.year, () => <int, int>{});
      months[j.month] = (months[j.month] ?? 0) + 1;
    }
    return map;
  }();

  late final List<BankTransaction> _thisMonth =
      transactionsInFilter(JalaliDateFilter.thisMonth(_now));

  /// Monthly income excluding internal transfers.
  late final int monthIncome = _thisMonth
      .where((t) => t.type == TransactionType.income)
      .fold(0, (s, t) => s + t.amountRial);

  /// Monthly expense excluding internal transfers.
  late final int monthExpense = _thisMonth
      .where((t) => t.type == TransactionType.expense)
      .fold(0, (s, t) => s + t.amountRial);

  /// Aggregated expense slices for [filter], sorted largest-first (cached).
  List<CategoryExpenseSlice> expenseBreakdown(JalaliDateFilter filter) {
    final cached = _breakdownCache[filter];
    if (cached != null) return cached;

    final txs = transactionsInFilter(filter);
    final amounts = <UiCategory, int>{};
    final counts = <UiCategory, int>{};
    var total = 0;

    for (final t in txs) {
      if (t.type != TransactionType.expense) continue;
      final cat = categoryOf(t.categoryId);
      amounts[cat] = (amounts[cat] ?? 0) + t.amountRial;
      counts[cat] = (counts[cat] ?? 0) + 1;
      total += t.amountRial;
    }

    if (total <= 0) {
      _breakdownCache[filter] = const [];
      return const [];
    }

    final slices = [
      for (final e in amounts.entries)
        CategoryExpenseSlice(
          category: e.key,
          amountRial: e.value,
          transactionCount: counts[e.key] ?? 0,
          percentage: (e.value * 100.0) / total,
        ),
    ]..sort((a, b) => b.amountRial.compareTo(a.amountRial));

    _breakdownCache[filter] = slices;
    return slices;
  }

  /// Computes spent vs. limit progress for all user-defined [budgets] within
  /// [monthFilter]. Overall monthly budget (if any) appears first, followed by
  /// category budgets ordered by highest spending ratio first.
  List<BudgetProgressItem> budgetProgress(
    List<CategoryBudget> budgets,
    JalaliDateFilter monthFilter,
  ) {
    if (budgets.isEmpty) return const [];

    final slices = expenseBreakdown(monthFilter);
    final spentByCategory = <String, int>{
      for (final s in slices) s.category.name: s.amountRial,
    };
    final totalSpent = slices.fold<int>(0, (sum, s) => sum + s.amountRial);

    final items = <BudgetProgressItem>[];
    for (final b in budgets) {
      if (b.limitRial <= 0) continue;
      final spent = b.isOverall
          ? totalSpent
          : (spentByCategory[b.categoryId] ?? 0);
      final ratio = spent / b.limitRial;
      final status = ratio >= CategoryBudget.exceededThreshold
          ? BudgetStatus.exceeded
          : (ratio >= CategoryBudget.warningThreshold
                ? BudgetStatus.warning
                : BudgetStatus.safe);

      items.add(
        BudgetProgressItem(
          categoryId: b.categoryId,
          label: b.isOverall ? 'سقف کل ماه' : b.categoryId,
          isOverall: b.isOverall,
          category: b.isOverall ? null : categoryOf(b.categoryId),
          spentRial: spent,
          limitRial: b.limitRial,
          ratio: ratio,
          percent: (ratio * 100).round(),
          status: status,
        ),
      );
    }

    items.sort((a, b) {
      if (a.isOverall != b.isOverall) {
        return a.isOverall ? -1 : 1;
      }
      final ratioCmp = b.ratio.compareTo(a.ratio);
      if (ratioCmp != 0) return ratioCmp;
      final spentCmp = b.spentRial.compareTo(a.spentRial);
      if (spentCmp != 0) return spentCmp;
      return a.label.compareTo(b.label);
    });

    return List<BudgetProgressItem>.unmodifiable(items);
  }

  late final List<UiSender> senders = () {
    final countsByCanonical = <String, int>{};
    for (final m in state.bankMessages) {
      final canonical = SmsSender.canonicalAddress(m.senderAddress);
      countsByCanonical[canonical] = (countsByCanonical[canonical] ?? 0) + 1;
    }

    return state.senders.map((SmsSender s) {
      final canonical = SmsSender.canonicalAddress(s.number);
      return UiSender(
        number: s.number,
        bank: bank(s.bankKey),
        enabled: s.enabled,
        autoDetected: s.autoDetected,
        messageCount: countsByCanonical[canonical] ?? 0,
      );
    }).toList(growable: false);
  }();

  /// Computes income, expense, net cashflow, and savings rate for a single
  /// Jalali `(year, month)`.
  UiMonthlySummary monthlySummary(int year, int month) {
    final filter = JalaliDateFilter.month(year: year, month: month);
    final txs = transactionsInFilter(filter);
    var income = 0;
    var expense = 0;
    for (final t in txs) {
      if (t.type == TransactionType.income) {
        income += t.amountRial;
      } else if (t.type == TransactionType.expense) {
        expense += t.amountRial;
      }
    }
    final int net = income - expense;
    final double? savingsRate = income > 0 ? ((net * 100.0) / income) : null;

    return UiMonthlySummary(
      year: year,
      month: month,
      label: filter.label,
      shortMonthName: JalaliDateFilter.persianMonthNames[month - 1],
      incomeRial: income,
      expenseRial: expense,
      netRial: net,
      savingsRatePercent: savingsRate,
      transactionCount: txs.length,
    );
  }

  /// Chronological list of monthly income/expense summaries ending at the
  /// current Jalali month (covering [months] months, default 6).
  List<UiMonthlySummary> monthlyTrend({int months = 6}) {
    final int count = months.clamp(1, 24);
    final List<UiMonthlySummary> list = <UiMonthlySummary>[];
    var cursor = JalaliDateFilter.thisMonth(_now);
    for (var i = 0; i < count; i++) {
      list.add(monthlySummary(cursor.year!, cursor.month!));
      cursor = cursor.previousMonth();
    }
    return List<UiMonthlySummary>.unmodifiable(list.reversed);
  }

  static double? _percentChange(int current, int previous) {
    if (previous <= 0) return null;
    return ((current - previous) * 100.0) / previous;
  }

  /// Compares primary month [monthA] against reference month [monthB],
  /// returning overall deltas, sorted per-category changes, and concise
  /// deterministic Persian insights generated purely offline.
  UiMonthComparison compareMonths(
    JalaliDateFilter monthA,
    JalaliDateFilter monthB,
  ) {
    final JalaliDateFilter effA = monthA.kind == JalaliFilterKind.month
        ? monthA
        : JalaliDateFilter.thisMonth(_now);
    final JalaliDateFilter effB = monthB.kind == JalaliFilterKind.month
        ? monthB
        : JalaliDateFilter.lastMonth(_now);

    final summaryA = monthlySummary(effA.year!, effA.month!);
    final summaryB = monthlySummary(effB.year!, effB.month!);

    final Map<UiCategory, int> mapA = {
      for (final s in expenseBreakdown(effA)) s.category: s.amountRial,
    };
    final Map<UiCategory, int> mapB = {
      for (final s in expenseBreakdown(effB)) s.category: s.amountRial,
    };

    final Set<UiCategory> categories = {...mapA.keys, ...mapB.keys};
    final List<UiCategoryDelta> deltas = [
      for (final cat in categories)
        UiCategoryDelta(
          category: cat,
          currentRial: mapA[cat] ?? 0,
          previousRial: mapB[cat] ?? 0,
          deltaRial: (mapA[cat] ?? 0) - (mapB[cat] ?? 0),
          deltaPercent: _percentChange(mapA[cat] ?? 0, mapB[cat] ?? 0),
        ),
    ]..sort(
      (a, b) => b.deltaRial.abs().compareTo(a.deltaRial.abs()),
    );

    final int expenseDelta = summaryA.expenseRial - summaryB.expenseRial;
    final double? expensePct = _percentChange(
      summaryA.expenseRial,
      summaryB.expenseRial,
    );
    final int incomeDelta = summaryA.incomeRial - summaryB.incomeRial;
    final double? incomePct = _percentChange(
      summaryA.incomeRial,
      summaryB.incomeRial,
    );

    final List<String> insights = <String>[];
    if (expensePct != null) {
      final int roundedPct = expensePct.abs().round();
      if (expenseDelta > 0) {
        insights.add(
          PersianFormat.digits(
            'مخارج ${effA.compactLabel(_now)} نسبت به ${effB.compactLabel(_now)} $roundedPct٪ افزایش داشته است (${PersianFormat.toman(expenseDelta)} ت بیشتر)',
          ),
        );
      } else if (expenseDelta < 0) {
        insights.add(
          PersianFormat.digits(
            'مخارج ${effA.compactLabel(_now)} نسبت به ${effB.compactLabel(_now)} $roundedPct٪ کاهش یافته است (${PersianFormat.toman(expenseDelta.abs())} ت صرفه‌جویی)',
          ),
        );
      } else {
        insights.add(
          'مخارج ${effA.compactLabel(_now)} دقیقاً برابر با ${effB.compactLabel(_now)} است',
        );
      }
    } else if (summaryA.expenseRial > 0 && summaryB.expenseRial == 0) {
      insights.add(
        'در ${effB.compactLabel(_now)} هزینه‌ای برای مقایسه ثبت نشده است',
      );
    }

    if (deltas.isNotEmpty) {
      final top = deltas.first;
      if (top.deltaRial > 0) {
        insights.add(
          'بیشترین رشد هزینه در «${top.category.name}» با ${PersianFormat.toman(top.deltaRial)} تومان افزایش',
        );
      } else if (top.deltaRial < 0) {
        insights.add(
          'بیشترین کاهش هزینه در «${top.category.name}» با ${PersianFormat.toman(top.deltaRial.abs())} تومان صرفه‌جویی',
        );
      }
    }

    if (summaryA.savingsRatePercent != null) {
      final int rate = summaryA.savingsRatePercent!.round();
      if (rate >= 0) {
        insights.add(
          PersianFormat.digits(
            'نرخ پس‌انداز در ${effA.compactLabel(_now)}: $rate٪ از درآمد ماهانه',
          ),
        );
      } else {
        insights.add(
          PersianFormat.digits(
            'در ${effA.compactLabel(_now)} مخارج ${rate.abs()}٪ بیشتر از درآمد ماه بوده است',
          ),
        );
      }
    }

    return UiMonthComparison(
      monthA: effA,
      monthB: effB,
      summaryA: summaryA,
      summaryB: summaryB,
      expenseDeltaRial: expenseDelta,
      expenseDeltaPercent: expensePct,
      incomeDeltaRial: incomeDelta,
      incomeDeltaPercent: incomePct,
      categoryDeltas: List<UiCategoryDelta>.unmodifiable(deltas),
      insights: List<String>.unmodifiable(insights),
    );
  }

  (String dateLabel, String timeLabel) _formatDateTime(DateTime dt) {
    final txDay = DateTime(dt.year, dt.month, dt.day);
    final diff = _dayStart.difference(txDay).inDays;
    final String dateLabel;
    if (diff == 0) {
      dateLabel = 'امروز';
    } else if (diff == 1) {
      dateLabel = 'دیروز';
    } else {
      final j = Jalali.fromDateTime(dt);
      dateLabel = j.year == _nowJalali.year
          ? '${j.day} ${j.formatter.mN}'
          : '${j.day} ${j.formatter.mN} ${j.year}';
    }
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return (PersianFormat.digits(dateLabel), PersianFormat.digits('$hh:$mm'));
  }
}
