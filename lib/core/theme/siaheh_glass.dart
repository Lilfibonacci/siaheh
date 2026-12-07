import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:siaheh/core/theme/app_colors.dart';

/// Centralized Liquid Glass design tokens, primitives, and calm tonal backdrop
/// tailored for Siaheh's warm-graphite (dark) and warm-ivory (light) ledger.
class SiahehGlass {
  SiahehGlass._();

  /// Bottom clearance so scrollable lists clear the floating [GlassTabBar.bottom].
  static const double floatingNavBottomInset = 112.0;

  /// App-wide [GlassThemeData] passed to [LiquidGlassWidgets.wrap].
  static final GlassThemeData themeData = GlassThemeData(
    style: GlassStyle.ios27,
    dark: GlassThemeVariant(
      settings: GlassThemeSettings.ios27Dark.copyWith(
        glassColor: const Color(0x361C1A17),
        blur: 8,
        frost: 0,
        saturation: 1.18,
      ),
      glowColors: const GlassGlowColors(
        primary: AppColors.goldDarkTheme,
        secondary: AppColors.emeraldDark,
        success: AppColors.emeraldDark,
        danger: AppColors.crimsonDark,
        info: AppColors.transferDark,
        pressLight: Color(0x40D6B254),
      ),
    ),
    light: GlassThemeVariant(
      settings: GlassThemeSettings.ios27Light.copyWith(
        glassColor: const Color(0xB8FFFFFF),
        blur: 8,
        frost: 0,
        saturation: 1.22,
      ),
      glowColors: const GlassGlowColors(
        primary: AppColors.goldLightTheme,
        secondary: AppColors.emeraldLight,
        success: AppColors.emeraldLight,
        danger: AppColors.crimsonLight,
        info: AppColors.transferLight,
        pressLight: Color(0x339F7418),
      ),
    ),
  );

  /// Neutral smoked-glass settings for the primary [BalanceHeaderCard] hero.
  static LiquidGlassSettings heroCardSettings(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    if (isDark) {
      return const LiquidGlassSettings(
        glassColor: Color(0x661C1A17),
        blur: 6,
        frost: 0,
        thickness: 20,
        refractiveIndex: 1.18,
        saturation: 1.15,
        lightIntensity: 0.24,
        ambientStrength: 0.10,
        fresnelStrength: 0.24,
        rimLight: 0.56,
      );
    }
    return const LiquidGlassSettings(
      glassColor: Color(0xCCFFFFFF),
      blur: 6,
      frost: 0,
      thickness: 20,
      refractiveIndex: 1.18,
      saturation: 1.18,
      lightIntensity: 0.20,
      ambientStrength: 0.08,
      fresnelStrength: 0.22,
      rimLight: 0.85,
    );
  }

  /// Lightweight Liquid Glass shader settings for scrollable cards.
  static LiquidGlassSettings scrollCardSettings(
    Brightness brightness, {
    Color? tintColor,
  }) {
    final bool isDark = brightness == Brightness.dark;
    if (isDark) {
      return LiquidGlassSettings(
        glassColor: tintColor != null
            ? tintColor.withValues(alpha: 0.14)
            : const Color(0x9C1B1917),
        blur: 0,
        frost: 0,
        thickness: 16,
        refractiveIndex: 1.16,
        saturation: 1.15,
        lightIntensity: 0.24,
        ambientStrength: 0.08,
        fresnelStrength: 0.22,
        rimLight: 0.50,
      );
    }
    return LiquidGlassSettings(
      glassColor: tintColor != null
          ? tintColor.withValues(alpha: 0.12)
          : const Color(0xD6FFFFFF),
      blur: 0,
      frost: 0,
      thickness: 16,
      refractiveIndex: 1.16,
      saturation: 1.18,
      lightIntensity: 0.20,
      ambientStrength: 0.08,
      fresnelStrength: 0.20,
      rimLight: 0.85,
    );
  }

