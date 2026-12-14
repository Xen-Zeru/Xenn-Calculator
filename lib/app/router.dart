import 'package:go_router/go_router.dart';
import 'package:xenn_calculator/app/routes.dart';
import 'package:xenn_calculator/features/calculator/presentation/calculator_screen.dart';
import 'package:xenn_calculator/features/formulas/presentation/formula_browser_screen.dart';
import 'package:xenn_calculator/features/history/presentation/history_screen.dart';
import 'package:xenn_calculator/features/search/presentation/formula_search_screen.dart';
import 'package:xenn_calculator/features/settings/presentation/settings_screen.dart';
import 'package:xenn_calculator/features/statistics/presentation/statistics_screen.dart';
import 'package:xenn_calculator/app/app_shell.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.calculator,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.calculator,
              builder: (context, state) => const CalculatorScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.statistics,
              builder: (context, state) => const StatisticsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.formulas,
              builder: (context, state) => const FormulaBrowserScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.search,
              builder: (context, state) => const FormulaSearchScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.history,
              builder: (context, state) => const HistoryScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);
