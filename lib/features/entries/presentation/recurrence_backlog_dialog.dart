import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../data/recurrences_repository.dart';

/// Pergunta o que fazer com um recorrente que lançaria vários meses de uma vez (feat 0061). Antes o app
/// gravava tudo em silêncio, e uma planilha antiga importada podia encher o cartão de lançamentos.
/// Fechar o diálogo sem escolher vale como "lançar todos", o comportamento de sempre.
Future<BacklogChoice?> askBacklogChoice(BuildContext context, RecurrenceBacklog item) => showDialog<BacklogChoice>(
  context: context,
  barrierDismissible: false,
  builder: (context) => AlertDialog(
    title: Text('Lançar ${Formatters.count(item.months, 'mês', 'meses')} de ${item.description}?'),
    content: Text(
      '"${item.description}" está ${Formatters.count(item.months, 'mês', 'meses')} sem lançar. '
      'Lançar todos grava um lançamento por mês, de uma vez. Pular segue do próximo vencimento, '
      'sem lançar os atrasados.',
    ),
    actions: [
      TextButton(onPressed: () => Navigator.of(context).pop(BacklogChoice.skip), child: const Text('Pular os atrasados')),
      TextButton(onPressed: () => Navigator.of(context).pop(BacklogChoice.last), child: const Text('Só o último')),
      FilledButton(onPressed: () => Navigator.of(context).pop(BacklogChoice.all), child: const Text('Lançar todos')),
    ],
  ),
);
