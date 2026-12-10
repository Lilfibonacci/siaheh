import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:siaheh/core/theme/app_colors.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';
import 'package:siaheh/presentation/bloc/budget/budget_bloc.dart';
import 'package:siaheh/presentation/bloc/finance/finance_bloc.dart';
import 'package:siaheh/presentation/bloc/finance/finance_event.dart';
import 'package:siaheh/presentation/bloc/finance/finance_mapper.dart';
import 'package:siaheh/presentation/bloc/finance/finance_state.dart';
import 'package:siaheh/presentation/bloc/finance/finance_ui_models.dart';
import 'package:siaheh/presentation/bloc/obligation/obligation_bloc.dart';
import 'package:siaheh/presentation/bloc/pro/pro_bloc.dart';
import 'package:siaheh/presentation/bloc/security/security_bloc.dart';
import 'package:siaheh/presentation/widgets/account_card.dart';
import 'package:siaheh/presentation/widgets/add_obligation_sheet.dart';
import 'package:siaheh/presentation/widgets/balance_header_card.dart';
import 'package:siaheh/presentation/widgets/budget_bar_chart_card.dart';
import 'package:siaheh/presentation/widgets/budget_manage_sheet.dart';
import 'package:siaheh/presentation/widgets/expense_donut.dart';
import 'package:siaheh/presentation/widgets/jalali_period_picker.dart';
import 'package:siaheh/presentation/widgets/monthly_comparison_preview_card.dart';
import 'package:siaheh/presentation/widgets/section_header.dart';
import 'package:siaheh/presentation/widgets/upcoming_obligations_card.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({
    super.key,
    required this.onCategorySelected,
    required this.onOpenObligations,
    required this.onOpenComparison,
  });

  final void Function(String? categoryName, JalaliDateFilter monthFilter)
      onCategorySelected;
  final VoidCallback onOpenObligations;
  final VoidCallback onOpenComparison;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  JalaliDateFilter _selectedMonth = JalaliDateFilter.thisMonth();
  bool _pickingMonth = false;

  Future<void> _pickCustomMonth(FinanceMapper mapper) async {
    if (_pickingMonth) return;
    _pickingMonth = true;
    try {
      final JalaliDateFilter? picked = await showJalaliPeriodPickerSheet(
        context: context,
        title: 'انتخاب ماه و سال',
        initialFilter: _selectedMonth,
        countsByYearMonth: mapper.expenseCountsByYearMonth,
        allowAll: false,
        allowWholeYear: false,
        allowQuickRanges: false,
        itemUnitLabel: 'هزینه',
      );
      if (picked != null && mounted) {
        setState(() => _selectedMonth = picked);
      }
    } finally {
      _pickingMonth = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final FinanceState state = context.watch<FinanceBloc>().state;
    final FinanceMapper m = FinanceMapper.of(state);
    final List<UiAccount> accounts = m.accounts;
    final List<CategoryExpenseSlice> slices = m.expenseBreakdown(_selectedMonth);
    final BudgetState budgetState = context.watch<BudgetBloc>().state;
    final List<BudgetProgressItem> budgetItems = m.budgetProgress(
      budgetState.budgets,
      _selectedMonth,
    );
    final ObligationState obligationState = context.watch<ObligationBloc>().state;
    final DateTime now = DateTime.now();
    final int upcomingObligationsRial =
        obligationState.unpaidThroughCurrentJalaliMonthRial(now);
    final int remainingDaysInMonth =
        ObligationState.remainingJalaliDaysInMonth(now);
    final int total = accounts.fold(0, (s, a) => s + a.balanceRial);
    final UiMonthComparison monthComparison = m.compareMonths(
      JalaliDateFilter.thisMonth(now),
      JalaliDateFilter.lastMonth(now),
    );

    final bool hideAmounts = context.select<SecurityBloc, bool>(
      (b) => b.state.privacyModeEnabled,
    );

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: () async {
          context.read<FinanceBloc>().add(const FinanceSyncRequested());
        },
        child: ListView(
          padding: const EdgeInsets.only(
            bottom: SiahehGlass.floatingNavBottomInset,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Row(
                children: [
                  SiahehGlassCard(
                    width: 40,
                    height: 40,
                    shape: const LiquidOval(),
                    tintColor: AppColors.lime,
                    borderColor: theme.brightness == Brightness.dark
                        ? AppColors.lime.withValues(alpha: 0.30)
                        : AppColors.hairline(theme.brightness),
                    child: Center(
                      child: Icon(
                        Icons.account_balance_wallet_rounded,
                        color: theme.brightness == Brightness.dark
                            ? AppColors.lime
                            : AppColors.obsidian,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'سیاهه',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          m.currentJalaliMonthLabel,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary(theme.brightness),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (!state.hasPermission)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: SiahehPrimaryGlassButton(
                  onTap: () => context.read<FinanceBloc>().add(
                    const FinancePermissionRequested(),
                  ),
                  icon: Icons.lock_open_rounded,
                  label: 'دادن دسترسی پیامک برای تشخیص خودکار بانک‌ها',
                ),
              ),
            BalanceHeaderCard(
              totalRial: total,
              incomeRial: m.monthIncome,
              expenseRial: m.monthExpense,
              upcomingObligationsRial: upcomingObligationsRial,
              remainingDaysInMonth: remainingDaysInMonth,
              hidden: hideAmounts,
              onToggleHidden: () => context.read<SecurityBloc>().add(
                const SecurityPrivacyModeToggled(),
              ),
            ),
            const SectionHeader(title: 'حساب‌های من'),
            if (accounts.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SiahehGlassCard(
                  radius: 20,
                  padding: const EdgeInsets.all(18),
                  child: Text(
                    'هنوز حساب بانکی شناسایی نشده است. پس از دادن دسترسی پیامک، تمام بانک‌های شما به صورت خودکار تشخیص داده می‌شوند.',
                    style: theme.textTheme.bodySmall?.copyWith(height: 1.7),
                  ),
                ),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final double accountCardWidth =
                      ((constraints.maxWidth - 40 - 12) / 2).clamp(
                        136.0,
                        220.0,
                      );
                  return SizedBox(
                    height: 136,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: accounts.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (_, i) => AccountCard(
                        account: accounts[i],
                        width: accountCardWidth,
                        hideAmounts: hideAmounts,
                      ),
                    ),
                  );
                },
              ),
            if (state.transactions.isNotEmpty) ...[
              const SectionHeader(title: 'هزینه‌ها بر اساس دسته'),
              ExpenseDonut(
                selectedMonth: _selectedMonth,
                onMonthChanged: (month) =>
                    setState(() => _selectedMonth = month),
                onPickCustomMonth: () => _pickCustomMonth(m),
                slices: slices,
                hideAmounts: hideAmounts,
                onCategoryTap: (category) =>
                    widget.onCategorySelected(category, _selectedMonth),
              ),
              const SizedBox(height: 12),
              MonthlyComparisonPreviewCard(
                comparison: monthComparison,
                hideAmounts: hideAmounts,
                isPro: context.select<ProBloc, bool>((b) => b.state.isPro),
                onOpenComparison: widget.onOpenComparison,
              ),
            ],
            const SectionHeader(title: 'اقساط و چک‌ها'),
            UpcomingObligationsCard(
              hideAmounts: hideAmounts,
              onAddTap: () => showAddObligationSheet(context),
              onSeeAllTap: widget.onOpenObligations,
            ),
            const SectionHeader(title: 'بودجه ماهانه'),
            BudgetBarChartCard(
              selectedMonth: _selectedMonth,
              items: budgetItems,
              hideAmounts: hideAmounts,
              onManageTap: () => showBudgetManageSheet(context),
              onEditBudget: (categoryId) => showBudgetManageSheet(
                context,
                initialCategoryId: categoryId,
              ),
              onBudgetTap: (item) => widget.onCategorySelected(
                item.isOverall ? null : item.categoryId,
                _selectedMonth,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