  /// Liquid Glass settings for interactive filter & selector chips.
  static LiquidGlassSettings chipSettings(
    Brightness brightness, {
    bool selected = false,
    Color? accent,
  }) {
    final bool isDark = brightness == Brightness.dark;
    final Color effectiveAccent =
        accent ?? (isDark ? AppColors.goldDarkTheme : AppColors.goldLightTheme);
    if (isDark) {
      return LiquidGlassSettings(
        glassColor: selected
            ? effectiveAccent.withValues(alpha: 0.24)
            : const Color(0x38201E1B),
        blur: 4,
        frost: 0,
        thickness: 14,
        refractiveIndex: 1.16,
        saturation: 1.15,
        lightIntensity: 0.20,
        rimLight: selected ? 0.65 : 0.42,
      );
    }
    return LiquidGlassSettings(
      glassColor: selected
          ? effectiveAccent.withValues(alpha: 0.18)
          : const Color(0xC2FFFFFF),
      blur: 4,
      frost: 0,
      thickness: 14,
      refractiveIndex: 1.16,
      saturation: 1.18,
      lightIntensity: 0.18,
      rimLight: selected ? 0.85 : 0.72,
    );
  }

  /// Liquid Glass settings for [GlassSearchBar] and [GlassTextField].
  static LiquidGlassSettings inputSettings(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    if (isDark) {
      return const LiquidGlassSettings(
        glassColor: Color(0x4D1B1917),
        blur: 6,
        frost: 0,
        thickness: 16,
        refractiveIndex: 1.16,
        saturation: 1.15,
        lightIntensity: 0.20,
        rimLight: 0.48,
      );
    }
    return const LiquidGlassSettings(
      glassColor: Color(0xD2FFFFFF),
      blur: 6,
      frost: 0,
      thickness: 16,
      refractiveIndex: 1.16,
      saturation: 1.18,
      lightIntensity: 0.18,
      rimLight: 0.82,
    );
  }

  /// Liquid Glass settings for small grouped panels.
  static LiquidGlassSettings cardSettings(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    if (isDark) {
      return const LiquidGlassSettings(
        glassColor: Color(0x381B1917),
        blur: 6,
        frost: 0,
        thickness: 18,
        refractiveIndex: 1.16,
        saturation: 1.15,
        lightIntensity: 0.20,
        ambientStrength: 0.08,
        rimLight: 0.46,
      );
    }
    return const LiquidGlassSettings(
      glassColor: Color(0xB8FFFFFF),
      blur: 6,
      frost: 0,
      thickness: 18,
      refractiveIndex: 1.16,
      saturation: 1.18,
      lightIntensity: 0.18,
      ambientStrength: 0.08,
      rimLight: 0.80,
    );
  }

  /// High-legibility frosted glass settings for modal [GlassSheet] & [GlassDialog].
  static LiquidGlassSettings sheetSettings(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    if (isDark) {
      return const LiquidGlassSettings(
        glassColor: Color(0xDE161513),
        blur: 14,
        frost: 0,
        thickness: 22,
        refractiveIndex: 1.14,
        saturation: 1.15,
        lightIntensity: 0.18,
        rimLight: 0.52,
      );
    }
    return const LiquidGlassSettings(
      glassColor: Color(0xEBF8F5EF),
      blur: 14,
      frost: 0,
      thickness: 22,
      refractiveIndex: 1.14,
      saturation: 1.18,
      lightIntensity: 0.16,
      rimLight: 0.84,
    );
  }

  /// Floating dock settings for [GlassTabBar.bottom].
  static LiquidGlassSettings tabBarSettings(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    if (isDark) {
      return const LiquidGlassSettings(
        glassColor: Color(0x66181614),
        blur: 10,
        frost: 0,
        thickness: 24,
        refractiveIndex: 1.18,
        saturation: 1.18,
        rimLight: 0.68,
        bodyShade: 0.18,
      );
    }
    return const LiquidGlassSettings(
      glassColor: Color(0xCCFFFFFF),
      blur: 10,
      frost: 0,
      thickness: 24,
      refractiveIndex: 1.18,
      saturation: 1.24,
      rimLight: 0.90,
    );
  }
}

