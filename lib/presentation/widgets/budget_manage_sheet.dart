import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:siaheh/core/theme/app_colors.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';
import 'package:siaheh/core/utils/persian_format.dart';
import 'package:siaheh/domain/entities/category_budget.dart';
import 'package:siaheh/domain/entities/category_ids.dart';
import 'package:siaheh/domain/entities/custom_category.dart';
import 'package:siaheh/presentation/bloc/budget/budget_bloc.dart';
import 'package:siaheh/presentation/bloc/finance/finance_bloc.dart';
import 'package:siaheh/presentation/bloc/finance/finance_event.dart';
import 'package:siaheh/presentation/bloc/finance/finance_mapper.dart';
import 'package:siaheh/presentation/bloc/finance/finance_ui_models.dart';
import 'package:siaheh/presentation/widgets/create_category_dialog.dart';

/// Opens a Liquid Glass modal sheet to create, update, or delete monthly
/// category & overall spending limits (entered in Tomans, stored in Rials).
Future<void> showBudgetManageSheet(
  BuildContext context, {
  String? initialCategoryId,
}) {
  final ThemeData capturedTheme = Theme.of(context);
  final FinanceBloc capturedFinance = context.read<FinanceBloc>();
  final BudgetBloc capturedBudget = context.read<BudgetBloc>();

  return GlassSheet.show<void>(
    context: context,
    settings: SiahehGlass.sheetSettings(capturedTheme.brightness),
    topBorderRadius: 34,
    margin: const EdgeInsets.fromLTRB(8, 8, 8, 8),
    isScrollable: false,
    interactionScale: 1.0,
    stretch: 0.12,
    enableInteractionGlow: false,
    enableSaturationGlow: false,
    suppressInteractionOnChildren: true,
    dragIndicatorColor: capturedTheme.colorScheme.onSurface.withValues(
      alpha: 0.28,
    ),
    builder: (_) => MultiBlocProvider(
      providers: [
        BlocProvider.value(value: capturedFinance),
        BlocProvider.value(value: capturedBudget),
      ],
      child: Theme(
        data: capturedTheme,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Material(
            type: MaterialType.transparency,
            child: _BudgetManageSheet(initialCategoryId: initialCategoryId),
          ),
        ),
      ),
    ),
  );
}

class _BudgetManageSheet extends StatefulWidget {
  const _BudgetManageSheet({this.initialCategoryId});

  final String? initialCategoryId;

  @override
  State<_BudgetManageSheet> createState() => _BudgetManageSheetState();
}

