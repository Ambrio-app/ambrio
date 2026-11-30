import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/repositories.dart';
import '../domain/recurrence_with_account.dart';

/// Todos os recorrentes (feat 0032), com a conta, por dia do mês.
final recurrencesProvider = StreamProvider.autoDispose<List<RecurrenceWithAccount>>(
  (ref) => ref.watch(entriesRepositoryProvider).recurrences.watchAll(),
);

/// O que ainda vai cair neste mês pelos recorrentes: despesas e entradas, em centavos.
/// Fica à parte do saldo e do "em aberto"; a Situação mostra como previsão.
final upcomingRecurrencesProvider = StreamProvider.autoDispose<({int expenses, int incomes})>(
  (ref) => ref.watch(entriesRepositoryProvider).recurrences.watchUpcomingThisMonth(),
);
