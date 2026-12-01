import 'package:ambrio/core/database/app_database.dart';
import 'package:ambrio/features/accounts/data/accounts_repository.dart';
import 'package:ambrio/features/accounts/domain/account_kind.dart';
import 'package:ambrio/features/entries/data/entries_repository.dart';
import 'package:ambrio/features/entries/data/recurrences_repository.dart';
import 'package:ambrio/features/entries/domain/entry_type.dart';
import 'package:ambrio/features/import/data/spreadsheet_tables.dart';
import 'package:ambrio/features/import/data/xlsx_workbook.dart';
import 'package:ambrio/features/entries/domain/recurrence.dart';
import 'package:ambrio/features/import/domain/build_import_plan.dart';
import 'package:ambrio/features/import/domain/import_plan.dart';
import 'package:ambrio/features/import/domain/import_batch.dart';
import 'package:ambrio/features/import/domain/parsed_row.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Importar "Gastos Recorrentes" da planilha (feat 0032): a leitura, a data de cada um dentro da aba,
/// os modelos da aba mais recente e o que o app faz depois.

RawTableRow _despesa(int row, String nome, double valor, String banco, DateTime dia) => RawTableRow(row, [
  XlsxText(nome),
  XlsxNumber(valor),
  const XlsxText('Debito'),
  XlsxText(banco),
  const XlsxBlank(),
  XlsxDate(dia),
]);

/// Uma linha de Gastos Recorrentes: o Dia é um número (como na planilha real).
RawTableRow _recorrente(
  int row,
  String nome,
  double valor,
  String banco,
  XlsxValue dia, {
  String tipo = 'Debito',
}) => RawTableRow(row, [
  XlsxText(nome),
  XlsxNumber(valor),
  XlsxText(tipo),
  XlsxText(banco),
  const XlsxBlank(),
  dia,
]);

/// Uma aba que começa no dia 27 e vai até o dia 26 do mês seguinte (o mês começa no dia do salário).
SpreadsheetTables _tabelas(List<RawTableRow> recorrentes) => SpreadsheetTables(
  despesasGerais: [
    _despesa(20, 'Padaria', 10, 'Azul', DateTime(2026, 11, 27)),
    _despesa(21, 'Mercado', 20, 'Azul', DateTime(2026, 12, 10)),
    _despesa(22, 'Farmácia', 30, 'Azul', DateTime(2026, 12, 26)),
  ],
  entradaDeValor: const [],
  gastosRecorrentes: recorrentes,
);

