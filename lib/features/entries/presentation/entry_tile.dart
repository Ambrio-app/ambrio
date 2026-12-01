import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/money_text.dart';
import '../../accounts/presentation/account_label.dart';
import '../domain/entry_type.dart';
import '../domain/entry_with_account.dart';
import 'entry_detail_screen.dart';

class EntryTile extends ConsumerWidget {
  const EntryTile({super.key, required this.row});

  final EntryWithAccount row;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final EntryWithAccount(:entry, :account, :toAccount) = row;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    // Transferência "Bradesco → C6" e pagamento "Bradesco → fatura Amazon":
    // valor neutro (não é gasto). Ajuste: sinal explícito, também neutro.
    final (icon, where, sign, color) = switch (entry.type) {
      EntryType.transfer => (
        Icons.swap_horiz,
        '${accountLabel(account)} → ${toAccount == null ? '?' : accountLabel(toAccount)}',
        '',
        colors.onSurfaceVariant,
      ),
      EntryType.billPayment => (
        Icons.receipt_long_outlined,
        '${accountLabel(account)} → fatura ${toAccount?.name ?? '?'}',
        '',
        colors.onSurfaceVariant,
      ),
      EntryType.adjustmentIncrease => (
        Icons.tune,
        accountLabel(account),
        '+ ',
        colors.onSurfaceVariant,
      ),
      EntryType.adjustmentDecrease => (
        Icons.tune,
        accountLabel(account),
        '− ',
        colors.onSurfaceVariant,
      ),
      EntryType.income => (
        accountIcon(account),
        accountLabel(account),
        '+ ',
        colors.primary,
      ),
      EntryType.expense => (
        accountIcon(account),
        accountLabel(account),
        '',
        null,
      ),
    };

    return ListTile(
      leading: Icon(icon, color: colors.onSurfaceVariant),
      title: Text(entry.description),
      subtitle: Text(
        [
          Formatters.dayMonth(entry.date),
          where,
          if (entry.installmentCount != null) 'parcela ${entry.installmentNumber}/${entry.installmentCount}',
          if (entry.recurrenceId != null) 'recorrente',
          ?entry.note,
        ].join(' · '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      // O valor é o que se procura na lista: no tamanho do texto do nome (o padrão
      // do trailing era ~11 sp) e em negrito leve.
      // O valor respeita o olhinho (júri da 1.3.0): com ele fechado, "R$ ••••".
      trailing: MoneyText(
        entry.amountCents,
        prefix: sign,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      onTap: () => context.push(EntryDetailScreen.pathFor(entry.id)),
    );
  }
}
