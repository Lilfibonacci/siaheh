import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:siaheh/core/theme/app_colors.dart';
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
                      radius: 24,
                      padding: const EdgeInsets.all(24),
                      borderColor: AppColors.hairline(theme.brightness),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SiahehGlassCard(
                            width: 64,
                            height: 64,
                            shape: const LiquidOval(),
                            tintColor: AppColors.lime,
                            borderColor: isDark
                                ? AppColors.lime.withValues(alpha: 0.30)
                                : AppColors.hairline(theme.brightness),
                            child: Center(
                              child: Icon(
                                Icons.fingerprint_rounded,
                                size: 32,
                                color: isDark
                                    ? AppColors.lime
                                    : AppColors.obsidian,
                              ),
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
                            'برای مشاهده اطلاعات مالی، هویت خود را با اثرانگشت یا رمز گوشی تأیید کنید',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              height: 1.6,
                              color: AppColors.textSecondary(theme.brightness),
                            ),
                          ),
                          if (state.feedbackIsError &&
                              state.feedbackMessage != null) ...[
                            const SizedBox(height: 16),
                            Text(
                              state.feedbackMessage!,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.error,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          SiahehPrimaryGlassButton(
                            label: state.isAuthenticating
                                ? 'در حال بررسی'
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