void main() {
  group('leitura', () {
    test('o dia numérico vira data dentro da aba, mesmo quando ela cruza o mês do calendário', () {
      final parsed = parseSheet(
        _tabelas([
          _recorrente(20, 'Aluguel', 1500, 'Azul', const XlsxNumber(5)), // dia 5: já é de dezembro
          _recorrente(21, 'Seguro', 80, 'Azul', const XlsxNumber(28)), // dia 28: ainda é de novembro
        ]),
      );

      expect(parsed.recorrentes.map((r) => r.nome), ['Aluguel', 'Seguro']);
      expect(parsed.recorrentes[0].data, DateTime(2026, 12, 5));
      expect(parsed.recorrentes[1].data, DateTime(2026, 11, 28));
      expect(parsed.recorrentes.every((r) => r.recurringDay != null && !r.suspiciousDate), isTrue);
      expect(parsed.windowEnd, DateTime(2026, 12, 26));
    });

    test('mês curto vale o último dia', () {
      final parsed = parseSheet(
        SpreadsheetTables(
          despesasGerais: [
            _despesa(20, 'Padaria', 10, 'Azul', DateTime(2027, 2, 1)),
            _despesa(21, 'Mercado', 20, 'Azul', DateTime(2027, 2, 28)),
          ],
          entradaDeValor: const [],
          gastosRecorrentes: [_recorrente(20, 'Condomínio', 400, 'Azul', const XlsxNumber(31))],
        ),
      );

      expect(parsed.recorrentes.single.data, DateTime(2027, 2, 28));
    });

    test('o Dia também pode vir como data ou como texto', () {
      final parsed = parseSheet(
        _tabelas([
          _recorrente(20, 'Internet', 99.9, 'Azul', XlsxDate(DateTime(2026, 1, 15))),
          _recorrente(21, 'Telefone', 50, 'Azul', const XlsxText('12')),
        ]),
      );

      expect(parsed.recorrentes.map((r) => r.recurringDay), [15, 12]);
    });

    test('valor zero ou vazio é ignorado e contado, sem virar erro', () {
      final parsed = parseSheet(
        _tabelas([
          _recorrente(20, 'Academia', 0, 'Azul', const XlsxNumber(10)),
          RawTableRow(21, [
            const XlsxText('Clube'),
            const XlsxBlank(),
            const XlsxText('Debito'),
            const XlsxText('Azul'),
            const XlsxBlank(),
            const XlsxNumber(3),
          ]),
          _recorrente(22, 'Internet', 99.9, 'Azul', const XlsxNumber(15)),
        ]),
      );

      expect(parsed.recorrentes.map((r) => r.nome), ['Internet']);
      expect(parsed.recurringIgnored, 2);
      expect(parsed.rowErrors, isEmpty);
    });

    test('dia fora de 1 a 31 ou sem banco vira erro, nunca um chute', () {
      final parsed = parseSheet(
        _tabelas([
          _recorrente(20, 'Estranho', 10, 'Azul', const XlsxNumber(45)),
          _recorrente(21, 'Sem dia', 10, 'Azul', const XlsxBlank()),
        ]),
      );

      expect(parsed.recorrentes, isEmpty);
      expect(parsed.rowErrors, hasLength(2));
      expect(parsed.rowErrors.first, contains('recorrentes'));
    });

    test('o banco que só aparece nos recorrentes também precisa de conta', () {
      final parsed = parseSheet(
        _tabelas([_recorrente(20, 'Streaming', 40, 'Roxo', const XlsxNumber(5), tipo: 'Crédito')]),
      );

      expect([for (final (nome, _) in parsed.mappingPairs) nome], containsAll(['Azul', 'Roxo']));
    });

    test('a tabela é opcional: aba sem ela segue como antes', () {
      final parsed = parseSheet(_tabelas(const []));

      expect(parsed.recorrentes, isEmpty);
      expect(parsed.recurringIgnored, 0);
    });

    test('a junção de várias abas leva os recorrentes e soma os ignorados', () {
      final a = parseSheet(_tabelas([_recorrente(20, 'Internet', 99.9, 'Azul', const XlsxNumber(15))]));
      final b = parseSheet(_tabelas([_recorrente(20, 'Zerado', 0, 'Azul', const XlsxNumber(15))]));
      final merged = mergeParsedSheets([(name: 'A', parsed: a), (name: 'B', parsed: b)]);

      expect(merged.recorrentes, hasLength(1));
      expect(merged.recurringIgnored, 1);
    });
  });

  group('plano e modelos', () {
    Future<bool> never(EntryDraft _) async => false;
    final mapped = {'azul|debito': 1, 'roxo|credito': 2};

    test('as linhas recorrentes viram despesas do mês, marcadas como recorrentes', () async {
      final parsed = parseSheet(_tabelas([_recorrente(20, 'Aluguel', 1500, 'Azul', const XlsxNumber(5))]));
      final plan = await buildImportPlan(parsed: parsed, mapped: mapped, isDuplicate: never);

      final recurring = plan.rows.where((r) => r.recurringDay != null).single;
      expect(recurring.type, EntryType.expense);
      expect(recurring.description, 'Aluguel');
      expect(recurring.row.data, DateTime(2026, 12, 5));
      expect(importNotes(parsed, plan.rows), contains(startsWith('1 gasto recorrente entra')));
    });

    test('os modelos vêm da aba dada, com a conta mapeada; o que já existe vem desmarcado', () async {
      final parsed = parseSheet(
        _tabelas([
          _recorrente(20, 'Aluguel', 1500, 'Azul', const XlsxNumber(5)),
          _recorrente(21, 'Streaming', 40, 'Roxo', const XlsxNumber(8), tipo: 'Crédito'),
        ]),
      );
      final templates = await buildRecurrenceTemplates(
        parsed: parsed,
        mapped: mapped,
        exists: ({required int accountId, required String description, required int dayOfMonth}) async =>
            description == 'Streaming',
      );

      expect(templates.map((t) => t.description), ['Aluguel', 'Streaming']);
      expect(templates[0].include, isTrue);
      expect(templates[0].accountId, 1);
      expect(templates[0].importedDate, DateTime(2026, 12, 5));
      expect(templates[0].generatedThroughFor(DateTime(2026, 12, 20)), DateTime(2026, 12, 5));
      expect(templates[1].include, isFalse, reason: 'já cadastrado');
      expect(templates[1].alreadyExists, isTrue);
    });

    test('banco pulado ou sem mapeamento não gera modelo', () async {
      final parsed = parseSheet(_tabelas([_recorrente(20, 'Aluguel', 1500, 'Azul', const XlsxNumber(5))]));

      final skipped = await buildRecurrenceTemplates(
        parsed: parsed,
        mapped: mapped,
        skipped: {'azul|debito'},
        exists: ({required int accountId, required String description, required int dayOfMonth}) async => false,
      );
      final unmapped = await buildRecurrenceTemplates(
        parsed: parsed,
        mapped: const {},
        exists: ({required int accountId, required String description, required int dayOfMonth}) async => false,
      );

      expect(skipped, isEmpty);
      expect(unmapped, isEmpty);
    });
  });

  group('repositório', () {
    late AppDatabase db;
    late EntriesRepository repo;
    late int bank;
    var today = DateTime(2026, 12, 20);

    setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

    setUp(() async {
      today = DateTime(2026, 12, 20);
      db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
      repo = EntriesRepository(db, now: () => today);
      bank = await AccountsRepository(db, repo).create(name: 'Azul', kind: AccountKind.checking);
    });
    tearDown(() => db.close().timeout(const Duration(seconds: 5), onTimeout: () {}));

    RecurrenceDraft draft() => RecurrenceDraft(
      accountId: bank,
      type: EntryType.expense,
      description: 'Aluguel',
      amountCents: 150000,
      dayOfMonth: 5,
      startDate: DateTime(2026, 12, 5),
    );

    test('criado já como lançado no mês da aba: não lança de novo esse mês, e lança o seguinte', () async {
      await repo.recurrences.save(draft(), generatedThrough: DateTime(2026, 12, 5));

      expect(await repo.recurrences.generateDue(), isEmpty, reason: 'dezembro já veio da planilha');

      today = DateTime(2027, 1, 5);
      final created = await repo.recurrences.generateDue();
      expect(created.map((c) => c.date), [DateTime(2027, 1, 5)]);
    });

    test('exists compara descrição sem diferenciar maiúsculas, conta e dia', () async {
      await repo.recurrences.save(draft());

      expect(await repo.recurrences.exists(accountId: bank, description: ' aluguel ', dayOfMonth: 5), isTrue);
      expect(await repo.recurrences.exists(accountId: bank, description: 'Aluguel', dayOfMonth: 6), isFalse);
      expect(await repo.recurrences.exists(accountId: bank + 1, description: 'Aluguel', dayOfMonth: 5), isFalse);
    });
  });

  // Júri da 1.3.0: uma planilha antiga (janeiro e fevereiro) importada em dezembro criava os recorrentes
  // marcados em fevereiro, e o app recuperava março a dezembro de uma vez (dívida falsa no cartão).
  group('planilha antiga não recupera os meses até hoje', () {
    test('o modelo conta como lançado até a última data dele que já passou', () {
      final parsed = parseSheet(
        SpreadsheetTables(
          despesasGerais: [
            _despesa(20, 'Padaria', 10, 'Azul', DateTime(2026, 2, 2)),
            _despesa(21, 'Mercado', 20, 'Azul', DateTime(2026, 2, 26)),
          ],
          entradaDeValor: const [],
          gastosRecorrentes: [_recorrente(20, 'Streaming', 40, 'Azul', const XlsxNumber(5))],
        ),
      );
      final template = RecurrenceTemplate(row: parsed.recorrentes.single, accountId: 1, include: true);

      expect(template.generatedThroughFor(DateTime(2026, 12, 1)), DateTime(2026, 11, 5), reason: 'dia 5 de dezembro ainda não chegou');
      expect(template.generatedThroughFor(DateTime(2026, 12, 5)), DateTime(2026, 12, 5));
      expect(template.generatedThroughFor(DateTime(2026, 2, 20)), DateTime(2026, 2, 5), reason: 'aba do mês corrente fica como estava');
    });

    test('latestRecurrenceDateUpTo: mês corrente, mês anterior e mês curto', () {
      expect(latestRecurrenceDateUpTo(5, DateTime(2026, 12, 1)), DateTime(2026, 11, 5));
      expect(latestRecurrenceDateUpTo(5, DateTime(2026, 12, 5)), DateTime(2026, 12, 5));
      expect(latestRecurrenceDateUpTo(31, DateTime(2027, 3, 1)), DateTime(2027, 2, 28));
      expect(latestRecurrenceDateUpTo(10, DateTime(2027, 1, 3)), DateTime(2026, 12, 10), reason: 'vira o ano');
    });

    group('no banco', () {
      late AppDatabase db;
      late EntriesRepository repo;
      late int card;
      var today = DateTime(2026, 12, 1);

      setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

      setUp(() async {
        today = DateTime(2026, 12, 1);
        db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
        repo = EntriesRepository(db, now: () => today);
        final bank = await AccountsRepository(db, repo).create(name: 'Azul', kind: AccountKind.checking);
        card = await AccountsRepository(db, repo).create(
          name: 'Roxo',
          kind: AccountKind.creditCard,
          linkedAccountId: bank,
          closingDay: 20,
        );
      });
      tearDown(() => db.close().timeout(const Duration(seconds: 5), onTimeout: () {}));

      Future<void> saveImportedStreaming() async {
        final parsed = parseSheet(
          SpreadsheetTables(
            despesasGerais: [
              _despesa(20, 'Padaria', 10, 'Azul', DateTime(2026, 2, 2)),
              _despesa(21, 'Mercado', 20, 'Azul', DateTime(2026, 2, 26)),
            ],
            entradaDeValor: const [],
            gastosRecorrentes: [_recorrente(20, 'Streaming', 40, 'Roxo', const XlsxNumber(5), tipo: 'Crédito')],
          ),
        );
        final t = RecurrenceTemplate(row: parsed.recorrentes.single, accountId: card, include: true);
        await repo.recurrences.save(
          RecurrenceDraft(
            accountId: card,
            type: EntryType.expense,
            description: t.description,
            amountCents: t.row.valorCents,
            dayOfMonth: t.dayOfMonth,
            startDate: t.importedDate,
          ),
          generatedThrough: t.generatedThroughFor(today),
        );
      }

      test('reabrir o app em dezembro não cria nenhum lançamento e o saldo do cartão não muda', () async {
        await saveImportedStreaming();
        final before = await repo.balanceOf(card, today: today);

        final created = await repo.recurrences.generateDue();

        expect(created, isEmpty, reason: 'nada de março a dezembro');
        expect(await db.select(db.entries).get(), isEmpty);
        expect(await repo.balanceOf(card, today: today), before);
      });

      test('no vencimento seguinte lança uma vez só', () async {
        await saveImportedStreaming();
        today = DateTime(2026, 12, 5);

        final created = await repo.recurrences.generateDue();
        expect(created.map((c) => c.date), [DateTime(2026, 12, 5)]);
        expect(await repo.recurrences.generateDue(), isEmpty);
      });
    });
  });
}
