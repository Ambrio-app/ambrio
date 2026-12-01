import 'package:ambrio/app.dart';
import 'package:ambrio/core/database/app_database.dart';
import 'package:ambrio/core/database/database_provider.dart';
import 'package:ambrio/core/utils/clock.dart';
import 'package:ambrio/core/utils/formatters.dart';
import 'package:ambrio/core/utils/year_month.dart';
import 'package:ambrio/core/widgets/money_text.dart';
import 'package:ambrio/core/widgets/tour_target.dart';
import 'package:ambrio/features/accounts/data/accounts_repository.dart';
import 'package:ambrio/features/accounts/domain/account_kind.dart';
import 'package:ambrio/features/accounts/presentation/account_form_screen.dart';
import 'package:ambrio/features/accounts/presentation/accounts_screen.dart';
import 'package:ambrio/features/entries/data/entries_repository.dart';
import 'package:ambrio/features/entries/domain/entry_type.dart';
import 'package:ambrio/features/entries/presentation/bill_payment_screen.dart';
import 'package:ambrio/features/entries/presentation/month_screen.dart';
import 'package:ambrio/features/entries/presentation/situation_screen.dart';
import 'package:ambrio/features/import/presentation/import_done_step.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Cartão com crédito (feat 0056): quando os pagamentos de fatura passam das compras lançadas
/// (ex.: importar um mês cuja fatura paga compras do mês anterior), o cartão não deve aparecer
/// como "em aberto" negativo nem convidar a pagar o que não existe.
void main() {
  final now = DateTime(2026, 11, 28, 12);

  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    await initializeDateFormatting('pt_BR');
  });

  late AppDatabase db;
  late EntriesRepository repo;
  late int bank;
  late int card;

  setUp(() async {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    repo = EntriesRepository(db, now: () => now);
    final accounts = AccountsRepository(db, repo);
    bank = await accounts.create(name: 'Azul', kind: AccountKind.checking);
    card = await accounts.create(
      name: 'Roxo',
      kind: AccountKind.creditCard,
      linkedAccountId: bank,
      closingDay: 26,
      dueDay: 5,
    );
  });
  tearDown(() => db.close().timeout(const Duration(seconds: 5), onTimeout: () {}));

  Future<void> buy(int cents) => repo.save(
    EntryDraft(accountId: card, type: EntryType.expense, description: 'Compra', amountCents: cents, date: DateTime(2026, 1, 6)),
  );

  Future<void> payBill(int cents) => repo.save(
    EntryDraft(
      accountId: bank,
      toAccountId: card,
      type: EntryType.billPayment,
      description: 'Pagamento fatura Roxo',
      amountCents: cents,
      date: DateTime(2026, 1, 7),
    ),
  );

  Future<void> openApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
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

  Future<void> go(WidgetTester tester, String path, {Object? extra}) async {
    GoRouter.of(tester.element(find.byType(MonthScreen, skipOffstage: false))).push(path, extra: extra);
    await tester.pumpAndSettle();
  }

  group('cartão com crédito (pagou R\$ 300,00 de R\$ 84,90 em compras)', () {
    setUp(() async {
      await buy(8490);
      await payBill(30000);
    });
    final credit = Formatters.money(21510);

    testWidgets('a tela do cartão fala em crédito, com o valor positivo, e não em "em aberto" negativo', (tester) async {
      await openApp(tester);
      await go(tester, AccountFormScreen.editPath(card));

      expect(find.text('Crédito no cartão'), findsOneWidget);
      expect(find.text(credit), findsOneWidget);
      expect(find.textContaining('Você pagou $credit a mais do que as compras lançadas'), findsOneWidget);
      expect(find.text('Em aberto hoje'), findsNothing);
      expect(find.textContaining('-R'), findsNothing, reason: 'nunca um valor negativo');
    });

    testWidgets('pagar fatura explica o crédito em vez de só dizer "nada em aberto"', (tester) async {
      await openApp(tester);
      await go(tester, BillPaymentScreen.pathFor(card));

      expect(find.textContaining('Este cartão está com $credit de crédito'), findsOneWidget);
      expect(find.textContaining('Não há fatura em aberto neste cartão'), findsNothing);
    });

    testWidgets('a lista de contas mostra "crédito R\$ X" no cartão', (tester) async {
      await openApp(tester);
      await go(tester, AccountsScreen.path);

      expect(find.text('crédito $credit'), findsOneWidget);
      expect(find.text('sem fatura'), findsNothing);
    });

    testWidgets('a Situação mostra "Crédito R\$ X" e nenhum valor negativo', (tester) async {
      await openApp(tester);
      await go(tester, SituationScreen.path, extra: YearMonth(2026, 11));

      expect(find.text('Crédito $credit'), findsOneWidget);
      expect(find.textContaining('Os pagamentos passaram das compras lançadas'), findsOneWidget);
      expect(find.textContaining('-R\$ 215'), findsNothing, reason: 'o crédito nunca aparece negativo');
      // Júri da 1.3.0: nada a pagar, então nada de botão que leva a "Nada em aberto".
      expect(find.widgetWithText(FilledButton, 'Pagar fatura'), findsNothing);
      expect(find.text('Ver lançamentos'), findsOneWidget);
    });

    testWidgets('uma compra maior que o crédito devolve o cartão ao "em aberto" normal', (tester) async {
      await buy(30000); // 84,90 + 300,00 = 384,90 de compras para 300,00 pagos: 84,90 em aberto
      await openApp(tester);
      await go(tester, AccountFormScreen.editPath(card));

      expect(find.text('Em aberto hoje'), findsOneWidget);
      expect(find.text(Formatters.money(8490)), findsOneWidget);
      expect(find.text('Crédito no cartão'), findsNothing);
    });
  });

  testWidgets('a Situação de um cartão com fatura em aberto mantém o botão Pagar fatura', (tester) async {
    await buy(8490);
    await openApp(tester);
    await go(tester, SituationScreen.path, extra: YearMonth(2026, 11));

    expect(find.widgetWithText(FilledButton, 'Pagar fatura'), findsOneWidget);
  });

  testWidgets('cartão com fatura em aberto continua como sempre (sem crédito)', (tester) async {
    await buy(8490);
    await openApp(tester);
    await go(tester, AccountFormScreen.editPath(card));

    expect(find.text('Em aberto hoje'), findsOneWidget);
    expect(find.text(Formatters.money(8490)), findsOneWidget);
    expect(find.text('Crédito no cartão'), findsNothing);
  });

  testWidgets('a tela final da importação avisa quando um cartão ficou com crédito', (tester) async {
    await buy(8490);
    await payBill(30000);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db), clockProvider.overrideWithValue(() => now)],
        child: const MaterialApp(home: Scaffold(body: ImportDoneStep(savedCount: 9))),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('9 lançamentos importados.'), findsOneWidget);
    expect(
      find.textContaining('O cartão Roxo ficou com crédito de ${Formatters.money(21510)}'),
      findsOneWidget,
    );
  });

  testWidgets('sem crédito, a tela final da importação não traz o aviso', (tester) async {
    await buy(8490);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db), clockProvider.overrideWithValue(() => now)],
        child: const MaterialApp(home: Scaffold(body: ImportDoneStep(savedCount: 1))),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 lançamento importado.'), findsOneWidget);
    expect(find.textContaining('ficou com crédito'), findsNothing);
  });

  testWidgets('cartão zerado: "sem fatura" na lista e o texto antigo em pagar fatura', (tester) async {
    await openApp(tester);
    await go(tester, AccountsScreen.path);
    expect(find.text('sem fatura'), findsOneWidget);

    await go(tester, BillPaymentScreen.pathFor(card));
    expect(find.textContaining('Não há fatura em aberto neste cartão'), findsOneWidget);
  });
}
