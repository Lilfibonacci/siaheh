import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:siaheh/core/theme/app_colors.dart';

/// Centralized Liquid Glass design tokens, reusable 100%-glass primitives, and
/// ambient refraction backdrop tailored for `#0B0B0C` • `#FFFFFF` • `#C6F432`.
class SiahehGlass {
  SiahehGlass._();

  /// Bottom clearance so scrollable lists clear the floating [GlassTabBar.bottom].
  static const double floatingNavBottomInset = 112.0;

  /// App-wide [GlassThemeData] passed to [LiquidGlassWidgets.wrap].
  static final GlassThemeData themeData = GlassThemeData(
    style: GlassStyle.ios27,
    dark: GlassThemeVariant(
      settings: GlassThemeSettings.ios27Dark.copyWith(
        glassColor: const Color(0x42161619),
        blur: 10,
        frost: 0,
        saturation: 1.25,
      ),
      glowColors: const GlassGlowColors(
        primary: AppColors.lime,
        secondary: AppColors.emeraldDark,
        success: AppColors.emeraldDark,
        danger: AppColors.crimsonDark,
        info: AppColors.transferDark,
        pressLight: Color(0x52C6F432),
      ),
    ),
    light: GlassThemeVariant(
      settings: GlassThemeSettings.ios27Light.copyWith(
        glassColor: const Color(0xCCFFFFFF),
        blur: 10,
        frost: 0,
        saturation: 1.25,
      ),
      glowColors: const GlassGlowColors(
        primary: AppColors.lime,
        secondary: AppColors.emeraldLight,
        success: AppColors.emeraldLight,
        danger: AppColors.crimsonLight,
        info: AppColors.transferLight,
        pressLight: Color(0x40C6F432),
      ),
    ),
  );

  /// Refractive smoked/frosted glass settings for [BalanceHeaderCard].
  static LiquidGlassSettings heroCardSettings(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    if (isDark) {
      return const LiquidGlassSettings(
        glassColor: Color(0x70161619),
        blur: 8,
        frost: 0,
        thickness: 22,
        refractiveIndex: 1.20,
        saturation: 1.22,
        lightIntensity: 0.28,
        ambientStrength: 0.10,
        fresnelStrength: 0.28,
        rimLight: 0.65,
      );
    }
    return const LiquidGlassSettings(
      glassColor: Color(0xD9FFFFFF),
      blur: 8,
      frost: 0,
      thickness: 22,
      refractiveIndex: 1.20,
      saturation: 1.22,
      lightIntensity: 0.22,
      ambientStrength: 0.08,
      fresnelStrength: 0.24,
      rimLight: 0.90,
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
            ? tintColor.withValues(alpha: 0.16)
            : const Color(0x9E161619),
        blur: 0,
        frost: 0,
        thickness: 16,
        refractiveIndex: 1.18,
        saturation: 1.20,
        lightIntensity: 0.26,
        ambientStrength: 0.08,
        fresnelStrength: 0.24,
        rimLight: 0.56,
      );
    }
    return LiquidGlassSettings(
      glassColor: tintColor != null
          ? tintColor.withValues(alpha: tintColor == AppColors.lime ? 0.36 : 0.14)
          : const Color(0xDEFFFFFF),
      blur: 0,
      frost: 0,
      thickness: 16,
      refractiveIndex: 1.18,
      saturation: 1.20,
      lightIntensity: 0.22,
      ambientStrength: 0.08,
      fresnelStrength: 0.22,
      rimLight: 0.88,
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
        accent ?? (isDark ? AppColors.lime : AppColors.limeInkLight);
    if (isDark) {
      return LiquidGlassSettings(
        glassColor: selected
            ? effectiveAccent.withValues(alpha: 0.24)
            : const Color(0x401C1C20),
        blur: 4,
        frost: 0,
        thickness: 14,
        refractiveIndex: 1.18,
        saturation: 1.20,
        lightIntensity: 0.22,
        rimLight: selected ? 0.70 : 0.46,
      );
    }
    final Color lightSelectedFill = effectiveAccent == AppColors.limeInkLight
        ? AppColors.lime.withValues(alpha: 0.42)
        : effectiveAccent.withValues(alpha: 0.18);
    return LiquidGlassSettings(
      glassColor: selected ? lightSelectedFill : const Color(0xCCFFFFFF),
      blur: 4,
      frost: 0,
      thickness: 14,
      refractiveIndex: 1.18,
      saturation: 1.20,
      lightIntensity: 0.18,
      rimLight: selected ? 0.88 : 0.76,
    );
  }

