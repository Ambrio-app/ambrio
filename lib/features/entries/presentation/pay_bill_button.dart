import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'bill_payment_screen.dart';

/// Botão "Pagar fatura" da tela de um cartão (abre [BillPaymentScreen]).
class PayBillButton extends StatelessWidget {
  const PayBillButton({super.key, required this.cardId, this.enabled = true});

  final int cardId;

  /// Desligado enquanto há alterações sem salvar na tela do cartão (um ajuste de saldo
  /// pendente seria calculado depois do pagamento e o desfaria).
  final bool enabled;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: FilledButton.tonalIcon(
        icon: const Icon(Icons.payments_outlined),
        label: const Text('Pagar fatura'),
        onPressed: enabled ? () => context.push(BillPaymentScreen.pathFor(cardId)) : null,
      ),
    ),
  );
}
