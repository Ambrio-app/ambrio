import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/clock.dart';
import '../utils/formatters.dart';

/// Como os valores aparecem quando escondidos.
const String kHiddenMoney = 'R\$ ••••';

/// Valores escondidos ao abrir o app (feat 0048). Os testes de tela que procuram
/// números sobrescrevem isto com `false`; o app de verdade começa escondido.
final balancesHiddenAtStartProvider = Provider<bool>((ref) => true);

/// Um valor para dentro de um texto montado: "R$ ••••" com o olhinho fechado.
String maskedMoney(bool hidden, int cents) => hidden ? kHiddenMoney : Formatters.money(cents);

/// O "olhinho" dos apps de banco: esconde **todo valor de leitura** (saldos, totais, o valor de cada
/// lançamento, a lista de recorrentes e a prévia da importação). **Só vale enquanto o app está
/// aberto**: a cada abertura volta a começar escondido, sem gravar nada no banco (sem migração) nem no
/// backup. Ficam visíveis o que a pessoa digita, a tela de Pagar fatura e o relatório em PDF (ação
/// explícita). Também **fecha de novo** quando o app volta depois de mais de [rehideAfter] fora (júri da
/// 1.3.0), exceto enquanto um seletor de arquivo está aberto ([whileOutsideApp]).
class BalancesHidden extends Notifier<bool> with WidgetsBindingObserver {
  static const Duration rehideAfter = Duration(seconds: 30);

  DateTime? _leftAt;
  int _outsideApp = 0;

  @override
  bool build() {
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() => WidgetsBinding.instance.removeObserver(this));
    return ref.watch(balancesHiddenAtStartProvider);
  }

  void toggle() => state = !state;

  /// Roda [action] (um seletor de arquivo, por exemplo) sem que a volta ao app feche o olhinho.
  Future<T> whileOutsideApp<T>(Future<T> Function() action) async {
    _outsideApp++;
    try {
      return await action();
    } finally {
      _outsideApp--;
      _leftAt = null;
    }
  }

  @override
  // ignore: avoid_renaming_method_parameters ("state" é o estado do notifier)
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    if (lifecycle == AppLifecycleState.paused) {
      _leftAt = ref.read(clockProvider)();
    } else if (lifecycle == AppLifecycleState.resumed) {
      final left = _leftAt;
      _leftAt = null;
      if (left == null || _outsideApp > 0) return;
      if (ref.read(clockProvider)().difference(left) > rehideAfter) state = true;
    }
  }
}

final balancesHiddenProvider = NotifierProvider<BalancesHidden, bool>(BalancesHidden.new);

/// Um valor em reais que respeita o olhinho: "R$ ••••" quando escondido (com
/// rótulo falado "valor oculto" para o leitor de tela).
class MoneyText extends ConsumerWidget {
  const MoneyText(this.cents, {super.key, this.style, this.prefix = '', this.suffix = '', this.textAlign});

  final int cents;
  final TextStyle? style;

  /// Texto antes e depois do valor (ex.: "Faturas abertas ", " em aberto"); continuam quando escondido.
  final String prefix;
  final String suffix;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hidden = ref.watch(balancesHiddenProvider);
    final text = hidden ? kHiddenMoney : Formatters.money(cents);
    final child = Text('$prefix$text$suffix', style: style, textAlign: textAlign);
    if (!hidden) return child;
    return Semantics(label: '${prefix}valor oculto$suffix', excludeSemantics: true, child: child);
  }
}

/// O botão do olhinho: mostra ou esconde os saldos e totais.
class BalancesEyeButton extends ConsumerWidget {
  const BalancesEyeButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hidden = ref.watch(balancesHiddenProvider);
    return IconButton(
      tooltip: hidden ? 'Mostrar valores' : 'Ocultar valores',
      icon: Icon(hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
      onPressed: () => ref.read(balancesHiddenProvider.notifier).toggle(),
    );
  }
}