class _BudgetManageSheetState extends State<_BudgetManageSheet> {
  late String _selectedCategoryId;
  late final TextEditingController _amountController;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _selectedCategoryId = widget.initialCategoryId ?? CategoryIds.transport;
    final CategoryBudget? existing = context
        .read<BudgetBloc>()
        .state
        .budgetFor(_selectedCategoryId);
    _amountController = TextEditingController(
      text: existing != null ? '${existing.limitRial ~/ 10}' : '',
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _selectCategory(String categoryId, BudgetState budgetState) {
    final CategoryBudget? existing = budgetState.budgetFor(categoryId);
    setState(() {
      _selectedCategoryId = categoryId;
      _validationError = null;
      _amountController.text = existing != null
          ? '${existing.limitRial ~/ 10}'
          : '';
    });
  }

  static int? _parseTomanInput(String raw) {
    final buffer = StringBuffer();
    for (final rune in raw.runes) {
      if (rune >= 0x06F0 && rune <= 0x06F9) {
        buffer.writeCharCode(0x30 + (rune - 0x06F0));
      } else if (rune >= 0x0660 && rune <= 0x0669) {
        buffer.writeCharCode(0x30 + (rune - 0x0660));
      } else if (rune >= 0x30 && rune <= 0x39) {
        buffer.writeCharCode(rune);
      }
    }
    if (buffer.isEmpty) return null;
    return int.tryParse(buffer.toString());
  }

  void _save() {
    final int? toman = _parseTomanInput(_amountController.text);
    if (toman == null || toman <= 0) {
      setState(() {
        _validationError = 'لطفاً یک مبلغ معتبر بیشتر از صفر (به تومان) وارد کنید.';
      });
      return;
    }

    context.read<BudgetBloc>().add(
      BudgetSaved(categoryId: _selectedCategoryId, limitRial: toman * 10),
    );
    Navigator.pop(context);
  }

  void _delete() {
    context.read<BudgetBloc>().add(BudgetDeleted(_selectedCategoryId));
    Navigator.pop(context);
  }

  Future<void> _openCreateCategoryDialog(BudgetState budgetState) async {
    final CustomCategory? created = await showCreateCategoryDialog(context);
    if (created == null || !mounted) return;
    context.read<FinanceBloc>().add(FinanceCustomCategoryAdded(created));
    _selectCategory(created.name, budgetState);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final double maxHeight =
        (MediaQuery.sizeOf(context).height - keyboardInset) * 0.72;
    final Color dividerColor = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : scheme.outline.withValues(alpha: 0.45);
    final BudgetState budgetState = context.watch<BudgetBloc>().state;
    final List<UiCategory> expenseCategories =
        FinanceMapper.of(context.watch<FinanceBloc>().state).allCategories
            .where(
              (c) =>
                  c.name != CategoryIds.salary &&
                  c.name != CategoryIds.transfer &&
                  c.name != CategoryIds.other,
            )
            .toList(growable: false);
    final CategoryBudget? existing = budgetState.budgetFor(_selectedCategoryId);
    final String targetTitle =
        _selectedCategoryId == CategoryBudget.overallCategoryKey
        ? 'سقف کل ماه'
        : _selectedCategoryId;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight.clamp(280.0, 900.0)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'مدیریت بودجه ماهانه',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'این سقف هر ماه شمسی به‌صورت خودکار محاسبه می‌شود و از ۸۰٪ به بعد هشدار می‌دهد.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      height: 1.5,
                      color: scheme.onSurface.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: dividerColor),
            Flexible(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'انتخاب دسته یا سقف کل',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GlassInteractionSilence(
                      child: GlassBackdropGroup(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 10,
                          children: [
                            SiahehGlassChip(
                              selected:
                                  _selectedCategoryId ==
                                  CategoryBudget.overallCategoryKey,
                              accentColor: scheme.primary,
                              icon: Icon(
                                Icons.account_balance_wallet_rounded,
                                size: 16,
                                color: scheme.primary,
                              ),
                              label: budgetState.budgetFor(
                                        CategoryBudget.overallCategoryKey,
                                      ) !=
                                      null
                                  ? 'سقف کل ماه ✓'
                                  : 'سقف کل ماه',
                              onTap: () => _selectCategory(
                                CategoryBudget.overallCategoryKey,
                                budgetState,
                              ),
                            ),
                            for (final cat in expenseCategories)
                              SiahehGlassChip(
                                selected: _selectedCategoryId == cat.name,
                                accentColor: cat.color,
                                icon: Icon(cat.icon, size: 16, color: cat.color),
                                label: budgetState.budgetFor(cat.name) != null
                                    ? '${cat.name} ✓'
                                    : cat.name,
                                onTap: () =>
                                    _selectCategory(cat.name, budgetState),
                              ),
                            SiahehGlassChip(
                              selected: false,
                              accentColor: AppColors.transfer(theme.brightness),
                              icon: Icon(
                                Icons.add_rounded,
                                size: 16,
                                color: AppColors.transfer(theme.brightness),
                              ),
                              label: 'دسته جدید',
                              labelColor: AppColors.transfer(theme.brightness),
                              onTap: () =>
                                  _openCreateCategoryDialog(budgetState),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'سقف ماهانه برای «$targetTitle» (تومان)',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurface.withValues(alpha: 0.78),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    GlassInteractionSilence(
                      child: GlassTextField(
                        controller: _amountController,
                        useOwnLayer: true,
                        quality: GlassQuality.standard,
                        settings: SiahehGlass.inputSettings(theme.brightness),
                        shape: const LiquidRoundedSuperellipse(borderRadius: 16),
                        keyboardType: TextInputType.number,
                        placeholder: 'مثلاً ۳٬۰۰۰٬۰۰۰',
                        selectionControls: materialTextSelectionHandleControls,
                        onChanged: (_) {
                          if (_validationError != null) {
                            setState(() => _validationError = null);
                          }
                        },
                        prefixIcon: Icon(
                          Icons.payments_outlined,
                          size: 20,
                          color: scheme.primary,
                        ),
                        textStyle: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                        placeholderStyle: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurface.withValues(alpha: 0.48),
                        ),
                      ),
                    ),
                    if (_validationError != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _validationError!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ] else if (existing != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'سقف فعلی: ${PersianFormat.toman(existing.limitRial)} تومان',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Divider(height: 1, color: dividerColor),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                children: [
                  if (existing != null) ...[
                    GlassInteractionSilence(
                      child: GlassIconButton(
                        useOwnLayer: true,
                        quality: GlassQuality.standard,
                        size: 50,
                        semanticLabel: 'حذف بودجه',
                        onPressed: _delete,
                        iconColor: scheme.error,
                        tintColor: scheme.error.withValues(alpha: 0.14),
                        icon: const Icon(Icons.delete_outline_rounded),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: SiahehPrimaryGlassButton(
                      onTap: _save,
                      height: 50,
                      label: existing != null
                          ? 'به‌روزرسانی بودجه'
                          : 'ذخیره بودجه',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
