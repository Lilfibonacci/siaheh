import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:siaheh/core/theme/app_colors.dart';
import 'package:siaheh/core/theme/app_fonts.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';
import 'package:siaheh/core/utils/persian_format.dart';
import 'package:siaheh/domain/entities/bank_transaction.dart';
import 'package:siaheh/domain/entities/financial_obligation.dart';
import 'package:siaheh/presentation/bloc/finance/finance_bloc.dart';
import 'package:siaheh/presentation/bloc/finance/finance_mapper.dart';
import 'package:siaheh/presentation/bloc/obligation/obligation_bloc.dart';
import 'package:siaheh/presentation/bloc/security/security_bloc.dart';
import 'package:siaheh/presentation/widgets/add_obligation_sheet.dart';

enum _ObligationFilter { all, installment, cheque, paid }

/// Full-screen sub-page for managing monthly installments, cheques,
/// offline reminders, and SMS transaction matching.
class ObligationsScreen extends StatefulWidget {
  const ObligationsScreen({super.key});

  @override
  State<ObligationsScreen> createState() => _ObligationsScreenState();
}

class _ObligationsScreenState extends State<ObligationsScreen> {
  static const List<String> _months = [
    'فروردین',
    'اردیبهشت',
    'خرداد',
    'تیر',
    'مرداد',
    'شهریور',
    'مهر',
    'آبان',
    'آذر',
    'دی',
    'بهمن',
    'اسفند',
  ];

  _ObligationFilter _filter = _ObligationFilter.all;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
    final bool isDark = brightness == Brightness.dark;
    final DateTime now = DateTime.now();

    final ObligationState state = context.watch<ObligationBloc>().state;
    final List<BankTransaction> activeTxs = FinanceMapper.of(
      context.watch<FinanceBloc>().state,
    ).activeTransactions;
    final bool hideAmounts = context.select<SecurityBloc, bool>(
      (b) => b.state.privacyModeEnabled,
    );

    final int unpaidMonthRial = state.unpaidThroughCurrentJalaliMonthRial(now);
    final int totalUnpaidRial = state.unpaidObligations.fold(
      0,
      (s, o) => s + o.amountRial,
    );

    final List<FinancialObligation> filtered = state.obligations
        .where((item) => switch (_filter) {
          _ObligationFilter.all => true,
          _ObligationFilter.installment =>
            !item.isPaid && item.kind == ObligationKind.installment,
          _ObligationFilter.cheque =>
            !item.isPaid && item.kind == ObligationKind.cheque,
          _ObligationFilter.paid => item.isPaid,
        })
        .toList(growable: false);

    final double bottomInset = MediaQuery.paddingOf(context).bottom;

