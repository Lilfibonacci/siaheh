import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';
import 'package:siaheh/domain/entities/custom_category.dart';
import 'package:siaheh/presentation/bloc/finance/finance_ui_models.dart';

/// Opens a Liquid Glass dialog allowing the user to create a new custom
/// category with a Persian name, color, and icon.
Future<CustomCategory?> showCreateCategoryDialog(BuildContext context) {
  final ThemeData capturedTheme = Theme.of(context);
  return showDialog<CustomCategory>(
    context: context,
    builder: (_) => Theme(
      data: capturedTheme,
      child: const Directionality(
        textDirection: TextDirection.rtl,
        child: _CreateCategoryDialog(),
      ),
    ),
  );
}

class _CreateCategoryDialog extends StatefulWidget {
  const _CreateCategoryDialog();

  @override
  State<_CreateCategoryDialog> createState() => _CreateCategoryDialogState();
}

class _CreateCategoryDialogState extends State<_CreateCategoryDialog> {
  final TextEditingController _name = TextEditingController();
  IconData _selectedIcon = AppCategories.customIconChoices.first;
  Color _selectedColor = AppCategories.customColorChoices.first;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool canSubmit = _name.text.trim().isNotEmpty;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: GlassContainer(
        useOwnLayer: true,
        quality: GlassQuality.standard,
        shape: const LiquidRoundedSuperellipse(borderRadius: 28),
        settings: SiahehGlass.sheetSettings(theme.brightness),
        padding: const EdgeInsets.all(20),
        child: Material(
          type: MaterialType.transparency,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ساخت دسته‌بندی جدید',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                GlassTextField(
                  controller: _name,
                  autofocus: true,
                  useOwnLayer: true,
                  quality: GlassQuality.standard,
                  settings: SiahehGlass.inputSettings(theme.brightness),
                  shape: const LiquidRoundedSuperellipse(borderRadius: 16),
                  placeholder: 'مثلاً کافه، آموزش، حیوان خانگی',
                  selectionControls: materialTextSelectionHandleControls,
                  onChanged: (_) => setState(() {}),
                  prefixIcon: Icon(_selectedIcon, color: _selectedColor),
                  textStyle: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurface,
                  ),
                  placeholderStyle: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurface.withValues(alpha: 0.48),
                  ),
                ),
                const SizedBox(height: 16),
                Text('رنگ', style: theme.textTheme.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final Color color in AppCategories.customColorChoices)
                      GestureDetector(
                        onTap: () => setState(() => _selectedColor = color),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: _selectedColor == color
                                ? Border.all(
                                    color: scheme.onSurface,
                                    width: 2.5,
                                  )
                                : null,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('آیکون', style: theme.textTheme.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final IconData icon in AppCategories.customIconChoices)
                      GestureDetector(
                        onTap: () => setState(() => _selectedIcon = icon),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: _selectedIcon == icon
                                ? _selectedColor.withValues(alpha: 0.22)
                                : scheme.surfaceContainerHighest.withValues(
                                    alpha: 0.5,
                                  ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _selectedIcon == icon
                                  ? _selectedColor
                                  : scheme.outline,
                            ),
                          ),
                          child: Icon(
                            icon,
                            size: 20,
                            color: _selectedIcon == icon
                                ? _selectedColor
                                : scheme.onSurface.withValues(alpha: 0.7),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: GlassButton.custom(
                        useOwnLayer: true,
                        quality: GlassQuality.standard,
                        height: 46,
                        stretch: 0.14,
                        shape: const LiquidRoundedSuperellipse(
                          borderRadius: 16,
                        ),
                        label: 'انصراف',
                        onTap: () => Navigator.pop(context),
                        child: Text(
                          'انصراف',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.onSurface.withValues(alpha: 0.78),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SiahehPrimaryGlassButton(
                        label: 'افزودن',
                        height: 46,
                        enabled: canSubmit,
                        onTap: () {
                          if (!canSubmit) return;
                          Navigator.pop(
                            context,
                            CustomCategory(
                              name: _name.text.trim(),
                              iconCodePoint: _selectedIcon.codePoint,
                              colorValue: _selectedColor.toARGB32(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
