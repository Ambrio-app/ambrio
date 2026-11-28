import 'package:flutter/material.dart';

import '../domain/account_kind.dart';

/// Conta ou cartão: o tipo só se escolhe ao criar (depois de criado, não muda).
class AccountKindPicker extends StatelessWidget {
  const AccountKindPicker({super.key, required this.kind, required this.isEditing, required this.onChanged});

  final AccountKind kind;
  final bool isEditing;
  final ValueChanged<AccountKind> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SegmentedButton<AccountKind>(
        segments: [
          for (final k in AccountKind.values) ButtonSegment(value: k, label: Text(k.label), enabled: !isEditing),
        ],
        selected: {kind},
        onSelectionChanged: (s) => onChanged(s.single),
      ),
      if (isEditing)
        const Padding(padding: EdgeInsets.only(top: 8), child: Text('O tipo não muda depois de criado.')),
    ],
  );
}
