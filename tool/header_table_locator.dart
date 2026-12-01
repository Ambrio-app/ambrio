// Localiza as tabelas de uma aba só pelos cabeçalhos, sem IA e sem rede (feat 0062).
//
// Serve ao gerador do banco real: as abas da planilha do autor têm o mesmo layout, então dá para achar
// as tabelas por regra. Quando não acha, **para** e diz qual tabela falta, em vez de adivinhar.
import 'package:ambrio/features/import/data/llm_table_locator.dart';
import 'package:ambrio/features/import/data/xlsx_workbook.dart';
import 'package:ambrio/features/import/domain/parsed_row.dart' show normalizeBankName;
import 'package:ambrio/features/import/data/spreadsheet_tables.dart';

/// A tabela de uma aba não foi encontrada pelos cabeçalhos.
class HeaderLocatorException implements Exception {
  const HeaderLocatorException(this.message);

  final String message;

  @override
  String toString() => message;
}

class _Candidate {
  const _Candidate(this.row, this.col, this.columns, this.title);

  final int row;
  final int col;
  final int columns;

  /// O texto do título logo acima do cabeçalho (normalizado), se houver.
  final String title;
}

String _norm(XlsxValue v) => v is XlsxText ? normalizeBankName(v.value) : '';

/// Acha as três tabelas de [grid]. Despesas e entradas são obrigatórias; recorrentes é opcional.
TableLocations locateByHeaders(SheetGrid grid, {required String sheetName}) {
  final candidates = <_Candidate>[];
  final expenses = despesasGeraisHeader.map(normalizeBankName).toList();
  final incomes = entradaDeValorHeader.map(normalizeBankName).toList();

  for (var r = 1; r <= grid.maxRow; r++) {
    final row = grid.row(r);
    for (final col in row.keys) {
      if (_norm(row[col]!) != 'nome') continue;
      bool matches(List<String> header) {
        for (var i = 0; i < header.length; i++) {
          if (_norm(grid.cell(r, col + i)) != header[i]) return false;
        }
        return true;
      }

      final columns = matches(expenses)
          ? expenses.length
          : matches(incomes)
          ? incomes.length
          : 0;
      if (columns == 0) continue;
      var title = '';
      for (var up = 1; up <= 3 && title.isEmpty && r - up >= 1; up++) {
        title = _norm(grid.cell(r - up, col));
      }
      candidates.add(_Candidate(r, col, columns, title));
    }
  }

  TableLocation at(_Candidate c) => TableLocation(headerRow: c.row, startCol: c.col);

  final entradas = candidates.where((c) => c.columns == incomes.length).toList();
  final seis = candidates.where((c) => c.columns == expenses.length).toList()
    ..sort((a, b) => a.row != b.row ? a.row.compareTo(b.row) : a.col.compareTo(b.col));

  // Título reconhecível manda; sem título, a forma decide: das tabelas de 6 colunas, a mais à esquerda é
  // a despesa e a seguinte, na mesma linha de cabeçalho, é a de recorrentes (o layout da planilha).
  final tituladaRecorrente = seis.where((c) => c.title.contains('recorrente')).toList();
  final semFatura = seis.where((c) => !c.title.contains('fatura') && !c.title.contains('recorrente')).toList();
  if (semFatura.isEmpty) {
    throw HeaderLocatorException('Aba $sheetName: não achei a tabela de despesas (Nome, Valor, Tipo, Banco, Observação, Dia).');
  }
  if (entradas.isEmpty) {
    throw HeaderLocatorException('Aba $sheetName: não achei a tabela de entradas (Nome, Valor, Banco, Observação, Dia).');
  }
  final despesa = semFatura.first;
  _Candidate? recorrente = tituladaRecorrente.isEmpty ? null : tituladaRecorrente.first;
  recorrente ??= semFatura.where((c) => c.row == despesa.row && c.col > despesa.col).firstOrNull;
  final entrada = (entradas.where((c) => c.title.contains('entrada')).firstOrNull) ?? entradas.first;
  return TableLocations(
    despesasGerais: at(despesa),
    entradaDeValor: at(entrada),
    gastosRecorrentes: recorrente == null ? null : at(recorrente),
    servedBy: 'cabeçalhos (local)',
  );
}
