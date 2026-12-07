import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:siaheh/core/theme/app_colors.dart';
import 'package:siaheh/core/theme/app_fonts.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';
import 'package:siaheh/core/utils/persian_format.dart';
import 'package:siaheh/domain/entities/bank_transaction.dart';
import 'package:siaheh/domain/entities/category_ids.dart';
import 'package:siaheh/domain/entities/custom_category.dart';
import 'package:siaheh/domain/entities/iranian_bank_registry.dart';
import 'package:siaheh/presentation/bloc/finance/finance_bloc.dart';
import 'package:siaheh/presentation/bloc/finance/finance_event.dart';
import 'package:siaheh/presentation/bloc/finance/finance_mapper.dart';
import 'package:siaheh/presentation/bloc/finance/finance_ui_models.dart';
import 'package:siaheh/presentation/widgets/bank_logo.dart';
import 'package:siaheh/presentation/widgets/create_category_dialog.dart';

/// Opens a bounded Liquid Glass bottom sheet to manually record an expense or
/// income transaction in cash (`نقدی / دستی`) or linked to an existing bank
/// account without altering SMS bank balances.
Future<void> showAddTransactionSheet(BuildContext context) {
  final ThemeData capturedTheme = Theme.of(context);
  final FinanceBloc capturedBloc = context.read<FinanceBloc>();

  return GlassSheet.show<void>(
    context: context,
    settings: SiahehGlass.sheetSettings(capturedTheme.brightness),
    topBorderRadius: 24,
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
    builder: (_) => BlocProvider.value(
      value: capturedBloc,
      child: Theme(
        data: capturedTheme,
        child: const Directionality(
          textDirection: TextDirection.rtl,
          child: Material(
            type: MaterialType.transparency,
            child: _AddTransactionSheet(),
          ),
        ),
      ),
    ),
  );
}

enum _DatePreset { today, yesterday, custom }

class _AddTransactionSheet extends StatefulWidget {
  const _AddTransactionSheet();

