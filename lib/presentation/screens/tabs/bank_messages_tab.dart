import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:siaheh/core/theme/app_colors.dart';
import 'package:siaheh/core/theme/app_fonts.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';
import 'package:siaheh/core/utils/persian_format.dart';
import 'package:siaheh/domain/entities/bank_sms_message.dart';
import 'package:siaheh/domain/entities/iranian_bank_registry.dart';
import 'package:siaheh/presentation/bloc/finance/finance_bloc.dart';
import 'package:siaheh/presentation/bloc/finance/finance_event.dart';
import 'package:siaheh/presentation/bloc/finance/finance_state.dart';
import 'package:siaheh/presentation/bloc/finance/finance_mapper.dart';
import 'package:siaheh/presentation/bloc/finance/finance_ui_models.dart';
import 'package:siaheh/presentation/widgets/bank_logo.dart';
import 'package:siaheh/presentation/widgets/filter_sheets.dart';
import 'package:siaheh/presentation/widgets/jalali_period_picker.dart';
import 'package:siaheh/presentation/widgets/transaction_edit_sheet.dart';

/// Dedicated inbox tab displaying ALL detected bank SMS across all banks
/// (transactions, info alerts, OTPs, and unparsed financial messages).
class BankMessagesTab extends StatefulWidget {
  const BankMessagesTab({super.key, this.showBackButton = false});

  final bool showBackButton;

  @override
  State<BankMessagesTab> createState() => _BankMessagesTabState();
}