  /// Liquid Glass settings for [GlassSearchBar] and [GlassTextField].
  static LiquidGlassSettings inputSettings(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    if (isDark) {
      return const LiquidGlassSettings(
        glassColor: Color(0x5217171A),
        blur: 6,
        frost: 0,
        thickness: 16,
        refractiveIndex: 1.18,
        saturation: 1.20,
        lightIntensity: 0.22,
        rimLight: 0.52,
      );
    }
    return const LiquidGlassSettings(
      glassColor: Color(0xD8FFFFFF),
      blur: 6,
      frost: 0,
      thickness: 16,
      refractiveIndex: 1.18,
      saturation: 1.20,
      lightIntensity: 0.18,
      rimLight: 0.84,
    );
  }

  /// Balanced Liquid Glass settings for small grouped panels.
  static LiquidGlassSettings cardSettings(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    if (isDark) {
      return const LiquidGlassSettings(
        glassColor: Color(0x4018181B),
        blur: 6,
        frost: 0,
        thickness: 18,
        refractiveIndex: 1.18,
        saturation: 1.20,
        lightIntensity: 0.22,
        ambientStrength: 0.08,
        rimLight: 0.50,
      );
    }
    return const LiquidGlassSettings(
      glassColor: Color(0xCCFFFFFF),
      blur: 6,
      frost: 0,
      thickness: 18,
      refractiveIndex: 1.18,
      saturation: 1.20,
      lightIntensity: 0.18,
      ambientStrength: 0.08,
      rimLight: 0.84,
    );
  }

  /// High-legibility frosted glass settings for modal [GlassSheet] & [GlassDialog].
  static LiquidGlassSettings sheetSettings(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    if (isDark) {
      return const LiquidGlassSettings(
        glassColor: Color(0xE0141416),
        blur: 14,
        frost: 0,
        thickness: 22,
        refractiveIndex: 1.16,
        saturation: 1.18,
        lightIntensity: 0.20,
        rimLight: 0.56,
      );
    }
    return const LiquidGlassSettings(
      glassColor: Color(0xEDF8F9FB),
      blur: 14,
      frost: 0,
      thickness: 22,
      refractiveIndex: 1.16,
      saturation: 1.18,
      lightIntensity: 0.18,
      rimLight: 0.88,
    );
  }

  /// Floating dock settings for [GlassTabBar.bottom].
  static LiquidGlassSettings tabBarSettings(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    if (isDark) {
      return const LiquidGlassSettings(
        glassColor: Color(0x6E141416),
        blur: 12,
        frost: 0,
        thickness: 24,
        refractiveIndex: 1.20,
        saturation: 1.24,
        rimLight: 0.72,
        bodyShade: 0.18,
      );
    }
    return const LiquidGlassSettings(
      glassColor: Color(0xD8FFFFFF),
      blur: 12,
      frost: 0,
      thickness: 24,
      refractiveIndex: 1.20,
      saturation: 1.26,
      rimLight: 0.92,
    );
  }
}

