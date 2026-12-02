import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'domain/services/recurring_transaction_service.dart';
import 'providers/database_provider.dart';

void main() {
  runApp(const ProviderScope(child: _AppRunner()));
}

class _AppRunner extends ConsumerStatefulWidget {
  const _AppRunner();

  @override
  ConsumerState<_AppRunner> createState() => _AppRunnerState();
}

class _AppRunnerState extends ConsumerState<_AppRunner>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _runCatchUp();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _runCatchUp();
    }
  }

  Future<void> _runCatchUp() async {
    final db = ref.read(databaseProvider);
    final service = RecurringTransactionService(db);
    await service.generateDueInstances(DateTime.now());
  }

  @override
  Widget build(BuildContext context) => const FinLifeApp();
}
