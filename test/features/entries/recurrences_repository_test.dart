import 'package:ambrio/core/database/app_database.dart';
import 'package:ambrio/features/accounts/data/accounts_repository.dart';
import 'package:ambrio/features/accounts/domain/account_kind.dart';
import 'package:ambrio/features/entries/data/entries_repository.dart';
import 'package:ambrio/features/entries/data/recurrences_repository.dart';
import 'package:ambrio/features/entries/domain/entry_type.dart';
import 'package:drift/drift.dart' show DatabaseConnection, OrderingTerm, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Recorrentes (feat 0032), no banco de verdade (em memória).
void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  late AppDatabase db;
  late EntriesRepository repo;
  late AccountsRepository accounts;
  late int bank;
  late int card;
  var today = DateTime(2026, 11, 17);

  setUp(() async {
    today = DateTime(2026, 11, 17);
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    repo = EntriesRepository(db, now: () => today);
    accounts = AccountsRepository(db, repo);
    bank = await accounts.create(name: 'Bradesco', kind: AccountKind.checking);
    card = await accounts.create(
      name: 'Nubank',
      kind: AccountKind.creditCard,
      closingDay: 26,
      dueDay: 5,
      linkedAccountId: bank,
    );
  });
  tearDown(() => db.close().timeout(const Duration(seconds: 5), onTimeout: () {}));

  RecurrenceDraft rent({
    int? account,
    EntryType type = EntryType.expense,
    int day = 5,
    DateTime? start,
    DateTime? end,
    String? note,
  }) => RecurrenceDraft(
    accountId: account ?? bank,
    type: type,
    description: 'Aluguel',
    amountCents: 150000,
    dayOfMonth: day,
    startDate: start ?? DateTime(2026, 11, 1),
    endDate: end,
    note: note,
  );

  Future<List<Entry>> entriesOf() =>
      (db.select(db.entries)..orderBy([(e) => OrderingTerm(expression: e.date)])).get();

  test('lança o que já venceu, como lançamento comum ligado ao modelo', () async {
    final id = await repo.recurrences.save(rent(note: 'contrato'));

    final created = await repo.recurrences.generateDue();

    expect(created.map((c) => c.description), ['Aluguel']);
    final entries = await entriesOf();
    expect(entries, hasLength(1));
    final e = entries.single;
    expect(e.recurrenceId, id);
    expect(e.type, EntryType.expense);
    expect(e.amountCents, 150000);
    expect(e.date, DateTime(2026, 11, 5));
    expect(e.competence, 202611);
    expect(e.note, 'contrato');
    expect(e.installmentGroupId, isNull);
  });

  test('rodar de novo não duplica', () async {
    await repo.recurrences.save(rent());
    await repo.recurrences.generateDue();
    final again = await repo.recurrences.generateDue();

    expect(again, isEmpty);
    expect(await entriesOf(), hasLength(1));
  });

  test('recupera o atraso de vários meses de uma vez e depois segue mês a mês', () async {
    await repo.recurrences.save(rent(start: DateTime(2026, 8, 1)));

    await repo.recurrences.generateDue();
    expect((await entriesOf()).map((e) => e.date), [
      DateTime(2026, 8, 5),
      DateTime(2026, 9, 5),
      DateTime(2026, 10, 5),
      DateTime(2026, 11, 5),
    ]);

    today = DateTime(2026, 12, 5);
    final created = await repo.recurrences.generateDue();
    expect(created.map((c) => c.date), [DateTime(2026, 12, 5)]);
  });

  test('início no futuro não lança nada', () async {
    await repo.recurrences.save(rent(start: DateTime(2026, 12, 1)));
    expect(await repo.recurrences.generateDue(), isEmpty);
    expect(await entriesOf(), isEmpty);
  });

  test('entrada na conta vira entrada, e soma no saldo', () async {
    await repo.recurrences.save(
      RecurrenceDraft(
        accountId: bank,
        type: EntryType.income,
        description: 'Salário',
        amountCents: 500000,
        dayOfMonth: 5,
        startDate: DateTime(2026, 11, 1),
      ),
    );
    await repo.recurrences.generateDue();

    final e = (await entriesOf()).single;
    expect(e.type, EntryType.income);
    expect(await repo.balanceOf(bank, today: today), 500000);
  });

  test('despesa no cartão usa a competência da fatura (dia 28 com fechamento dia 26 vai para o mês seguinte)', () async {
    today = DateTime(2026, 11, 29);
    await repo.recurrences.save(rent(account: card, day: 28, start: DateTime(2026, 11, 1)));
    await repo.recurrences.generateDue();

    final e = (await entriesOf()).single;
    expect(e.accountId, card);
    expect(e.date, DateTime(2026, 11, 28));
    expect(e.competence, 202612);
  });

  test('entrada em cartão é recusada', () async {
    expect(
      () => repo.recurrences.save(rent(account: card, type: EntryType.income)),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('valida valor, dia, descrição e fim', () async {
    expect(
      () => repo.recurrences.save(
        RecurrenceDraft(
          accountId: bank,
          type: EntryType.expense,
          description: 'X',
          amountCents: 0,
          dayOfMonth: 5,
          startDate: today,
        ),
      ),
      throwsA(isA<ArgumentError>()),
    );
    expect(() => repo.recurrences.save(rent(day: 32)), throwsA(isA<ArgumentError>()));
    expect(
      () => repo.recurrences.save(rent(start: DateTime(2026, 11, 10), end: DateTime(2026, 11, 1))),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('a data de fim para de lançar', () async {
    await repo.recurrences.save(rent(start: DateTime(2026, 8, 1), end: DateTime(2026, 9, 30)));
    await repo.recurrences.generateDue();

    expect((await entriesOf()).map((e) => e.date), [DateTime(2026, 8, 5), DateTime(2026, 9, 5)]);
  });

  test('o que a pessoa exclui não volta', () async {
    await repo.recurrences.save(rent());
    await repo.recurrences.generateDue();
    final e = (await entriesOf()).single;
    await repo.delete(e.id);

    await repo.recurrences.generateDue();
    expect(await entriesOf(), isEmpty);
  });

  test('editar o lançamento gerado não mexe no modelo, e o Desfazer devolve o vínculo', () async {
    final id = await repo.recurrences.save(rent());
    await repo.recurrences.generateDue();
    final e = (await entriesOf()).single;

    await repo.save(
      EntryDraft(
        id: e.id,
        accountId: bank,
        type: EntryType.expense,
        description: 'Aluguel (reajuste)',
        amountCents: 160000,
        date: e.date,
      ),
    );
    final edited = (await repo.find(e.id))!;
    expect(edited.amountCents, 160000);
    expect(edited.recurrenceId, id, reason: 'editar não perde a origem');
    expect((await repo.recurrences.find(id))!.amountCents, 150000);

    await repo.delete(e.id);
    await repo.restore(edited);
    expect((await repo.find(e.id))!.recurrenceId, id);
  });

  test('pausar não lança; ao voltar, o que venceu na pausa não é lançado de uma vez', () async {
    final id = await repo.recurrences.save(rent(start: DateTime(2026, 8, 1)));
    await repo.recurrences.generateDue();
    await repo.recurrences.setActive(id, false);

    today = DateTime(2027, 2, 17);
    expect(await repo.recurrences.generateDue(), isEmpty);

    await repo.recurrences.setActive(id, true);
    expect(await repo.recurrences.generateDue(), isEmpty, reason: 'dez a fev ficam sem lançar');

    today = DateTime(2027, 3, 5);
    final created = await repo.recurrences.generateDue();
    expect(created.map((c) => c.date), [DateTime(2027, 3, 5)]);
  });

  test('excluir o modelo mantém os lançamentos já criados', () async {
    final id = await repo.recurrences.save(rent());
    await repo.recurrences.generateDue();
    await repo.recurrences.delete(id);

    expect(await entriesOf(), hasLength(1));
    expect(await repo.recurrences.find(id), isNull);
  });

  test('conta com recorrente não pode ser excluída (e o cartão dono também não)', () async {
    await repo.recurrences.save(rent(account: card));

    expect(await repo.recurrences.countForAccount(card), 1);
    expect(() => accounts.delete(card), throwsA(isA<AccountHasRecurrencesException>()));
  });

  test('previsão do mês: o que ainda vai cair, separado em despesas e entradas', () async {
    await repo.recurrences.save(rent(day: 28));
    await repo.recurrences.save(
      RecurrenceDraft(
        accountId: bank,
        type: EntryType.income,
        description: 'Salário',
        amountCents: 500000,
        dayOfMonth: 30,
        startDate: DateTime(2026, 11, 1),
      ),
    );
    await repo.recurrences.save(rent(day: 5));

    final upcoming = await repo.recurrences.watchUpcomingThisMonth().first;
    expect(upcoming.expenses, 150000, reason: 'só o do dia 28; o do dia 5 já passou');
    expect(upcoming.incomes, 500000);
  });
}
