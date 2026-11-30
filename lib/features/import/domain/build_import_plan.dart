import '../../entries/data/entries_repository.dart';
import '../../entries/domain/entry_type.dart';
import 'import_plan.dart';
import 'parsed_row.dart';

/// Diz se já existe um lançamento igual a [draft] no banco.
typedef IsDuplicate = Future<bool> Function(EntryDraft draft);

/// O que a prévia mostra: as linhas prontas e o que ficou de fora com motivo.
class ImportPlan {
  const ImportPlan({
    required this.rows,
    required this.errors,
    this.leftOutByChoice = 0,
    this.templates = const [],
  });

  final List<ImportPlanRow> rows;

  /// Os recorrentes a criar (feat 0032), da aba mais recente.
  final List<RecurrenceTemplate> templates;
  final List<String> errors;

  /// Linhas que o usuário deixou de fora ao marcar um banco como "não importar".
  /// Não são erro: foi escolha, então só aparecem como número.
  final int leftOutByChoice;
}

/// O passo do mapeamento pode seguir?
///
/// Cada chave de [keys] (banco|tipo) precisa de uma decisão — ligada a uma conta
/// ([mapped]) ou marcada "não importar" ([skipped]) — e **pelo menos uma** tem de
/// ser importada: pular tudo não traria nada. Isto é o que permite importar só
/// uma parte da aba, em vez de exigir todos os bancos mapeados.
bool canContinueMapping({
  required Iterable<String> keys,
  required Map<String, int> mapped,
  required Set<String> skipped,
}) {
  final all = keys.toList();
  final decided = all.every((k) => mapped.containsKey(k) || skipped.contains(k));
  final importsSomething = all.any(mapped.containsKey);
  return decided && importsSomething;
}

String _two(int n) => n.toString().padLeft(2, '0');

/// Os avisos da prévia (feat 0025): o que a importação fez de diferente do que
/// está escrito na planilha, para nenhuma linha "sumir" sem explicação. A
/// planilha real mostrou que, sem isso, a pessoa conta as linhas e não bate.
List<String> importNotes(ParsedSheetData parsed, List<ImportPlanRow> plan) {
  // Só o que o **app** desmarcou (já importada, data fora do mês). O que a própria pessoa
  // desmarcou na prévia não entra: a nota dizia "vieram desmarcadas" até para essas (0036).
  final unchecked = plan.where((p) => p.reason != null).length;
  final undated = plan.where((p) => p.row.undated).length;
  final parcelas = plan.where((p) => p.row.originalDate != null).length;
  final semCartao = plan.where((p) => p.row.cardUnknown).length;
  final recorrentes = plan.where((p) => p.recurringDay != null).length;
  // Várias abas: quantas linhas veio de cada uma, na ordem em que foram lidas.
  final bySheet = <String, int>{};
  for (final p in plan) {
    final name = p.sheetName;
    if (name != null) bySheet[name] = (bySheet[name] ?? 0) + 1;
  }
  return [
    if (bySheet.length > 1)
      '${bySheet.length} abas: ${[for (final e in bySheet.entries) '${e.key} (${e.value})'].join(', ')}.',
    if (unchecked > 0)
      '${unchecked == 1 ? '1 veio desmarcada' : '$unchecked vieram desmarcadas'} para você revisar (já importada antes, ou data muito longe do mês da aba).',
    if (parcelas > 0)
      parcelas == 1
          ? '1 parcela estava com a data da compra original e foi trazida para o mês da aba (a data da compra fica na observação).'
          : '$parcelas parcelas estavam com a data da compra original e foram trazidas para o mês da aba (a data da compra fica na observação).',
    if (undated > 0)
      undated == 1
          ? '1 linha estava sem data na planilha e entra com a última data da aba.'
          : '$undated linhas estavam sem data na planilha e entram com a última data da aba.',
    if (semCartao > 0)
      semCartao == 1
          ? '1 fatura sem o cartão na planilha usa o cartão escolhido no passo anterior.'
          : '$semCartao faturas sem o cartão na planilha usam o cartão escolhido no passo anterior.',
    if (parsed.mirrorsConsumed > 0)
      parsed.mirrorsConsumed == 1
          ? '1 transferência aparecia duas vezes (saída e entrada) e entra uma vez só.'
          : '${parsed.mirrorsConsumed} transferências apareciam duas vezes (saída e entrada) e entram uma vez só.',
    if (recorrentes > 0)
      recorrentes == 1
          ? '1 gasto recorrente entra como lançamento do mês (no dia indicado na planilha).'
          : '$recorrentes gastos recorrentes entram como lançamentos do mês (no dia indicado na planilha).',
    if (parsed.recurringIgnored > 0)
      parsed.recurringIgnored == 1
          ? '1 gasto recorrente sem valor (ou com valor zero) foi ignorado.'
          : '${parsed.recurringIgnored} gastos recorrentes sem valor (ou com valor zero) foram ignorados.',
  ];
}

