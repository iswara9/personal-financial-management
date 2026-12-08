import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';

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

/// Sidebar groupings. The reference splits the nav into three labelled bands
/// rather than one flat list — with seven destinations a flat list is just
/// long enough to need scanning, and the bands turn it into three short ones.
enum NavGroup {
  overview('Overview'),
  money('Money'),
  growth('Growth');

  const NavGroup(this.label);

  final String label;
}

class _NavDestination {
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String route;
  final NavGroup group;

  const _NavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.route,
    required this.group,
  });
}

// Declaration order is the index order used by _locationToIndex and the
// phone's bottom bar. The sidebar renders by group instead, so the two can
// differ without either needing to know about the other.
const _destinations = [
  _NavDestination(
    label: 'Dashboard',
    icon: Icons.grid_view_outlined,
    selectedIcon: Icons.grid_view_rounded,
    route: '/dashboard',
    group: NavGroup.overview,
  ),
  _NavDestination(
    label: 'Transactions',
    icon: Icons.receipt_long_outlined,
    selectedIcon: Icons.receipt_long,
    route: '/transactions',
    group: NavGroup.money,
  ),
  _NavDestination(
    label: 'Investments',
    icon: Icons.trending_up_outlined,
    selectedIcon: Icons.trending_up,
    route: '/investments',
    group: NavGroup.growth,
  ),
  _NavDestination(
    label: 'Goals',
    icon: Icons.flag_outlined,
    selectedIcon: Icons.flag,
    route: '/goals',
    group: NavGroup.growth,
  ),
  _NavDestination(
    label: 'Budget',
    icon: Icons.pie_chart_outline,
    selectedIcon: Icons.pie_chart,
    route: '/budget',
    group: NavGroup.money,
  ),
  _NavDestination(
    label: 'Grocery',
    icon: Icons.shopping_basket_outlined,
    selectedIcon: Icons.shopping_basket,
    route: '/grocery',
    group: NavGroup.money,
  ),
  _NavDestination(
    label: 'Settings',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
    route: '/settings',
    group: NavGroup.overview,
  ),
];

int _locationToIndex(String location) {
  for (var i = 0; i < _destinations.length; i++) {
    if (location.startsWith(_destinations[i].route)) return i;
  }
  return 0;
}

// ── AppShell ──────────────────────────────────────────────────────────────────

class AppShell extends StatefulWidget {
  final Widget child;
  final String location;

  const AppShell({super.key, required this.child, required this.location});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  /// Collapsed to icons only. Session-scoped on purpose: it is a "give me
  /// room for this one wide table" control, not a preference worth a row in
  /// the settings table.
  bool _collapsed = false;

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _locationToIndex(widget.location);
    final isWide = MediaQuery.of(context).size.width >= 600;

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            _AppSidebar(
              selectedIndex: selectedIndex,
              collapsed: _collapsed,
              onSelect: (i) => context.go(_destinations[i].route),
              onToggleCollapsed: () =>
                  setState(() => _collapsed = !_collapsed),
            ),
            Container(width: 1, color: Theme.of(context).colorScheme.outline),
            Expanded(child: widget.child),
          ],
        ),
      );
    }

    return Scaffold(
      body: widget.child,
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

/// Settings sits apart at the foot rather than in a band with the rest.
const _settingsIndex = 6;

class _AppSidebar extends StatelessWidget {
  final int selectedIndex;
  final bool collapsed;
  final ValueChanged<int> onSelect;
  final VoidCallback onToggleCollapsed;

  const _AppSidebar({
    required this.selectedIndex,
    required this.collapsed,
    required this.onSelect,
    required this.onToggleCollapsed,
  });

  static const double _expandedWidth = 232;
  static const double _collapsedWidth = 76;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final light = theme.brightness == Brightness.light;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      width: collapsed ? _collapsedWidth : _expandedWidth,
      color: light ? AppColors.lightSurfaceRaised : AppColors.darkSurfaceRaised,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Wordmark(collapsed: collapsed),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              children: [
                for (final group in NavGroup.values)
                  ..._bandFor(context, group),
              ],
            ),
          ),
          Divider(height: 1, color: theme.colorScheme.outline),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: _SidebarItem(
              destination: _destinations[_settingsIndex],
              isSelected: selectedIndex == _settingsIndex,
              collapsed: collapsed,
              onTap: () => onSelect(_settingsIndex),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
            child: _CollapseButton(
              collapsed: collapsed,
              onTap: onToggleCollapsed,
            ),
          ),
        ],
      ),
    );
  }

  /// One labelled band. Settings is excluded — it has its own place at the
  /// foot — and an empty band renders nothing rather than a bare heading.
  List<Widget> _bandFor(BuildContext context, NavGroup group) {
    final entries = [
      for (var i = 0; i < _destinations.length; i++)
        if (i != _settingsIndex && _destinations[i].group == group) i,
    ];
    if (entries.isEmpty) return const [];

    return [
      if (!collapsed)
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
          child: Text(
            group.label.toUpperCase(),
            style: TextStyle(
              fontFamily: kBodyFont,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
              color: Theme.of(context).colorScheme.onSurface.withValues(
                    alpha: 0.42,
                  ),
            ),
          ),
        )
      else
        const SizedBox(height: 14),
      for (final i in entries)
        _SidebarItem(
          destination: _destinations[i],
          isSelected: selectedIndex == i,
          collapsed: collapsed,
          onTap: () => onSelect(i),
        ),
    ];
  }
}

