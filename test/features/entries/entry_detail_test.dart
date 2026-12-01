import 'package:ambrio/app.dart';
import 'package:ambrio/core/database/app_database.dart';
import 'package:ambrio/core/database/database_provider.dart';
import 'package:ambrio/core/utils/clock.dart';
import 'package:ambrio/core/widgets/money_text.dart';
import 'package:ambrio/core/widgets/tour_target.dart';
import 'package:ambrio/features/accounts/data/accounts_repository.dart';
import 'package:ambrio/features/accounts/domain/account_kind.dart';
import 'package:ambrio/features/entries/data/entries_repository.dart';
import 'package:ambrio/features/entries/domain/entry_type.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../support/real_fonts.dart';

/// Detalhe do lançamento (feat 0061): tocar na lista abre a leitura completa; editar e excluir ficam ali.
void main() {
  final now = DateTime(2026, 11, 17, 12);
  const longNote = 'Compra do mês com a nota fiscal guardada na gaveta da cozinha, para conferir o desconto do cartão de fidelidade.';

  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    await initializeDateFormatting('pt_BR');
    await loadRealFonts();
  });

  late AppDatabase db;
  late EntriesRepository repo;
  late int bank;
  late int card;

  setUp(() async {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    repo = EntriesRepository(db, now: () => now);
    final accounts = AccountsRepository(db, repo);
    bank = await accounts.create(name: 'Bradesco', kind: AccountKind.checking);
    card = await accounts.create(name: 'Nubank', kind: AccountKind.creditCard, linkedAccountId: bank, closingDay: 31);
    await repo.save(
      EntryDraft(
        accountId: bank,
        type: EntryType.expense,
        description: 'Mercado',
        amountCents: 12345,
        date: DateTime(2026, 11, 10),
        note: longNote,
      ),
    );
    await repo.save(
      EntryDraft(
        accountId: card,
        type: EntryType.expense,
        description: 'Notebook',
        amountCents: 50000,
        date: DateTime(2026, 11, 12),
        installmentGroupId: 'g1',
        installmentNumber: 3,
        installmentCount: 6,
      ),
    );
    await repo.save(
      EntryDraft(accountId: bank, type: EntryType.expense, description: 'Aluguel', amountCents: 150000, date: DateTime(2026, 11, 5), recurrenceId: 1),
    );
  });
  tearDown(() => db.close().timeout(const Duration(seconds: 5), onTimeout: () {}));

  Future<void> openApp(WidgetTester tester, {bool hidden = false}) async {
    tester.view.physicalSize = const Size(1080, 2400);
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

  Future<void> openEntry(WidgetTester tester, String description) async {
    await tester.tap(find.text(description));
    await tester.pumpAndSettle();
  }

  testWidgets('tocar abre o detalhe com conta, data, mês e a observação inteira', (tester) async {
    await openApp(tester);
    await openEntry(tester, 'Mercado');

    expect(find.text('Lançamento'), findsOneWidget);
    expect(find.text('Despesa'), findsOneWidget);
    expect(find.text('Bradesco'), findsWidgets);
    expect(find.text('10/11/2026'), findsOneWidget);
    expect(find.text('novembro de 2026'), findsOneWidget);
    expect(find.text(longNote), findsOneWidget, reason: 'a lista corta a observação; o detalhe mostra tudo');
    expect(find.textContaining('123,45'), findsOneWidget);
    expect(find.text('Editar lançamento'), findsNothing, reason: 'ainda não é o formulário');
  });

  testWidgets('parcela e recorrente dizem de onde vieram', (tester) async {
    await openApp(tester);

    await openEntry(tester, 'Notebook');
    expect(find.text('3 de 6'), findsOneWidget);
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();

    await openEntry(tester, 'Aluguel');
    expect(find.textContaining('Recorrente'), findsWidgets);
  });

  testWidgets('Editar abre o formulário e ao voltar o detalhe mostra o que mudou', (tester) async {
    await openApp(tester);
    await openEntry(tester, 'Mercado');

    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    expect(find.text('Editar lançamento'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Descrição'), 'Feira');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Lançamento'), findsOneWidget, reason: 'salvar volta ao detalhe');
    expect(find.text('Feira'), findsOneWidget);
  });

  testWidgets('Excluir tira da lista e oferece Desfazer', (tester) async {
    await openApp(tester);
    await openEntry(tester, 'Mercado');

    await tester.tap(find.byTooltip('Excluir lançamento'));
    await tester.pumpAndSettle();

    expect(find.text('Mercado'), findsNothing);
    expect(find.text('Lançamento excluído.'), findsOneWidget);
    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();
    expect(find.text('Mercado'), findsOneWidget);
  });

  testWidgets('olhinho fechado esconde o valor também no detalhe', (tester) async {
    await openApp(tester, hidden: true);
    await openEntry(tester, 'Mercado');

    expect(find.textContaining('123,45'), findsNothing);
    expect(find.text(kHiddenMoney), findsOneWidget);
  });

  testWidgets('ajuste de saldo mostra o detalhe sem botão Editar', (tester) async {
    await repo.adjustBalance(accountId: bank, target: 100000, today: now);
    await openApp(tester);
    await openEntry(tester, 'Ajuste de saldo');

    expect(find.text('Ajuste de saldo'), findsWidgets);
    expect(find.text('Editar'), findsNothing);
    expect(find.byTooltip('Excluir lançamento'), findsOneWidget);
  });
}
