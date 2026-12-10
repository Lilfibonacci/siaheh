import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:siaheh/core/theme/app_colors.dart';
import 'package:siaheh/core/theme/app_fonts.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';
import 'package:siaheh/core/utils/persian_format.dart';
import 'package:siaheh/domain/entities/financial_obligation.dart';
import 'package:siaheh/domain/entities/pro_entitlement.dart';
import 'package:siaheh/presentation/bloc/obligation/obligation_bloc.dart';
import 'package:siaheh/presentation/bloc/pro/pro_bloc.dart';
import 'package:siaheh/presentation/widgets/pro_paywall_sheet.dart';

/// Opens a bounded Liquid Glass bottom sheet to record either an installment
/// series (single or multi-month Jalali schedule) or a cheque with maturity
/// date and local reminder settings.
Future<void> showAddObligationSheet(BuildContext context) {
  final ThemeData capturedTheme = Theme.of(context);
  final ObligationBloc capturedBloc = context.read<ObligationBloc>();
  final ProBloc capturedProBloc = context.read<ProBloc>();

  return GlassSheet.show<void>(
    context: context,
    settings: SiahehGlass.sheetSettings(capturedTheme.brightness),
    topBorderRadius: 24,
    margin: const EdgeInsets.all(8),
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
        BlocProvider.value(value: capturedBloc),
        BlocProvider.value(value: capturedProBloc),
      ],
      child: Theme(
        data: capturedTheme,
        child: const Directionality(
          textDirection: TextDirection.rtl,
          child: Material(
            type: MaterialType.transparency,
            child: _AddObligationSheet(),
          ),
        ),
      ),
    ),
  );
}

class _AddObligationSheet extends StatefulWidget {
  const _AddObligationSheet();

  @override
  State<_AddObligationSheet> createState() => _AddObligationSheetState();
}

class _AddObligationSheetState extends State<_AddObligationSheet> {
  static const List<int> _countPresets = [1, 6, 12, 24];
  static const List<int> _reminderPresets = [0, 1, 2, 3, 7];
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

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _payeeController = TextEditingController();
  final TextEditingController _chequeNumberController = TextEditingController();

