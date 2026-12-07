import 'package:flutter/material.dart';
import 'package:siaheh/core/theme/app_colors.dart';
import 'package:siaheh/core/theme/app_fonts.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';
import 'package:siaheh/core/utils/persian_format.dart';
import 'package:siaheh/presentation/bloc/finance/finance_ui_models.dart';
import 'package:siaheh/presentation/widgets/bank_logo.dart';

class AccountCard extends StatelessWidget {
  const AccountCard({
    super.key,
    required this.account,
    this.width = 160,
    this.hideAmounts = false,
  });

  static final RegExp _fourDigits = RegExp(r'^\d{4}$');

  final UiAccount account;
  final double width;
  final bool hideAmounts;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color mutedColor = AppColors.textSecondary(theme.brightness);
    final bool isDigits = _fourDigits.hasMatch(account.last4);
    final String formattedLast4 = PersianFormat.digits(account.last4);
    final TextStyle? subtitleStyle = theme.textTheme.labelSmall?.copyWith(
      color: mutedColor,
      fontFeatures: AppFonts.tabularNumbers,
    );

    return SiahehGlassCard(
      width: width,
      radius: 16,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              BankLogo(bankKey: account.bank.key, size: 32),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  account.bank.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isDigits ? 'حساب •••• ' : 'حساب ',
                style: subtitleStyle,
              ),
              Flexible(
                child: Text(
                  formattedLast4,
                  textDirection: TextDirection.ltr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: subtitleStyle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    hideAmounts
                        ? '••••••'
                        : PersianFormat.toman(account.balanceRial),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: AppFonts.tabularNumbers,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                'تومان',
                style: theme.textTheme.labelSmall?.copyWith(color: mutedColor),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
