// F8 Budget notifications (see docs/adr/0009-basic-budget-notifications.md)
//
// How it works:
// 1. initNotifications() runs once in main()
// 2. requestNotificationPermission() runs when the main screen opens
//    (Android 13+ shows the "Allow notifications?" popup)
// 3. checkBudgetAndNotify(db) runs after every saved transaction and after the
//    budget is saved. If this month's spending passes 80% or 100% of the
//    budget for the first time, it shows a notification.
//
// The column budgets.notified_level remembers the highest level already
// notified this month (0, 80 or 100), so the same alert is not sent again
// every time a transaction is saved.
//
// Notifications are skipped on web (Chrome). Test them on the emulator.

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:sqflite/sqflite.dart';

import 'main.dart';

final FlutterLocalNotificationsPlugin notificationsPlugin =
    FlutterLocalNotificationsPlugin();

/// Android channel: users can see/turn off "Budget alerts" in phone settings
const AndroidNotificationDetails budgetChannel = AndroidNotificationDetails(
  'budget_alerts',
  'Budget alerts',
  channelDescription: 'Alerts when spending reaches 80% or 100% of the budget',
  importance: Importance.high,
  priority: Priority.high,
);

Future<void> initNotifications() async {
  if (kIsWeb) return;
  try {
    // '@mipmap/ic_launcher' = use the app icon as the notification icon
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwin = DarwinInitializationSettings();
    const settings = InitializationSettings(
      android: android,
      iOS: darwin,
      macOS: darwin,
    );
    await notificationsPlugin.initialize(settings: settings);
  } catch (e) {
    // If notifications fail, the rest of the app should still work
    logError('initNotifications', e);
  }
}

Future<void> requestNotificationPermission() async {
  if (kIsWeb) return;
  try {
    // Get the Android part of the plugin (null when not running on Android)
    final android = notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      await android.requestNotificationsPermission();
    }
  } catch (e) {
    logError('requestNotificationPermission', e);
  }
}

/// Compare this month's expenses with this month's budget, and notify once
/// at 80% and once at 100%.
Future<void> checkBudgetAndNotify(Database db) async {
  if (kIsWeb) return;

  final month = monthKey(DateTime.now());

  // 1. This month's budget (no row = no budget = nothing to check)
  final budgetRows = await db.query(
    'budgets',
    where: 'month = ?',
    whereArgs: [month],
  );
  if (budgetRows.isEmpty) return;
  final budget = toDouble(budgetRows.first['amount']);
  final notifiedLevel = budgetRows.first['notified_level'] as int;
  if (budget <= 0) return;

  // 2. This month's total expenses
  final spentRows = await db.rawQuery(
    '''
    SELECT SUM(amount) AS total
    FROM transactions
    WHERE type = 'expense' AND date LIKE ?
  ''',
    ['$month%'],
  );
  final spent = toDouble(spentRows.first['total']);

  // 3. Percent used
  final percent = spent / budget * 100;

  // 4. Notify only if we passed a level that was not notified yet
  int newLevel = notifiedLevel;
  try {
    if (percent >= 100 && notifiedLevel < 100) {
      await notificationsPlugin.show(
        id: 100,
        title: 'Over budget! 🥺',
        body:
            'You spent ${formatMoney(spent)} of your ${formatMoney(budget)} budget this month.',
        notificationDetails: const NotificationDetails(android: budgetChannel),
      );
      newLevel = 100;
    } else if (percent >= 80 && notifiedLevel < 80) {
      await notificationsPlugin.show(
        id: 80,
        title: 'Budget almost used 🌷',
        body:
            'You used ${percent.toStringAsFixed(0)}% of this month\'s budget. Spend carefully!',
        notificationDetails: const NotificationDetails(android: budgetChannel),
      );
      newLevel = 80;
    }
  } catch (e) {
    logError('checkBudgetAndNotify', e);
  }

  // 5. Remember the level, so the same alert is not shown again this month
  if (newLevel != notifiedLevel) {
    await db.update(
      'budgets',
      {'notified_level': newLevel},
      where: 'month = ?',
      whereArgs: [month],
    );
  }
}

void logError(String where, Object e) {
  // ignore: avoid_print
  print('[Bloomie] $where failed: $e');
}