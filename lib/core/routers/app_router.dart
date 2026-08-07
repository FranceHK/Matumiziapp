import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/authentication/providers/auth_providers.dart';
import '../../features/authentication/screens/lock_screen.dart';
import '../../features/authentication/screens/login_screen.dart';
import '../../features/authentication/screens/setup_pin_screen.dart';
import '../../features/budgets/providers/budget_providers.dart';
import '../../features/budgets/screens/budget_detail_screen.dart';
import '../../features/budgets/screens/budget_form_screen.dart';
import '../../features/budgets/screens/budgets_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/debts/providers/debt_providers.dart';
import '../../features/debts/screens/debt_detail_screen.dart';
import '../../features/debts/screens/debt_form_screen.dart';
import '../../features/debts/screens/debts_screen.dart';
import '../../features/goals/providers/goal_providers.dart';
import '../../features/goals/screens/goal_detail_screen.dart';
import '../../features/goals/screens/goal_form_screen.dart';
import '../../features/goals/screens/goals_screen.dart';
import '../../features/onboarding/providers/onboarding_providers.dart';
import '../../features/onboarding/screens/onboarding_screen.dart';
import '../../features/onboarding/screens/register_screen.dart';
import '../../features/onboarding/screens/splash_screen.dart';
import '../../features/shopping/screens/shopping_list_screen.dart';
import '../../features/reports/screens/reports_screen.dart';
import '../../features/search/screens/search_screen.dart';
import '../../features/settings/screens/legal_screen.dart';
import '../../features/settings/screens/security_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/transactions/providers/transaction_providers.dart';
import '../../features/transactions/screens/transaction_detail_screen.dart';
import '../../features/transactions/screens/transaction_form_screen.dart';
import '../../features/transactions/screens/transactions_screen.dart';
import '../../features/wallets/providers/wallet_providers.dart';
import '../../features/wallets/screens/wallet_detail_screen.dart';
import '../../features/wallets/screens/wallet_form_screen.dart';
import '../../features/wallets/screens/wallets_screen.dart';
import 'root_shell.dart';

/// Reads a `?id=` query parameter from the current route.
String? _idParam(BuildContext context) =>
    GoRouterState.of(context).uri.queryParameters['id'];

String? _queryParam(BuildContext context, String name) =>
    GoRouterState.of(context).uri.queryParameters[name];

/// App-wide GoRouter. Refreshes whenever auth or onboarding state changes so
/// the lock and first-launch redirects stay in sync.
final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final path = state.uri.path;

      // 1. App lock gate.
      final auth = ref.read(authStateProvider);
      if (auth.locked && path != '/lock') {
        return '/lock';
      }
      if (!auth.locked && path == '/lock') {
        return '/';
      }

      // 2. First-launch onboarding gate.
      final onboarding = ref.read(onboardingControllerProvider);
      if (onboarding.isLoading) {
        return path == SplashScreen.routePath ? null : SplashScreen.routePath;
      }
      if (!onboarding.isComplete &&
          path != OnboardingScreen.routePath &&
          path != RegisterScreen.routePath &&
          path != LoginScreen.routePath) {
        return OnboardingScreen.routePath;
      }
      // The profile has loaded, so the splash has nothing left to wait for.
      // Without this the app strands there: the branch above parks us on
      // /splash while loading, and nothing ever moves us off it afterwards.
      if (path == SplashScreen.routePath) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: SplashScreen.routePath,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: OnboardingScreen.routePath,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: RegisterScreen.routePath,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: LoginScreen.routePath,
        builder: (context, state) => const LoginScreen(),
      ),
      // Branch order == bottom-nav order: Home, Bajeti, Orodha, Account. The
      // 5th nav item ("Ongeza Matumizi") is a center action button in
      // RootShell, not a branch — it just pushes TransactionFormScreen.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => RootShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/budgets',
                builder: (context, state) => const BudgetsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/orodha',
                builder: (context, state) => const ShoppingListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
              GoRoute(
                path: '/settings/security',
                builder: (context, state) => const SecurityScreen(),
              ),
              GoRoute(
                path: LegalScreen.termsRoutePath,
                builder: (context, state) => const LegalScreen(
                  title: 'Masharti ya Matumizi',
                  body: termsBody,
                ),
              ),
              GoRoute(
                path: LegalScreen.privacyRoutePath,
                builder: (context, state) => const LegalScreen(
                  title: 'Sera ya Faragha',
                  body: privacyBody,
                ),
              ),
              GoRoute(
                path: LegalScreen.sourceRoutePath,
                builder: (context, state) => const LegalScreen(
                  title: 'Msimbo wa Chanzo',
                  body: sourceBody,
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: LockScreenRoute.path,
        builder: (context, state) => const LockScreen(),
      ),
      GoRoute(
        path: SetupPinScreen.routePath,
        builder: (context, state) => const SetupPinScreen(),
      ),
      // Transactions
      GoRoute(
        path: '/transactions',
        builder: (context, state) => const TransactionsScreen(),
      ),
      GoRoute(
        path: TransactionFormScreen.routePath,
        builder: (context, state) => _TransactionFormRoute(),
      ),
      GoRoute(
        path: '/transactions/:id',
        builder: (context, state) =>
            TransactionDetailScreen(transactionId: state.pathParameters['id']!),
      ),
      // Wallets — pushed from the Home quick-actions card; not a bottom-nav
      // tab, so it lives outside the shell (same pattern as Goals/Debts).
      GoRoute(
        path: '/wallets',
        builder: (context, state) => const WalletsScreen(),
      ),
      GoRoute(
        path: WalletFormScreen.routePath,
        builder: (context, state) => _WalletFormRoute(),
      ),
      GoRoute(
        path: '/wallets/:id',
        builder: (context, state) =>
            WalletDetailScreen(walletId: state.pathParameters['id']!),
      ),
      // Budgets
      GoRoute(
        path: BudgetFormScreen.routePath,
        builder: (context, state) => _BudgetFormRoute(),
      ),
      GoRoute(
        path: '/budgets/:id',
        builder: (context, state) =>
            BudgetDetailScreen(budgetId: state.pathParameters['id']!),
      ),
      // Goals
      GoRoute(
        path: GoalsScreen.routePath,
        builder: (context, state) => const GoalsScreen(),
      ),
      GoRoute(
        path: GoalFormScreen.routePath,
        builder: (context, state) => _GoalFormRoute(),
      ),
      GoRoute(
        path: '/goals/:id',
        builder: (context, state) =>
            GoalDetailScreen(goalId: state.pathParameters['id']!),
      ),
      // Debts
      GoRoute(
        path: DebtsScreen.routePath,
        builder: (context, state) => const DebtsScreen(),
      ),
      GoRoute(
        path: DebtFormScreen.routePath,
        builder: (context, state) => _DebtFormRoute(),
      ),
      GoRoute(
        path: '/debts/:id',
        builder: (context, state) =>
            DebtDetailScreen(debtId: state.pathParameters['id']!),
      ),
      // Reports + search
      GoRoute(
        path: ReportsScreen.routePath,
        builder: (context, state) => const ReportsScreen(),
      ),
      GoRoute(
        path: SearchScreen.routePath,
        builder: (context, state) => const SearchScreen(),
      ),
    ],
  );

  ref.listen(authStateProvider, (_, __) => router.refresh());
  ref.listen(onboardingControllerProvider, (_, __) => router.refresh());
  return router;
});

