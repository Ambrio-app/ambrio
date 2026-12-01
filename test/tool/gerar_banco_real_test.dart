import 'dart:io';

import 'package:ambrio/core/database/app_database.dart';
import 'package:ambrio/features/accounts/domain/account_kind.dart';
import 'package:ambrio/features/entries/data/entries_repository.dart';
import 'package:ambrio/features/entries/domain/entry_type.dart';
import 'package:ambrio/features/import/data/xlsx_workbook.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tool/gerar_banco_real_lib.dart';
import '../../tool/header_table_locator.dart';

/// O gerador do banco real (feat 0062), testado com a planilha **fictícia** do corpus.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final hoje = DateTime(2026, 12, 1);
  const contas = [
    ContaSpec('Azul', AccountKind.checking),
    ContaSpec('Verde', AccountKind.checking),
    ContaSpec('Roxo', AccountKind.creditCard, closingDay: 20, dueDay: 5, ownerName: 'Azul'),
  ];
  final config = BancoRealConfig(
    contas: contas,
    abas: const ['Mes1', 'Mes2'],
    diaDeVirada: 30,
    hoje: hoje,
    saldoInicialEm: DateTime(2025, 12, 31),
    privacyNoticeVersion: 3,
  );

  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<BancoRealResultado> gerar([BancoRealConfig? c]) async =>
      gerarBancoReal(db, File('docs/exemplo/espelho-do-real.xlsx').readAsBytesSync(), c ?? config);

  test('cria as contas e os cartões com fechamento, vencimento e dono', () async {
    final r = await gerar();
    expect(r.contasCriadas, 3);

    final accounts = await db.select(db.accounts).get();
    final card = accounts.singleWhere((a) => a.kind == AccountKind.creditCard);
    final owner = accounts.singleWhere((a) => a.name == 'Azul');
    expect(card.name, 'Roxo');
    expect(card.closingDay, 20);
    expect(card.dueDay, 5);
    expect(card.linkedAccountId, owner.id);
  });

  test('grava os lançamentos de todas as abas, sem perder linha em silêncio', () async {
    final r = await gerar();

    expect(r.abas.map((a) => a.nome), ['Mes1', 'Mes2']);
    final total = r.abas.fold<int>(0, (s, a) => s + a.importadas);
    expect(total, greaterThan(0));
    final todos = await db.select(db.entries).get();
    final ajustes = todos.where((e) => e.type.isAdjustment).length;
    expect(todos.length - ajustes, total, reason: 'o que entrou é exatamente o que foi contado (fora os ajustes de saldo)');
    for (final a in r.abas) {
      expect(
        a.importadas + a.erros + a.duplicatas + a.suspeitas + a.deixadasPorEscolha,
        lessThanOrEqualTo(a.linhasLidas + a.erros),
        reason: 'toda linha lida tem destino: entrou ou está contada como ignorada',
      );
    }
  });

  test('dia de virada, tour concluído e aviso de privacidade vistos', () async {
    await gerar();
    final s = await db.select(db.appSettings).getSingle();
    expect(s.monthStartDay, 30);
    expect(s.tourStep, greaterThan(0));
    expect(s.privacyNoticeVersion, 3);
  });

  test('recorrentes nascem já lançados até hoje: reabrir o app não cria lançamentos de atraso', () async {
    final r = await gerar();
    expect(r.recorrentesCriados, greaterThan(0));

    final antes = (await db.select(db.entries).get()).length;
    final entries = EntriesRepository(db, now: () => hoje);
    final criados = await entries.recurrences.generateDue();
    expect(criados, isEmpty, reason: 'nada de meses de atraso (regra da 1.3.1)');
    expect((await db.select(db.entries).get()).length, antes);
  });

  test('saldo inicial: um ajuste por conta corrente achada no bloco "Bancos" da primeira aba', () async {
    final r = await gerar();
    expect(r.saldoInicialAchado, {'Azul': true, 'Verde': true});

    final ajustes = (await db.select(db.entries).get()).where((e) => e.type.isAdjustment).toList();
    expect(ajustes, hasLength(2));
    expect(ajustes.every((e) => e.date == DateTime(2025, 12, 31)), isTrue, reason: 'datados antes de qualquer lançamento');
  });

  test('sem data de saldo inicial na configuração, nenhum ajuste é criado', () async {
    final semSaldo = BancoRealConfig(contas: contas, abas: const ['Mes1', 'Mes2'], diaDeVirada: 30, hoje: hoje);
    final r = await gerar(semSaldo);
    expect(r.saldoInicialAchado, isEmpty);
    expect((await db.select(db.entries).get()).where((e) => e.type.isAdjustment), isEmpty);
  });

  test('banco sem conta correspondente: para e lista só os nomes, sem gravar lançamentos', () async {
    final incompleta = BancoRealConfig(
      contas: const [ContaSpec('Azul', AccountKind.checking)],
      abas: const ['Mes1'],
      diaDeVirada: 30,
      hoje: hoje,
    );
    await expectLater(
      gerar(incompleta),
      throwsA(isA<StateError>().having((e) => e.message, 'mensagem', allOf(contains('sem conta correspondente'), contains('verde')))),
    );
    expect(await db.select(db.entries).get(), isEmpty);
  });

  group('bloco Bancos (saldo inicial)', () {
    test('lê nome e número ao lado, com sinal, e para no Total', () {
      final grid = SheetGrid({
        2: {4: const XlsxText('Bancos')},
        3: {4: const XlsxText('C6'), 5: const XlsxNumber(1234.56)},
        4: {4: const XlsxText('Caixa'), 5: const XlsxNumber(-50)},
        5: {4: const XlsxText('Total'), 5: const XlsxNumber(1184.56)},
        6: {4: const XlsxText('Outro'), 5: const XlsxNumber(9)},
      }, 6);

      final saldos = lerSaldosDoBloco(grid);
      expect(saldos, {'c6': 123456, 'caixa': -5000});
    });

    test('sem o bloco, devolve vazio', () {
      expect(lerSaldosDoBloco(SheetGrid({}, 0)), isEmpty);
    });
  });

  group('localizador por cabeçalhos', () {
    test('aba sem as tabelas: para dizendo qual falta', () {
      expect(
        () => locateByHeaders(SheetGrid({}, 0), sheetName: 'Vazia'),
        throwsA(isA<HeaderLocatorException>().having((e) => e.message, 'mensagem', allOf(contains('Vazia'), contains('despesas')))),
      );
    });

    test('acha as três tabelas da planilha fictícia', () {
      final grid = XlsxWorkbook.open(File('docs/exemplo/espelho-do-real.xlsx').readAsBytesSync()).readSheet('Mes1');
      final loc = locateByHeaders(grid, sheetName: 'Mes1');
      expect(loc.despesasGerais, isNotNull);
      expect(loc.entradaDeValor, isNotNull);
      expect(loc.gastosRecorrentes, isNotNull);
      expect(loc.despesasGerais!.headerRow, 18, reason: 'o esperado.json do corpus diz linha 18');
      expect(loc.despesasGerais!.startCol, 1);
    });
  });

  test('tipo EntryType usado nos ajustes existe (guarda contra renomear)', () {
    expect(EntryType.values.any((t) => t.isAdjustment), isTrue);
  });
}
