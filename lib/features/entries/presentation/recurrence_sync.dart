import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/repositories.dart';
import '../../../core/utils/formatters.dart';
import '../data/recurrences_repository.dart';
import 'recurrence_backlog_dialog.dart';

/// O aviso depois de lançar os recorrentes que venceram: "2 lançamentos de recorrentes: Aluguel, Internet".
String generatedMessage(List<GeneratedRecurrence> created) {
  final names = <String>[];
  for (final c in created) {
    if (!names.contains(c.description)) names.add(c.description);
  }
  final shown = names.take(3).join(', ');
  final more = names.length > 3 ? ' e mais ${names.length - 3}' : '';
  return '${Formatters.count(created.length, 'lançamento', 'lançamentos')} de ${created.length == 1 ? 'recorrente' : 'recorrentes'}: $shown$more';
}

/// Lança os recorrentes que já venceram (feat 0032): ao abrir o app e ao voltar do segundo plano
/// (cobre a virada do dia). Não desenha nada; o aviso sai pelo [messengerKey] do app.
class RecurrenceSync extends ConsumerStatefulWidget {
  const RecurrenceSync({super.key, required this.messengerKey, required this.navigatorKey, required this.child});

  final GlobalKey<ScaffoldMessengerState> messengerKey;

  /// Para abrir a pergunta dos recorrentes com muitos meses em atraso.
  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  @override
  ConsumerState<RecurrenceSync> createState() => _RecurrenceSyncState();
}

class _RecurrenceSyncState extends ConsumerState<RecurrenceSync> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _sync();
  }

  bool _syncing = false;

  Future<void> _sync() async {
    if (_syncing) return; // abrir e voltar ao app juntos não pergunta duas vezes
    _syncing = true;
    try {
      final recurrences = ref.read(entriesRepositoryProvider).recurrences;
      final choices = <int, BacklogChoice>{};
      for (final item in await recurrences.backlog()) {
        final context = widget.navigatorKey.currentContext;
        if (context == null || !context.mounted) break;
        choices[item.id] = await askBacklogChoice(context, item) ?? BacklogChoice.all;
      }
      final created = await recurrences.generateDue(choices: choices);
      if (created.isEmpty || !mounted) return;
      widget.messengerKey.currentState?.showSnackBar(SnackBar(content: Text(generatedMessage(created))));
    } catch (e) {
      // Falhar aqui não pode derrubar o app: o próximo "abrir" tenta de novo.
      debugPrint('Recorrentes: não consegui lançar ($e)');
    } finally {
      _syncing = false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
