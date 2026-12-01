import 'package:ambrio/app.dart';
import 'package:ambrio/core/database/app_database.dart';
import 'package:ambrio/core/database/database_provider.dart';
import 'package:ambrio/core/platform/screen_capture.dart';
import 'package:ambrio/core/utils/clock.dart';
import 'package:ambrio/core/widgets/money_text.dart';
import 'package:ambrio/core/widgets/tour_target.dart';
import 'package:ambrio/features/accounts/data/accounts_repository.dart';
import 'package:ambrio/features/accounts/domain/account_kind.dart';
import 'package:ambrio/features/entries/data/entries_repository.dart';
import 'package:ambrio/features/entries/domain/entry_type.dart';
import 'package:ambrio/features/settings/data/settings_repository.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../support/menu.dart';
import '../../support/real_fonts.dart';

class _FakeCapture implements ScreenCapture {
  final calls = <bool>[];

  @override
  Future<void> block(bool value) async => calls.add(value);
}

/// Dica única do olhinho e bloqueio de captura (feat 0061).
void main() {
  final now = DateTime(2026, 11, 17, 12);

  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    await initializeDateFormatting('pt_BR');
    await loadRealFonts();
  });

  late AppDatabase db;
  late _FakeCapture capture;

  setUp(() async {
    db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    final repo = EntriesRepository(db, now: () => now);
    final bank = await AccountsRepository(db, repo).create(name: 'Bradesco', kind: AccountKind.checking);
    await repo.save(
      EntryDraft(accountId: bank, type: EntryType.expense, description: 'Mercado', amountCents: 12345, date: DateTime(2026, 11, 10)),
    );
    capture = _FakeCapture();
  });
  tearDown(() => db.close().timeout(const Duration(seconds: 5), onTimeout: () {}));

  Future<void> openApp(WidgetTester tester, {required bool hidden}) async {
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
          screenCaptureProvider.overrideWithValue(capture),
        ],
        child: const AmbrioApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<bool> hintSeen() async => (await db.select(db.appSettings).getSingle()).eyeHintSeen;

  group('dica do olhinho', () {
    testWidgets('aparece com os valores escondidos e some com "Entendi", para sempre', (tester) async {
      await openApp(tester, hidden: true);
      expect(find.text('Os valores começam escondidos. Toque no olho para ver.'), findsOneWidget);

      await tester.tap(find.text('Entendi'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Os valores começam escondidos'), findsNothing);
      expect(await hintSeen(), isTrue);
    });

    testWidgets('tocar no olho também encerra a dica', (tester) async {
      await openApp(tester, hidden: true);
      await tester.tap(find.byTooltip('Mostrar valores').first);
      await tester.pumpAndSettle();

      expect(find.textContaining('Os valores começam escondidos'), findsNothing);
      expect(await hintSeen(), isTrue);
    });

    testWidgets('com os valores abertos ou a dica já vista, não aparece', (tester) async {
      await openApp(tester, hidden: false);
      expect(find.textContaining('Os valores começam escondidos'), findsNothing);
    });

    testWidgets('já vista antes: não volta ao abrir de novo', (tester) async {
      await SettingsRepository(db, EntriesRepository(db)).markEyeHintSeen();
      await openApp(tester, hidden: true);
      expect(find.textContaining('Os valores começam escondidos'), findsNothing);
    });
  });

  group('bloqueio de captura', () {
    testWidgets('começa desligado e o app o libera na abertura', (tester) async {
      await openApp(tester, hidden: false);
      expect(capture.calls, [false]);
      expect((await db.select(db.appSettings).getSingle()).blockCapture, isFalse);
    });

    testWidgets('o interruptor em Configurações › Geral liga e desliga o bloqueio', (tester) async {
      await openApp(tester, hidden: false);
      await goViaMenu(tester, 'Configurações');
      await tester.tap(find.text('Geral'));
      await tester.pumpAndSettle();

      final toggle = find.text('Bloquear captura de tela');
      await tester.scrollUntilVisible(toggle, 200, scrollable: find.byType(Scrollable).first);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(capture.calls.last, isTrue);
      expect((await db.select(db.appSettings).getSingle()).blockCapture, isTrue);

      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(capture.calls.last, isFalse);
    });

    testWidgets('já ligado antes: a abertura aplica o bloqueio', (tester) async {
      await SettingsRepository(db, EntriesRepository(db)).setBlockCapture(true);
      await openApp(tester, hidden: false);
      expect(capture.calls, contains(true));
    });
  });
}
