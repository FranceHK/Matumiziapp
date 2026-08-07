import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/enums.dart';
import '../../../core/providers/database_provider.dart';
import '../models/debt_model.dart';
import '../models/debt_payment_model.dart';
import '../repositories/debt_repository.dart';

final debtRepositoryProvider = Provider<DebtRepository>(
  (ref) => LocalDebtRepository(ref.watch(debtDaoProvider)),
);

final debtsProvider = StreamProvider<List<DebtModel>>(
  (ref) => ref.watch(debtRepositoryProvider).watchAll(),
);

final debtProvider = StreamProvider.family<DebtModel?, String>(
  (ref, id) => ref.watch(debtRepositoryProvider).watchById(id),
);

final debtPaymentsProvider =
    StreamProvider.family<List<DebtPaymentModel>, String>(
      (ref, debtId) => ref.watch(debtRepositoryProvider).watchPayments(debtId),
    );

/// Total outstanding: what the user owes minus what they are owed.
final netDebtProvider = FutureProvider<double>((ref) async {
  final debts = await ref.watch(debtsProvider.future);
  double owed = 0;
  double receivable = 0;
  for (final d in debts) {
    if (d.isSettled) continue;
    if (d.direction == DebtDirection.borrowed) {
      owed += d.remaining;
    } else {
      receivable += d.remaining;
    }
  }
  return receivable - owed;
});
