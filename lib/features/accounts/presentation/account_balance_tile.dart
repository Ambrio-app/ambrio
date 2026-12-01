import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/money_text.dart';

/// Saldo de hoje (ou "em aberto" no cartão) + o ajuste pendente, se houver.
class AccountBalanceTile extends ConsumerWidget {
  const AccountBalanceTile({
    super.key,
    required this.isCard,
    required this.balance,
    required this.pendingTarget,
    required this.onAdjust,
    required this.onUndo,
  });

  final bool isCard;

  /// Saldo com sinal; no cartão é negativo (dívida). `null` enquanto carrega.
  final int? balance;

  /// O que vai virar ao salvar, na mesma unidade que o usuário digitou (saldo
  /// da conta, ou valor em aberto no cartão). `null` = nada pendente.
  final int? pendingTarget;

  final VoidCallback onAdjust;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final hidden = ref.watch(balancesHiddenProvider);
    final value = balance;
    // Cartão com saldo positivo: os pagamentos passaram das compras lançadas, então não há
    // nada em aberto e sim um crédito (feat 0056). Nunca mostrar isso como "em aberto" negativo.
    final credit = isCard && value != null && value > 0;
    final shown = value == null
        ? '…'
        : maskedMoney(hidden, credit ? value : (isCard ? -value : value));
    final pending = pendingTarget;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(credit ? 'Crédito no cartão' : (isCard ? 'Em aberto hoje' : 'Saldo hoje')),
                  Text(shown, style: theme.textTheme.titleLarge),
                  if (credit)
                    Padding(
                      padding: const EdgeInsets.only(top: 2, right: 8),
                      child: Text(
                        'Você pagou ${maskedMoney(hidden, value)} a mais do que as compras lançadas até hoje. '
                        'Compras novas abatem esse crédito antes de entrar na fatura.',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ),
                  if (pending != null)
                    Text(
                      '→ ${Formatters.money(pending)} ao salvar',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
            if (pending != null)
              IconButton(
                tooltip: 'Desfazer ajuste',
                icon: const Icon(Icons.undo),
                onPressed: onUndo,
              ),
            OutlinedButton(
              onPressed: onAdjust,
              child: Text(pending == null ? 'Ajustar saldo' : 'Alterar ajuste'),
            ),
          ],
        ),
      ),
    );
  }
}
