import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:siaheh/core/theme/app_colors.dart';
import 'package:siaheh/core/theme/app_fonts.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';
import 'package:siaheh/core/utils/persian_format.dart';
import 'package:siaheh/domain/entities/financial_obligation.dart';
import 'package:siaheh/presentation/bloc/obligation/obligation_bloc.dart';

/// Compact Liquid Glass summary card on HomeTab showing upcoming installments
/// and cheques with countdown badges and one-tap completion.
class UpcomingObligationsCard extends StatelessWidget {
  const UpcomingObligationsCard({
    super.key,
    required this.onAddTap,
    required this.onSeeAllTap,
    this.hideAmounts = false,
  });

  final VoidCallback onAddTap;
  final VoidCallback onSeeAllTap;
  final bool hideAmounts;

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

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Brightness brightness = theme.brightness;
    final bool isDark = brightness == Brightness.dark;

    final ObligationState state = context.watch<ObligationBloc>().state;
    final DateTime now = DateTime.now();
    final List<FinancialObligation> unpaid = state.unpaidObligations;
    final int overdue = state.overdueCount(now);
    final int dueSoon = state.dueSoonCount(now);
    final List<FinancialObligation> preview = unpaid.take(3).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SiahehGlassCard(
        radius: 20,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.event_note_rounded,
                  size: 16,
                  color: AppColors.textSecondary(brightness),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    unpaid.isEmpty
                        ? 'بدون قسط یا چک باز'
                        : PersianFormat.digits(
                            '${unpaid.length} تعهد باز${overdue > 0 ? ' • $overdue عقب‌افتاده' : (dueSoon > 0 ? ' • $dueSoon نزدیک سررسید' : '')}',
                          ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: overdue > 0
                          ? scheme.error
                          : AppColors.textSecondary(brightness),
                      fontWeight: FontWeight.w500,
                      fontFeatures: AppFonts.tabularNumbers,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SiahehGlassPillButton(
                  label: unpaid.isEmpty ? 'ثبت' : 'همه',
                  accentLime: true,
                  onTap: unpaid.isEmpty ? onAddTap : onSeeAllTap,
                ),
              ],
            ),
            if (preview.isEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'اقساط ماهانه و سررسید چک‌ها را ثبت کنید تا پیش از موعد یادآور محلی بگیرید و پول آزاد قابل خرج محاسبه شود.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary(brightness),
                  height: 1.55,
                ),
              ),
            ] else ...[
              const SizedBox(height: 12),
              Divider(height: 1, color: AppColors.hairline(brightness)),
              const SizedBox(height: 8),
              for (final item in preview) ...[
                _ObligationPreviewRow(
                  item: item,
                  now: now,
                  isDark: isDark,
                  hideAmounts: hideAmounts,
                  months: _months,
                  onTogglePaid: () => context.read<ObligationBloc>().add(
                    ObligationPaidToggled(id: item.id, isPaid: true),
                  ),
                  onTap: onSeeAllTap,
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _ObligationPreviewRow extends StatelessWidget {
  const _ObligationPreviewRow({
    required this.item,
    required this.now,
    required this.isDark,
    required this.hideAmounts,
    required this.months,
    required this.onTogglePaid,
    required this.onTap,
  });

  final FinancialObligation item;
  final DateTime now;
  final bool isDark;
  final bool hideAmounts;
  final List<String> months;
  final VoidCallback onTogglePaid;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
    final ObligationStatus status = item.statusAt(now);
    final int diff = item.daysUntilDue(now);
    final Jalali j = Jalali.fromDateTime(item.dueDate);
    final String dateText = PersianFormat.digits(
      '${j.day} ${months[j.month - 1]}',
    );
    final String dueLabel = switch (status) {
      ObligationStatus.overdue => PersianFormat.digits('${-diff} روز تأخیر'),
      ObligationStatus.dueSoon when diff == 0 => 'سررسید امروز',
      ObligationStatus.dueSoon when diff == 1 => 'فردا',
      _ => PersianFormat.digits('$diff روز مانده'),
    };
    final Color statusColor = switch (status) {
      ObligationStatus.overdue =>
        isDark ? AppColors.crimsonDark : AppColors.crimsonLight,
      ObligationStatus.dueSoon =>
        isDark ? AppColors.amberDark : AppColors.amberLight,
      ObligationStatus.paid =>
        isDark ? AppColors.emeraldDark : AppColors.emeraldLight,
      ObligationStatus.upcoming => AppColors.textSecondary(brightness),
    };

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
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
                  Text(
                    item.installmentNumber != null
                        ? PersianFormat.digits(
                            '${item.title} (${item.installmentNumber}/${item.totalInstallments})',
                          )
                        : item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$dateText • $dueLabel',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: statusColor,
                      fontFeatures: AppFonts.tabularNumbers,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              hideAmounts
                  ? '••••'
                  : '${PersianFormat.toman(item.amountRial)} ت',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: AppFonts.tabularNumbers,
              ),
            ),
            const SizedBox(width: 8),
            SiahehGlassIconButton(
              icon: Icons.check_rounded,
              label: 'تأیید پرداخت',
              size: 32,
              iconSize: 16,
              iconColor: isDark ? AppColors.lime : AppColors.obsidian,
              tintColor: AppColors.lime.withValues(alpha: isDark ? 0.16 : 0.36),
              onTap: onTogglePaid,
            ),
          ],
        ),
      ),
    );
  }
}
