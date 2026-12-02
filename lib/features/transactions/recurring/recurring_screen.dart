import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../transaction_providers.dart';

class RecurringScreen extends ConsumerWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rulesAsync = ref.watch(recurringRulesProvider);
    final isWide = MediaQuery.of(context).size.width >= 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recurring Transactions'),
      ),
      floatingActionButton: isWide
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/transactions/recurring/new'),
              icon: const Icon(Icons.add),
              label: const Text('New Rule'),
            )
          : FloatingActionButton(
              onPressed: () => context.push('/transactions/recurring/new'),
              child: const Icon(Icons.add),
            ),
      body: rulesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (rules) {
          if (rules.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.repeat_outlined,
                    size: 56,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.25),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No recurring rules',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.5),
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap + to set up a recurring salary, bill or investment.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.4),
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            itemCount: rules.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final rule = rules[i];
              final isIncome = rule.type == 'INCOME';
              final isInvestment = rule.type == 'INVESTMENT_CONTRIBUTION';
              final amountColor = isIncome
                  ? AppColors.income
                  : isInvestment
                      ? AppColors.investment
                      : AppColors.expense;
              final nextDate = fromIsoDate(rule.nextRunDate);

              return Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: amountColor.withOpacity(0.12),
                    child: Icon(
                      isIncome
                          ? Icons.arrow_downward
                          : isInvestment
                              ? Icons.trending_up
                              : Icons.arrow_upward,
                      color: amountColor,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    rule.description,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        _Chip(label: _typeLabel(rule.type)),
                        const SizedBox(width: 6),
                        _Chip(label: _freqLabel(rule.frequency)),
                        const SizedBox(width: 6),
                        Text(
                          'Next: ${formatTableDate(nextDate)}',
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withOpacity(0.55),
                              ),
                        ),
                      ],
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            formatRupiah(rule.amount),
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: amountColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                          ),
                          Switch.adaptive(
                            value: rule.isActive == 1,
                            onChanged: (v) {},
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                        ],
                      ),
                    ],
                  ),
                  onTap: () => context.push(
                      '/transactions/recurring/edit/${rule.recurringId}'),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _typeLabel(String type) {
    switch (type) {
      case 'INCOME':
        return 'Income';
      case 'EXPENSE':
        return 'Expense';
      case 'INVESTMENT_CONTRIBUTION':
        return 'Investment';
      default:
        return type;
    }
  }

  String _freqLabel(String freq) {
    switch (freq) {
      case 'WEEKLY':
        return 'Weekly';
      case 'MONTHLY':
        return 'Monthly';
      case 'YEARLY':
        return 'Yearly';
      default:
        return freq;
    }
  }
}

class _Chip extends StatelessWidget {
  final String label;

  const _Chip({required this.label});

  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      );
}