  @override
  State<_AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<_AddTransactionSheet> {
  static const List<String> _monthNames = [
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

  TransactionType _type = TransactionType.expense;
  UiCategory _category = AppCategories.food;
  bool _userPickedCategory = false;
  UiAccount? _selectedAccount;
  _DatePreset _datePreset = _DatePreset.today;
  late Jalali _customJalali = Jalali.fromDateTime(DateTime.now());
  bool _pickingDate = false;
  String? _amountError;

  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    super.dispose();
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

  Future<void> _openCreateCategoryDialog() async {
    final CustomCategory? created = await showCreateCategoryDialog(context);
    if (created == null || !mounted) return;
    context.read<FinanceBloc>().add(FinanceCustomCategoryAdded(created));
    setState(() {
      _category = AppCategories.fromCustom(created);
      _userPickedCategory = true;
    });
  }

  DateTime _resolveOccurredAt() {
    final DateTime now = DateTime.now();
    return switch (_datePreset) {
      _DatePreset.today => now,
      _DatePreset.yesterday => now.subtract(const Duration(days: 1)),
      _DatePreset.custom => () {
        final DateTime picked = _customJalali.toDateTime();
        if (picked.year == now.year &&
            picked.month == now.month &&
            picked.day == now.day) {
          return now;
        }
        return DateTime(picked.year, picked.month, picked.day, 12, 0);
      }(),
    };
  }

  void _save() {
    final int? toman = _parseTomanInput(_amountController.text);
    if (toman == null || toman <= 0) {
      setState(() {
        _amountError = 'لطفاً مبلغ معتبر بیشتر از صفر (به تومان) وارد کنید.';
      });
      return;
    }

    final DateTime occurredAt = _resolveOccurredAt();
    final String trimmedTitle = _titleController.text.trim();
    final UiAccount? acc = _selectedAccount;

    late final String bankKey;
    late final String accountNumber;
    if (acc == null) {
      bankKey = IranianBankRegistry.cashKey;
      accountNumber = 'نقدی';
    } else {
      bankKey = acc.bank.key;
      final String prefix = '${acc.bank.key}_';
      accountNumber = acc.accountKey.startsWith(prefix)
          ? acc.accountKey.substring(prefix.length)
          : acc.last4;
    }

    final BankTransaction tx = BankTransaction(
      id: 'manual_${occurredAt.millisecondsSinceEpoch}_${DateTime.now().microsecondsSinceEpoch}',
      bankKey: bankKey,
      accountNumber: accountNumber,
      senderNumber: BankTransaction.manualSenderId,
      amountRial: toman * 10,
      type: _type,
      occurredAt: occurredAt,
      rawBody: '',
      smsId: null,
      balanceRial: null,
      categoryId: _category.name,
      title: trimmedTitle.isEmpty ? null : trimmedTitle,
      needsReview: false,
      userEdited: true,
    );

    context.read<FinanceBloc>().add(FinanceTransactionAdded(tx));
    Navigator.of(context).pop();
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

    final FinanceMapper mapper = FinanceMapper.of(
      context.watch<FinanceBloc>().state,
    );
    final List<UiCategory> categories = mapper.allCategories
        .where((c) => c.name != CategoryIds.transfer)
        .toList(growable: false);
    final List<UiAccount> accounts = mapper.accounts;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight.clamp(280.0, 900.0)),
        child: AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: _pickingDate
                ? _InlineJalaliDatePicker(
                    key: const ValueKey('manual_date_picker'),
                    initialDate: _customJalali,
                    monthNames: _monthNames,
                    onBack: () => setState(() => _pickingDate = false),
                    onConfirm: (picked) => setState(() {
                      _customJalali = picked;
                      _datePreset = _DatePreset.custom;
                      _pickingDate = false;
                    }),
                  )
                : Column(
                    key: const ValueKey('manual_tx_form'),
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                        child: Row(
                          children: [
                            Icon(
                              Icons.add_card_rounded,
                              color: scheme.primary,
                              size: 22,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'ثبت تراکنش دستی',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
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
                              GlassInteractionSilence(
                                child: GlassSegmentedControl(
                                  useOwnLayer: true,
                                  height: 42,
                                  borderRadius: 21,
                                  selectedIndex:
                                      _type == TransactionType.expense ? 0 : 1,
                                  onSegmentSelected: (idx) => setState(() {
                                    _type = idx == 0
                                        ? TransactionType.expense
                                        : TransactionType.income;
                                    if (!_userPickedCategory) {
                                      _category = idx == 0
                                          ? AppCategories.food
                                          : AppCategories.salary;
                                    }
                                  }),
                                  backgroundColor: isDark
                                      ? Colors.white.withValues(alpha: 0.08)
                                      : Colors.black.withValues(alpha: 0.06),
                                  indicatorColor: isDark
                                      ? scheme.primary.withValues(alpha: 0.28)
                                      : Colors.white.withValues(alpha: 0.94),
                                  selectedTextStyle: TextStyle(
                                    fontFamily: AppFonts.family,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? scheme.primary
                                        : scheme.onSurface,
                                  ),
                                  unselectedTextStyle: TextStyle(
                                    fontFamily: AppFonts.family,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: scheme.onSurface.withValues(
                                      alpha: 0.68,
                                    ),
                                  ),
                                  segments: const [
                                    GlassSegment(label: 'برداشت (هزینه)'),
                                    GlassSegment(label: 'واریز (درآمد)'),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'مبلغ (تومان)',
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
                                  settings: SiahehGlass.inputSettings(
                                    theme.brightness,
                                  ),
                                  shape: const LiquidRoundedSuperellipse(
                                    borderRadius: 16,
                                  ),
                                  keyboardType: TextInputType.number,
                                  placeholder: 'مثلاً ۲۵۰٬۰۰۰',
                                  selectionControls:
                                      materialTextSelectionHandleControls,
                                  onChanged: (_) {
                                    if (_amountError != null) {
                                      setState(() => _amountError = null);
                                    }
                                  },
                                  prefixIcon: Icon(
                                    Icons.payments_outlined,
                                    size: 20,
                                    color: scheme.primary,
                                  ),
                                  textStyle: theme.textTheme.bodyMedium
                                      ?.copyWith(
                                        color: scheme.onSurface,
                                        fontWeight: FontWeight.w700,
                                      ),
                                  placeholderStyle: theme.textTheme.bodySmall
                                      ?.copyWith(
                                        color: scheme.onSurface.withValues(
                                          alpha: 0.48,
                                        ),
                                      ),
                                ),
                              ),
                              if (_amountError != null) ...[
                                const SizedBox(height: 6),
                                Text(
                                  _amountError!,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.error,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              Text(
                                'عنوان (اختیاری)',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: scheme.onSurface.withValues(alpha: 0.78),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              GlassInteractionSilence(
                                child: GlassTextField(
                                  controller: _titleController,
                                  useOwnLayer: true,
                                  quality: GlassQuality.standard,
                                  settings: SiahehGlass.inputSettings(
                                    theme.brightness,
                                  ),
                                  shape: const LiquidRoundedSuperellipse(
                                    borderRadius: 16,
                                  ),
                                  placeholder: 'مثلاً نانوایی، تاکسی، هدیه...',
                                  selectionControls:
                                      materialTextSelectionHandleControls,
                                  prefixIcon: Icon(
                                    Icons.edit_note_rounded,
                                    size: 20,
                                    color: scheme.primary,
                                  ),
                                  textStyle: theme.textTheme.bodyMedium
                                      ?.copyWith(color: scheme.onSurface),
                                  placeholderStyle: theme.textTheme.bodySmall
                                      ?.copyWith(
                                        color: scheme.onSurface.withValues(
                                          alpha: 0.48,
                                        ),
                                      ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'تاریخ (شمسی)',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              GlassInteractionSilence(
                                child: GlassBackdropGroup(
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      SiahehGlassChip(
                                        label: 'امروز',
                                        selected:
                                            _datePreset == _DatePreset.today,
                                        onTap: () => setState(
                                          () => _datePreset = _DatePreset.today,
                                        ),
                                      ),
                                      SiahehGlassChip(
                                        label: 'دیروز',
                                        selected:
                                            _datePreset == _DatePreset.yesterday,
                                        onTap: () => setState(
                                          () => _datePreset =
                                              _DatePreset.yesterday,
                                        ),
                                      ),
                                      SiahehGlassChip(
                                        icon: Icon(
                                          Icons.calendar_month_rounded,
                                          size: 16,
                                          color: _datePreset ==
                                                  _DatePreset.custom
                                              ? scheme.primary
                                              : scheme.onSurface.withValues(
                                                  alpha: 0.75,
                                                ),
                                        ),
                                        label: _datePreset == _DatePreset.custom
                                            ? PersianFormat.digits(
                                                '${_customJalali.day} ${_monthNames[_customJalali.month - 1]} ${_customJalali.year}',
                                              )
                                            : 'انتخاب تاریخ',
                                        selected:
                                            _datePreset == _DatePreset.custom,
                                        onTap: () =>
                                            setState(() => _pickingDate = true),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'منبع / حساب',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              GlassInteractionSilence(
                                child: GlassBackdropGroup(
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      SiahehGlassChip(
                                        selected: _selectedAccount == null,
                                        accentColor: scheme.secondary,
                                        icon: const BankLogo(
                                          bankKey: IranianBankRegistry.cashKey,
                                          size: 18,
                                        ),
                                        label: 'نقدی / دستی',
                                        onTap: () => setState(
                                          () => _selectedAccount = null,
                                        ),
                                      ),
                                      for (final UiAccount acc in accounts)
                                        SiahehGlassChip(
                                          selected:
                                              _selectedAccount?.accountKey ==
                                              acc.accountKey,
                                          icon: BankLogo(
                                            bankKey: acc.bank.key,
                                            size: 18,
                                          ),
                                          label: acc.last4 ==
                                                  BankTransaction
                                                      .defaultAccountLabel
                                              ? acc.bank.name
                                              : PersianFormat.digits(
                                                  '${acc.bank.name} (${acc.last4})',
                                                ),
                                          onTap: () => setState(
                                            () => _selectedAccount = acc,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'دسته‌بندی',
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
                                      for (final UiCategory cat in categories)
                                        SiahehGlassChip(
                                          selected: _category == cat,
                                          accentColor: cat.color,
                                          icon: Icon(
                                            cat.icon,
                                            size: 16,
                                            color: cat.color,
                                          ),
                                          label: cat.name,
                                          onTap: () => setState(() {
                                            _category = cat;
                                            _userPickedCategory = true;
                                          }),
                                        ),
                                      SiahehGlassChip(
                                        selected: false,
                                        accentColor: AppColors.transfer(
                                          theme.brightness,
                                        ),
                                        icon: Icon(
                                          Icons.add_rounded,
                                          size: 16,
                                          color: AppColors.transfer(
                                            theme.brightness,
                                          ),
                                        ),
                                        label: 'دسته جدید',
                                        labelColor: AppColors.transfer(
                                          theme.brightness,
                                        ),
                                        onTap: _openCreateCategoryDialog,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Divider(height: 1, color: dividerColor),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                        child: SiahehPrimaryGlassButton(
                          label: 'ثبت تراکنش',
                          icon: Icons.check_rounded,
                          onTap: _save,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _InlineJalaliDatePicker extends StatefulWidget {
  const _InlineJalaliDatePicker({
    super.key,
    required this.initialDate,
    required this.monthNames,
    required this.onBack,
    required this.onConfirm,
  });

  final Jalali initialDate;
  final List<String> monthNames;
  final VoidCallback onBack;
  final ValueChanged<Jalali> onConfirm;

  @override
  State<_InlineJalaliDatePicker> createState() =>
      _InlineJalaliDatePickerState();
}

class _InlineJalaliDatePickerState extends State<_InlineJalaliDatePicker> {
  late final Jalali _today = Jalali.fromDateTime(DateTime.now());
  late int _year = widget.initialDate.year;
  late int _month = widget.initialDate.month;
  late int _day = widget.initialDate.day;

  void _clampDate() {
    if (_year == _today.year && _month > _today.month) {
      _month = _today.month;
    }
    final int maxDay = _year == _today.year && _month == _today.month
        ? _today.day
        : Jalali(_year, _month, 1).monthLength;
    if (_day > maxDay) {
      _day = maxDay;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final Color dividerColor = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : scheme.outline.withValues(alpha: 0.45);
    final List<int> years = [_today.year, _today.year - 1, _today.year - 2];
    final int monthLength = Jalali(_year, _month, 1).monthLength;
    final Jalali selected = Jalali(_year, _month, _day);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 20, 10),
          child: Row(
            children: [
              SiahehGlassIconButton(
                icon: Icons.arrow_forward_rounded,
                label: 'بازگشت',
                size: 36,
                iconSize: 18,
                onTap: widget.onBack,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'انتخاب تاریخ شمسی',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                PersianFormat.digits(
                  '${selected.day} ${widget.monthNames[selected.month - 1]} ${selected.year}',
                ),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Divider(height: 1, color: dividerColor),
        Flexible(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GlassBackdropGroup(
                  child: Row(
                    children: [
                      for (final y in years)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: SiahehGlassChip(
                              label: PersianFormat.digits('$y'),
                              selected: _year == y,
                              onTap: () => setState(() {
                                _year = y;
                                _clampDate();
                              }),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'ماه',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisExtent: 38,
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 6,
                  ),
                  itemCount: 12,
                  itemBuilder: (_, idx) {
                    final int m = idx + 1;
                    final bool disabled =
                        _year == _today.year && m > _today.month;
                    final bool isSelected = _month == m;
                    return Opacity(
                      opacity: disabled ? 0.35 : 1.0,
                      child: SiahehGlassCard(
                        radius: 12,
                        tintColor: isSelected ? scheme.primary : null,
                        borderColor: isSelected
                            ? scheme.primary.withValues(alpha: 0.78)
                            : null,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: disabled
                              ? null
                              : () => setState(() {
                                  _month = m;
                                  _clampDate();
                                }),
                          child: Center(
                            child: Text(
                              widget.monthNames[idx],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: isSelected
                                    ? (isDark
                                          ? scheme.primary
                                          : scheme.onSurface)
                                    : scheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  'روز',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisExtent: 38,
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 6,
                  ),
                  itemCount: monthLength,
                  itemBuilder: (_, idx) {
                    final int d = idx + 1;
                    final bool disabled =
                        _year == _today.year &&
                        _month == _today.month &&
                        d > _today.day;
                    final bool isSelected = _day == d;
                    return Opacity(
                      opacity: disabled ? 0.35 : 1.0,
                      child: SiahehGlassCard(
                        radius: 11,
                        tintColor: isSelected ? scheme.primary : null,
                        borderColor: isSelected
                            ? scheme.primary.withValues(alpha: 0.78)
                            : null,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(11),
                          onTap: disabled
                              ? null
                              : () => setState(() => _day = d),
                          child: Center(
                            child: Text(
                              PersianFormat.digits('$d'),
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: isSelected
                                    ? (isDark
                                          ? scheme.primary
                                          : scheme.onSurface)
                                    : scheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        Divider(height: 1, color: dividerColor),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: SiahehPrimaryGlassButton(
            label: 'تأیید تاریخ',
            icon: Icons.check_rounded,
            onTap: () => widget.onConfirm(selected),
          ),
        ),
      ],
    );
  }
}
