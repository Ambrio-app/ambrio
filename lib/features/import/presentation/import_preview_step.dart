import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../entries/domain/entry_type.dart';
import '../domain/build_import_plan.dart';
import '../domain/import_plan.dart';
import '../domain/parsed_row.dart';
import 'import_details_screen.dart';
import 'import_summary_card.dart';

/// Passo 4: a prévia do que vai ser importado, em **resumo** (feat 0049): um cartão
/// por tipo (quantas linhas, quantas marcadas, quanto somam), o que pede revisão e
/// os avisos recolhidos. As linhas uma a uma ficam em "Ver mais detalhes".
class ImportPreviewStep extends StatelessWidget {
  const ImportPreviewStep({
    super.key,
    required this.banner,
    required this.parsed,
    required this.plan,
    this.templates = const [],
    required this.planErrors,
    required this.sheetNames,
    required this.leftOut,
    required this.busy,
    required this.onChanged,
    required this.onConfirm,
  });

  final Widget banner;
  final ParsedSheetData parsed;
  final List<ImportPlanRow> plan;

  /// Os recorrentes a criar (feat 0032).
  final List<RecurrenceTemplate> templates;
  final List<String> planErrors;
  final List<String> sheetNames;
  final int leftOut;
  final bool busy;

  /// Uma linha ou grupo foi (des)marcado: a tela refaz a contagem.
  final VoidCallback onChanged;
  final VoidCallback onConfirm;

  void _setAll(List<ImportPlanRow> rows, bool value) {
    for (final p in rows) {
      p.include = value;
    }
    onChanged();
  }

  void _openDetails(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ImportDetailsScreen(plan: plan, templates: templates, onChanged: onChanged),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Os gastos recorrentes da planilha são despesas, mas ficam num grupo à parte (feat 0032).
    List<ImportPlanRow> ofType(EntryType type) => [
      for (final p in plan)
        if (p.type == type && p.recurringDay == null) p,
    ];
    final groups = [
      (Icons.shopping_bag_outlined, 'Despesas', ofType(EntryType.expense)),
      (Icons.event_repeat_outlined, 'Gastos recorrentes', [for (final p in plan) if (p.recurringDay != null) p]),
      (Icons.savings_outlined, 'Entradas', ofType(EntryType.income)),
      (Icons.swap_horiz, 'Transferências', ofType(EntryType.transfer)),
      (Icons.credit_card_outlined, 'Pagamentos de fatura', ofType(EntryType.billPayment)),
    ];
    final toImport = plan.where((p) => p.include).length;
    final toReview = plan.where((p) => p.reason != null).length;
    final repeated = plan.where((p) => p.include && p.reason == ImportSkipReason.duplicate).length;
    final errors = [...parsed.rowErrors, ...planErrors];
    final notes = [
      ...importNotes(parsed, plan),
      if (leftOut > 0)
        leftOut == 1
            ? '1 linha ficou de fora nos bancos que você marcou "Não importar".'
            : '$leftOut linhas ficaram de fora nos bancos que você marcou "Não importar".',
    ];

    return Column(
      children: [
        banner,
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 8),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Text(
                  '$toImport de ${Formatters.count(plan.length, 'lançamento', 'lançamentos')} ${toImport == 1 ? 'será importado' : 'serão importados'} '
                  '${sheetNames.length == 1 ? 'de "${sheetNames.first}"' : 'de ${sheetNames.length} abas'}.',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              for (final (icon, label, rows) in groups)
                if (rows.isNotEmpty)
                  ImportGroupSummary(
                    icon: icon,
                    label: label,
                    rows: rows,
                    onToggleAll: (value) => _setAll(rows, value),
                  ),
              if (templates.isNotEmpty)
                ImportTemplatesSummary(
                  templates: templates,
                  onToggleAll: (value) {
                    for (final t in templates) {
                      t.include = value;
                    }
                    onChanged();
                  },
                ),
              if (repeated > 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    repeated == 1
                        ? '1 linha já importada está marcada e será repetida.'
                        : '$repeated linhas já importadas estão marcadas e serão repetidas.',
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
                  ),
                ),
              if (toReview > 0)
                Card(
                  color: theme.colorScheme.secondaryContainer,
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.flag_outlined, color: theme.colorScheme.onSecondaryContainer),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '$toReview ${toReview == 1 ? 'linha veio desmarcada' : 'linhas vieram desmarcadas'} '
                            'para você revisar (já importadas antes, ou com data fora do mês da aba). '
                            'Veja em "Ver mais detalhes".',
                            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSecondaryContainer),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (notes.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    leading: const Icon(Icons.info_outline),
                    title: Text('${notes.length} ${notes.length == 1 ? 'aviso' : 'avisos'} sobre esta importação'),
                    children: [
                      for (final note in notes)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(note, style: theme.textTheme.bodySmall),
                          ),
                        ),
                    ],
                  ),
                ),
              if (errors.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    leading: Icon(Icons.error_outline, color: theme.colorScheme.error),
                    title: Text(
                      '${errors.length} ${errors.length == 1 ? 'linha ignorada' : 'linhas ignoradas'} por erro',
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                    children: [
                      for (final message in errors)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(message, style: TextStyle(color: theme.colorScheme.error)),
                          ),
                        ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton.icon(
                    onPressed: () => _openDetails(context),
                    icon: const Icon(Icons.list_alt_outlined),
                    label: const Text('Ver mais detalhes'),
                  ),
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: FilledButton(
              onPressed: toImport == 0 || busy ? null : onConfirm,
              child: busy
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text('Importar ${Formatters.count(toImport, 'lançamento', 'lançamentos')}'),
            ),
          ),
        ),
      ],
    );
  }
}
