import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/spending_planner/spending_plan_detail_screen.dart';
import '../features/spending_planner/spending_plan_form.dart';
import '../features/budget/budget_form.dart';
import '../features/budget/budget_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/goals/goal_form.dart';
import '../features/goals/goals_screen.dart';
import '../features/grocery/grocery_form.dart';
import '../features/grocery/grocery_screen.dart';
import '../features/investments/investment_form.dart';
import '../features/investments/investments_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/transactions/recurring/recurring_form.dart';
import '../features/transactions/recurring/recurring_screen.dart';
import '../features/transactions/transaction_form.dart';
import '../features/transactions/transactions_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/dashboard',
  routes: [
    ShellRoute(
      builder: (context, state, child) => AppShell(
        location: state.uri.path,
        child: child,
      ),
      routes: [
        GoRoute(
          path: '/dashboard',
          builder: (_, __) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/transactions',
          builder: (_, __) => const TransactionsScreen(),
          routes: [
            GoRoute(
              path: 'new',
              builder: (_, __) => const TransactionForm(),
            ),
            GoRoute(
              path: 'edit/:id',
              builder: (_, state) =>
                  TransactionForm(editId: state.pathParameters['id']),
            ),
            GoRoute(
              path: 'duplicate/:id',
              builder: (_, state) => TransactionForm(
                duplicateFromId: state.pathParameters['id'],
              ),
            ),
            GoRoute(
              path: 'recurring',
              builder: (_, __) => const RecurringScreen(),
              routes: [
                GoRoute(
                  path: 'new',
                  builder: (_, __) => const RecurringForm(),
                ),
                GoRoute(
                  path: 'edit/:id',
                  builder: (_, state) =>
                      RecurringForm(editId: state.pathParameters['id']),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/investments',
          builder: (_, __) => const InvestmentsScreen(),
          routes: [
            GoRoute(
              path: 'new',
              builder: (_, __) => const InvestmentForm(),
            ),
            GoRoute(
              path: 'edit/:id',
              builder: (_, state) =>
                  InvestmentForm(editId: state.pathParameters['id']),
            ),
            GoRoute(
              path: 'instrument/edit/:id',
              builder: (_, state) => InvestmentForm(
                editInstrumentId: state.pathParameters['id'],
              ),
            ),
          ],
        ),
        GoRoute(
          path: '/goals',
          builder: (_, __) => const GoalsScreen(),
          routes: [
            GoRoute(
              path: 'new',
              builder: (_, __) => const GoalForm(),
            ),
            GoRoute(
              path: 'edit/:id',
              builder: (_, state) =>
                  GoalForm(editId: state.pathParameters['id']),
            ),
            // Spending plans live under /goals because they share its screen.
            // Fixed path segments ('new', 'edit', 'view') keep every route
            // unambiguous instead of relying on match order against ':id'.
            GoRoute(
              path: 'plan/new',
              builder: (_, __) => const SpendingPlanForm(),
            ),
            GoRoute(
              path: 'plan/edit/:id',
              builder: (_, state) =>
                  SpendingPlanForm(editId: state.pathParameters['id']),
            ),
            GoRoute(
              path: 'plan/view/:id',
              builder: (_, state) =>
                  SpendingPlanDetailScreen(listId: state.pathParameters['id']!),
              routes: [
                // Recording the expense that fulfils one checklist item.
                GoRoute(
                  path: 'log/:itemId',
                  builder: (_, state) => TransactionForm(
                    bucketListId: state.pathParameters['id'],
                    bucketListItemId: state.pathParameters['itemId'],
                  ),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/budget',
          builder: (_, __) => const BudgetScreen(),
          routes: [
            GoRoute(
              path: 'new',
              builder: (_, __) => const BudgetForm(),
            ),
            GoRoute(
              path: 'edit/:id',
              builder: (_, state) =>
                  BudgetForm(editId: state.pathParameters['id']),
            ),
          ],
        ),
        GoRoute(
          path: '/grocery',
          builder: (_, __) => const GroceryScreen(),
          routes: [
            GoRoute(
              path: 'new',
              builder: (_, __) => const GroceryForm(),
            ),
            GoRoute(
              path: 'edit/:id',
              builder: (_, state) =>
                  GroceryForm(editId: state.pathParameters['id']),
            ),
          ],
        ),
        GoRoute(
          path: '/settings',
          builder: (_, __) => const SettingsScreen(),
        ),
      ],
    ),
  ],
);

// ── Navigation destinations ───────────────────────────────────────────────────

class _NavDestination {
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String route;

  const _NavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.route,
  });
}

const _destinations = [
  _NavDestination(
    label: 'Dashboard',
    icon: Icons.dashboard_outlined,
    selectedIcon: Icons.dashboard,
    route: '/dashboard',
  ),
  _NavDestination(
    label: 'Transactions',
    icon: Icons.receipt_long_outlined,
    selectedIcon: Icons.receipt_long,
    route: '/transactions',
  ),
  _NavDestination(
    label: 'Investments',
    icon: Icons.trending_up_outlined,
    selectedIcon: Icons.trending_up,
    route: '/investments',
  ),
  _NavDestination(
    label: 'Goals',
    icon: Icons.flag_outlined,
    selectedIcon: Icons.flag,
    route: '/goals',
  ),
  _NavDestination(
    label: 'Budget',
    icon: Icons.pie_chart_outline,
    selectedIcon: Icons.pie_chart,
    route: '/budget',
  ),
  _NavDestination(
    label: 'Grocery',
    icon: Icons.shopping_basket_outlined,
    selectedIcon: Icons.shopping_basket,
    route: '/grocery',
  ),
  _NavDestination(
    label: 'Settings',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
    route: '/settings',
  ),
];

int _locationToIndex(String location) {
  for (var i = 0; i < _destinations.length; i++) {
    if (location.startsWith(_destinations[i].route)) return i;
  }
  return 0;
}

// ── AppShell ──────────────────────────────────────────────────────────────────

class AppShell extends StatelessWidget {
  final Widget child;
  final String location;

  const AppShell({super.key, required this.child, required this.location});

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _locationToIndex(location);
    final isWide = MediaQuery.of(context).size.width >= 600;

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            _AppSidebar(
              selectedIndex: selectedIndex,
              onSelect: (i) => context.go(_destinations[i].route),
            ),
            Container(width: 1, color: Theme.of(context).dividerColor),
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (i) => context.go(_destinations[i].route),
        destinations: _destinations
            .map(
              (d) => NavigationDestination(
                icon: Icon(d.icon),
                selectedIcon: Icon(d.selectedIcon),
                label: d.label,
              ),
            )
            .toList(),
      ),
    );
  }
}

// ── Sidebar ───────────────────────────────────────────────────────────────────

// Main nav items (index 0–5), settings is the last entry
const _mainNavCount = 6;

class _AppSidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const _AppSidebar({
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      width: 200,
      color: cs.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Logo ───────────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.eco_rounded, color: cs.primary, size: 18),
                ),
                const SizedBox(width: 10),
                Text(
                  'FinLife',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),

          // ── Main nav ────────────────────────────────────────────────────────
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: [
                for (var i = 0; i < _mainNavCount; i++)
                  _SidebarItem(
                    destination: _destinations[i],
                    isSelected: selectedIndex == i,
                    onTap: () => onSelect(i),
                  ),
              ],
            ),
          ),

          // ── Bottom: settings ────────────────────────────────────────────────
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 6, 10, 20),
            child: _SidebarItem(
              destination: _destinations[_mainNavCount],
              isSelected: selectedIndex == _mainNavCount,
              onTap: () => onSelect(_mainNavCount),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final _NavDestination destination;
  final bool isSelected;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.destination,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: isSelected
                ? BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  )
                : null,
            child: Row(
              children: [
                Icon(
                  isSelected ? destination.selectedIcon : destination.icon,
                  size: 18,
                  color: isSelected
                      ? cs.primary
                      : cs.onSurface.withValues(alpha: 0.6),
                ),
                const SizedBox(width: 10),
                // Flexible, not bare: the sidebar is a fixed width, so a
                // label only has to grow — a longer name, or the text scale
                // of someone who has turned it up in their OS — for the row
                // to overflow. Ellipsising is the right answer either way.
                Flexible(
                  child: Text(
                    destination.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.normal,
                      color: isSelected
                          ? cs.primary
                          : cs.onSurface.withValues(alpha: 0.75),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
