import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/formatters.dart';
import '../../accounts/presentation/accounts_providers.dart';
import '../../entries/presentation/month_screen.dart';

/// Passo 5: concluído.
class ImportDoneStep extends ConsumerWidget {
  const ImportDoneStep({super.key, required this.savedCount});

  final int savedCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    // Cartão que ficou com crédito: o pagamento de fatura da planilha é maior que as compras
    // importadas (ele quita compras do mês anterior, que não vieram). Só aparece quando acontece (feat 0056).
    final accounts = ref.watch(accountsProvider).value ?? const [];
    final balances = ref.watch(accountBalancesProvider).value ?? const <int, int>{};
    final credits = [
      for (final a in accounts)
        if (a.kind.isCard && (balances[a.id] ?? 0) > 0) (name: a.name, cents: balances[a.id]!),
    ];

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_outline, size: 56, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(savedCount == 1 ? '1 lançamento importado.' : '$savedCount lançamentos importados.'),
            for (final c in credits) ...[
              const SizedBox(height: 16),
              Text(
                'O cartão ${c.name} ficou com crédito de ${Formatters.money(c.cents)}: o pagamento de fatura '
                'da planilha é maior que as compras importadas. Importe também o mês anterior ou ajuste o '
                'saldo do cartão.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              // `go`, não `pop`: a importação é aberta pelo menu (que troca a tela), então
              // não há tela por baixo para desempilhar.
              onPressed: () => context.go(MonthScreen.path),
              child: const Text('Voltar para o mês'),
            ),
          ],
        ),
      ),
    );
  }
}
