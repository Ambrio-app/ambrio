import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/money_text.dart';
import '../domain/import_plan.dart';

/// O resumo de um grupo da prévia da importação (feat 0049): quantas linhas, quantas
/// estão marcadas e quanto somam, com **um** interruptor para o grupo inteiro. As
/// linhas uma a uma ficam em "Ver mais detalhes".
class ImportGroupSummary extends ConsumerWidget {
  const ImportGroupSummary({
    super.key,
    required this.icon,
    required this.label,
    required this.rows,
    required this.onToggleAll,
  });

  final IconData icon;
  final String label;
  final List<ImportPlanRow> rows;

  /// Marca ou desmarca o grupo inteiro (o valor novo vem do interruptor).
  final ValueChanged<bool> onToggleAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final on = rows.where((r) => r.include).toList();
    final review = rows.where((r) => r.reason != null).length;
    final total = on.fold<int>(0, (sum, r) => sum + r.row.valorCents);
    final allOn = on.length == rows.length;

    final summary = [
      '${on.length} de ${rows.length} ${rows.length == 1 ? 'marcada' : 'marcadas'}',
      if (on.isNotEmpty) maskedMoney(ref.watch(balancesHiddenProvider), total),
    ].join(' · ');

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(icon, size: 20, color: theme.colorScheme.onPrimaryContainer),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.titleSmall),
                  Text(summary, style: theme.textTheme.bodyMedium),
                  if (review > 0)
                    Text(
                      '$review para revisar',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                    ),
                ],
              ),
            ),
            Semantics(
              label: 'Importar todas as linhas de $label',
              child: Switch(value: allOn, onChanged: onToggleAll),
            ),
          ],
        ),
      ),
    );
  }
}

/// O resumo dos recorrentes a criar (feat 0032): quantos, com **um** interruptor. A lista fica em
/// "Ver mais detalhes".
class ImportTemplatesSummary extends StatelessWidget {
  const ImportTemplatesSummary({super.key, required this.templates, required this.onToggleAll});

  final List<RecurrenceTemplate> templates;
  final ValueChanged<bool> onToggleAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final on = templates.where((t) => t.include).length;
    final existing = templates.where((t) => t.alreadyExists).length;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(Icons.event_repeat_outlined, size: 20, color: theme.colorScheme.onPrimaryContainer),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Recorrentes a criar', style: theme.textTheme.titleSmall),
                  Text(
                    '$on de ${templates.length} ${templates.length == 1 ? 'marcado' : 'marcados'} (da aba mais recente)',
                    style: theme.textTheme.bodyMedium,
                  ),
                  Text(
                    'Entram a partir do próximo vencimento; os meses até hoje não são lançados.',
                    style: theme.textTheme.bodySmall,
                  ),
                  if (existing > 0)
                    Text(
                      existing == 1 ? '1 já cadastrado' : '$existing já cadastrados',
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
            Semantics(
              label: 'Criar todos os recorrentes',
              child: Switch(value: on == templates.length, onChanged: onToggleAll),
            ),
          ],
        ),
      ),
    );
  }
}
