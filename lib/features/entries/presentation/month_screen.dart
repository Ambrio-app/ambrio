import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/clock.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../../core/widgets/double_back_to_exit.dart';
import '../../../core/widgets/tour_step.dart';
import '../../../core/widgets/tour_target.dart';
import '../../accounts/presentation/accounts_providers.dart';
import '../domain/competence.dart';
import 'entry_filters_provider.dart';
import 'entry_form_screen.dart';
import 'month_filters.dart';
import 'month_providers.dart';
import 'month_body.dart';
import 'month_swipe.dart';
import 'month_title.dart';
import 'no_accounts_view.dart';

/// Home: os lançamentos de um mês de competência e a situação de relance.
///
/// O topo é enxuto de propósito (feat 0022): o mês e as ações na barra e **um**
/// cartão de situação; o detalhe (cada conta, cada fatura, o resumo do mês) fica
/// numa folha que abre ao tocar no cartão. O que interessa é a lista.
class MonthScreen extends ConsumerStatefulWidget {
  const MonthScreen({super.key});

  static const String path = '/';

  @override
  ConsumerState<MonthScreen> createState() => _MonthScreenState();
}

class _MonthScreenState extends ConsumerState<MonthScreen> {
  bool _searching = false;

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsProvider);
    final startDay = ref.watch(monthStartDayProvider);
    final query = ref.watch(entryFiltersProvider.select((f) => f.query));
    final filtersController = ref.read(entryFiltersProvider.notifier);
    final select = ref.read(selectedMonthProvider.notifier).select;

    // Os filtros valem para um mês. Ao mudar de mês — pelas setas ou porque um
    // lançamento novo levou a tela para outro — voltam ao normal, senão um
    // filtro esquecido poderia esconder o lançamento que acabou de ser salvo.
    ref.listen(selectedMonthProvider, (_, _) {
      filtersController.reset();
      if (_searching) setState(() => _searching = false);
    });

    final list = accounts.value;
    final start = startDay.value;
    final hasAccounts = list != null && list.isNotEmpty && start != null;
    final month = hasAccounts
        ? (ref.watch(selectedMonthProvider) ??
              competenceOf(ref.read(clockProvider)(), start))
        : null;
    final searchOpen = _searching || query.isNotEmpty;

    return DoubleBackToExit(
      child: Scaffold(
        appBar: hasAccounts
            ? AppBar(
                titleSpacing: 0,
                title: searchOpen
                    ? const SearchTitleField()
                    : MonthTitle(
                        month: month!,
                        onPrevious: () => select(month.previous()),
                        onNext: () => select(month.next()),
                      ),
                actions: [
                  TourTarget(
                    anchor: TourAnchor.homeFilters,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (searchOpen)
                          IconButton(
                            tooltip: 'Fechar busca',
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              filtersController.setQuery('');
                              setState(() => _searching = false);
                            },
                          )
                        else
                          IconButton(
                            tooltip: 'Buscar',
                            icon: const Icon(Icons.search),
                            onPressed: () => setState(() => _searching = true),
                          ),
                        FilterButton(accounts: list),
                      ],
                    ),
                  ),
                ],
              )
            : AppBar(title: const Text('Ambrio')),
        drawer: const AppDrawer(current: AppDestination.home),
        body: switch ((accounts, startDay)) {
          (AsyncData(), AsyncData()) when !hasAccounts =>
            const NoAccountsView(),
          (AsyncData(), AsyncData()) => MonthSwipe(
            monthKey: month!,
            onPrevious: () => select(month.previous()),
            onNext: () => select(month.next()),
            child: MonthBody(accounts: list!, month: month),
          ),
          (AsyncError(:final error), _) || (_, AsyncError(:final error)) =>
            Center(child: Text('Erro ao carregar: $error')),
          _ => const Center(child: CircularProgressIndicator()),
        },
        floatingActionButton: switch (accounts) {
          AsyncData(value: final list) when list.isNotEmpty =>
            FloatingActionButton(
              tooltip: 'Novo lançamento',
              onPressed: () => context.push(EntryFormScreen.newPath),
              child: const Icon(Icons.add),
            ),
          _ => null,
        },
      ),
    );
  }
}

