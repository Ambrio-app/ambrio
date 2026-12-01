import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ambrio/app.dart';
import 'package:ambrio/core/database/app_database.dart';
import 'package:ambrio/core/database/database_provider.dart';
import 'package:ambrio/core/widgets/tour_target.dart';
import 'package:ambrio/features/accounts/data/accounts_repository.dart';
import 'package:ambrio/features/accounts/domain/account_kind.dart';
import 'package:ambrio/features/entries/data/entries_repository.dart';
import 'package:ambrio/features/import/data/ai_slots_store.dart';
import 'package:ambrio/features/settings/data/settings_repository.dart';
import 'package:ambrio/features/settings/domain/privacy_text.dart';
import 'package:ambrio/features/import/data/llm_slot.dart';
import 'package:ambrio/features/import/data/llm_table_locator.dart';
import 'package:ambrio/features/import/data/xlsx_workbook.dart';
import 'package:ambrio/features/entries/presentation/month_screen.dart';
import 'package:ambrio/features/import/presentation/import_providers.dart';
import 'package:ambrio/features/import/presentation/import_screen.dart';

import '../../support/real_fonts.dart';

/// Devolve onde ficam as tabelas da planilha de exemplo, como se a IA tivesse acertado.
class _KnownLocator implements LlmTableLocator {
  @override
  String get providerName => 'esperado';

  @override
  Future<TableLocations> locate(SheetGrid grid, {required String sheetName}) async => const TableLocations(
    despesasGerais: TableLocation(headerRow: 18, startCol: 1),
    entradaDeValor: TableLocation(headerRow: 18, startCol: 15),
    gastosRecorrentes: TableLocation(headerRow: 18, startCol: 8),
  );
}

/// Como o [_KnownLocator], mas falha nas abas de [failing] (limite do provedor, rede...).
class _FlakyLocator extends _KnownLocator {
  _FlakyLocator(this.failing);

  final Set<String> failing;

  @override
  Future<TableLocations> locate(SheetGrid grid, {required String sheetName}) {
    if (failing.contains(sheetName)) throw const LlmLocatorException('O provedor está sobrecarregado.');
    return super.locate(grid, sheetName: sheetName);
  }
}

