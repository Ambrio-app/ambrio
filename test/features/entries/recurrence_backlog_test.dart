import 'package:ambrio/app.dart';
import 'package:ambrio/core/database/app_database.dart';
import 'package:ambrio/core/database/database_provider.dart';
import 'package:ambrio/core/utils/clock.dart';
import 'package:ambrio/core/widgets/money_text.dart';
import 'package:ambrio/core/widgets/tour_target.dart';
import 'package:ambrio/features/accounts/data/accounts_repository.dart';
import 'package:ambrio/features/accounts/domain/account_kind.dart';
import 'package:ambrio/features/entries/data/entries_repository.dart';
import 'package:ambrio/features/entries/data/recurrences_repository.dart';
import 'package:ambrio/features/entries/domain/entry_type.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../support/real_fonts.dart';

/// Júri da 1.3.1 (feat 0061): um recorrente com 3 meses ou mais em atraso pergunta antes de lançar.
void main() {
  final now = DateTime(2026, 11, 17, 12);

  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    await initializeDateFormatting('pt_BR');
    await loadRealFonts();
  });

  late AppDatabase db;
  late EntriesRepository repo;
  late int bank;

  Future<int> addRecurrence(String name, DateTime start) =>
      repo.recurrences.save(
        RecurrenceDraft(accountId: bank, type: EntryType.expense, description: name, amountCents: 150000, dayOfMonth: 20, startDate: start),
      );

  setUp(() async {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    repo = EntriesRepository(db, now: () => now);
    bank = await AccountsRepository(db, repo).create(name: 'Bradesco', kind: AccountKind.checking);
  });
  tearDown(() => db.close().timeout(const Duration(seconds: 5), onTimeout: () {}));

  Future<int> entryCount() async => (await db.select(db.entries).get()).length;

  group('repositório', () {
    test('backlog lista só quem lançaria 3 meses ou mais', () async {
      await addRecurrence('Aluguel', DateTime(2026, 6, 20)); // jun a out: 5 meses
      await addRecurrence('Internet', DateTime(2026, 9, 20)); // set e out: 2 meses
      final backlog = await repo.recurrences.backlog();

      expect(backlog.map((b) => b.description), ['Aluguel']);
      expect(backlog.single.months, 5);
    });

    test('sem escolha, lança todos (o comportamento de sempre)', () async {
      await addRecurrence('Aluguel', DateTime(2026, 6, 20));
      await repo.recurrences.generateDue();
      expect(await entryCount(), 5);
    });

    test('"só o último" lança um e segue dali; rodar de novo não repete', () async {
      final id = await addRecurrence('Aluguel', DateTime(2026, 6, 20));
      await repo.recurrences.generateDue(choices: {id: BacklogChoice.last});

      final entries = await db.select(db.entries).get();
      expect(entries, hasLength(1));
      expect(entries.single.date, DateTime(2026, 10, 20));
      await repo.recurrences.generateDue();
      expect(await entryCount(), 1);
    });

    test('"pular" não lança nenhum atrasado e os vencimentos seguintes entram', () async {
      final id = await addRecurrence('Aluguel', DateTime(2026, 6, 20));
      await repo.recurrences.generateDue(choices: {id: BacklogChoice.skip});
      expect(await entryCount(), 0);
      expect(await repo.recurrences.backlog(), isEmpty);

      final december = EntriesRepository(db, now: () => DateTime(2026, 12, 21));
      await december.recurrences.generateDue();
      expect(await entryCount(), 2, reason: 'os vencimentos de novembro e de dezembro, depois do que foi pulado');
    });
  });

  group('na abertura do app', () {
    Future<void> openApp(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            tourEnabledProvider.overrideWithValue(false),
            clockProvider.overrideWithValue(() => now),
            balancesHiddenAtStartProvider.overrideWithValue(false),
          ],
          child: const AmbrioApp(),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('pergunta antes de lançar e "Pular os atrasados" não grava nada', (tester) async {
      await addRecurrence('Aluguel', DateTime(2026, 6, 20));
      await openApp(tester);

      expect(find.text('Lançar 5 meses de Aluguel?'), findsOneWidget);
      expect(await entryCount(), 0, reason: 'nada é gravado antes da resposta');

      await tester.tap(find.text('Pular os atrasados'));
      await tester.pumpAndSettle();
      expect(await entryCount(), 0);
    });

    testWidgets('"Lançar todos" grava os meses e avisa', (tester) async {
      await addRecurrence('Aluguel', DateTime(2026, 6, 20));
      await openApp(tester);

      await tester.tap(find.text('Lançar todos'));
      await tester.pumpAndSettle();
      expect(await entryCount(), 5);
      expect(find.textContaining('5 lançamentos de recorrentes'), findsOneWidget);
    });

    testWidgets('1 ou 2 meses de atraso lançam sem perguntar', (tester) async {
      await addRecurrence('Internet', DateTime(2026, 9, 20));
      await openApp(tester);

      expect(find.textContaining('Lançar'), findsNothing);
      expect(await entryCount(), 2);
    });
  });
}
