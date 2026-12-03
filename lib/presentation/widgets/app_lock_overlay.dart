import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';
import 'package:siaheh/presentation/bloc/security/security_bloc.dart';

/// Full-screen Liquid Glass lock overlay obscuring all financial information
/// until the user completes local biometric / device-credential verification.
class AppLockOverlay extends StatelessWidget {
  const AppLockOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final SecurityState state = context.watch<SecurityBloc>().state;

    return PopScope(
      canPop: false,
      child: SiahehAmbientBackground(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: ColoredBox(
            color: isDark
                ? Colors.black.withValues(alpha: 0.45)
                : Colors.white.withValues(alpha: 0.35),
            child: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 380),
                    child: SiahehGlassCard(
                      radius: 28,
                      padding: const EdgeInsets.all(28),
                      borderColor: scheme.primary.withValues(alpha: 0.35),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: scheme.primary.withValues(alpha: 0.16),
                              border: Border.all(
                                color: scheme.primary.withValues(alpha: 0.45),
                                width: 1.5,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.fingerprint_rounded,
                              size: 40,
                              color: scheme.primary,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'سیاهه قفل است',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'برای مشاهده اطلاعات مالی، هویت خود را با اثرانگشت یا رمز گوشی تأیید کنید.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              height: 1.6,
                              color: scheme.onSurface.withValues(alpha: 0.72),
                            ),
                          ),
                          if (state.feedbackIsError &&
                              state.feedbackMessage != null) ...[
                            const SizedBox(height: 14),
                            Text(
                              state.feedbackMessage!,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.error,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          SiahehPrimaryGlassButton(
                            label: state.isAuthenticating
                                ? 'در حال بررسی...'
                                : 'باز کردن قفل',
                            icon: Icons.fingerprint_rounded,
                            enabled: !state.isAuthenticating,
                            onTap: () => context.read<SecurityBloc>().add(
                              const SecurityUnlockRequested(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
