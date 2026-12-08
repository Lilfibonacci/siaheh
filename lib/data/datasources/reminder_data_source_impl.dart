import 'dart:io';

import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:siaheh/core/utils/persian_format.dart';
import 'package:siaheh/data/datasources/reminder_data_source.dart';
import 'package:siaheh/domain/entities/financial_obligation.dart';

/// Schedules offline local Android notifications for unpaid installments and
/// cheques via `AlarmManager` on [MethodChannel] `com.example.siaheh/reminders`.
class ReminderDataSourceImpl implements ReminderDataSource {
  static const MethodChannel _channel = MethodChannel(
    'com.example.siaheh/reminders',
  );

  bool _permissionChecked = false;

  Future<void> _ensureNotificationPermission() async {
    if (_permissionChecked || !Platform.isAndroid) return;
    _permissionChecked = true;
    try {
      final status = await Permission.notification.status;
      if (status.isDenied) {
        await Permission.notification.request();
      }
    } catch (_) {
      // Safe fallback in headless/test environments.
    }
  }

  @override
  Future<void> syncReminders(List<FinancialObligation> items) async {
    final DateTime now = DateTime.now();
    final List<Map<String, dynamic>> payloads = <Map<String, dynamic>>[];
    bool hasFutureReminder = false;

    for (final item in items) {
      if (item.isPaid) continue;

      final String amountToman = PersianFormat.toman(item.amountRial);
      final String kindWord = item.kind == ObligationKind.cheque ? 'چک' : 'قسط';

      if (item.reminderDaysBefore > 0) {
        final DateTime preDate = DateTime(
          item.dueDate.year,
          item.dueDate.month,
          item.dueDate.day,
          9,
        ).subtract(Duration(days: item.reminderDaysBefore));

        if (preDate.isAfter(now)) {
          hasFutureReminder = true;
          payloads.add({
            'id': '${item.id}_pre',
            'title': 'یادآور سررسید $kindWord: ${item.title}',
            'body':
                '${PersianFormat.digits('${item.reminderDaysBefore}')} روز تا سررسید • مبلغ $amountToman تومان',
            'triggerAtMs': preDate.millisecondsSinceEpoch,
          });
        }
      }

      final DateTime dueMorning = DateTime(
        item.dueDate.year,
        item.dueDate.month,
        item.dueDate.day,
        9,
      );
      if (dueMorning.isAfter(now)) {
        hasFutureReminder = true;
        payloads.add({
          'id': '${item.id}_due',
          'title': 'سررسید امروز $kindWord: ${item.title}',
          'body': 'امروز موعد پرداخت $amountToman تومان است.',
          'triggerAtMs': dueMorning.millisecondsSinceEpoch,
        });
      }
    }

    if (hasFutureReminder) {
      await _ensureNotificationPermission();
    }

    try {
      await _channel.invokeMethod<void>('syncReminders', {
        'reminders': payloads,
      });
    } on MissingPluginException {
      // No native platform handler in unit/widget tests or non-Android platforms.
    } on PlatformException {
      // Best-effort offline scheduling; never break persistence flow.
    }
  }
}
