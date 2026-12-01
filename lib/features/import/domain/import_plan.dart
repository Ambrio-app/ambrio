import '../../entries/data/entries_repository.dart';
import '../../entries/domain/entry_type.dart';
import '../../entries/domain/recurrence.dart';
import 'parsed_row.dart';

/// Por que a linha veio desmarcada por padrão na prévia.
enum ImportSkipReason { duplicate, suspiciousDate }

/// Um recorrente a criar a partir da tabela "Gastos Recorrentes" da aba mais recente (feat 0032).
/// Já nasce marcado como lançado no mês da aba ([generatedThrough]): o app continua do mês seguinte.
class RecurrenceTemplate {
  RecurrenceTemplate({
    required this.row,
    required this.accountId,
    required this.include,
    this.alreadyExists = false,
  });

  final ParsedRow row;
  final int accountId;
  bool include;

  /// Já há um recorrente igual (mesma descrição, conta e dia): vem desmarcado.
  final bool alreadyExists;

  String get description => row.nome;
  int get dayOfMonth => row.recurringDay!;

  /// A data já importada desse mês.
  DateTime get importedDate => row.data;

  /// Até quando o recorrente já conta como lançado: a data importada ou, se a planilha é antiga, a última
  /// data dele que já passou. O app **não recupera** os meses entre a planilha e hoje (a pessoa não os
  /// lançou; recuperar criava dívida no cartão), e continua do próximo vencimento.
  DateTime generatedThroughFor(DateTime today) {
    final latest = latestRecurrenceDateUpTo(dayOfMonth, today);
    return latest.isAfter(importedDate) ? latest : importedDate;
  }
}

/// Uma linha já pronta para virar um `EntryDraft` — falta só o usuário
/// confirmar. As contas já foram resolvidas pelo mapeamento (passo 3 do
/// fluxo); `include` é editável na prévia (passo 4).
class ImportPlanRow {
  ImportPlanRow({
    required this.row,
    required this.accountId,
    this.toAccountId,
    required this.type,
    required this.description,
    this.note,
    required this.include,
    this.reason,
    this.sheetName,
    this.recurringDay,
  });

  final ParsedRow row;

  /// A conta do lançamento. Em transferência e pagamento de fatura, a **origem**.
  final int accountId;

  /// Só em transferência (outra conta) e pagamento de fatura (o cartão).
  final int? toAccountId;

  final EntryType type;

  /// O que aparece na lista do mês. Em transferência e fatura segue o texto do
  /// formulário manual ("Transferência", "Pagamento fatura Amazon"), para o
  /// lançamento importado ser igual ao digitado — e a checagem de duplicata,
  /// determinística.
  final String description;
  final String? note;

  bool include;
  final ImportSkipReason? reason;

  /// A aba de onde a linha veio. Só preenchido quando se importam **várias** abas de uma vez
  /// (feat 0029); com uma aba só fica nulo.
  final String? sheetName;

  /// Veio de "Gastos Recorrentes" (feat 0032): o dia do mês. Nulo nas demais.
  final int? recurringDay;

  EntryDraft toDraft() => EntryDraft(
    accountId: accountId,
    toAccountId: toAccountId,
    type: type,
    description: description,
    amountCents: row.valorCents,
    date: row.data,
    note: note,
  );
}
