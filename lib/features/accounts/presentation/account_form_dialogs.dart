import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../data/accounts_repository.dart';

/// "Descartar alterações?": a pessoa mudou a conta e tenta sair sem salvar.
Future<bool> confirmDiscardAccountChanges(BuildContext context) async {
  final discard = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Descartar alterações?'),
      content: const Text('Você mudou esta conta e não salvou. Sair agora descarta as mudanças.'),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Continuar editando')),
        FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Descartar')),
      ],
    ),
  );
  return discard == true;
}

/// "Excluir conta?": não dá para desfazer.
Future<bool> confirmDeleteAccount(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Excluir conta?'),
      content: const Text('Não dá para desfazer.'),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
        FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Excluir')),
      ],
    ),
  );
  return confirmed == true;
}

/// Por que a conta não pôde ser excluída (tem lançamentos).
String accountInUseMessage(AccountInUseException e) =>
    'Esta conta tem ${Formatters.count(e.entryCount, 'lançamento', 'lançamentos')}. '
    'Exclua-${e.entryCount == 1 ? 'o' : 'os'} antes de excluir a conta.';

/// Por que a conta não pôde ser excluída (tem recorrentes).
String accountHasRecurrencesMessage(AccountHasRecurrencesException e) =>
    'Esta conta tem ${Formatters.count(e.recurrenceCount, 'recorrente', 'recorrentes')}. '
    'Exclua-${e.recurrenceCount == 1 ? 'o' : 'os'} antes de excluir a conta.';

/// Por que a conta não pôde ser excluída (é dona de cartões).
String accountHasCardsMessage(AccountHasCardsException e) =>
    'Esta conta é dona de ${e.cardCount} ${e.cardCount == 1 ? 'cartão' : 'cartões'}. '
    'Passe ${e.cardCount == 1 ? 'o cartão' : 'os cartões'} para outra conta antes.';

/// Por que a conta não pôde ser excluída, ou `null` se o erro é outro.
String? accountDeleteBlockedMessage(Object e) => switch (e) {
  AccountInUseException() => accountInUseMessage(e),
  AccountHasRecurrencesException() => accountHasRecurrencesMessage(e),
  AccountHasCardsException() => accountHasCardsMessage(e),
  _ => null,
};

/// O aviso depois de salvar com um ajuste de saldo pendente.
String accountSavedAdjustmentMessage(int delta) => delta == 0
    ? 'Conta salva. O saldo já batia; nenhum ajuste registrado.'
    : 'Conta salva. Ajuste de ${delta > 0 ? '+' : '−'} ${Formatters.money(delta.abs())} registrado.';
