import 'package:flutter/material.dart';

import '../../../core/utils/year_month.dart';

/// "‹ Setembro de 2026 ›" no lugar do título da barra. Só o **texto** encolhe
/// quando falta espaço; as setas mantêm o alvo de toque de 48 dp.
class MonthTitle extends StatelessWidget {
  const MonthTitle({
    super.key,
    required this.month,
    required this.onPrevious,
    required this.onNext,
  });

  final YearMonth month;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Mês anterior',
          icon: const Icon(Icons.chevron_left),
          onPressed: onPrevious,
        ),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              month.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Próximo mês',
          icon: const Icon(Icons.chevron_right),
          onPressed: onNext,
        ),
      ],
    );
  }
}
