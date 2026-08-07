import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/database_provider.dart';
import '../models/user_profile_model.dart';
import '../repositories/user_profile_repository.dart';

final userProfileRepositoryProvider = Provider<UserProfileRepository>(
  (ref) => LocalUserProfileRepository(ref.watch(userProfileDaoProvider)),
);

/// The current profile, or null before onboarding completes.
final userProfileProvider = StreamProvider<UserProfileModel?>(
  (ref) => ref.watch(userProfileRepositoryProvider).watchProfile(),
);

/// Gate state controlling the onboarding redirect.
class OnboardingState {
  const OnboardingState({required this.isLoading, required this.isComplete});

  final bool isLoading;
  final bool isComplete;
}

/// Tracks whether the user has finished registration. Starts "loading" while
/// the profile is read from the local database, then settles on a decision.
final onboardingControllerProvider =
    NotifierProvider<OnboardingController, OnboardingState>(
      OnboardingController.new,
    );

class OnboardingController extends Notifier<OnboardingState> {
  @override
  OnboardingState build() {
    _load();
    return const OnboardingState(isLoading: true, isComplete: false);
  }

  Future<void> _load() async {
    UserProfileModel? profile;
    try {
      profile = await ref.read(userProfileRepositoryProvider).getProfile();
    } catch (_) {
      // A failed read must still settle the gate — leaving `isLoading` true
      // would strand the app on the splash screen with no way forward.
      profile = null;
    }
    state = OnboardingState(isLoading: false, isComplete: profile != null);
  }

  /// Called by the registration screen after a profile is saved so the
  /// router gate unlocks immediately.
  void setComplete() =>
      state = const OnboardingState(isLoading: false, isComplete: true);

  /// Reloads from storage (e.g. after profile edits).
  Future<void> refresh() => _load();

  /// Clears the local profile and returns the app to the onboarding gate so
  /// the user lands back on the login screen.
  Future<void> logout() async {
    await ref.read(userProfileRepositoryProvider).deleteProfile();
    state = const OnboardingState(isLoading: false, isComplete: false);
  }
}
