import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:siaheh/domain/entities/iranian_bank_registry.dart';

/// Round bank logo backed by the `persianlabs/icons` SVG set (MIT),
/// with a safe fallback icon for unknown or unmapped bank keys.
class BankLogo extends StatelessWidget {
  const BankLogo({super.key, required this.bankKey, this.size = 44});

  final String bankKey;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    if (bankKey == IranianBankRegistry.cashKey) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: scheme.secondary.withValues(alpha: 0.16),
          shape: BoxShape.circle,
          border: Border.all(color: scheme.secondary.withValues(alpha: 0.35)),
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.payments_rounded,
          size: size * 0.54,
          color: scheme.secondary,
        ),
      );
    }

    final bool hasLogo = IranianBankRegistry.hasLogo(bankKey);
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.16),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
      child: hasLogo
          ? SvgPicture.asset(
              'assets/icons/banks/$bankKey.svg',
              fit: BoxFit.contain,
              placeholderBuilder: (_) => Icon(
                Icons.account_balance_rounded,
                size: size * 0.52,
                color: Theme.of(context).colorScheme.primary,
              ),
            )
          : Icon(
              Icons.account_balance_rounded,
              size: size * 0.52,
              color: Theme.of(context).colorScheme.primary,
            ),
    );
  }
}
