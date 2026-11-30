/// Importar várias abas de uma vez (feat 0029): juntar o que foi lido de cada uma.
///
/// Só a conta; ler a aba (IA) e gravar ficam em `import_operations.dart`.
library;

import 'parsed_row.dart';

/// Uma aba lida e interpretada.
typedef LoadedSheet = ({String name, ParsedSheetData parsed});

/// Uma aba que não pôde ser lida (limite do provedor, rede...), com o motivo em português.
class FailedSheet {
  const FailedSheet(this.name, this.message);

  final String name;
  final String message;
}

/// Junta as abas num [ParsedSheetData] só, na ordem de [order] (a do arquivo); as que não estão em
/// [order] vão no fim, na ordem em que vieram.
///
/// * As linhas de todas as abas ficam nas mesmas listas (despesas com despesas, etc.).
/// * As linhas com erro ganham o prefixo "Aba X: ", porque o número da linha se repete entre abas.
/// * O que é do mapeamento (`mappingPairs`) já é a união, sem repetir.
ParsedSheetData mergeParsedSheets(List<LoadedSheet> sheets, {List<String> order = const []}) {
  final sorted = [...sheets];
  int rank(LoadedSheet s) {
    final i = order.indexOf(s.name);
    return i < 0 ? order.length : i;
  }

  sorted.sort((a, b) => rank(a).compareTo(rank(b)));
  final many = sorted.length > 1;
  return ParsedSheetData(
    despesas: [for (final s in sorted) ...s.parsed.despesas],
    entradas: [for (final s in sorted) ...s.parsed.entradas],
    transfers: [for (final s in sorted) ...s.parsed.transfers],
    billPayments: [for (final s in sorted) ...s.parsed.billPayments],
    recorrentes: [for (final s in sorted) ...s.parsed.recorrentes],
    recurringIgnored: sorted.fold(0, (a, s) => a + s.parsed.recurringIgnored),
    mirrorsConsumed: sorted.fold(0, (a, s) => a + s.parsed.mirrorsConsumed),
    rowErrors: [
      for (final s in sorted)
        for (final e in s.parsed.rowErrors) many ? 'Aba ${s.name}: $e' : e,
    ],
  );
}