class _BankMessagesTabState extends State<BankMessagesTab> {
  String? _selectedBankKey;
  BankSmsKind? _selectedKind;
  JalaliDateFilter _dateFilter = const JalaliDateFilter.all();
  bool _searching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openFilterSheet(FinanceMapper mapper) async {
    final MessageFilterSelection? picked = await showMessageFilterSheet(
      context: context,
      initial: MessageFilterSelection(
        kind: _selectedKind,
        bankKey: _selectedBankKey,
        dateFilter: _dateFilter,
      ),
      banks: mapper.detectedBanks,
      messageCountForBank: mapper.messageCountForBank,
      countsByYearMonth: mapper.messageCountsByYearMonth,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedKind = picked.kind;
      _selectedBankKey = picked.bankKey;
      _dateFilter = picked.dateFilter;
    });
  }

  Future<void> _openDateFilterPicker(FinanceMapper mapper) async {
    final JalaliDateFilter? picked = await showJalaliPeriodPickerSheet(
      context: context,
      title: 'فیلتر زمانی پیامک‌ها',
      initialFilter: _dateFilter,
      countsByYearMonth: mapper.messageCountsByYearMonth,
      allowAll: true,
      allowWholeYear: true,
      allowQuickRanges: true,
      itemUnitLabel: 'پیامک',
    );
    if (picked != null && mounted) {
      setState(() => _dateFilter = picked);
    }
  }

  void _clearAllFilters() {
    setState(() {
      _selectedKind = null;
      _selectedBankKey = null;
      _dateFilter = const JalaliDateFilter.all();
    });
  }

  List<BankSmsMessage> _filtered(List<BankSmsMessage> all) {
    final query = _searchController.text.trim().toLowerCase();
    final (DateTime? start, DateTime? end) = _dateFilter.bounds();

    return all.where((m) {
      if (start != null && m.receivedAt.isBefore(start)) return false;
      if (end != null && !m.receivedAt.isBefore(end)) return false;

      if (_selectedBankKey != null && m.bankKey != _selectedBankKey) {
        return false;
      }
      if (_selectedKind != null && m.kind != _selectedKind) {
        return false;
      }
      if (query.isNotEmpty) {
        final inBody = m.body.toLowerCase().contains(query);
        final inBank =
            IranianBankRegistry.byKey(m.bankKey).name.toLowerCase().contains(query);
        final inSender = m.senderAddress.toLowerCase().contains(query);
        if (!inBody && !inBank && !inSender) return false;
      }
      return true;
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FinanceState state = context.watch<FinanceBloc>().state;
    final FinanceMapper mapper = FinanceMapper.of(state);
    final List<BankSmsMessage> allMessages = mapper.activeBankMessages;
    final List<UiBank> banks = mapper.detectedBanks;
    final List<BankSmsMessage> items = _filtered(allMessages);
    final int activeFilterCount =
        (_selectedKind != null ? 1 : 0) +
        (_selectedBankKey != null ? 1 : 0) +
        (_dateFilter.isActive ? 1 : 0);
    final String subtitle =
        activeFilterCount > 0 || _searchController.text.trim().isNotEmpty
        ? PersianFormat.digits(
            '${items.length} از ${allMessages.length} پیامک'
            '${_dateFilter.isActive ? ' • ${_dateFilter.label}' : ''}',
          )
        : PersianFormat.digits(
            '${allMessages.length} پیامک از ${banks.length} بانک',
          );

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Row(
              children: [
                if (widget.showBackButton) ...[
                  GlassButton.custom(
                    useOwnLayer: true,
                    quality: GlassQuality.standard,
                    width: 42,
                    height: 42,
                    stretch: 0.15,
                    label: 'بازگشت',
                    onTap: () => Navigator.of(context).maybePop(),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 20,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'پیامک‌های بانکی',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                GlassBackdropGroup(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FilterActionButton(
                        activeCount: activeFilterCount,
                        size: 40,
                        onTap: () => _openFilterSheet(mapper),
                      ),
                      const SizedBox(width: 8),
                      GlassButton.custom(
                        useOwnLayer: true,
                        quality: GlassQuality.standard,
                        width: 40,
                        height: 40,
                        stretch: 0.12,
                        label: _searching ? 'بستن جستجو' : 'جستجو',
                        onTap: () {
                          setState(() {
                            _searching = !_searching;
                            if (!_searching) _searchController.clear();
                          });
                        },
                        child: Icon(
                          _searching
                              ? Icons.close_rounded
                              : Icons.search_rounded,
                          size: 20,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(width: 8),
                      GlassButton.custom(
                        useOwnLayer: true,
                        quality: GlassQuality.standard,
                        width: 40,
                        height: 40,
                        stretch: 0.12,
                        enabled: !state.syncing,
                        label: 'بروزرسانی پیامک‌ها',
                        onTap: () => context.read<FinanceBloc>().add(
                          const FinanceSyncRequested(),
                        ),
                        child: state.syncing
                            ? SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: scheme.primary,
                                ),
                              )
                            : Icon(
                                Icons.refresh_rounded,
                                size: 20,
                                color: scheme.onSurface,
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_searching)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: GlassSearchBar(
                controller: _searchController,
                autofocus: true,
                useOwnLayer: true,
                quality: GlassQuality.standard,
                settings: SiahehGlass.inputSettings(theme.brightness),
                placeholder: 'جستجو',
                searchIconColor: AppColors.textSecondary(theme.brightness),
                clearIconColor: AppColors.textSecondary(theme.brightness),
                textStyle: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurface,
                ),
                placeholderStyle: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted(theme.brightness),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
          if (activeFilterCount > 0) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 38,
              child: GlassBackdropGroup(
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    if (_selectedKind != null)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: SiahehGlassChip(
                            selected: true,
                            label: bankSmsKindLabel(_selectedKind!),
                            onTap: () => _openFilterSheet(mapper),
                            onDeleted: () =>
                                setState(() => _selectedKind = null),
                          ),
                        ),
                      ),
                    if (_selectedBankKey != null)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: SiahehGlassChip(
                            selected: true,
                            icon: BankLogo(
                              bankKey: _selectedBankKey!,
                              size: 18,
                            ),
                            label: FinanceMapper.bank(_selectedBankKey!).name,
                            onTap: () => _openFilterSheet(mapper),
                            onDeleted: () =>
                                setState(() => _selectedBankKey = null),
                          ),
                        ),
                      ),
                    if (_dateFilter.isActive)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: JalaliDateFilterChip(
                            filter: _dateFilter,
                            onTap: () => _openDateFilterPicker(mapper),
                            onClear: () => setState(
                              () => _dateFilter = const JalaliDateFilter.all(),
                            ),
                          ),
                        ),
                      ),
                    if (activeFilterCount >= 2)
                      Center(
                        child: SiahehGlassChip(
                          selected: false,
                          icon: Icon(
                            Icons.clear_all_rounded,
                            size: 16,
                            color: scheme.onSurface.withValues(alpha: 0.78),
                          ),
                          label: 'پاک کردن همه',
                          onTap: _clearAllFilters,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Expanded(
            child: !state.hasPermission
                ? _PermissionEmptyState(
                    onGrant: () => context.read<FinanceBloc>().add(
                      const FinancePermissionRequested(),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: () async {
                      context.read<FinanceBloc>().add(
                        const FinanceSyncRequested(),
                      );
                    },
                    child: items.isEmpty
                        ? ListView(
                            children: [
                              const SizedBox(height: 80),
                              Center(
                                child: Text(
                                  'پیامک بانکی با این فیلتر یافت نشد',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: scheme.onSurface.withValues(alpha: 0.55),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: EdgeInsets.fromLTRB(
                              20,
                              8,
                              20,
                              widget.showBackButton
                                  ? MediaQuery.paddingOf(context).bottom + 32
                                  : SiahehGlass.floatingNavBottomInset,
                            ),
                            itemCount: items.length,
                            itemBuilder: (_, i) {
                              final UiBankMessage msg =
                                  mapper.toUiMessage(items[i]);
                              final bool hasLinkedTx =
                                  msg.transactionId != null &&
                                  mapper.transactionUiById(msg.transactionId) !=
                                      null;
                              return _BankMessageCard(
                                message: msg,
                                onOpenTransaction: !hasLinkedTx
                                    ? null
                                    : () {
                                        final tx = mapper.transactionUiById(
                                          msg.transactionId,
                                        );
                                        if (tx != null) {
                                          showTransactionEditSheet(context, tx);
                                        }
                                      },
                              );
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _BankMessageCard extends StatelessWidget {
  const _BankMessageCard({
    required this.message,
    this.onOpenTransaction,
  });

  final UiBankMessage message;
  final VoidCallback? onOpenTransaction;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    final (String kindLabel, Color kindColor) = switch (message.kind) {
      BankSmsKind.transaction => ('تراکنش', scheme.secondary),
      BankSmsKind.otp => ('رمز پویا', AppColors.amber(theme.brightness)),
      BankSmsKind.info => ('اطلاع‌رسانی', scheme.primary),
      BankSmsKind.unparsed => ('پارس‌نشده', scheme.error),
    };

    final String senderDisplay = PersianFormat.ltrIsolate(
      PersianFormat.digits(message.senderAddress),
    );

    return SiahehGlassCard(
      radius: 16,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              BankLogo(bankKey: message.bank.key, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message.bank.name,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '$senderDisplay • ${PersianFormat.digits('${message.dateLabel} ${message.timeLabel}')}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.textSecondary(theme.brightness),
                        fontFeatures: AppFonts.tabularNumbers,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: kindColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  kindLabel,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: kindColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            message.body,
            style: theme.textTheme.bodySmall?.copyWith(
              height: 1.65,
              color: scheme.onSurface.withValues(alpha: 0.88),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (onOpenTransaction != null)
                SiahehGlassPillButton(
                  icon: Icons.receipt_long_rounded,
                  label: 'مشاهده تراکنش',
                  accentLime: true,
                  onTap: onOpenTransaction!,
                ),
              const SizedBox(width: 8),
              SiahehGlassIconButton(
                icon: Icons.copy_rounded,
                label: 'کپی متن پیامک',
                size: 32,
                iconSize: 16,
                onTap: () {
                  Clipboard.setData(ClipboardData(text: message.body));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('متن پیامک کپی شد'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PermissionEmptyState extends StatelessWidget {
  const _PermissionEmptyState({required this.onGrant});

  final VoidCallback onGrant;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.sms_outlined,
              size: 48,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              'برای نمایش خودکار پیامک‌های بانک‌ها، دسترسی خواندن پیامک را فعال کنید.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            SiahehPrimaryGlassButton(
              onTap: onGrant,
              fullWidth: false,
              icon: Icons.lock_open_rounded,
              label: 'دادن دسترسی به پیامک',
            ),
          ],
        ),
      ),
    );
  }
}
