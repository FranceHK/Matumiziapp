import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/database_provider.dart';
import '../models/goal_model.dart';
import '../repositories/goal_repository.dart';

final goalRepositoryProvider = Provider<GoalRepository>(
  (ref) => LocalGoalRepository(ref.watch(goalDaoProvider)),
);

final goalsProvider = StreamProvider<List<GoalModel>>(
  (ref) => ref.watch(goalRepositoryProvider).watchAll(),
);

final goalProvider = StreamProvider.family<GoalModel?, String>(
  (ref, id) => ref.watch(goalRepositoryProvider).watchById(id),
);

/// Sum of goal target amounts across all active goals.
final totalGoalsTargetProvider = FutureProvider<double>((ref) async {
  final goals = await ref.watch(goalsProvider.future);
  return goals.fold<double>(0, (sum, g) => sum + g.targetAmount);
});
