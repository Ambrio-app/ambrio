import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/clock.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/database/repositories.dart';
import '../../../core/utils/year_month.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/tour_step.dart';
import '../../../core/widgets/tour_target.dart';
import '../../accounts/presentation/accounts_providers.dart';
import '../../settings/presentation/data_settings_screen.dart';
import '../../settings/presentation/settings_providers.dart';
import '../domain/entry_filters.dart';
import '../domain/month_situation.dart';
import '../domain/month_summary.dart';
import 'entry_filters_provider.dart';
import '../../settings/presentation/privacy_notice.dart';
import 'entry_tile.dart';
import 'eye_hint.dart';
import 'month_providers.dart';
import 'month_panel_card.dart';
import 'month_situation_widgets.dart';
import 'situation_screen.dart';

/// O corpo da tela do mês: avisos, o painel, o título da lista e os lançamentos (um scroll só).
class MonthBody extends ConsumerWidget {
  const MonthBody({super.key, required this.accounts, required this.month});

  final List<Account> accounts;
  final YearMonth month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(monthEntriesProvider(month));
    final balances = ref.watch(accountBalancesProvider).value;
    final filters = ref.watch(entryFiltersProvider);
    final filtersController = ref.read(entryFiltersProvider.notifier);
    final entryCount = ref.watch(entryCountProvider).value;
    final lastBackup = ref.watch(lastBackupProvider);
    final noticeDismissed = ref.watch(backupNoticeDismissedProvider);
    final hidden = ref.watch(balancesHiddenProvider);
    final eyeHintSeen = ref.watch(eyeHintSeenProvider).value ?? true; // sem resposta do banco, não mostra
    // Tocar no olho já ensina o que ele faz: a dica não volta mais.
    ref.listen(balancesHiddenProvider, (before, now) {
      if (before == true && !now && !eyeHintSeen) ref.read(settingsRepositoryProvider).markEyeHintSeen();
    });

    final rows = entries.value;
    final situation = balances == null
        ? null
        : MonthSituation.from(
            accounts: accounts,
            balances: balances,
            summary: rows == null || rows.isEmpty
                ? null
                : MonthSummary.from(rows),
          );

    // Lembrete de backup: nunca feito (só depois de a pessoa ter uma base de
    // lançamentos que valha guardar) ou vencido. Dispensável.
    final last = lastBackup.value;
    final showBackupNotice =
        !noticeDismissed &&
        lastBackup.hasValue &&
        (last == null
            ? (entryCount ?? 0) >= 10
            : ref.read(clockProvider)().difference(last) >
                  DataSettingsScreen.staleAfter);

    // Um scroll só: o topo rola junto com a lista.
    return ListView(
      padding: const EdgeInsets.only(bottom: 88), // espaço do FAB
      children: [
        const PrivacyNotice(),
        if (showBackupNotice) BackupNotice(lastBackup: last),
        if (hidden && !eyeHintSeen && situation != null) const EyeHint(),
        if (situation != null)
          TourTarget(
            anchor: TourAnchor.situationCard,
            child: MonthPanelCard(
              situation: situation,
              monthLoaded: rows != null,
              onTap: () => context.push(SituationScreen.path, extra: month),
            ),
          ),
        ...switch (entries) {
          AsyncData(value: final rows) when rows.isEmpty => [
            if (entryCount == 0)
              FirstStepsCard(hasCard: accounts.any((a) => a.kind.isCard))
            else
              Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'Nenhum lançamento em ${month.label}.',
                  textAlign: TextAlign.center,
                ),
              ),
          ],
          AsyncData(value: final rows) => [
            ...switch (applyFilters(rows, filters)) {
              final shown => [
                if (filters.isActive)
                  _FilterStatus(
                    shown: shown.length,
                    total: rows.length,
                    onClear: filtersController.clearFilters,
                  ),
                if (shown.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'Nenhum lançamento com esses filtros.',
                      textAlign: TextAlign.center,
                    ),
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Semantics(
                      header: true,
                      child: Text(
                        'Lançamentos de ${month.label}',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                  ),
                  for (final row in shown) EntryTile(row: row),
                ],
              ],
            },
          ],
          AsyncError(:final error) => [Center(child: Text('Erro: $error'))],
          _ => [const Center(child: CircularProgressIndicator())],
        },
      ],
    );
  }
}

/// "Mostrando N de M lançamentos", só quando há filtro, com o atalho para limpar.
class _FilterStatus extends StatelessWidget {
  const _FilterStatus({
    required this.shown,
    required this.total,
    required this.onClear,
  });

  final int shown;
  final int total;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
      child: Row(
        children: [
          Expanded(child: Text('Mostrando $shown de ${Formatters.count(total, 'lançamento', 'lançamentos')}')),
          TextButton(onPressed: onClear, child: const Text('Limpar filtros')),
        ],
      ),
    );
  }
}
