import 'package:go_router/go_router.dart';
import '../screens/splash_screen.dart';
import '../screens/shell_screen.dart';
import '../screens/home_screen.dart';
import '../screens/transactions_screen.dart';
import '../screens/analytics_screen.dart';
import '../screens/add_transaction_screen.dart';
import '../screens/paste_sms_screen.dart';
import '../screens/loans_screen.dart';
import '../screens/settings_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    // Splash
    GoRoute(
      path: '/splash',
      builder: (ctx, state) => const SplashScreen(),
    ),

    // Main shell with bottom nav
    StatefulShellRoute.indexedStack(
      builder: (ctx, state, shell) => ShellScreen(navigationShell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/home',
            builder: (ctx, state) => const HomeScreen(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/transactions',
            builder: (ctx, state) => const TransactionsScreen(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/analytics',
            builder: (ctx, state) => const AnalyticsScreen(),
          ),
        ]),
      ],
    ),

    // Full-screen routes (no bottom nav)
    GoRoute(
      path: '/add-transaction',
      builder: (ctx, state) => const AddTransactionScreen(),
    ),
    GoRoute(
      path: '/paste-sms',
      builder: (ctx, state) => const PasteSmsScreen(),
    ),
    GoRoute(
      path: '/loans',
      builder: (ctx, state) => const LoansScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (ctx, state) => const SettingsScreen(),
    ),
  ],
);
