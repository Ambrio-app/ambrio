import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/repositories.dart';
import '../../accounts/presentation/accounts_providers.dart';
import '../../entries/domain/competence.dart';
import '../../entries/presentation/month_providers.dart';
import '../data/llm_table_locator.dart';
import '../data/xlsx_workbook.dart';
import '../../../core/utils/clock.dart';
import '../../entries/data/recurrences_repository.dart';
import '../../entries/domain/entry_type.dart';
import '../domain/build_import_plan.dart';
import '../domain/import_batch.dart';
import '../domain/import_error_message.dart';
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

/// O que veio de ler várias abas: as lidas, as que falharam e se a pessoa cancelou no meio.
class SheetsLoad {
  const SheetsLoad({required this.loaded, required this.failed, this.fallbackNote, this.cancelled = false});

  final List<LoadedSheet> loaded;
  final List<FailedSheet> failed;
  final String? fallbackNote;
  final bool cancelled;
}

/// Lê [names] **em sequência** (uma chamada de IA por aba), na ordem dada. Uma aba que falha não derruba as
/// outras: vai para [SheetsLoad.failed]. Falta de chave de IA, porém, vale para todas: sobe como erro.
/// [mapped] é compartilhado, então o que se adivinha numa aba já vale para as próximas.
Future<SheetsLoad> loadSheets(
  WidgetRef ref,
  XlsxWorkbook workbook,
  List<String> names,
  Map<String, int> mapped, {
  void Function(int index, int total, String name)? onProgress,
  bool Function()? isCancelled,
}) async {
  final loaded = <LoadedSheet>[];
  final failed = <FailedSheet>[];
  String? note;
  var cancelled = false;
  for (final (i, name) in names.indexed) {
    if (isCancelled?.call() ?? false) {
      cancelled = true;
      break;
    }
    onProgress?.call(i, names.length, name);
    try {
      final load = await loadSheet(ref, workbook, name, mapped);
      loaded.add((name: name, parsed: load.parsed));
      note ??= load.fallbackNote;
    } catch (e) {
      if (e is LlmLocatorException && e.missingKey) rethrow;
      failed.add(FailedSheet(name, describeImportError(e, during: 'ler essa aba').text));
    }
  }
  return SheetsLoad(loaded: loaded, failed: failed, fallbackNote: note, cancelled: cancelled);
}

/// Monta o plano de **cada** aba lida (duplicata contra o banco, como sempre) e junta tudo. Com mais de uma
/// aba, cada linha leva o nome da sua aba. O mapeamento é guardado uma vez, com os pares de todas.
Future<ImportPlan> buildPlansFor(
  WidgetRef ref, {
  required List<LoadedSheet> sheets,
  required Map<String, int> mapped,
  required Set<String> skipped,
  required List<(String banco, SourceTipo tipo)> pairs,
}) async {
  final rows = <ImportPlanRow>[];
  final errors = <String>[];
  var leftOut = 0;
  final many = sheets.length > 1;
  for (final s in sheets) {
    final plan = await _planOf(ref, parsed: s.parsed, mapped: mapped, skipped: skipped, sheetName: many ? s.name : null);
    rows.addAll(plan.rows);
    errors.addAll(plan.errors);
    leftOut += plan.leftOutByChoice;
  }
  await _rememberMappings(ref, pairs, mapped);
  // Os recorrentes novos vêm só da aba mais recente (a de datas mais adiante); as antigas só dão histórico.
  final latest = _latestSheet(sheets);
  final recurrences = ref.read(entriesRepositoryProvider).recurrences;
  final templates = latest == null
      ? <RecurrenceTemplate>[]
      : await buildRecurrenceTemplates(
          parsed: latest.parsed,
          mapped: mapped,
          skipped: skipped,
          exists: recurrences.exists,
        );
  return ImportPlan(rows: rows, errors: errors, leftOutByChoice: leftOut, templates: templates);
}

/// A aba mais recente: a de maior `windowEnd`; em empate, a que vem depois no arquivo.
LoadedSheet? _latestSheet(List<LoadedSheet> sheets) {
  LoadedSheet? best;
  for (final s in sheets) {
    final end = s.parsed.windowEnd;
    if (end == null) continue;
    final bestEnd = best?.parsed.windowEnd;
    if (best == null || bestEnd == null || !end.isBefore(bestEnd)) best = s;
  }
  return best;
}

Future<ImportPlan> _planOf(
  WidgetRef ref, {
  required ParsedSheetData parsed,
  required Map<String, int> mapped,
  required Set<String> skipped,
  String? sheetName,
}) {
  final entries = ref.read(entriesRepositoryProvider);
  return buildImportPlan(
    parsed: parsed,
    mapped: mapped,
    skipped: skipped,
    sheetName: sheetName,
    isDuplicate: (d) => entries.hasDuplicate(
      accountId: d.accountId,
      toAccountId: d.toAccountId,
      type: d.type,
      description: d.description,
      amountCents: d.amountCents,
      date: d.date,
    ),
  );
}

Future<void> _rememberMappings(WidgetRef ref, List<(String banco, SourceTipo tipo)> pairs, Map<String, int> mapped) async {
  final mappingRepo = ref.read(importMappingRepositoryProvider);
  for (final (nome, tipo) in pairs) {
    final accountId = mapped[bankMappingKey(nome, tipo)];
    if (accountId != null) await mappingRepo.remember(nome, tipo, accountId);
  }
}

/// O que a gravação fez.
class ImportSaved {
  const ImportSaved({required this.entries, required this.recurrences});

  final int entries;
  final int recurrences;
}

/// Grava os lançamentos marcados, cria os recorrentes marcados (já como lançados no mês da aba) e leva a
/// tela do mês para o mês da maioria dos lançamentos.
Future<ImportSaved> saveImport(
  WidgetRef ref,
  List<ImportPlanRow> plan, {
  List<RecurrenceTemplate> templates = const [],
}) async {
  final included = plan.where((p) => p.include).toList();
  final entries = ref.read(entriesRepositoryProvider);
  await entries.saveAll([for (final p in included) p.toDraft()]);

  var created = 0;
  final today = ref.read(clockProvider)();
  for (final t in templates.where((t) => t.include)) {
    await entries.recurrences.save(
      RecurrenceDraft(
        accountId: t.accountId,
        type: EntryType.expense,
        description: t.description,
        amountCents: t.row.valorCents,
        dayOfMonth: t.dayOfMonth,
        startDate: t.importedDate,
        note: t.row.observacao,
      ),
      generatedThrough: t.generatedThroughFor(today),
    );
    created++;
  }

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
  return ImportSaved(entries: included.length, recurrences: created);
}
