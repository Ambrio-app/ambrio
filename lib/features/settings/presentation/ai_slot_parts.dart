import 'package:flutter/material.dart';

import '../../import/data/llm_slot.dart';

/// A frase de ajuda de cada serviço de IA, no campo "Serviço".
String aiServiceHelp(LlmServiceKind kind) => switch (kind) {
  LlmServiceKind.groq => 'Plano grátis. Chave em console.groq.com/keys',
  LlmServiceKind.anthropic => 'Paga por uso. Chave em console.anthropic.com',
  LlmServiceKind.openaiCompatible =>
    'Qualquer serviço na API da OpenAI (OpenAI, OpenRouter, Together…). '
        'O modelo precisa aceitar saída em JSON.',
};

/// A Reserva não existe sem a Principal: o cartão dela só avisa isso.
class AiSlotLockedCard extends StatelessWidget {
  const AiSlotLockedCard({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              'Configure a Principal primeiro. A Reserva só faz sentido junto com ela.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
