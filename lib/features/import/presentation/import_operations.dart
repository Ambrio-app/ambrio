import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/repositories.dart';
import '../../accounts/presentation/accounts_providers.dart';
import '../../entries/domain/competence.dart';
import '../../entries/presentation/month_providers.dart';
import '../data/llm_table_locator.dart';
import '../data/xlsx_workbook.dart';
import '../domain/build_import_plan.dart';
import '../domain/import_plan.dart';
import '../domain/parsed_row.dart';
import 'import_providers.dart';

/// O que a importação faz de verdade, sem tela: ler a aba (com a IA), montar o plano e gravar. A
/// [ImportScreen] só guarda o passo e mostra o resultado; cada operação devolve o que ela produziu.

/// Uma aba lida: o que a IA achou, interpretado, e o que dá para adivinhar do mapeamento.
class SheetLoad {
  const SheetLoad({required this.parsed, required this.pairs, required this.fallbackNote});

  final ParsedSheetData parsed;

  /// Uma entrada por (banco, tipo) distinto encontrado na aba, na ordem em que apareceram. Inclui o
  /// destino das transferências e o cartão das faturas, que podem nem ter compra nenhuma na aba.
  final List<(String banco, SourceTipo tipo)> pairs;

  /// Preenchida quando a reserva respondeu no lugar do provedor principal.
  final String? fallbackNote;
}

/// Lê a aba [name] de [workbook]: acha as tabelas (IA), interpreta as linhas e já deixa em [mapped] o
/// que dá para adivinhar (conta com o mesmo nome do banco, ou o salvo numa importação anterior). Sem
/// isso, quem importa dez abas do histórico refaz o mesmo mapeamento dez vezes.
Future<SheetLoad> loadSheet(WidgetRef ref, XlsxWorkbook workbook, String name, Map<String, int> mapped) async {
  final grid = workbook.readSheet(name);
  final located = await extractTablesWithAi(grid, sheetName: name, locator: ref.read(llmTableLocatorProvider));
  final parsed = parseSheet(located.tables);
  final pairs = parsed.mappingPairs;

  final mappings = ref.read(importMappingRepositoryProvider);
  final accounts = await ref.read(accountsProvider.future);
  for (final (banco, tipo) in pairs) {
    final suggestion = await mappings.suggest(banco, tipo, accounts);
    if (suggestion != null) mapped[bankMappingKey(banco, tipo)] = suggestion.id;
  }
  return SheetLoad(parsed: parsed, pairs: pairs, fallbackNote: located.note);
}

/// Monta o plano da aba com o mapeamento escolhido e guarda o mapeamento para a próxima vez. Só os
/// [pairs] desta aba: [mapped] pode ter sobras de uma aba escolhida antes (a pessoa volta e troca).
Future<ImportPlan> buildPlanFor(
  WidgetRef ref, {
  required ParsedSheetData parsed,
  required Map<String, int> mapped,
  required Set<String> skipped,
  required List<(String banco, SourceTipo tipo)> pairs,
}) async {
  final entries = ref.read(entriesRepositoryProvider);
  final plan = await buildImportPlan(
    parsed: parsed,
    mapped: mapped,
    skipped: skipped,
    isDuplicate: (d) => entries.hasDuplicate(
      accountId: d.accountId,
      toAccountId: d.toAccountId,
      type: d.type,
      description: d.description,
      amountCents: d.amountCents,
      date: d.date,
    ),
  );
  final mappingRepo = ref.read(importMappingRepositoryProvider);
  for (final (nome, tipo) in pairs) {
    final accountId = mapped[bankMappingKey(nome, tipo)];
    if (accountId != null) await mappingRepo.remember(nome, tipo, accountId);
  }
  return plan;
}

/// Grava os lançamentos marcados e leva a tela do mês para o mês da maioria deles. Devolve quantos
/// foram gravados.
Future<int> saveImport(WidgetRef ref, List<ImportPlanRow> plan) async {
  final included = plan.where((p) => p.include).toList();
  await ref.read(entriesRepositoryProvider).saveAll([for (final p in included) p.toDraft()]);

  final startDay = await ref.read(monthStartDayProvider.future);
  final accounts = await ref.read(accountsProvider.future);
  final counts = <dynamic, int>{};
  for (final p in included) {
    final account = accounts.where((a) => a.id == p.accountId).firstOrNull;
    if (account == null) continue;
    final competence = competenceForAccount(
      date: p.row.data,
      kind: account.kind,
      closingDay: account.closingDay,
      closingDayInCurrent: account.closingDayInCurrent,
      monthStartDay: startDay,
    );
    counts[competence] = (counts[competence] ?? 0) + 1;
  }
  if (counts.isNotEmpty) {
    final month = counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
    ref.read(selectedMonthProvider.notifier).select(month);
  }
  return included.length;
}
