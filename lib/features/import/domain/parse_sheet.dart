import '../data/spreadsheet_tables.dart';
import '../data/xlsx_workbook.dart';
import 'parsed_row.dart';
import 'pending_transfer.dart';
import 'resolve_transfers.dart';
import 'sheet_cells.dart';

/// Interpreta as tabelas já localizadas.
///
/// - `fatura` (Despesas): conta = `Banco`, cartão = `Observação`. Sem ambiguidade.
/// - `transfer` (Despesas): origem = `Banco`, destino = `Observação`. Se o
///   destino estiver em branco, é completado pelo espelho em Entrada de Valor
///   (mesmo valor); se isso não for possível **sem chutar**, vira erro.
/// - `transfer` (Entrada): é o espelho da saída — usado só para casar e
///   completar. Espelho sem saída correspondente vira erro.
///
/// Na planilha real cada transferência aparece duas vezes (saída em Despesas,
/// entrada em Entrada de Valor) e o lado de Entrada é o menos confiável (uma
/// das quatro estava sem data), por isso a fonte é sempre o lado Despesas.
ParsedSheetData parseSheet(SpreadsheetTables tables) {
  final errors = <String>[];
  final pendings = <PendingTransfer>[];
  final mirrors = <TransferMirror>[];
  final billPayments = <ParsedRow>[];

  bool isTransferName(String normalized) => normalized == 'transfer' || normalized.startsWith('transferencia');
  bool isFaturaName(String normalized) => normalized == 'fatura';

  ParsedRow? parseDespesa(RawTableRow row) {
    final nome = cellText(row[0]);
    if (nome == null) return null; // linha sem nome: não é um lançamento

    final normalizedNome = normalizeBankName(nome);
    final tipoRaw = cellText(row[2]);
    final normalizedTipo = tipoRaw == null ? '' : normalizeBankName(tipoRaw);
    final valor = cellCents(row[1]);
    final banco = cellText(row[3]);
    final observacao = cellText(row[4]);
    final data = cellDate(row[5]);

    if (isFaturaName(normalizedNome)) {
      if (valor == null || banco == null) {
        errors.add(
          'Linha ${row.sheetRow} (gastos, fatura): faltou valor ou a '
          'conta que pagou; ignorada.',
        );
        return null;
      }
      // Sem data e sem o cartão ainda entram (feat 0025): a data vem do mês da
      // aba e o cartão é perguntado no mapeamento — ver [unknownCardName].
      billPayments.add(
        ParsedRow(
          sheetRow: row.sheetRow,
          nome: nome,
          valorCents: valor,
          data: data ?? noDateYet,
          banco: banco,
          tipo: SourceTipo.debito,
          observacao: null,
          suspiciousDate: false,
          kind: ParsedKind.billPayment,
          destino: observacao ?? unknownCardName(banco),
          undated: data == null,
          cardUnknown: observacao == null,
        ),
      );
      return null;
    }

    if (isTransferName(normalizedNome) || isTransferName(normalizedTipo)) {
      if (valor == null || banco == null || data == null) {
        errors.add(
          'Linha ${row.sheetRow} (gastos, transfer): faltou valor, '
          'origem ou data; ignorada.',
        );
        return null;
      }
      pendings.add(
        PendingTransfer(
          sheetRow: row.sheetRow,
          valorCents: valor,
          data: data,
          banco: banco,
          destino: observacao,
        ),
      );
      return null;
    }

    final tipo = parseTipo(normalizedTipo);
    if (valor == null || banco == null || tipo == null) {
      errors.add(
        'Linha ${row.sheetRow} (gastos, "$nome"): '
        'faltou valor, banco ou o Tipo não é Débito/Crédito; ignorada.',
      );
      return null;
    }

    return ParsedRow(
      sheetRow: row.sheetRow,
      nome: nome,
      valorCents: valor,
      data: data ?? noDateYet,
      banco: banco,
      tipo: tipo,
      observacao: observacao,
      suspiciousDate: false,
      undated: data == null,
      lastInstallment: switch (row[4]) {
        // Número na faixa de datas do Excel (anos ~1982–2064): data sem formato.
        XlsxNumber(:final value) when value >= 30000 && value <= 60000 => excelSerialToDate(value),
        XlsxDate(:final value) => value,
        _ => null,
      },
    );
  }

  ParsedRow? parseEntrada(RawTableRow row) {
    final nome = cellText(row[0]);
    if (nome == null) return null;

    final normalizedNome = normalizeBankName(nome);
    final valor = cellCents(row[1]);
    final banco = cellText(row[2]);
    final data = cellDate(row[4]);

    if (isTransferName(normalizedNome)) {
      if (valor == null || banco == null) {
        errors.add(
          'Linha ${row.sheetRow} (entradas, transfer): faltou valor ou '
          'conta; ignorada.',
        );
        return null;
      }
      mirrors.add(
        TransferMirror(
          sheetRow: row.sheetRow,
          valorCents: valor,
          data: data,
          banco: banco,
          observacao: cellText(row[3]),
        ),
      );
      return null;
    }
    if (isFaturaName(normalizedNome)) {
      errors.add(
        'Linha ${row.sheetRow} (entradas, fatura): pagamento de fatura '
        'não é esperado nas entradas; ignorada.',
      );
      return null;
    }

    if (valor == null || banco == null) {
      errors.add(
        'Linha ${row.sheetRow} (entradas, "$nome"): '
        'faltou valor ou banco; ignorada.',
      );
      return null;
    }

    return ParsedRow(
      sheetRow: row.sheetRow,
      nome: nome,
      valorCents: valor,
      data: data ?? noDateYet,
      banco: banco,
      tipo: null,
      observacao: cellText(row[3]),
      suspiciousDate: false,
      kind: ParsedKind.income,
      undated: data == null,
    );
  }

  final despesas = [for (final row in tables.despesasGerais) ?parseDespesa(row)];
  final entradas = [for (final row in tables.entradaDeValor) ?parseEntrada(row)];
  final transfers = resolveTransfers(pendings, mirrors, errors);

  final all = [...despesas, ...entradas, ...transfers, ...billPayments];
  final mirrorsConsumed = mirrors.where((m) => m.used).length;
  for (final m in mirrors.where((m) => !m.used)) {
    errors.add(
      'Linha ${m.sheetRow} (entradas, transfer): transferência recebida '
      'sem saída correspondente nos gastos; ignorada.',
    );
  }

  // As datas da aba dizem qual é o "mês da aba". Só as linhas que TÊM data
  // entram na conta; as sem data recebem uma depois.
  final dated = [for (final r in all) if (!r.undated) r.data]..sort();
  if (dated.isEmpty) {
    // Nenhuma data na aba: não há mês para usar nas linhas sem data.
    for (final r in all.where((r) => r.undated)) {
      errors.add(
        'Linha ${r.sheetRow} ("${r.nome}"): sem data, e a aba não tem nenhuma '
        'outra data para usar; ignorada.',
      );
    }
    return ParsedSheetData(
      despesas: const [],
      entradas: const [],
      transfers: transfers,
      billPayments: const [],
      mirrorsConsumed: mirrorsConsumed,
      rowErrors: errors,
    );
  }

  final median = dated[dated.length ~/ 2];
  bool suspicious(DateTime d) => d.difference(median).abs().inDays > 40;
  // O intervalo "normal" da aba (sem as datas suspeitas): a última data é o
  // "fim do mês da aba" das linhas sem data (decisão do dono), e nenhuma data
  // ajustada sai dele — assim o lançamento cai no mesmo mês que os outros.
  final normal = dated.where((d) => !suspicious(d)).toList();
  final first = normal.isEmpty ? median : normal.first;
  final last = normal.isEmpty ? median : normal.last;

  ParsedRow resolve(ParsedRow r) {
    if (r.undated) return r.copyWith(data: last, suspiciousDate: false);
    if (!suspicious(r.data)) return r.copyWith(suspiciousDate: false);
    // Parcela copiada mês a mês com a data da compra original: é um gasto
    // DESTE mês — mesmo dia no mês da aba, dentro das datas da aba. No formato
    // antigo, só se o parcelamento ainda corre no mês da aba.
    final ended = r.lastInstallment != null &&
        !parcelaPattern.hasMatch(r.observacao?.trim() ?? '') &&
        r.lastInstallment!.isBefore(first.subtract(const Duration(days: 3)));
    if (r.isParcela && !ended) {
      final lastDay = DateTime(median.year, median.month + 1, 0).day;
      var moved = DateTime(median.year, median.month, r.data.day > lastDay ? lastDay : r.data.day);
      if (moved.isBefore(first)) moved = first;
      if (moved.isAfter(last)) moved = last;
      return r.copyWith(data: moved, originalDate: r.data, suspiciousDate: false);
    }
    return r.copyWith(suspiciousDate: true);
  }

  List<ParsedRow> resolveAll(List<ParsedRow> rows) => [for (final r in rows) resolve(r)];

  return ParsedSheetData(
    despesas: resolveAll(despesas),
    entradas: resolveAll(entradas),
    transfers: resolveAll(transfers),
    billPayments: resolveAll(billPayments),
    mirrorsConsumed: mirrorsConsumed,
    rowErrors: errors,
  );
}
