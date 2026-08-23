import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../presentation/add_edit_expense_screen/add_edit_expense_screen.dart';
import '../presentation/expense_dashboard_screen/expense_dashboard_screen.dart';
import '../presentation/expense_history_screen/expense_history_screen.dart';
import '../presentation/settlement_screen/settlement_screen.dart';
import '../presentation/machine_dashboard_screen/machine_dashboard_screen.dart';
import '../presentation/machine_profile_screen/machine_profile_screen.dart';
import '../presentation/daily_report_screen/daily_report_screen.dart';
import '../presentation/customer_management_screen/customer_management_screen.dart';
import '../presentation/money_dashboard_screen/money_dashboard_screen.dart';
import '../presentation/maintenance_screen/maintenance_screen.dart';
import '../presentation/partner_ledger_screen/partner_ledger_screen.dart';
import '../presentation/rent_management_screen/rent_management_screen.dart';
import '../presentation/monthly_summary_screen/monthly_summary_screen.dart';
import '../widgets/app_scaffold.dart';

class AppRoutes {
  static const String initial = '/';
  static const String expenseDashboardScreen = '/expense-dashboard-screen';
  static const String addEditExpenseScreen = '/add-edit-expense-screen';
  static const String expenseHistoryScreen = '/expense-history-screen';
  static const String settlementScreen = '/settlement-screen';
  // New machine tracker routes
  static const String machineDashboardScreen = '/machine-dashboard';
  static const String machineProfileScreen = '/machine-profile';
  static const String dailyReportScreen = '/daily-report';
  static const String customerManagementScreen = '/customers';
  static const String moneyDashboardScreen = '/money-dashboard';
  static const String maintenanceScreen = '/maintenance';
  static const String partnerLedgerScreen = '/partner-ledger';
  static const String rentManagementScreen = '/rent-management';
  static const String monthlySummaryScreen = '/monthly-summary';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.machineDashboardScreen,
  routes: [
    GoRoute(
      path: AppRoutes.settlementScreen,
      pageBuilder: (context, state) => CustomTransitionPage(
        child: const SettlementScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                .animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 280),
      ),
    ),
    // Push routes (no bottom nav)
    GoRoute(
      path: AppRoutes.machineProfileScreen,
      pageBuilder: (context, state) => CustomTransitionPage(
        child: const MachineProfileScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                .animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 280),
      ),
    ),
    GoRoute(
      path: AppRoutes.dailyReportScreen,
      pageBuilder: (context, state) => CustomTransitionPage(
        child: const DailyReportScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                .animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 280),
      ),
    ),
    GoRoute(
      path: AppRoutes.customerManagementScreen,
      pageBuilder: (context, state) => CustomTransitionPage(
        child: const CustomerManagementScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                .animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 280),
      ),
    ),
    GoRoute(
      path: AppRoutes.moneyDashboardScreen,
      pageBuilder: (context, state) => CustomTransitionPage(
        child: const MoneyDashboardScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                .animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 280),
      ),
    ),
    GoRoute(
      path: AppRoutes.maintenanceScreen,
      pageBuilder: (context, state) => CustomTransitionPage(
        child: const MaintenanceScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                .animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 280),
      ),
    ),
    GoRoute(
      path: AppRoutes.partnerLedgerScreen,
      pageBuilder: (context, state) => CustomTransitionPage(
        child: const PartnerLedgerScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                .animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 280),
      ),
    ),
    GoRoute(
      path: AppRoutes.rentManagementScreen,
      pageBuilder: (context, state) => CustomTransitionPage(
        child: const RentManagementScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                .animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 280),
      ),
    ),
    GoRoute(
      path: AppRoutes.monthlySummaryScreen,
      pageBuilder: (context, state) => CustomTransitionPage(
        child: const MonthlySummaryScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                .animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 280),
      ),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppScaffold(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.machineDashboardScreen,
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: MachineDashboardScreen()),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.expenseDashboardScreen,
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: ExpenseDashboardScreen()),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.addEditExpenseScreen,
              pageBuilder: (context, state) => NoTransitionPage(
                child: AddEditExpenseScreen(
                  expenseData: state.extra as Map<String, dynamic>?,
                ),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.expenseHistoryScreen,
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: ExpenseHistoryScreen()),
            ),
          ],
        ),
      ],
    ),
  ],
);
