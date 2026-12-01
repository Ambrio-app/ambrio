import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/repositories.dart';

/// Dica única do olhinho (feat 0061): quem abre o app e vê só "R$ ••••" pode não saber o que é o ícone.
/// Aparece enquanto os valores estão escondidos e some ao dispensar ou ao tocar no olho; não volta.
class EyeHint extends ConsumerWidget {
  const EyeHint({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSecondaryContainer;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      padding: const EdgeInsets.only(left: 12),
      decoration: BoxDecoration(color: theme.colorScheme.secondaryContainer, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(Icons.visibility_outlined, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Os valores começam escondidos. Toque no olho para ver.',
              style: theme.textTheme.bodyMedium?.copyWith(color: color),
            ),
          ),
          TextButton(
            onPressed: ref.read(settingsRepositoryProvider).markEyeHintSeen,
            child: const Text('Entendi'),
          ),
        ],
      ),
    );
  }
}
