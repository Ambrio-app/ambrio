import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';

/// Onde a leitura está, para o texto e a barra de progresso (feat 0029).
typedef ImportProgress = ({int index, int total, String name});

/// Passo 2: quais abas (meses) importar. Pode ser uma ou várias de uma vez.
class ImportPickSheetStep extends StatefulWidget {
  const ImportPickSheetStep({
    super.key,
    required this.sheetNames,
    required this.banner,
    required this.busy,
    required this.onRead,
    this.progress,
    this.onCancel,
  });

  final List<String> sheetNames;
  final Widget banner;
  final bool busy;
  final void Function(List<String> names) onRead;

  /// Qual aba está sendo lida agora (só enquanto [busy]).
  final ImportProgress? progress;

  /// Para a leitura depois da aba corrente.
  final VoidCallback? onCancel;

  @override
  State<ImportPickSheetStep> createState() => _ImportPickSheetStepState();
}

class _ImportPickSheetStepState extends State<ImportPickSheetStep> {
  final Set<String> _selected = {};

  List<String> get _ordered => [
    for (final n in widget.sheetNames)
      if (_selected.contains(n)) n,
  ];

  @override
  Widget build(BuildContext context) {
    final all = _selected.length == widget.sheetNames.length;
    final progress = widget.progress;
    final String hint;
    if (!widget.busy) {
      hint =
          'Este passo precisa de internet: um serviço externo ajuda a localizar as tabelas. '
          'Cada aba escolhida é enviada separadamente.';
    } else if (progress != null && progress.total > 1) {
      hint = 'Lendo a aba ${progress.index + 1} de ${progress.total}: ${progress.name}. Pode levar alguns segundos por aba.';
    } else {
      hint = 'Localizando as tabelas… pode levar alguns segundos.';
    }
    final count = _selected.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // A chamada ao LLM pode levar vários segundos (e mais, se o provedor
        // estiver sobrecarregado e houver nova tentativa) — sem isto a tela
        // fica idêntica e parece que o toque não pegou.
        if (widget.busy)
          LinearProgressIndicator(
            value: progress == null || progress.total <= 1 ? null : progress.index / progress.total,
          ),
        widget.banner,
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text('Quais abas (meses) importar?'),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
          child: Text(hint, style: const TextStyle(fontSize: 12)),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: TextButton(
              onPressed: widget.busy
                  ? null
                  : () => setState(() {
                      if (all) {
                        _selected.clear();
                      } else {
                        _selected.addAll(widget.sheetNames);
                      }
                    }),
              child: Text(all ? 'Limpar a seleção' : 'Selecionar todas'),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            children: [
              for (final name in widget.sheetNames)
                CheckboxListTile(
                  value: _selected.contains(name),
                  title: Text(name),
                  onChanged: widget.busy
                      ? null
                      : (v) => setState(() {
                          if (v == true) {
                            _selected.add(name);
                          } else {
                            _selected.remove(name);
                          }
                        }),
                ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: widget.busy
                ? SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(onPressed: widget.onCancel, child: const Text('Cancelar')),
                  )
                : SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: count == 0 ? null : () => widget.onRead(_ordered),
                      child: Text(count == 0 ? 'Escolha uma aba' : 'Ler ${Formatters.count(count, 'aba', 'abas')}'),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