    return SiahehAmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                    child: Row(
                      children: [
                        SiahehGlassIconButton(
                          icon: Icons.arrow_forward_rounded,
                          label: 'بازگشت',
                          size: 40,
                          iconSize: 20,
                          onTap: () => Navigator.of(context).maybePop(),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'اقساط و چک‌ها',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                PersianFormat.digits(
                                  '${state.unpaidObligations.length} تعهد باز • یادآوری خودکار آفلاین',
                                ),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary(brightness),
                                  fontFeatures: AppFonts.tabularNumbers,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: SiahehGlassCard(
                            radius: 16,
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'تعهدات این ماه',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.textSecondary(brightness),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  hideAmounts
                                      ? '•••• تومان'
                                      : '${PersianFormat.toman(unpaidMonthRial)} تومان',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: isDark
                                        ? AppColors.lime
                                        : AppColors.obsidian,
                                    fontWeight: FontWeight.w600,
                                    fontFeatures: AppFonts.tabularNumbers,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SiahehGlassCard(
                            radius: 16,
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'کل مانده اقساط و چک',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.textSecondary(brightness),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  hideAmounts
                                      ? '•••• تومان'
                                      : '${PersianFormat.toman(totalUnpaidRial)} تومان',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontFeatures: AppFonts.tabularNumbers,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: GlassSegmentedControl(
                      useOwnLayer: true,
                      quality: GlassQuality.standard,
                      height: 40,
                      borderRadius: 14,
                      selectedIndex: _filter.index,
                      onSegmentSelected: (idx) => setState(
                        () => _filter = _ObligationFilter.values[idx],
                      ),
                      backgroundColor: isDark
                          ? AppColors.pureWhite.withValues(alpha: 0.06)
                          : AppColors.obsidian.withValues(alpha: 0.05),
                      indicatorColor: AppColors.lime.withValues(
                        alpha: isDark ? 0.90 : 0.92,
                      ),
                      selectedTextStyle: const TextStyle(
                        fontFamily: AppFonts.family,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0,
                        color: AppColors.obsidian,
                      ),
                      unselectedTextStyle: TextStyle(
                        fontFamily: AppFonts.family,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0,
                        color: AppColors.textSecondary(brightness),
                      ),
                      segments: const [
                        GlassSegment(label: 'همه'),
                        GlassSegment(label: 'اقساط'),
                        GlassSegment(label: 'چک‌ها'),
                        GlassSegment(label: 'پرداخت‌شده'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: filtered.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                'موردی در این بخش ثبت نشده است',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textSecondary(brightness),
                                ),
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: EdgeInsets.fromLTRB(
                              20,
                              4,
                              20,
                              96 + bottomInset,
                            ),
                            itemCount: filtered.length,
                            itemBuilder: (_, idx) {
                              final item = filtered[idx];
                              final suggestedTx = state.findSuggestedTransaction(
                                item,
                                activeTxs,
                              );
                              return _ObligationTile(
                                item: item,
                                now: now,
                                months: _months,
                                hideAmounts: hideAmounts,
                                suggestedTransaction: suggestedTx,
                                onTogglePaid: () =>
                                    context.read<ObligationBloc>().add(
                                      ObligationPaidToggled(
                                        id: item.id,
                                        isPaid: !item.isPaid,
                                        linkedTransactionId: !item.isPaid
                                            ? suggestedTx?.id
                                            : null,
                                      ),
                                    ),
                                onDelete: () => context
                                    .read<ObligationBloc>()
                                    .add(ObligationDeleted(item.id)),
                                onDeleteGroup: item.groupId == null
                                    ? null
                                    : () => context
                                          .read<ObligationBloc>()
                                          .add(
                                            ObligationGroupDeleted(
                                              item.groupId!,
                                            ),
                                          ),
                              );
                            },
                          ),
                  ),
                ],
              ),
              PositionedDirectional(
                end: 20,
                bottom: 20 + bottomInset,
                child: GlassButton.custom(
                  useOwnLayer: true,
                  height: 48,
                  shape: const LiquidRoundedSuperellipse(borderRadius: 16),
                  tintColor: AppColors.lime.withValues(alpha: 0.92),
                  glowColor: Colors.transparent,
                  label: 'ثبت قسط یا چک',
                  onTap: () => showAddObligationSheet(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.add_rounded,
                          size: 20,
                          color: AppColors.obsidian,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'ثبت قسط یا چک',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.obsidian,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ObligationTile extends StatelessWidget {
  const _ObligationTile({
    required this.item,
    required this.now,
    required this.months,
    required this.hideAmounts,
    required this.suggestedTransaction,
    required this.onTogglePaid,
    required this.onDelete,
    this.onDeleteGroup,
  });

  final FinancialObligation item;
  final DateTime now;
  final List<String> months;
  final bool hideAmounts;
  final BankTransaction? suggestedTransaction;
  final VoidCallback onTogglePaid;
  final VoidCallback onDelete;
  final VoidCallback? onDeleteGroup;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
    final bool isDark = brightness == Brightness.dark;
    final ObligationStatus status = item.statusAt(now);
    final int diff = item.daysUntilDue(now);
    final Jalali j = Jalali.fromDateTime(item.dueDate);
    final String dateText = PersianFormat.digits(
      '${j.day} ${months[j.month - 1]} ${j.year}',
    );

    final (String statusLabel, Color statusColor) = switch (status) {
      ObligationStatus.paid => (
        'پرداخت‌شده',
        isDark ? AppColors.emeraldDark : AppColors.emeraldLight,
      ),
      ObligationStatus.overdue => (
        PersianFormat.digits('${-diff} روز تأخیر'),
        isDark ? AppColors.crimsonDark : AppColors.crimsonLight,
      ),
      ObligationStatus.dueSoon when diff == 0 => (
        'سررسید امروز',
        isDark ? AppColors.amberDark : AppColors.amberLight,
      ),
      ObligationStatus.dueSoon => (
        PersianFormat.digits('$diff روز مانده'),
        isDark ? AppColors.amberDark : AppColors.amberLight,
      ),
      ObligationStatus.upcoming => (
        PersianFormat.digits('$diff روز مانده'),
        AppColors.textSecondary(brightness),
      ),
    };

    return SiahehGlassCard(
      radius: 16,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SiahehGlassCard(
                width: 36,
                height: 36,
                radius: 10,
                child: Center(
                  child: Icon(
                    item.kind == ObligationKind.cheque
                        ? Icons.receipt_rounded
                        : Icons.event_repeat_rounded,
                    size: 18,
                    color: AppColors.textSecondary(brightness),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              decoration: item.isPaid
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                        if (item.installmentNumber != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.lime.withValues(
                                alpha: isDark ? 0.16 : 0.36,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              PersianFormat.digits(
                                'قسط ${item.installmentNumber} از ${item.totalInstallments}',
                              ),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isDark
                                    ? AppColors.lime
                                    : AppColors.obsidian,
                                fontFeatures: AppFonts.tabularNumbers,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$dateText • $statusLabel',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: statusColor,
                        fontFeatures: AppFonts.tabularNumbers,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                hideAmounts
                    ? '•••• ت'
                    : '${PersianFormat.toman(item.amountRial)} ت',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: AppFonts.tabularNumbers,
                ),
              ),
            ],
          ),
          if (item.payee != null || item.chequeNumber != null) ...[
            const SizedBox(height: 8),
            Text(
              [
                if (item.payee != null) 'در وجه: ${item.payee}',
                if (item.chequeNumber != null)
                  'شماره چک: ${PersianFormat.digits(item.chequeNumber!)}',
              ].join(' • '),
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.textMuted(brightness),
                fontFeatures: AppFonts.tabularNumbers,
              ),
            ),
          ],
          if (suggestedTransaction != null) ...[
            const SizedBox(height: 8),
            SiahehGlassPillButton(
              icon: Icons.auto_awesome_rounded,
              label:
                  'تطبیق با پیامک بانکی: ${suggestedTransaction!.title}',
              accentLime: true,
              onTap: onTogglePaid,
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              SiahehGlassPillButton(
                icon: item.isPaid
                    ? Icons.replay_rounded
                    : Icons.check_circle_outline_rounded,
                label: item.isPaid ? 'بازگشت به پرداخت‌نشده' : 'ثبت پرداخت',
                accentLime: !item.isPaid,
                onTap: onTogglePaid,
              ),
              const Spacer(),
              if (onDeleteGroup != null) ...[
                SiahehGlassPillButton(
                  label: 'حذف کل اقساط',
                  onTap: onDeleteGroup!,
                ),
                const SizedBox(width: 8),
              ],
              SiahehGlassIconButton(
                icon: Icons.delete_outline_rounded,
                label: 'حذف مورد',
                size: 32,
                iconSize: 16,
                iconColor: AppColors.textMuted(brightness),
                onTap: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
