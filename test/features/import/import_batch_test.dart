import 'package:ambrio/features/entries/data/entries_repository.dart';
import 'package:ambrio/features/import/domain/build_import_plan.dart';
import 'package:ambrio/features/import/domain/import_batch.dart';
import 'package:ambrio/features/import/domain/parsed_row.dart';
import 'package:ambrio/features/import/presentation/import_operations.dart';
import 'package:ambrio/features/import/presentation/import_session.dart';
import 'package:flutter_test/flutter_test.dart';

/// Importar várias abas de uma vez (feat 0029): juntar o que foi lido de cada uma.

ParsedRow _row(String nome, String banco, {int sheetRow = 1, ParsedKind kind = ParsedKind.expense, String? destino}) =>
    ParsedRow(
      sheetRow: sheetRow,
      nome: nome,
      valorCents: 1000,
      data: DateTime(2026, 11, 5),
      banco: banco,
      tipo: SourceTipo.debito,
      observacao: null,
      suspiciousDate: false,
      kind: kind,
      destino: destino,
    );

ParsedSheetData _data({
  List<ParsedRow> despesas = const [],
  List<ParsedRow> entradas = const [],
  List<String> errors = const [],
  int mirrors = 0,
}) => ParsedSheetData(despesas: despesas, entradas: entradas, rowErrors: errors, mirrorsConsumed: mirrors);

void main() {
  group('mergeParsedSheets', () {
    test('junta as linhas por tipo, soma os espelhos e mantém a ordem do arquivo', () {
      final merged = mergeParsedSheets(
        [
          (name: 'Out', parsed: _data(despesas: [_row('Café', 'Azul')], mirrors: 1)),
          (name: 'Set', parsed: _data(despesas: [_row('Pão', 'Azul')], entradas: [_row('Salário', 'Verde')], mirrors: 2)),
        ],
        order: ['Set', 'Out'],
      );

      expect(merged.despesas.map((r) => r.nome), ['Pão', 'Café'], reason: 'Set vem antes de Out no arquivo');
      expect(merged.entradas.map((r) => r.nome), ['Salário']);
      expect(merged.mirrorsConsumed, 3);
    });

    test('o mapeamento é a união dos bancos, sem repetir', () {
      final merged = mergeParsedSheets([
        (name: 'A', parsed: _data(despesas: [_row('x', 'Azul'), _row('y', 'Verde')])),
        (name: 'B', parsed: _data(despesas: [_row('z', 'Azul')], entradas: [_row('w', 'Roxo')])),
      ]);

      expect([for (final (nome, _) in merged.mappingPairs) nome], ['Azul', 'Verde', 'Roxo']);
    });

    test('com várias abas, os erros dizem de qual aba são; com uma só, ficam como estavam', () {
      final many = mergeParsedSheets([
        (name: 'A', parsed: _data(errors: ['Linha 3: sem valor'])),
        (name: 'B', parsed: _data(errors: ['Linha 3: sem data'])),
      ]);
      expect(many.rowErrors, ['Aba A: Linha 3: sem valor', 'Aba B: Linha 3: sem data']);

      final one = mergeParsedSheets([(name: 'A', parsed: _data(errors: ['Linha 3: sem valor']))]);
      expect(one.rowErrors, ['Linha 3: sem valor']);
    });
  });

  group('plano com várias abas', () {
    Future<bool> never(EntryDraft _) async => false;

    test('cada linha leva o nome da aba e a nota diz quantas vieram de cada uma', () async {
      final a = await buildImportPlan(
        parsed: _data(despesas: [_row('Café', 'Azul'), _row('Pão', 'Azul')]),
        mapped: {'azul|debito': 1},
        isDuplicate: never,
        sheetName: 'Out',
      );
      final b = await buildImportPlan(
        parsed: _data(despesas: [_row('Livro', 'Azul')]),
        mapped: {'azul|debito': 1},
        isDuplicate: never,
        sheetName: 'Nov',
      );
      final rows = [...a.rows, ...b.rows];

      expect(rows.map((r) => r.sheetName), ['Out', 'Out', 'Nov']);
      expect(importNotes(_data(), rows), contains('2 abas: Out (2), Nov (1).'));
    });

    test('o erro de mapeamento diz a aba; sem nome de aba segue como antes', () async {
      final withSheet = await buildImportPlan(
        parsed: _data(despesas: [_row('Café', 'Azul', sheetRow: 7)]),
        mapped: const {},
        isDuplicate: never,
        sheetName: 'Out',
      );
      expect(withSheet.errors.single, startsWith('Aba Out: Linha 7'));

      final alone = await buildImportPlan(
        parsed: _data(despesas: [_row('Café', 'Azul', sheetRow: 7)]),
        mapped: const {},
        isDuplicate: never,
      );
      expect(alone.errors.single, startsWith('Linha 7'));
    });
  });

  group('ImportSession', () {
    test('guarda o que foi lido, as falhas, e troca a aba lida de novo', () {
      final session = ImportSession(['Set', 'Out', 'Nov']);
      session.absorb(
        SheetsLoad(
          loaded: [(name: 'Set', parsed: _data(despesas: [_row('a', 'Azul')]))],
          failed: const [FailedSheet('Out', 'sobrecarregado')],
        ),
        ['Set', 'Out'],
      );
      expect(session.names, ['Set']);
      expect(session.failedNames, ['Out']);

      // "Tentar de novo só essa": Out passa a lida, sai das falhas e entra na ordem do arquivo.
      session.absorb(
        SheetsLoad(loaded: [(name: 'Out', parsed: _data(despesas: [_row('b', 'Verde')]))], failed: const []),
        ['Out'],
      );
      expect(session.names, ['Set', 'Out']);
      expect(session.failed, isEmpty);
      expect(session.parsed.despesas.map((r) => r.nome), ['a', 'b']);
      expect([for (final (nome, _) in session.pairs) nome], ['Azul', 'Verde']);

      session.clear();
      expect(session.sheets, isEmpty);
    });
  });
}
