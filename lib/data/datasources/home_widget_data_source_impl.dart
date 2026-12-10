import 'package:flutter/services.dart';
import 'package:siaheh/data/datasources/home_widget_data_source.dart';
import 'package:siaheh/domain/entities/category_ids.dart';
import 'package:siaheh/domain/entities/home_widget_snapshot.dart';
import 'package:siaheh/domain/entities/quick_expense_entry.dart';

/// Platform channel bridge to Siaheh's Android Home Screen widget & Quick-Add
/// translucent overlay (`com.example.siaheh/home_widget`).
class HomeWidgetDataSourceImpl implements HomeWidgetDataSource {
  static const MethodChannel _channel = MethodChannel(
    'com.example.siaheh/home_widget',
  );

  @override
  Future<void> updateWidget(HomeWidgetSnapshot snapshot) async {
    try {
      await _channel.invokeMethod<void>('updateWidget', {
        'totalBalanceLabel': snapshot.totalBalanceLabel,
        'monthExpenseLabel': snapshot.monthExpenseLabel,
        'safeToSpendLabel': snapshot.safeToSpendLabel,
        'monthLabel': snapshot.monthLabel,
        'themeMode': snapshot.themeMode,
        'hideAmounts': snapshot.hideAmounts,
        'isPro': snapshot.isPro,
      });
    } on MissingPluginException {
      // Safe no-op in headless tests / non-Android hosts.
    } on PlatformException {
      // Best-effort UI sync.
    }
  }

  @override
  Future<List<QuickExpenseEntry>> consumePendingQuickExpenses() async {
    try {
      final List<dynamic>? rawList = await _channel.invokeListMethod<dynamic>(
        'consumePendingQuickExpenses',
      );
      if (rawList == null || rawList.isEmpty) return const [];

      final List<QuickExpenseEntry> entries = <QuickExpenseEntry>[];
      for (final item in rawList) {
        if (item is! Map) continue;
        final int amountRial = (item['amountRial'] as num?)?.toInt() ?? 0;
        if (amountRial <= 0) continue;
        final String id = (item['id'] as String?) ?? '';
        final String categoryId =
            (item['categoryId'] as String?) ?? CategoryIds.food;
        final String title = (item['title'] as String?) ?? categoryId;
        final int occurredAtMs =
            (item['occurredAtMs'] as num?)?.toInt() ??
            DateTime.now().millisecondsSinceEpoch;
        entries.add(
          QuickExpenseEntry(
            id: id.isEmpty ? 'quick_$occurredAtMs' : id,
            amountRial: amountRial,
            title: title.trim().isEmpty ? categoryId : title.trim(),
            categoryId: categoryId,
            occurredAt: DateTime.fromMillisecondsSinceEpoch(occurredAtMs),
          ),
        );
      }
      return entries;
    } on MissingPluginException {
      return const [];
    } on PlatformException {
      return const [];
    }
  }

  @override
  Future<bool> requestPinWidget() async {
    try {
      final bool? pinned = await _channel.invokeMethod<bool>(
        'requestPinWidget',
      );
      return pinned ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
