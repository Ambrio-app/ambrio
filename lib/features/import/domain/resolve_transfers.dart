import 'parsed_row.dart';
import 'pending_transfer.dart';

/// Casa cada saída de transferência com o espelho em Entrada de Valor.
///
/// Quem já tem destino escolhe primeiro (só consome o espelho); quem não tem
/// completa o destino com o `Banco` do espelho — e **só** quando há uma
/// resposta inequívoca. Sem espelho, ou com espelhos que apontam para contas
/// diferentes, a linha vira erro: melhor apontar do que gravar uma
/// transferência para a conta errada.
List<ParsedRow> resolveTransfers(
  List<PendingTransfer> pendings,
  List<TransferMirror> mirrors,
  List<String> errors,
) {
  bool sameName(String? a, String? b) => a != null && b != null && normalizeBankName(a) == normalizeBankName(b);
  bool sameDay(DateTime? a, DateTime b) => a != null && a.year == b.year && a.month == b.month && a.day == b.day;

  List<TransferMirror> candidatesFor(PendingTransfer t) => [
    for (final m in mirrors)
      if (!m.used &&
          m.valorCents == t.valorCents &&
          (t.destino == null || sameName(m.banco, t.destino)) &&
          (m.observacao == null || sameName(m.observacao, t.banco)))
        m,
  ]..sort((a, b) => (sameDay(b.data, t.data) ? 1 : 0) - (sameDay(a.data, t.data) ? 1 : 0));

  final byRow = <int, ParsedRow>{};

  ParsedRow build(PendingTransfer t, String destino) => ParsedRow(
    sheetRow: t.sheetRow,
    nome: 'transfer',
    valorCents: t.valorCents,
    data: t.data,
    banco: t.banco,
    tipo: SourceTipo.debito,
    observacao: null,
    suspiciousDate: false,
    kind: ParsedKind.transfer,
    destino: destino,
  );

  void accept(PendingTransfer t, String destino) {
    if (sameName(t.banco, destino)) {
      errors.add(
        'Linha ${t.sheetRow} (gastos, transfer): origem e destino são '
        'a mesma conta ($destino); ignorada.',
      );
      return;
    }
    byRow[t.sheetRow] = build(t, destino);
  }

  // 1º: quem já sabe o destino (só reserva o espelho, se existir).
  for (final t in pendings.where((t) => t.destino != null)) {
    final candidates = candidatesFor(t);
    if (candidates.isNotEmpty) candidates.first.used = true;
    accept(t, t.destino!);
  }

  // 2º: quem precisa do espelho para descobrir o destino.
  for (final t in pendings.where((t) => t.destino == null)) {
    final candidates = candidatesFor(t);
    if (candidates.isEmpty) {
      errors.add(
        'Linha ${t.sheetRow} (gastos, transfer): destino em branco e '
        'nenhuma entrada com o mesmo valor nas entradas; ignorada.',
      );
      continue;
    }
    final destinos = {for (final m in candidates) normalizeBankName(m.banco)};
    if (destinos.length > 1) {
      errors.add(
        'Linha ${t.sheetRow} (gastos, transfer): destino em branco e '
        'mais de uma entrada com o mesmo valor apontando para contas diferentes; '
        'ignorada (não dá para saber qual é).',
      );
      continue;
    }
    candidates.first.used = true;
    accept(t, candidates.first.banco);
  }

  return [for (final r in (byRow.keys.toList()..sort())) byRow[r]!];
}
