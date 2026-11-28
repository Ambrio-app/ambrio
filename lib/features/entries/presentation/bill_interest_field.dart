import 'package:flutter/material.dart';

import '../../../core/utils/cents_input_formatter.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/percent_input_formatter.dart';

/// Juros e encargos da fatura (feat 0014 e 0027): o banco informa a diferença em R$ ou em taxa (ex.:
/// 2,5% ao mês), então a pessoa escolhe como digitar. Em %, a conta é sobre o **em aberto**, e só faz
/// sentido com algo em aberto (por isso o seletor some sem fatura). Só desenha: o valor em reais
/// calculado ([interestCents]) e o modo ([inPercent]) vêm da tela.
class BillInterestField extends StatelessWidget {
  const BillInterestField({
    super.key,
    required this.controller,
    required this.openCents,
    required this.inPercent,
    required this.interestCents,
    required this.onModeChanged,
    required this.onChanged,
  });

  final TextEditingController controller;
  final int openCents;
  final bool inPercent;

  /// O juros em centavos que a tela vai gravar (já calculado da taxa, se for o caso).
  final int interestCents;
  final ValueChanged<bool> onModeChanged;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final percent = inPercent && openCents > 0;
    final rateBps = PercentInputFormatter.parse(controller.text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (openCents > 0) ...[
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Juros em R\$')),
              ButtonSegment(value: true, label: Text('Juros em %')),
            ],
            selected: {inPercent},
            showSelectedIcon: false,
            onSelectionChanged: (s) => onModeChanged(s.single),
          ),
          const SizedBox(height: 12),
        ],
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [if (percent) PercentInputFormatter() else CentsInputFormatter()],
          decoration: InputDecoration(
            label: const Text('Juros e encargos desta fatura (opcional)', maxLines: 2),
            hintText: percent ? '0,00 %' : 'R\$ 0,00',
            helperText: percent
                ? (rateBps > 0
                      ? '${PercentInputFormatter.label(rateBps)}% de ${Formatters.money(openCents)} em aberto = '
                            '${Formatters.money(interestCents)}. Vira um gasto no cartão.'
                      : 'A taxa do banco (ex.: 2,5% ao mês) sobre o que está em aberto. Vira um gasto no cartão.')
                : 'Se a fatura do banco veio maior que o em aberto no app, coloque aqui a '
                      'diferença (juros, multa, IOF). Ela vira um gasto no cartão.',
            helperMaxLines: 3,
          ),
          onChanged: (_) => onChanged(),
        ),
      ],
    );
  }
}