  ObligationKind _kind = ObligationKind.installment;
  Jalali _dueJalali = Jalali.fromDateTime(
    DateTime.now().add(const Duration(days: 3)),
  );
  int _installmentCount = 1;
  int _reminderDays = 2;
  bool _pickingDate = false;
  String? _validationError;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _payeeController.dispose();
    _chequeNumberController.dispose();
    super.dispose();
  }

  static int? _parseTomanToRial(String raw) {
    const String fa = '۰۱۲۳۴۵۶۷۸۹';
    const String ar = '٠١٢٣٤٥٦٧٨٩';
    final StringBuffer buf = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      final int ch = raw.codeUnitAt(i);
      if (ch >= 48 && ch <= 57) {
        buf.writeCharCode(ch);
        continue;
      }
      final String s = raw[i];
      final int faIdx = fa.indexOf(s);
      if (faIdx >= 0) {
        buf.write(faIdx);
        continue;
      }
      final int arIdx = ar.indexOf(s);
      if (arIdx >= 0) {
        buf.write(arIdx);
      }
    }
    if (buf.isEmpty) return null;
    final int? toman = int.tryParse(buf.toString());
    if (toman == null || toman <= 0) return null;
    return toman * 10;
  }

  void _save() {
    final String title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _validationError = 'عنوان قسط یا چک را وارد کنید');
      return;
    }
    final int? amountRial = _parseTomanToRial(_amountController.text);
    if (amountRial == null || amountRial <= 0) {
      setState(() => _validationError = 'مبلغ معتبر به تومان وارد کنید');
      return;
    }

    final ObligationBloc obligationBloc = context.read<ObligationBloc>();
    final ProState proState = context.read<ProBloc>().state;
    final int requestedCount =
        _kind == ObligationKind.installment ? _installmentCount : 1;
    final int currentUnpaid = obligationBloc.state.unpaidObligations.length;
    if (!proState.canCreateObligations(
      currentUnpaidCount: currentUnpaid,
      newCount: requestedCount,
    )) {
      showProPaywallSheet(
        context,
        highlightFeature: ProFeature.unlimitedObligations,
      );
      return;
    }

    final DateTime now = DateTime.now();
    final String baseId = 'obl_${now.microsecondsSinceEpoch}';

    if (_kind == ObligationKind.installment) {
      final items = FinancialObligation.generateInstallmentSeries(
        groupId: baseId,
        title: title,
        amountRial: amountRial,
        firstDueJalali: _dueJalali,
        count: _installmentCount,
        reminderDaysBefore: _reminderDays,
        createdAt: now,
      );
      obligationBloc.add(ObligationsSaved(items));
    } else {
      final DateTime gregorianDue = _dueJalali.toDateTime();
      final String payee = _payeeController.text.trim();
      final String chequeNo = _chequeNumberController.text.trim();
      final cheque = FinancialObligation(
        id: baseId,
        title: title,
        kind: ObligationKind.cheque,
        amountRial: amountRial,
        dueDate: DateTime(
          gregorianDue.year,
          gregorianDue.month,
          gregorianDue.day,
          9,
        ),
        reminderDaysBefore: _reminderDays,
        payee: payee.isEmpty ? null : payee,
        chequeNumber: chequeNo.isEmpty ? null : chequeNo,
        createdAt: now,
      );
      obligationBloc.add(ObligationsSaved([cheque]));
    }

    Navigator.of(context).pop();
  }

  String _reminderLabel(int days) => switch (days) {
    0 => 'همان روز',
    1 => '۱ روز قبل',
    7 => '۱ هفته قبل',
    _ => '${PersianFormat.digits('$days')} روز قبل',
  };

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final Color dividerColor = AppColors.hairline(theme.brightness);
    final double keyboardBottom = MediaQuery.viewInsetsOf(context).bottom;
    final double maxSheetHeight = MediaQuery.sizeOf(context).height * 0.78;
    final String formattedDueDate = PersianFormat.digits(
      '${_dueJalali.day} ${_monthNames[_dueJalali.month - 1]} ${_dueJalali.year}',
    );

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxSheetHeight),
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboardBottom),
        child: _pickingDate
            ? _InlineObligationDatePicker(
                initialDate: _dueJalali,
                monthNames: _monthNames,
                onBack: () => setState(() => _pickingDate = false),
                onSelected: (picked) => setState(() {
                  _dueJalali = picked;
                  _pickingDate = false;
                }),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'ثبت قسط یا سررسید چک',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            SiahehGlassIconButton(
                              icon: Icons.close_rounded,
                              label: 'بستن',
                              size: 34,
                              iconSize: 18,
                              onTap: () => Navigator.of(context).pop(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        GlassSegmentedControl(
                          useOwnLayer: true,
                          quality: GlassQuality.standard,
                          height: 40,
                          borderRadius: 14,
                          selectedIndex:
                              _kind == ObligationKind.installment ? 0 : 1,
                          onSegmentSelected: (idx) => setState(() {
                            _kind = idx == 0
                                ? ObligationKind.installment
                                : ObligationKind.cheque;
                            _validationError = null;
                          }),
                          backgroundColor: isDark
                              ? AppColors.pureWhite.withValues(alpha: 0.06)
                              : AppColors.obsidian.withValues(alpha: 0.05),
                          indicatorColor: AppColors.lime.withValues(
                            alpha: isDark ? 0.90 : 0.92,
                          ),
                          selectedTextStyle: const TextStyle(
                            fontFamily: AppFonts.family,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0,
                            color: AppColors.obsidian,
                          ),
                          unselectedTextStyle: TextStyle(
                            fontFamily: AppFonts.family,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0,
                            color: AppColors.textSecondary(theme.brightness),
                          ),
                          segments: const [
                            GlassSegment(label: 'قسط ماهانه'),
                            GlassSegment(label: 'چک صیادی / بانکی'),
                          ],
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
                          Text(
                            'عنوان',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          GlassTextField(
                            controller: _titleController,
                            autofocus: false,
                            useOwnLayer: true,
                            quality: GlassQuality.standard,
                            settings: SiahehGlass.inputSettings(
                              theme.brightness,
                            ),
                            placeholder: _kind == ObligationKind.installment
                                ? 'مثلاً وام مسکن یا قسط اسنپ‌پی'
                                : 'مثلاً چک اجاره یا خرید',
                            textStyle: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurface,
                            ),
                            placeholderStyle: theme.textTheme.bodySmall
                                ?.copyWith(
                                  color: AppColors.textMuted(theme.brightness),
                                ),
                            onChanged: (_) {
                              if (_validationError != null) {
                                setState(() => _validationError = null);
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _kind == ObligationKind.installment &&
                                    _installmentCount > 1
                                ? 'مبلغ هر قسط (تومان)'
                                : 'مبلغ (تومان)',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          GlassTextField(
                            controller: _amountController,
                            autofocus: false,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9۰-۹٠-٩,٬]'),
                              ),
                            ],
                            useOwnLayer: true,
                            quality: GlassQuality.standard,
                            settings: SiahehGlass.inputSettings(
                              theme.brightness,
                            ),
                            placeholder: 'مثلاً ۳٬۵۰۰٬۰۰۰',
                            suffixIcon: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Center(
                                widthFactor: 1,
                                child: Text(
                                  'تومان',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.textSecondary(
                                      theme.brightness,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            textStyle: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurface,
                              fontFeatures: AppFonts.tabularNumbers,
                            ),
                            placeholderStyle: theme.textTheme.bodySmall
                                ?.copyWith(
                                  color: AppColors.textMuted(theme.brightness),
                                ),
                            onChanged: (_) {
                              if (_validationError != null) {
                                setState(() => _validationError = null);
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _kind == ObligationKind.installment
                                ? 'تاریخ اولین سررسید (شمسی)'
                                : 'تاریخ سررسید چک (شمسی)',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SiahehGlassPillButton(
                            icon: Icons.calendar_month_rounded,
                            trailingIcon: Icons.chevron_left_rounded,
                            label: formattedDueDate,
                            accentLime: true,
                            height: 40,
                            onTap: () => setState(() => _pickingDate = true),
                          ),
                          if (_kind == ObligationKind.installment) ...[
                            const SizedBox(height: 12),
                            Text(
                              'تعداد اقساط ماهانه',
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final count in _countPresets)
                                  Builder(
                                    builder: (context) {
                                      final bool isPro = context.select<ProBloc, bool>(
                                        (b) => b.state.isPro,
                                      );
                                      final bool locked = count > 1 && !isPro;
                                      return SiahehGlassChip(
                                        selected: _installmentCount == count,
                                        label: count == 1
                                            ? 'تکی'
                                            : PersianFormat.digits('$count قسط'),
                                        icon: locked
                                            ? Icon(
                                                Icons.lock_outline_rounded,
                                                size: 14,
                                                color: AppColors.textSecondary(
                                                  theme.brightness,
                                                ),
                                              )
                                            : null,
                                        onTap: () {
                                          if (locked) {
                                            showProPaywallSheet(
                                              context,
                                              highlightFeature:
                                                  ProFeature.unlimitedObligations,
                                            );
                                            return;
                                          }
                                          setState(
                                            () => _installmentCount = count,
                                          );
                                        },
                                      );
                                    },
                                  ),
                              ],
                            ),
                          ] else ...[
                            const SizedBox(height: 12),
                            Text(
                              'در وجه (اختیاری)',
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            GlassTextField(
                              controller: _payeeController,
                              useOwnLayer: true,
                              quality: GlassQuality.standard,
                              settings: SiahehGlass.inputSettings(
                                theme.brightness,
                              ),
                              placeholder: 'نام شخص یا فروشگاه',
                              textStyle: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurface,
                              ),
                              placeholderStyle: theme.textTheme.bodySmall
                                  ?.copyWith(
                                    color: AppColors.textMuted(
                                      theme.brightness,
                                    ),
                                  ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'شماره صیاد / چک (اختیاری)',
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            GlassTextField(
                              controller: _chequeNumberController,
                              keyboardType: TextInputType.number,
                              useOwnLayer: true,
                              quality: GlassQuality.standard,
                              settings: SiahehGlass.inputSettings(
                                theme.brightness,
                              ),
                              placeholder: 'مثلاً ۱۶ رقمی صیادی',
                              textStyle: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurface,
                                fontFeatures: AppFonts.tabularNumbers,
                              ),
                              placeholderStyle: theme.textTheme.bodySmall
                                  ?.copyWith(
                                    color: AppColors.textMuted(
                                      theme.brightness,
                                    ),
                                  ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Text(
                            'یادآور آفلاین روی گوشی',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final d in _reminderPresets)
                                SiahehGlassChip(
                                  selected: _reminderDays == d,
                                  label: _reminderLabel(d),
                                  onTap: () =>
                                      setState(() => _reminderDays = d),
                                ),
                            ],
                          ),
                          if (_validationError != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              _validationError!,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.error,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Divider(height: 1, color: dividerColor),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                    child: SiahehPrimaryGlassButton(
                      label: _kind == ObligationKind.installment &&
                              _installmentCount > 1
                          ? PersianFormat.digits(
                              'ثبت $_installmentCount قسط',
                            )
                          : 'ذخیره تعهد',
                      icon: Icons.check_rounded,
                      onTap: _save,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _InlineObligationDatePicker extends StatefulWidget {
  const _InlineObligationDatePicker({
    required this.initialDate,
    required this.monthNames,
    required this.onBack,
    required this.onSelected,
  });

  final Jalali initialDate;
  final List<String> monthNames;
  final VoidCallback onBack;
  final ValueChanged<Jalali> onSelected;

  @override
  State<_InlineObligationDatePicker> createState() =>
      _InlineObligationDatePickerState();
}

class _InlineObligationDatePickerState
    extends State<_InlineObligationDatePicker> {
  late int _year = widget.initialDate.year;
  late int _month = widget.initialDate.month;
  late int _day = widget.initialDate.day;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final int monthLength = Jalali(_year, _month, 1).monthLength;
    final int clampedDay = _day > monthLength ? monthLength : _day;
    final Color dividerColor = AppColors.hairline(theme.brightness);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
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
                  'انتخاب تاریخ سررسید',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                PersianFormat.digits(
                  '$clampedDay ${widget.monthNames[_month - 1]} $_year',
                ),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                  fontFeatures: AppFonts.tabularNumbers,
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SiahehGlassIconButton(
                      icon: Icons.chevron_right_rounded,
                      label: 'ماه قبل',
                      size: 34,
                      iconSize: 20,
                      onTap: () => setState(() {
                        if (_month == 1) {
                          _year--;
                          _month = 12;
                        } else {
                          _month--;
                        }
                      }),
                    ),
                    Text(
                      PersianFormat.digits(
                        '${widget.monthNames[_month - 1]} $_year',
                      ),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: AppFonts.tabularNumbers,
                      ),
                    ),
                    SiahehGlassIconButton(
                      icon: Icons.chevron_left_rounded,
                      label: 'ماه بعد',
                      size: 34,
                      iconSize: 20,
                      onTap: () => setState(() {
                        if (_month == 12) {
                          _year++;
                          _month = 1;
                        } else {
                          _month++;
                        }
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: monthLength,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    childAspectRatio: 1.05,
                  ),
                  itemBuilder: (_, idx) {
                    final int d = idx + 1;
                    final bool selected = d == clampedDay;
                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => setState(() => _day = d),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: selected
                              ? AppColors.lime
                              : (isDark
                                    ? AppColors.pureWhite.withValues(alpha: 0.05)
                                    : AppColors.obsidian.withValues(
                                        alpha: 0.04,
                                      )),
                        ),
                        child: Text(
                          PersianFormat.digits('$d'),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: selected
                                ? AppColors.obsidian
                                : scheme.onSurface,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            fontFeatures: AppFonts.tabularNumbers,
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
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
          child: SiahehPrimaryGlassButton(
            label: 'تأیید سررسید',
            icon: Icons.check_rounded,
            onTap: () => widget.onSelected(Jalali(_year, _month, clampedDay)),
          ),
        ),
      ],
    );
  }
}