/// O caminho de escolher a aba (feat 0023, correção): a importação é aberta pelo
/// menu, que **troca** a tela; a tela anterior (com os providers de contas e do
/// dia de virada) some. Ler esses providers no meio do fluxo falhava com "The
/// provider accountsProvider was disposed during loading state".
void main() {
  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    await initializeDateFormatting('pt_BR');
    await loadRealFonts();
  });

  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    final accounts = AccountsRepository(db, EntriesRepository(db));
    final azul = await accounts.create(name: 'Azul', kind: AccountKind.checking);
    await accounts.create(name: 'Verde', kind: AccountKind.checking);
    await accounts.create(name: 'Roxo', kind: AccountKind.creditCard, linkedAccountId: azul, closingDay: 20);
    // O envio à IA exige autorização (feat 0038): estes testes são do fluxo, não dela.
    await SettingsRepository(db, EntriesRepository(db))
        .grantAiConsent({'groq'}, DateTime(2026, 10, 25), version: kPrivacyVersion);
  });
  tearDown(() => db.close().timeout(const Duration(seconds: 5), onTimeout: () {}));

  Future<void> openImportFromMenu(WidgetTester tester, {LlmTableLocator? locator}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final bytes = File('docs/exemplo/espelho-do-real.xlsx').readAsBytesSync();
    final ai = MemoryAiSlotsStore()
      ..seed(AiSlot.primary, const LlmSlot(kind: LlmServiceKind.groq, apiKey: 'gsk_teste_1234'));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          aiSlotsStoreProvider.overrideWithValue(ai),
          llmTableLocatorProvider.overrideWithValue(locator ?? _KnownLocator()),
          importFilePickerProvider.overrideWithValue(() async => bytes),
          tourEnabledProvider.overrideWithValue(false),
        ],
        child: const AmbrioApp(),
      ),
    );
    await tester.pumpAndSettle();
    // Como o menu faz: `go` (a home sai da árvore).
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/importar');
    await tester.pumpAndSettle();
  }

  testWidgets('escolher o arquivo e depois a aba leva ao mapeamento, sem erro', (tester) async {
    await openImportFromMenu(tester);

    await tester.tap(find.text('Escolher arquivo'));
    await tester.pumpAndSettle();
    expect(find.text('Mes1'), findsOneWidget, reason: 'as abas da planilha');

    await tester.tap(find.text('Mes1'));
    await tester.pump();
    await tester.tap(find.text('Ler 1 aba'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Não consegui'), findsNothing, reason: 'nada de erro');
    expect(find.textContaining('disposed'), findsNothing);
    expect(find.textContaining('Para qual conta ou cartão vai cada um?'), findsOneWidget);
  });

  testWidgets('o fluxo inteiro (arquivo, aba, mapear, prévia, importar) grava os lançamentos, sem erro', (tester) async {
    await openImportFromMenu(tester);
    await tester.tap(find.text('Escolher arquivo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mes1'));
    await tester.pump();
    await tester.tap(find.text('Ler 1 aba'));
    await tester.pumpAndSettle();

    // Deixa de fora todos os pares e mapeia só o primeiro para a conta Azul.
    final skips = find.widgetWithText(ChoiceChip, 'Não importar');
    final total = tester.widgetList(skips).length;
    expect(total, greaterThan(0), reason: 'o mapeamento mostrou os pares da aba');
    for (var i = 0; i < total; i++) {
      await tester.ensureVisible(skips.at(i));
      await tester.pumpAndSettle();
      await tester.tap(skips.at(i));
      await tester.pumpAndSettle();
    }
    final azul = find.widgetWithText(ChoiceChip, 'Azul').first;
    await tester.ensureVisible(azul);
    await tester.pumpAndSettle();
    await tester.tap(azul);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Não consegui'), findsNothing);

    // O botão da prévia: "Importar N lançamentos".
    final importButton = find.ancestor(
      of: find.textContaining(RegExp(r'^Importar \d+ lançamento')),
      matching: find.byType(FilledButton),
    );
    expect(importButton, findsOneWidget, reason: 'a prévia tem lançamentos para importar');
    await tester.tap(importButton);
    await tester.pumpAndSettle();

    expect(find.textContaining('Não foi possível'), findsNothing, reason: 'nada de erro ao gravar');
    expect(find.textContaining('disposed'), findsNothing);
    expect((await db.select(db.entries).get()).length, greaterThan(0), reason: 'os lançamentos foram gravados');

    // "Voltar para o mês": a importação foi aberta pelo menu (`go`), então não há
    // tela por baixo para desempilhar; o botão tem de levar à home.
    await tester.tap(find.text('Voltar para o mês'));
    await tester.pumpAndSettle();
    expect(find.byType(MonthScreen), findsOneWidget, reason: 'o botão leva à home');
    expect(find.byType(ImportScreen), findsNothing);
  });

  /// Escolhe o arquivo e marca todas as abas; devolve sem ter lido.
  Future<void> pickAllSheets(WidgetTester tester) async {
    await tester.tap(find.text('Escolher arquivo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Selecionar todas'));
    await tester.pump();
  }

  testWidgets('várias abas: seleciona todas, lê as duas, mapeia uma vez e importa de 2 abas', (tester) async {
    await openImportFromMenu(tester);
    await pickAllSheets(tester);
    expect(find.text('Ler 2 abas'), findsOneWidget);

    await tester.tap(find.text('Ler 2 abas'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Para qual conta ou cartão vai cada um?'), findsOneWidget, reason: 'um mapeamento só');
    expect(find.textContaining('Não consegui'), findsNothing);

    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('de 2 abas'), findsWidgets, reason: 'a prévia soma as duas abas');

    final importButton = find.ancestor(
      of: find.textContaining(RegExp(r'^Importar \d+ lançamento')),
      matching: find.byType(FilledButton),
    );
    await tester.tap(importButton);
    await tester.pumpAndSettle();

    expect(find.textContaining('lançamentos importados de 2 abas.'), findsOneWidget);
    expect((await db.select(db.entries).get()).length, greaterThan(0));
  });

  testWidgets('uma aba que falha não derruba as outras, e dá para tentar de novo só ela', (tester) async {
    final locator = _FlakyLocator({'Mes2'});
    await openImportFromMenu(tester, locator: locator);
    await pickAllSheets(tester);
    await tester.tap(find.text('Ler 2 abas'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Para qual conta ou cartão vai cada um?'), findsOneWidget, reason: 'a Mes1 seguiu');
    expect(find.text('Não consegui ler: Mes2.'), findsOneWidget);

    locator.failing.clear();
    await tester.tap(find.text('Tentar de novo só essa'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Não consegui ler'), findsNothing, reason: 'a Mes2 foi lida');

    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('de 2 abas'), findsWidgets);
  });

  testWidgets('se todas as abas falham, fica na escolha e diz por quê', (tester) async {
    await openImportFromMenu(tester, locator: _FlakyLocator({'Mes1', 'Mes2'}));
    await pickAllSheets(tester);
    await tester.tap(find.text('Ler 2 abas'));
    await tester.pumpAndSettle();

    expect(find.text('Quais abas (meses) importar?'), findsOneWidget, reason: 'não avançou');
    expect(find.textContaining('Não consegui ler nenhuma das abas'), findsOneWidget);
  });

  testWidgets('o botão conta as abas escolhidas e limpa a seleção', (tester) async {
    await openImportFromMenu(tester);
    await tester.tap(find.text('Escolher arquivo'));
    await tester.pumpAndSettle();

    expect(find.text('Escolha uma aba'), findsOneWidget);
    await tester.tap(find.text('Mes1'));
    await tester.pump();
    expect(find.text('Ler 1 aba'), findsOneWidget);
    await tester.tap(find.text('Selecionar todas'));
    await tester.pump();
    expect(find.text('Ler 2 abas'), findsOneWidget);
    await tester.tap(find.text('Limpar a seleção'));
    await tester.pump();
    expect(find.text('Escolha uma aba'), findsOneWidget);
  });

  testWidgets('recorrentes da planilha: grupo próprio na prévia, modelos da aba mais recente e o fim diz quantos', (
    tester,
  ) async {
    await openImportFromMenu(tester);
    await pickAllSheets(tester);
    await tester.tap(find.text('Ler 2 abas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();

    expect(find.text('Gastos recorrentes'), findsOneWidget, reason: 'grupo próprio, fora de Despesas');
    expect(find.text('Recorrentes a criar'), findsOneWidget);
    expect(find.textContaining('(da aba mais recente)'), findsOneWidget);

    final importButton = find.ancestor(
      of: find.textContaining(RegExp(r'^Importar \d+ lançamento')),
      matching: find.byType(FilledButton),
    );
    await tester.tap(importButton);
    await tester.pumpAndSettle();

    // A Mes2 é a mais recente: Internet e Streaming (a Academia, de valor zero, não entra).
    final models = await db.select(db.recurrences).get();
    expect(models.map((m) => m.description).toSet(), {'Internet', 'Streaming'});
    expect(models.every((m) => m.generatedThrough != null), isTrue, reason: 'já lançados no mês da aba');
    expect(find.text('2 recorrentes criados.'), findsOneWidget);
    // O histórico dos recorrentes também entrou como lançamentos (Internet nas duas abas).
    final internet = (await db.select(db.entries).get()).where((e) => e.description == 'Internet');
    expect(internet, hasLength(2));
  });

  testWidgets('desligar "Recorrentes a criar" na prévia importa o histórico mas não cria modelos', (tester) async {
    await openImportFromMenu(tester);
    await pickAllSheets(tester);
    await tester.tap(find.text('Ler 2 abas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.ancestor(of: find.text('Recorrentes a criar'), matching: find.byType(Card)),
        matching: find.byType(Switch),
      ),
    );
    await tester.pumpAndSettle();
    final importButton = find.ancestor(
      of: find.textContaining(RegExp(r'^Importar \d+ lançamento')),
      matching: find.byType(FilledButton),
    );
    await tester.tap(importButton);
    await tester.pumpAndSettle();

    expect(await db.select(db.recurrences).get(), isEmpty);
    expect(find.textContaining('recorrente'), findsNothing, reason: 'o fim não fala de recorrentes criados');
  });

  // Júri da 1.3.0: religar linhas "já importadas" duplica o dinheiro; o app tem de avisar antes.
  testWidgets('religar linhas já importadas mostra o aviso e pergunta antes de repetir', (tester) async {
    await openImportFromMenu(tester);
    Finder importButton() => find.ancestor(
      of: find.textContaining(RegExp(r'^Importar \d+ lançamento')),
      matching: find.byType(FilledButton),
    );

    // Primeira importação: tudo entra.
    await pickAllSheets(tester);
    await tester.tap(find.text('Ler 2 abas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    await tester.tap(importButton());
    await tester.pumpAndSettle();
    final first = (await db.select(db.entries).get()).length;
    expect(first, greaterThan(0));

    // De novo: tudo vem desmarcado como "já importado"; a pessoa religa tudo.
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go(MonthScreen.path);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/importar');
    await tester.pumpAndSettle();
    await pickAllSheets(tester);
    await tester.tap(find.text('Ler 2 abas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('serão repetidas'), findsNothing, reason: 'nada marcado, nada a avisar');

    final off = find.byWidgetPredicate((w) => w is Switch && !w.value);
    for (var i = 0; i < 8 && off.evaluate().isNotEmpty; i++) {
      await tester.ensureVisible(off.first);
      await tester.tap(off.first);
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('já importadas estão marcadas e serão repetidas'), findsOneWidget);

    await tester.ensureVisible(importButton());
    await tester.tap(importButton());
    await tester.pumpAndSettle();
    expect(find.text('Importar linhas repetidas?'), findsOneWidget);

    // Voltar não grava nada.
    await tester.tap(find.text('Voltar'));
    await tester.pumpAndSettle();
    expect((await db.select(db.entries).get()).length, first);

    // Importar mesmo assim repete.
    await tester.tap(importButton());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Importar mesmo assim'));
    await tester.pumpAndSettle();
    expect((await db.select(db.entries).get()).length, greaterThan(first));
  });
}