/// A observação do lançamento, com o que a importação fez com a data (feat 0025):
/// parcela trazida para o mês da aba guarda a data da compra; linha sem data avisa.
String? _noteFor(ParsedRow row, String? base) {
  final original = row.originalDate;
  final ate = row.lastInstallment;
  final compra = original == null ? null : 'compra em ${_two(original.day)}/${_two(original.month)}/${original.year}';
  final extra = compra != null && ate != null && base == null
      ? 'parcela até ${_two(ate.month)}/${ate.year} · $compra'
      : compra ?? (row.undated ? 'sem data na planilha' : null);
  if (extra == null) return base;
  return base == null ? extra : '$base · $extra';
}

/// Transforma o que foi lido da aba em lançamentos prontos para gravar.
///
/// [mapped] liga cada chave `banco|tipo` (ver [bankMappingKey]) ao id da conta
/// ou cartão escolhido no passo de mapeamento. Vem desmarcada por padrão a
/// linha que já existe no banco ([ImportSkipReason.duplicate]) ou que tem data
/// fora do padrão da aba ([ImportSkipReason.suspiciousDate]).
///
/// É uma função pura (só o [isDuplicate] toca em banco) — separada do widget
/// para poder ser testada sem UI.
Future<ImportPlan> buildImportPlan({
  required ParsedSheetData parsed,
  required Map<String, int> mapped,
  required IsDuplicate isDuplicate,
  Set<String> skipped = const {},
  String? sheetName,
}) async {
  // Com várias abas, o número da linha repete: o erro diz de qual aba é.
  final where = sheetName == null ? '' : 'Aba $sheetName: ';
  final rows = <ImportPlanRow>[];
  final errors = <String>[];
  var leftOutByChoice = 0;

  for (final row in parsed.all) {
    final destinoKey = row.destinoKey;

    // O usuário disse "não importar" para esse banco. Transferência e fatura
    // dependem dos dois lados: se qualquer um foi pulado, a linha inteira sai
    // (importar só a metade deixaria o saldo errado). Não é erro, é escolha.
    if (skipped.contains(row.mappingKey) ||
        (destinoKey != null && skipped.contains(destinoKey))) {
      leftOutByChoice++;
      continue;
    }

    final accountId = mapped[row.mappingKey];
    final toAccountId = destinoKey == null ? null : mapped[destinoKey];

    if (accountId == null || (destinoKey != null && toAccountId == null)) {
      errors.add('${where}Linha ${row.sheetRow} ("${row.nome}"): conta ou cartão sem mapeamento; ignorada.');
      continue;
    }
    if (toAccountId != null && toAccountId == accountId) {
      errors.add(
        '${where}Linha ${row.sheetRow} ("${row.nome}"): origem e destino foram '
        'mapeados para a mesma conta; ignorada.',
      );
      continue;
    }

    final (type, description, baseNote) = switch (row.kind) {
      ParsedKind.expense => (EntryType.expense, row.nome, row.observacao),
      ParsedKind.income => (EntryType.income, row.nome, row.observacao),
      ParsedKind.transfer => (EntryType.transfer, 'Transferência', null),
      // Sem o cartão na planilha, o nome técnico do mapeamento não vai para a
      // descrição; a lista do mês já mostra "Conta → fatura Cartão".
      ParsedKind.billPayment when row.cardUnknown => (EntryType.billPayment, 'Pagamento fatura', null),
      ParsedKind.billPayment => (EntryType.billPayment, 'Pagamento fatura ${row.destino}', null),
    };
    final note = _noteFor(row, baseNote);

    final draft = EntryDraft(
      accountId: accountId,
      toAccountId: toAccountId,
      type: type,
      description: description,
      amountCents: row.valorCents,
      date: row.data,
      note: note,
    );
    final reason = await isDuplicate(draft)
        ? ImportSkipReason.duplicate
        : row.suspiciousDate
        ? ImportSkipReason.suspiciousDate
        : null;

    rows.add(
      ImportPlanRow(
        row: row,
        accountId: accountId,
        toAccountId: toAccountId,
        type: type,
        description: description,
        note: note,
        include: reason == null,
        reason: reason,
        sheetName: sheetName,
        recurringDay: row.recurringDay,
      ),
    );
  }

  return ImportPlan(rows: rows, errors: errors, leftOutByChoice: leftOutByChoice);
}

/// Diz se já existe um recorrente igual (mesma descrição, conta e dia do mês).
typedef RecurrenceExists = Future<bool> Function({required int accountId, required String description, required int dayOfMonth});

/// Os recorrentes a criar a partir das linhas de "Gastos Recorrentes" de **uma** aba (a mais recente).
///
/// Só entra quem tem conta mapeada (e não foi pulada). O que já existe no app vem desmarcado.
Future<List<RecurrenceTemplate>> buildRecurrenceTemplates({
  required ParsedSheetData parsed,
  required Map<String, int> mapped,
  required RecurrenceExists exists,
  Set<String> skipped = const {},
}) async {
  final templates = <RecurrenceTemplate>[];
  for (final row in parsed.recorrentes) {
    if (skipped.contains(row.mappingKey)) continue;
    final accountId = mapped[row.mappingKey];
    if (accountId == null) continue;
    final already = await exists(accountId: accountId, description: row.nome, dayOfMonth: row.recurringDay!);
    templates.add(
      RecurrenceTemplate(row: row, accountId: accountId, include: !already, alreadyExists: already),
    );
  }
  return templates;
}
