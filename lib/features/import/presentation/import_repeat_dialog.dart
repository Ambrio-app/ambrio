import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';

/// Pergunta antes de importar linhas que o app já tinha importado (júri da 1.3.0): repeti-las duplica o
/// dinheiro. `true` = importar mesmo assim.
Future<bool> confirmRepeatedImport(BuildContext context, int count) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Importar linhas repetidas?'),
      content: Text(
        '${Formatters.count(count, 'linha já foi importada', 'linhas já foram importadas')} antes. '
        'Importar de novo vai duplicar ${count == 1 ? 'esse lançamento' : 'esses lançamentos'}.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Voltar')),
        FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Importar mesmo assim')),
      ],
    ),
  );
  return ok == true;
}