class LockScreenRoute {
  static const String path = '/lock';
}

class _LoadingShell extends StatelessWidget {
  const _LoadingShell({this.label = 'Loading…'});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ),
    );
  }
}

/// Adapter that loads a transaction by `?id=` then hands it to the form.
class _TransactionFormRoute extends ConsumerWidget {
  const _TransactionFormRoute();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = _idParam(context);
    final walletId = _queryParam(context, 'wallet');
    if (id == null) {
      return TransactionFormScreen(walletId: walletId);
    }
    return ref
        .watch(transactionByIdProvider(id))
        .when(
          loading: () => const _LoadingShell(),
          error: (e, _) => _LoadingShell(label: '$e'),
          data: (tx) =>
              TransactionFormScreen(transaction: tx, walletId: walletId),
        );
  }
}

class _WalletFormRoute extends ConsumerWidget {
  const _WalletFormRoute();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = _idParam(context);
    if (id == null) return const WalletFormScreen();
    return ref
        .watch(walletByIdProvider(id))
        .when(
          loading: () => const _LoadingShell(),
          error: (e, _) => _LoadingShell(label: '$e'),
          data: (wallet) => WalletFormScreen(wallet: wallet),
        );
  }
}

class _BudgetFormRoute extends ConsumerWidget {
  const _BudgetFormRoute();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = _idParam(context);
    if (id == null) return const BudgetFormScreen();
    return ref
        .watch(budgetByIdProvider(id))
        .when(
          loading: () => const _LoadingShell(),
          error: (e, _) => _LoadingShell(label: '$e'),
          data: (budget) => BudgetFormScreen(budget: budget),
        );
  }
}

class _GoalFormRoute extends ConsumerWidget {
  const _GoalFormRoute();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = _idParam(context);
    if (id == null) return const GoalFormScreen();
    return ref
        .watch(goalProvider(id))
        .when(
          loading: () => const _LoadingShell(),
          error: (e, _) => _LoadingShell(label: '$e'),
          data: (goal) => GoalFormScreen(goal: goal),
        );
  }
}

class _DebtFormRoute extends ConsumerWidget {
  const _DebtFormRoute();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = _idParam(context);
    if (id == null) return const DebtFormScreen();
    return ref
        .watch(debtProvider(id))
        .when(
          loading: () => const _LoadingShell(),
          error: (e, _) => _LoadingShell(label: '$e'),
          data: (debt) => DebtFormScreen(debt: debt),
        );
  }
}