/// Real Liquid Glass card running the lightweight SDF specular shader
/// with a quiet hairline border.
class SiahehGlassCard extends StatelessWidget {
  const SiahehGlassCard({
    super.key,
    required this.child,
    this.radius = 16,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.borderColor,
    this.tintColor,
    this.shape,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final Color? borderColor;
  final Color? tintColor;
  final LiquidShape? shape;

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    final LiquidShape effectiveShape =
        shape ?? LiquidRoundedSuperellipse(borderRadius: radius);

    final Widget card = RepaintBoundary(
      child: GlassContainer(
        useOwnLayer: true,
        quality: GlassQuality.standard,
        width: width,
        height: height,
        shape: effectiveShape,
        settings: SiahehGlass.scrollCardSettings(
          brightness,
          tintColor: tintColor,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: shape is LiquidOval
                ? null
                : BorderRadius.circular(radius),
            shape: shape is LiquidOval ? BoxShape.circle : BoxShape.rectangle,
            border: Border.all(
              color: borderColor ?? AppColors.hairline(brightness),
              width: 1,
            ),
          ),
          child: padding != null
              ? Padding(padding: padding!, child: child)
              : child,
        ),
      ),
    );

    if (margin != null) {
      return Padding(padding: margin!, child: card);
    }
    return card;
  }
}

/// Primary Liquid Glass CTA button with restrained brass-gold glass tint
/// and clear label contrast without neon glow.
class SiahehPrimaryGlassButton extends StatelessWidget {
  const SiahehPrimaryGlassButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.enabled = true,
    this.height = 48,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool enabled;
  final double height;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final Color foreground = isDark ? scheme.primary : AppColors.lightTextPrimary;

    final Widget button = GlassButton.custom(
      useOwnLayer: true,
      quality: GlassQuality.standard,
      width: fullWidth ? double.infinity : null,
      height: height,
      stretch: 0.10,
      enabled: enabled,
      label: label,
      shape: const LiquidRoundedSuperellipse(borderRadius: 14),
      tintColor: scheme.primary.withValues(alpha: isDark ? 0.24 : 0.20),
      glowColor: Colors.transparent,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: foreground),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: foreground,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return GlassInteractionSilence(child: button);
  }
}

/// Shared translucent Liquid Glass filter/selection chip.
class SiahehGlassChip extends StatelessWidget {
  const SiahehGlassChip({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
    this.onDeleted,
    this.icon,
    this.deleteIcon,
    this.accentColor,
    this.labelColor,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onDeleted;
  final Widget? icon;
  final Widget? deleteIcon;
  final Color? accentColor;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final Color accent = accentColor ?? scheme.primary;

    final Color resolvedTextColor =
        labelColor ??
        (selected
            ? (isDark
                  ? Color.lerp(accent, AppColors.darkTextPrimary, 0.35)!
                  : AppColors.lightTextPrimary)
            : scheme.onSurface.withValues(alpha: 0.86));

    return GlassChip(
      useOwnLayer: true,
      quality: GlassQuality.standard,
      settings: SiahehGlass.chipSettings(
        theme.brightness,
        selected: selected,
        accent: accent,
      ),
      icon: icon,
      iconSize: 16,
      iconColor: isDark
          ? Color.lerp(accent, AppColors.darkTextPrimary, 0.25)
          : accent,
      label: label,
      selected: selected,
      selectedColor: Colors.transparent,
      labelStyle: theme.textTheme.labelMedium?.copyWith(
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        color: resolvedTextColor,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      stretch: 0.12,
      onTap: onTap,
      onDeleted: onDeleted,
      deleteIcon:
          deleteIcon ??
          Icon(
            Icons.close_rounded,
            size: 16,
            color: isDark
                ? Color.lerp(accent, AppColors.darkTextPrimary, 0.35)
                : accent,
          ),
    );
  }
}

/// Calm tonal backdrop behind scaffolds so Liquid Glass surfaces refract cleanly
/// without distracting colorful blobs behind UI content.
class SiahehAmbientBackground extends StatelessWidget {
  const SiahehAmbientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: isDark
                    ? const [
                        Color(0xFF171512),
                        AppColors.darkBackground,
                        Color(0xFF0D0D0C),
                      ]
                    : const [
                        Color(0xFFFBF8F1),
                        AppColors.lightBackground,
                        Color(0xFFEFECE3),
                      ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
