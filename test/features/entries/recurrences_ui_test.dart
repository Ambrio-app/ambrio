import 'package:ambrio/app.dart';
import 'package:ambrio/core/database/app_database.dart';
import 'package:ambrio/core/database/database_provider.dart';
import 'package:ambrio/core/utils/clock.dart';
import 'package:ambrio/core/utils/formatters.dart';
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

import '../../support/menu.dart';
import '../../support/real_fonts.dart';

/// Recorrentes nas telas (feat 0032): cadastro, lista, lançamento gerado, Situação e o
/// aviso de quando o app lança sozinho.
void main() {
  final now = DateTime(2026, 11, 17, 12);

  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    await initializeDateFormatting('pt_BR');
    await loadRealFonts();
  });

  late AppDatabase db;
  late EntriesRepository repo;
  late AccountsRepository accounts;
  late int bank;
  late int card;

  setUp(() async {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    repo = EntriesRepository(db, now: () => now);
    accounts = AccountsRepository(db, repo);
    bank = await accounts.create(name: 'Bradesco', kind: AccountKind.checking);
    card = await accounts.create(
      name: 'Nubank',
      kind: AccountKind.creditCard,
      linkedAccountId: bank,
      closingDay: 26,
      dueDay: 5,
    );
  });
  tearDown(() => db.close().timeout(const Duration(seconds: 5), onTimeout: () {}));

  Future<void> openApp(WidgetTester tester, {bool hidden = false}) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          tourEnabledProvider.overrideWithValue(false),
          clockProvider.overrideWithValue(() => now),
          balancesHiddenAtStartProvider.overrideWithValue(hidden),
        ],
        child: const AmbrioApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  RecurrenceDraft rent({DateTime? start, int day = 5, EntryType type = EntryType.expense, int? account}) =>
      RecurrenceDraft(
        accountId: account ?? bank,
        type: type,
        description: 'Aluguel',
        amountCents: 150000,
        dayOfMonth: day,
        startDate: start ?? DateTime(2026, 11, 1),
      );

  testWidgets('a lista vazia explica o que é e leva ao cadastro', (tester) async {
    await openApp(tester);
    await goViaMenu(tester, 'Recorrentes');

    expect(find.text('Nenhum recorrente ainda'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Novo recorrente'));
    await tester.pumpAndSettle();
    expect(find.text('Novo recorrente'), findsWidgets);
  });

  testWidgets('cadastrar um recorrente lança o do mês na hora e avisa', (tester) async {
    await openApp(tester);
    await goViaMenu(tester, 'Recorrentes');
    await tester.tap(find.byTooltip('Novo recorrente'));
    await tester.pumpAndSettle();

    // Todo dia 17 (hoje) a partir de hoje: o primeiro lançamento é hoje.
    await tester.enterText(find.widgetWithText(TextField, 'Valor'), '150000');
    await tester.enterText(find.widgetWithText(TextField, 'Descrição'), 'Aluguel');
    await tester.tap(find.widgetWithText(ChoiceChip, 'Bradesco'));
    await tester.pump();
    expect(find.text('Ao salvar, 1 lançamento de 17/11/2026 será criado.'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();

    final entries = await db.select(db.entries).get();
    expect(entries, hasLength(1));
    expect(entries.single.recurrenceId, isNotNull);
    expect(entries.single.date, DateTime(2026, 11, 17));
    expect(find.text('1 lançamento de recorrente: Aluguel'), findsOneWidget);
    expect(find.text('Aluguel'), findsOneWidget, reason: 'aparece na lista de recorrentes');
    expect(find.text('Todo dia 17 · Bradesco'), findsOneWidget);
  });

  testWidgets('sem valor, descrição e conta o formulário mostra os erros e não grava', (tester) async {
    await openApp(tester);
    await goViaMenu(tester, 'Recorrentes');
    await tester.tap(find.byTooltip('Novo recorrente'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Informe o valor'), findsOneWidget);
    expect(find.text('Informe a descrição'), findsOneWidget);
    expect(find.text('Escolha a conta ou o cartão'), findsOneWidget);
    expect(await db.select(db.recurrences).get(), isEmpty);
  });

  testWidgets('início no passado diz quantos lançamentos nascem ao salvar', (tester) async {
    await repo.recurrences.save(rent(start: DateTime(2026, 11, 1)));
    await openApp(tester);
    await goViaMenu(tester, 'Recorrentes');
    await tester.tap(find.text('Aluguel'));
    await tester.pumpAndSettle();

    expect(find.text('Os próximos lançamentos caem no dia 5 de cada mês.'), findsOneWidget);
  });

  testWidgets('cartão não aceita entrada: o tipo Entrada fica desligado', (tester) async {
    await openApp(tester);
    await goViaMenu(tester, 'Recorrentes');
    await tester.tap(find.byTooltip('Novo recorrente'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Nubank · cartão do Bradesco'));
    await tester.pump();

    final segmented = tester.widget<SegmentedButton<EntryType>>(find.byType(SegmentedButton<EntryType>));
    expect(segmented.segments.firstWhere((s) => s.value == EntryType.income).enabled, isFalse);
  });

  testWidgets('o lançamento gerado diz "recorrente" na lista e, ao editar, que muda só ele', (tester) async {
    await repo.recurrences.save(rent());
    await repo.recurrences.generateDue();
    await openApp(tester);

    expect(find.textContaining('recorrente'), findsWidgets);
    await tester.tap(find.text('Aluguel').first);
    await tester.pumpAndSettle();

    expect(find.text('Veio de um recorrente. Editar muda só este lançamento.'), findsOneWidget);
  });

  testWidgets('excluir o lançamento gerado tem Desfazer e não recria sozinho', (tester) async {
    await repo.recurrences.save(rent());
    await repo.recurrences.generateDue();
    await openApp(tester);
    await tester.tap(find.text('Aluguel').first);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Excluir lançamento'));
    await tester.pumpAndSettle();
    expect(await db.select(db.entries).get(), isEmpty);

    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();
    final back = await db.select(db.entries).get();
    expect(back, hasLength(1));
    expect(back.single.recurrenceId, isNotNull);
  });

  testWidgets('ao abrir o app, o que venceu é lançado e o aviso aparece', (tester) async {
    await repo.recurrences.save(rent(start: DateTime(2026, 9, 1)));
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
    await openApp(tester);
    // O aluguel tem 3 meses em atraso: o app pergunta antes (feat 0061).
    await tester.tap(find.text('Lançar todos'));
    await tester.pumpAndSettle();

    expect((await db.select(db.entries).get()).length, 4, reason: 'aluguel de set, out, nov e o salário de nov');
    expect(find.textContaining('lançamentos de recorrentes: Aluguel, Salário'), findsOneWidget);
  });

  testWidgets('pausar pelo formulário para de lançar', (tester) async {
    final id = await repo.recurrences.save(rent(start: DateTime(2026, 12, 1)));
    await openApp(tester);
    await goViaMenu(tester, 'Recorrentes');
    await tester.tap(find.text('Aluguel'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byType(Switch));
    await tester.tap(find.byType(Switch));
    await tester.pump();
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();

    expect((await repo.recurrences.find(id))!.active, isFalse);
    expect(find.textContaining('pausado'), findsOneWidget);
  });

  testWidgets('excluir o recorrente pede confirmação e mantém os lançamentos', (tester) async {
    await repo.recurrences.save(rent());
    await repo.recurrences.generateDue();
    await openApp(tester);
    await goViaMenu(tester, 'Recorrentes');
    await tester.tap(find.text('Aluguel'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Excluir recorrente'));
    await tester.pumpAndSettle();
    expect(find.text('Os lançamentos que ele já criou continuam.'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Excluir'));
    await tester.pumpAndSettle();

    expect(await db.select(db.recurrences).get(), isEmpty);
    expect(await db.select(db.entries).get(), hasLength(1));
  });

  testWidgets('a Situação mostra o que ainda cai neste mês e esconde com o olhinho fechado', (tester) async {
    await repo.recurrences.save(rent(day: 28));
    await openApp(tester);
    await tester.tap(find.textContaining('Em conta').first);
    await tester.pumpAndSettle();

    expect(find.text('Recorrentes a vencer neste mês ${Formatters.money(150000)}'), findsOneWidget);

    await tester.tap(find.byTooltip('Ocultar valores'));
    await tester.pump();
    expect(find.text('Recorrentes a vencer neste mês $kHiddenMoney'), findsOneWidget);
  });

  testWidgets('conta com recorrente avisa ao tentar excluir', (tester) async {
    // Início no futuro: nada é lançado ao abrir (o aviso de lançados taparia a mensagem).
    await repo.recurrences.save(rent(start: DateTime(2026, 12, 1)));
    await openApp(tester);
    await goViaMenu(tester, 'Contas e cartões');
    await tester.tap(find.textContaining('Bradesco').first);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Excluir conta'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Excluir'));
    await tester.pumpAndSettle();

    expect(find.text('Esta conta tem 1 recorrente. Exclua-o antes de excluir a conta.'), findsOneWidget);
  });

  testWidgets('despesa recorrente no cartão lança na fatura certa', (tester) async {
    await repo.recurrences.save(rent(account: card, day: 28, start: DateTime(2026, 10, 1)));
    await repo.recurrences.generateDue();

    final e = (await db.select(db.entries).get()).single;
    expect(e.accountId, card);
    expect(e.date, DateTime(2026, 10, 28));
    expect(e.competence, 202611, reason: 'dia 28 com fechamento dia 26 vai para a fatura seguinte');
  });
}
