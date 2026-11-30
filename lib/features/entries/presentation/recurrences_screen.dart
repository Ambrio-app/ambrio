import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../../core/widgets/money_text.dart';
import '../../accounts/presentation/account_label.dart';
import '../domain/entry_type.dart';
import '../domain/recurrence_with_account.dart';
import 'recurrence_form_screen.dart';
import 'recurrences_providers.dart';

/// Lista dos recorrentes (feat 0032): o que se repete todo mês e o app lança sozinho no dia.
class RecurrencesScreen extends ConsumerWidget {
  const RecurrencesScreen({super.key});

  static const String path = '/recorrentes';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = ref.watch(recurrencesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Recorrentes'), actions: const [BalancesEyeButton()]),
      drawer: const AppDrawer(current: AppDestination.recurrences),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Novo recorrente',
        onPressed: () => context.push(RecurrenceFormScreen.newPath),
        child: const Icon(Icons.add),
      ),
      body: rows.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Não foi possível carregar: $e')),
        data: (list) => list.isEmpty ? const _Empty() : _List(rows: list),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.event_repeat_outlined, size: 48, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: 16),
            Text('Nenhum recorrente ainda', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Aluguel, assinaturas, salário: cadastre uma vez e o app lança sozinho no dia de cada mês.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.push(RecurrenceFormScreen.newPath),
              child: const Text('Novo recorrente'),
            ),
          ],
        ),
      ),
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.rows});

  final List<RecurrenceWithAccount> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    var expenses = 0;
    var incomes = 0;
    for (final r in rows) {
      if (!r.recurrence.active) continue;
      if (r.recurrence.type == EntryType.income) {
        incomes += r.recurrence.amountCents;
      } else {
        expenses += r.recurrence.amountCents;
      }
    }
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Por mês, se todos estiverem ativos', style: muted),
              const SizedBox(height: 4),
              MoneyText(expenses, style: theme.textTheme.titleMedium, prefix: 'Saem '),
              if (incomes > 0) MoneyText(incomes, style: theme.textTheme.titleMedium, prefix: 'Entram '),
            ],
          ),
        ),
        const Divider(),
        for (final r in rows) _Tile(row: r),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.row});

  final RecurrenceWithAccount row;

  @override
  Widget build(BuildContext context) {
    final r = row.recurrence;
    final theme = Theme.of(context);
    final income = r.type == EntryType.income;
    final amount = Formatters.money(r.amountCents);
    return ListTile(
      leading: Icon(
        r.active ? Icons.event_repeat_outlined : Icons.pause_circle_outline,
        color: theme.colorScheme.onSurfaceVariant,
      ),
      title: Text(r.description),
      subtitle: Text(
        [
          if (!r.active) 'pausado',
          'Todo dia ${r.dayOfMonth}',
          accountLabel(row.account),
          if (r.endDate != null) 'até ${Formatters.date(r.endDate!)}',
        ].join(' · '),
        // Com texto grande, a conta e o "pausado" não podem sumir: até três linhas.
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        income ? '+ $amount' : amount,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: income ? theme.colorScheme.primary : null,
          fontWeight: FontWeight.w600,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      onTap: () => context.push(RecurrenceFormScreen.editPath(r.id)),
    );
  }
}
