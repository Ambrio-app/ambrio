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
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../support/menu.dart';
import '../support/real_fonts.dart';

/// Júri da 1.3.0: o olhinho cobre **todo valor de leitura** (lista, recorrentes, prévia), fecha de novo ao
/// voltar do segundo plano, e a orientação fica em pé só no celular.
void main() {
  final now = DateTime(2026, 11, 17, 12);

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    await initializeDateFormatting('pt_BR');
    await loadRealFonts();
  });

  late AppDatabase db;
  late EntriesRepository repo;
  late int bank;

  setUp(() async {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    repo = EntriesRepository(db, now: () => now);
    bank = await AccountsRepository(db, repo).create(name: 'Bradesco', kind: AccountKind.checking);
    await repo.save(
      EntryDraft(
        accountId: bank,
        type: EntryType.expense,
        description: 'Mercado',
        amountCents: 12345,
        date: DateTime(2026, 11, 10),
      ),
    );
    await repo.save(
      EntryDraft(
        accountId: bank,
        type: EntryType.income,
        description: 'Salário',
        amountCents: 500000,
        date: DateTime(2026, 11, 5),
      ),
    );
    await repo.recurrences.save(
      RecurrenceDraft(
        accountId: bank,
        type: EntryType.expense,
        description: 'Aluguel',
        amountCents: 150000,
        dayOfMonth: 20,
        startDate: DateTime(2026, 12, 1),
      ),
    );
  });
  tearDown(() => db.close().timeout(const Duration(seconds: 5), onTimeout: () {}));

  Future<void> openApp(WidgetTester tester, {required bool hidden, Size size = const Size(1080, 2400), double ratio = 3}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = ratio;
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

  group('olhinho fechado: nenhum valor de leitura aparece', () {
    testWidgets('a lista do mês esconde o valor de cada lançamento', (tester) async {
      await openApp(tester, hidden: true);

      expect(find.text('Mercado'), findsOneWidget);
      expect(find.textContaining('123,45'), findsNothing);
      expect(find.textContaining('5.000,00'), findsNothing);
      expect(find.text(kHiddenMoney), findsWidgets);
      expect(find.text('+ $kHiddenMoney'), findsOneWidget, reason: 'a entrada mantém o sinal');
    });

    testWidgets('a lista de recorrentes esconde o valor de cada um', (tester) async {
      await openApp(tester, hidden: true);
      await goViaMenu(tester, 'Recorrentes');

      expect(find.text('Aluguel'), findsOneWidget);
      expect(find.textContaining('1.500,00'), findsNothing);
      expect(find.text(kHiddenMoney), findsOneWidget);
    });

    testWidgets('com o olhinho aberto, os valores voltam', (tester) async {
      await openApp(tester, hidden: false);

      expect(find.textContaining('123,45'), findsWidgets);
      expect(find.textContaining('5.000,00'), findsWidgets);
    });

    testWidgets('o detalhe esconde o valor; o formulário (o que se edita) mostra', (tester) async {
      await openApp(tester, hidden: true);
      await tester.tap(find.text('Mercado'));
      await tester.pumpAndSettle();

      expect(find.text('Lançamento'), findsOneWidget);
      expect(find.textContaining('123,45'), findsNothing);

      await tester.tap(find.text('Editar'));
      await tester.pumpAndSettle();
      expect(find.textContaining('123,45'), findsOneWidget);
    });
  });

  group('fecha de novo ao voltar do segundo plano', () {
    late ProviderContainer container;
    late DateTime clock;

    setUp(() {
      clock = DateTime(2026, 11, 17, 12);
      container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(() => clock),
          balancesHiddenAtStartProvider.overrideWithValue(true),
        ],
      );
      addTearDown(container.dispose);
    });

    BalancesHidden open() {
      final notifier = container.read(balancesHiddenProvider.notifier);
      notifier.toggle(); // aberto
      expect(container.read(balancesHiddenProvider), isFalse);
      return notifier;
    }

    test('mais de 30 segundos fora: fecha', () {
      final notifier = open();
      notifier.didChangeAppLifecycleState(AppLifecycleState.paused);
      clock = clock.add(const Duration(seconds: 31));
      notifier.didChangeAppLifecycleState(AppLifecycleState.resumed);

      expect(container.read(balancesHiddenProvider), isTrue);
    });

    test('uma troca rápida de app (menos de 30 segundos) não fecha', () {
      final notifier = open();
      notifier.didChangeAppLifecycleState(AppLifecycleState.paused);
      clock = clock.add(const Duration(seconds: 10));
      notifier.didChangeAppLifecycleState(AppLifecycleState.resumed);

      expect(container.read(balancesHiddenProvider), isFalse);
    });

    test('com um seletor de arquivo aberto, a volta não fecha, mesmo demorando', () async {
      final notifier = open();
      await notifier.whileOutsideApp(() async {
        notifier.didChangeAppLifecycleState(AppLifecycleState.paused);
        clock = clock.add(const Duration(minutes: 5));
        notifier.didChangeAppLifecycleState(AppLifecycleState.resumed);
      });

      expect(container.read(balancesHiddenProvider), isFalse);
    });
  });

  group('orientação', () {
    Future<List<String>> orientationsAfter(WidgetTester tester, Size size, double ratio) async {
      final sent = <List<String>>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'SystemChrome.setPreferredOrientations') {
          sent.add([for (final o in call.arguments as List) o as String]);
        }
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      await openApp(tester, hidden: false, size: size, ratio: ratio);
      return sent.last;
    }

    testWidgets('celular (360 dp de largura): só em pé', (tester) async {
      final orientations = await orientationsAfter(tester, const Size(1080, 2400), 3);

      expect(orientations, ['DeviceOrientation.portraitUp', 'DeviceOrientation.portraitDown']);
    });

    testWidgets('tablet (800 dp de menor lado): livre', (tester) async {
      final orientations = await orientationsAfter(tester, const Size(1600, 2560), 2);

      expect(orientations, hasLength(4));
    });
  });
}