/// The leaf mark and the FinLife wordmark, set in the display serif.
class _Wordmark extends StatelessWidget {
  final bool collapsed;

  const _Wordmark({required this.collapsed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mark = Transform.rotate(
      angle: -0.35,
      child: Icon(
        Icons.spa_rounded,
        size: 26,
        color: theme.colorScheme.primary,
      ),
    );

    if (collapsed) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(0, 26, 0, 10),
        child: Center(child: mark),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 16, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          mark,
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'FinLife',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: kDisplayFont,
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'A calmer way\nto manage money',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 11.5,
                    height: 1.3,
                  ),
                ),
              ],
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
  final bool collapsed;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.destination,
    required this.isSelected,
    required this.collapsed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final light = theme.brightness == Brightness.light;
    final selectedInk =
        light ? AppColors.lightPrimaryText : AppColors.darkPrimary;
    final selectedFill =
        light ? AppColors.lightPrimarySoft : AppColors.darkPrimarySoft;

    final icon = Icon(
      isSelected ? destination.selectedIcon : destination.icon,
      size: 19,
      color: isSelected
          ? selectedInk
          : theme.colorScheme.onSurface.withValues(alpha: 0.6),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Tooltip(
        // The only label a collapsed rail has. Suppressed when expanded, or
        // every row would grow a redundant tooltip of its own name.
        message: collapsed ? destination.label : '',
        waitDuration: const Duration(milliseconds: 400),
        child: Material(
          color: isSelected ? selectedFill : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: collapsed ? 0 : 12,
                vertical: 11,
              ),
              child: collapsed
                  ? Center(child: icon)
                  : Row(
                      children: [
                        icon,
                        const SizedBox(width: 12),
                        // Expanded, not Flexible: it both caps the label
                        // (a longer name, or raised OS text scale, would
                        // otherwise overflow a fixed-width rail) and pushes
                        // the active dot out to the trailing edge.
                        Expanded(
                          child: Text(
                            destination.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: kBodyFont,
                              fontSize: 14,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: isSelected
                                  ? selectedInk
                                  : theme.colorScheme.onSurface
                                      .withValues(alpha: 0.78),
                            ),
                          ),
                        ),
                        // The dot the reference puts on the active row. It
                        // repeats what the fill already says, which is the
                        // point: the fill is very pale.
                        if (isSelected)
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CollapseButton extends StatelessWidget {
  final bool collapsed;
  final VoidCallback onTap;

  const _CollapseButton({required this.collapsed, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.55);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: collapsed ? 0 : 12,
            vertical: 10,
          ),
          child: Row(
            mainAxisAlignment: collapsed
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            children: [
              Icon(
                collapsed
                    ? Icons.keyboard_double_arrow_right
                    : Icons.keyboard_double_arrow_left,
                size: 18,
                color: muted,
              ),
              if (!collapsed) ...[
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    'Collapse',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: kBodyFont,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: muted,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
