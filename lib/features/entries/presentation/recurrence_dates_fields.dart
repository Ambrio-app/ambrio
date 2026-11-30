import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';

/// "A partir de" e "Até" do recorrente (feat 0032), com os erros embaixo de cada um.
class RecurrenceDatesFields extends StatelessWidget {
  const RecurrenceDatesFields({
    super.key,
    required this.start,
    required this.end,
    required this.startError,
    required this.endError,
    required this.onPickStart,
    required this.onPickEnd,
    required this.onClearEnd,
  });

  final DateTime start;
  final DateTime? end;
  final String? startError;
  final String? endError;
  final VoidCallback onPickStart;
  final VoidCallback onPickEnd;
  final VoidCallback onClearEnd;

  @override
  Widget build(BuildContext context) {
    final error = TextStyle(color: Theme.of(context).colorScheme.error);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          icon: const Icon(Icons.event_outlined),
          label: Text('A partir de: ${Formatters.date(start)}'),
          onPressed: onPickStart,
        ),
        if (startError != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(startError!, style: error)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.event_busy_outlined),
                label: Text(end == null ? 'Até: sem fim' : 'Até: ${Formatters.date(end!)}'),
                onPressed: onPickEnd,
              ),
            ),
            if (end != null)
              IconButton(tooltip: 'Tirar a data de fim', icon: const Icon(Icons.close), onPressed: onClearEnd),
          ],
        ),
        if (endError != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(endError!, style: error)),
      ],
    );
  }
}
