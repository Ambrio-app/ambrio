// ignore_for_file: unused_local_variable, unused_import
import 'package:ambrio/core/database/app_database.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';
import 'generated/schema_v10.dart' as v10;
import 'generated/schema_v11.dart' as v11;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  // v11 cria a tabela de recorrentes e acrescenta `entries.recurrence_id` (feat 0032). O que
  // importa: quem já tinha contas, parcelas e lançamentos continua com os mesmos valores,
  // datas e competências, nenhum lançamento vira "recorrente" e a tabela nova nasce vazia.
  test('migração v10 -> v11 mantém os lançamentos e cria a tabela de recorrentes vazia', () async {
    const at = 1764115200;
    await verifier.testWithDataIntegrity(
      oldVersion: 10,
      newVersion: 11,
      createOld: v10.DatabaseAtV10.new,
      createNew: v11.DatabaseAtV11.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.accounts, [
          const v10.AccountsData(id: 1, name: 'Caixa conta', kind: 'checking', createdAt: at, closingDayInCurrent: 0),
          const v10.AccountsData(
            id: 2,
            name: 'Caixa',
            kind: 'creditCard',
            linkedAccountId: 1,
            closingDay: 26,
            dueDay: 5,
            createdAt: at,
            closingDayInCurrent: 1,
          ),
        ]);
        batch.insertAll(oldDb.entries, [
          const v10.EntriesData(
            id: 1,
            accountId: 2,
            type: 'expense',
            description: 'Geladeira',
            amountCents: 20001,
            date: at,
            competence: 202512,
            createdAt: at,
            installmentGroupId: 'g1',
            installmentNumber: 1,
            installmentCount: 3,
          ),
          const v10.EntriesData(
            id: 2,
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
          const v10.AppSettingsData(
            id: 1,
            monthStartDay: 1,
            themeMode: 0,
            textScale: 1.0,
            highContrast: 0,
            tourStep: 0,
            aiConsentVersion: 0,
            aiConsentServices: '',
            privacyNoticeVersion: 0,
          ),
        ]);
      },
      validateItems: (newDb) async {
        final entries = await (newDb.select(newDb.entries)..orderBy([(e) => OrderingTerm.asc(e.id)])).get();
        expect(entries, hasLength(2));
        expect(entries.map((e) => e.amountCents), [20001, 500000]);
        expect(entries.map((e) => e.competence), [202512, 202511]);
        expect(entries.first.installmentGroupId, 'g1');
        expect(entries.first.installmentNumber, 1);
        expect(entries.first.installmentCount, 3);
        for (final e in entries) {
          expect(e.recurrenceId, isNull);
        }
        expect(await newDb.select(newDb.recurrences).get(), isEmpty);
      },
    );
  });
}