/// Real Liquid Glass card running the lightweight SDF specular shader
/// with a crisp specular hairline border.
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
    this.quality = GlassQuality.standard,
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
  final GlassQuality? quality;

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    final LiquidShape effectiveShape =
        shape ?? LiquidRoundedSuperellipse(borderRadius: radius);

    final Widget card = RepaintBoundary(
      child: GlassContainer(
        useOwnLayer: true,
        quality: quality,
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

/// Primary Electric Lime (`#C6F432`) Liquid Glass CTA button with obsidian
/// `#0B0B0C` ink foreground (16.2:1 contrast in both Dark and Light modes).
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
    final bool isDark = theme.brightness == Brightness.dark;

    final Widget button = GlassButton.custom(
      useOwnLayer: true,
      quality: GlassQuality.standard,
      width: fullWidth ? double.infinity : null,
      height: height,
      stretch: 0.10,
      enabled: enabled,
      label: label,
      shape: const LiquidRoundedSuperellipse(borderRadius: 14),
      tintColor: AppColors.lime.withValues(alpha: isDark ? 0.88 : 0.92),
      glowColor: AppColors.lime.withValues(alpha: isDark ? 0.20 : 0.16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: AppColors.obsidian),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.obsidian,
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

/// Compact circular/rounded-square Liquid Glass icon action replacing plain
/// Material [IconButton] controls throughout Siaheh.
class SiahehGlassIconButton extends StatelessWidget {
  const SiahehGlassIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.size = 36,
    this.iconSize = 18,
    this.iconColor,
    this.tintColor,
    this.circular = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final double size;
  final double iconSize;
  final Color? iconColor;
  final Color? tintColor;
  final bool circular;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool enabled = onTap != null;
    final Color resolvedIconColor = (iconColor ?? theme.colorScheme.onSurface)
        .withValues(alpha: enabled ? 0.85 : 0.28);

    final Widget button = GlassButton.custom(
      useOwnLayer: true,
      quality: GlassQuality.standard,
      width: size,
      height: size,
      stretch: 0.12,
      enabled: enabled,
      label: label,
      shape: circular
          ? const LiquidOval()
          : const LiquidRoundedSuperellipse(borderRadius: 10),
      tintColor: tintColor,
      glowColor: Colors.transparent,
      onTap: onTap ?? () {},
      child: Center(
        child: Icon(icon, size: iconSize, color: resolvedIconColor),
      ),
    );

    return Tooltip(
      message: label,
      child: GlassInteractionSilence(child: button),
    );
  }
}

/// Compact Liquid Glass text/icon pill action replacing plain [TextButton] links.
class SiahehGlassPillButton extends StatelessWidget {
  const SiahehGlassPillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.trailingIcon,
    this.accentLime = false,
    this.height = 32,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool accentLime;
  final double height;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color fgColor = accentLime
        ? (isDark ? AppColors.lime : AppColors.obsidian)
        : theme.colorScheme.onSurface;
    final Color? tint = accentLime
        ? AppColors.lime.withValues(alpha: isDark ? 0.16 : 0.42)
        : null;

    final Widget button = GlassButton.custom(
      useOwnLayer: true,
      quality: GlassQuality.standard,
      height: height,
      stretch: 0.10,
      label: label,
      shape: const LiquidRoundedSuperellipse(borderRadius: 12),
      tintColor: tint,
      glowColor: Colors.transparent,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 15, color: fgColor),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: fgColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (trailingIcon != null) ...[
              const SizedBox(width: 4),
              Icon(
                trailingIcon,
                size: 16,
                color: fgColor.withValues(alpha: 0.72),
              ),
            ],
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
    final bool usingDefaultAccent = accentColor == null;

    final Color resolvedTextColor =
        labelColor ??
        (selected
            ? (usingDefaultAccent
                  ? (isDark ? AppColors.lime : AppColors.obsidian)
                  : (isDark
                        ? Color.lerp(accent, AppColors.pureWhite, 0.35)!
                        : AppColors.obsidian))
            : scheme.onSurface.withValues(alpha: 0.88));

    final Color resolvedIconColor = usingDefaultAccent
        ? (isDark ? AppColors.lime : AppColors.obsidian)
        : (isDark ? Color.lerp(accent, AppColors.pureWhite, 0.25)! : accent);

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
      iconColor: resolvedIconColor,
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
          Icon(Icons.close_rounded, size: 16, color: resolvedIconColor),
    );
  }
}

/// Obsidian (`#0B0B0C`) & crisp ivory (`#F4F5F7`) backdrop with restrained
/// `#C6F432` and `#FFFFFF` luminance zones so Liquid Glass refraction stays vivid.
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
          child: ColoredBox(
            color: isDark ? AppColors.obsidian : AppColors.lightBackground,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned(
                  top: -110,
                  right: -80,
                  child: _AmbientGlow(
                    size: 320,
                    color: isDark
                        ? AppColors.lime.withValues(alpha: 0.11)
                        : AppColors.lime.withValues(alpha: 0.20),
                  ),
                ),
                Positioned(
                  bottom: -120,
                  left: -90,
                  child: _AmbientGlow(
                    size: 300,
                    color: isDark
                        ? AppColors.pureWhite.withValues(alpha: 0.04)
                        : AppColors.pureWhite.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _AmbientGlow extends StatelessWidget {
  const _AmbientGlow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        width: size,
        height: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                color,
                color.withValues(alpha: color.a * 0.35),
                color.withValues(alpha: 0),
              ],
              stops: const [0.0, 0.55, 1.0],
            ),
          ),
        ),
      ),
    );
  }
}
