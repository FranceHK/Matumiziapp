import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/budgets/providers/budget_providers.dart';
import '../../features/transactions/providers/transaction_providers.dart';
import '../models/app_settings.dart';
import '../services/notification_service.dart';
import '../utils/formatters.dart';
import 'settings_provider.dart';

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(FlutterLocalNotificationsPlugin()),
);

/// Entry point for scheduling reminders from anywhere in the app.
///
/// A notifier rather than a bare function because both widgets (`WidgetRef`)
/// and providers (`Ref`) need to trigger it, and only a notifier owns a `Ref`
/// they can both reach.
final reminderControllerProvider = NotifierProvider<ReminderController, void>(
  ReminderController.new,
);

class ReminderController extends Notifier<void> {
  @override
  void build() {}

  /// Re-applies every reminder from the current settings.
  ///
  /// Reminder text has to be built while the app is open (the OS just replays
  /// a string later), so this also folds in the newest transaction data.
  Future<void> sync() => syncReminders(ref);

  /// See [checkBudgetAlert].
  Future<String?> budgetAlert() => checkBudgetAlert(ref);
}

Future<void> syncReminders(Ref ref) async {
  final service = ref.read(notificationServiceProvider);
  final settings = ref.read(settingsProvider);
  final transactions = ref.read(transactionsProvider).value ?? const [];

  DateTime? lastRecordedAt;
  for (final t in transactions) {
    if (lastRecordedAt == null || t.createdAt.isAfter(lastRecordedAt)) {
      lastRecordedAt = t.createdAt;
    }
  }

  await service.syncAll(
    settings,
    lastRecordedAt: lastRecordedAt,
    weeklySummaryText: _weeklySummaryText(ref, settings),
  );
}

/// Checks every active budget after a transaction is saved and returns the
/// warning to show, or null when nothing is near its limit.
///
/// This deliberately runs at record time rather than on a schedule: a budget
/// warning is only useful at the moment the spending happens.
Future<String?> checkBudgetAlert(Ref ref) async {
  final settings = ref.read(settingsProvider);
  if (!settings.budgetAlertEnabled) return null;

  final statuses = await ref.read(budgetStatusesProvider.future);
  for (final status in statuses) {
    if (status.percentUsed < 80) continue;
    final name = status.budget.name;
    final message = status.isOverspent
        ? 'Umevuka bajeti ya "$name" '
              '(${Formatters.currency(status.spent, settings.currencyCode)}).'
        : 'Umetumia ${status.percentUsed.round()}% ya bajeti ya "$name".';
    await ref.read(notificationServiceProvider).showBudgetAlert(message);
    return message;
  }
  return null;
}

String? _weeklySummaryText(Ref ref, AppSettings settings) {
  final transactions = ref.read(transactionsProvider).value;
  if (transactions == null || transactions.isEmpty) return null;

  final now = DateTime.now();
  final weekAgo = now.subtract(const Duration(days: 7));
  var spent = 0.0;
  for (final t in transactions) {
    if (!t.isIncome && t.date.isAfter(weekAgo)) spent += t.amount;
  }
  if (spent <= 0) return null;
  return 'Wiki iliyopita ulitumia '
      '${Formatters.currency(spent, settings.currencyCode)}.';
}
