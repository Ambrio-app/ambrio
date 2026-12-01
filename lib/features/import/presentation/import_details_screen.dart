import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/money_text.dart';
import '../../entries/domain/entry_type.dart';
import '../domain/import_plan.dart';
import 'import_plan_tiles.dart';

/// "Ver mais detalhes" da prévia (feat 0049): todas as linhas, uma a uma, agrupadas
/// por tipo, para marcar ou desmarcar cada uma. Compartilha o mesmo [plan] da prévia
/// (as linhas são mutáveis), então o que se muda aqui já vale ao voltar.
class ImportDetailsScreen extends StatefulWidget {
  const ImportDetailsScreen({super.key, required this.plan, this.templates = const [], required this.onChanged});

  final List<ImportPlanRow> plan;

  /// Os recorrentes a criar (feat 0032).
  final List<RecurrenceTemplate> templates;

  /// Avisa a prévia (por baixo) que alguma linha mudou, para refazer o resumo.
  final VoidCallback onChanged;

  @override
  State<ImportDetailsScreen> createState() => _ImportDetailsScreenState();
}

class _ImportDetailsScreenState extends State<ImportDetailsScreen> {
  void _toggle(ImportPlanRow row) {
    setState(() => row.include = !row.include);
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    // Gastos recorrentes são despesas, mas têm grupo próprio (feat 0032).
    final groups = <(String, bool Function(ImportPlanRow))>[
      ('Despesas', (p) => p.type == EntryType.expense && p.recurringDay == null),
      ('Gastos recorrentes', (p) => p.recurringDay != null),
      ('Entradas', (p) => p.type == EntryType.income),
      ('Transferências', (p) => p.type == EntryType.transfer),
      ('Pagamentos de fatura', (p) => p.type == EntryType.billPayment),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes da importação')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          for (final (label, matches) in groups) ...[
            if (widget.plan.any(matches)) ...[
              ImportSectionHeader(
                label,
                trailing: Builder(
                  builder: (context) {
                    final rows = [
                      for (final p in widget.plan)
                        if (matches(p)) p,
                    ];
                    final allOn = rows.every((p) => p.include);
                    return TextButton(
                      onPressed: () {
                        setState(() {
                          for (final p in rows) {
                            p.include = !allOn;
                          }
                        });
                        widget.onChanged();
                      },
                      child: Text(allOn ? 'Desmarcar todas' : 'Marcar todas'),
                    );
                  },
                ),
              ),
              for (final p in widget.plan)
                if (matches(p)) ImportPlanTile(plan: p, onToggle: _toggle),
            ],
          ],
          if (widget.templates.isNotEmpty) ...[
            const ImportSectionHeader('Recorrentes a criar'),
            for (final t in widget.templates)
              CheckboxListTile(
                value: t.include,
                onChanged: (_) {
                  setState(() => t.include = !t.include);
                  widget.onChanged();
                },
                title: Text(t.description),
                subtitle: Consumer(
                  builder: (context, ref, _) => Text(
                    [
                      'Todo dia ${t.dayOfMonth}',
                      maskedMoney(ref.watch(balancesHiddenProvider), t.row.valorCents),
                      t.row.banco,
                      if (t.alreadyExists) 'já cadastrado',
                    ].join(' · '),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
