// ignore_for_file: unused_local_variable, unused_import
import 'package:ambrio/core/database/app_database.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';
import 'generated/schema_v11.dart' as v11;
import 'generated/schema_v12.dart' as v12;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  // v12 acrescenta duas colunas em `app_settings` (feat 0061): a dica do olhinho (já vista?) e o bloqueio de
  // captura. Quem já usava o app mantém contas, lançamentos e ajustes, vê a dica uma vez e começa com o
  // bloqueio desligado.
  test('migração v11 -> v12 mantém os dados e liga a dica, com o bloqueio de captura desligado', () async {
    const at = 1764115200;
    await verifier.testWithDataIntegrity(
      oldVersion: 11,
      newVersion: 12,
      createOld: v11.DatabaseAtV11.new,
      createNew: v12.DatabaseAtV12.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.accounts, [
          const v11.AccountsData(id: 1, name: 'Caixa conta', kind: 'checking', createdAt: at, closingDayInCurrent: 0),
        ]);
        batch.insertAll(oldDb.entries, [
          const v11.EntriesData(
            id: 1,
            accountId: 1,
            type: 'income',
            description: 'Salário',
            amountCents: 500000,
            date: at,
            competence: 202511,
            createdAt: at,
          ),
        ]);
        batch.insertAll(oldDb.appSettings, [
          const v11.AppSettingsData(
            id: 1,
            monthStartDay: 5,
            themeMode: 2,
            textScale: 1.2,
            highContrast: 1,
            tourStep: 8,
            aiConsentVersion: 0,
            aiConsentServices: '',
            privacyNoticeVersion: 1,
          ),
        ]);
      },
      validateItems: (newDb) async {
        final entries = await newDb.select(newDb.entries).get();
        expect(entries.single.amountCents, 500000);
        final settings = await newDb.select(newDb.appSettings).getSingle();
        expect(settings.monthStartDay, 5);
        expect(settings.themeMode, 2);
        expect(settings.highContrast, 1);
        expect(settings.eyeHintSeen, 0, reason: 'quem já usa vê a dica uma vez');
        expect(settings.blockCapture, 0, reason: 'o bloqueio de captura nasce desligado');
      },
    );
  });
}
