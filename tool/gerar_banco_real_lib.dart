// Gera um banco do Ambrio (.sqlite) a partir de uma planilha, local, sem IA e sem rede (feat 0062).
//
// Encadeia as funções puras do importador (parseSheet, buildImportPlan...) trocando o localizador de
// tabelas por um por cabeçalhos. Só devolve **contagens**: nenhum valor, descrição ou saldo é impresso.
import 'dart:typed_data';

import 'package:ambrio/core/database/app_database.dart';
import 'package:ambrio/features/accounts/data/accounts_repository.dart';
import 'package:ambrio/features/accounts/domain/account_kind.dart';
import 'package:ambrio/features/entries/data/entries_repository.dart';
import 'package:ambrio/features/entries/data/recurrences_repository.dart';
import 'package:ambrio/features/entries/domain/entry_type.dart';
import 'package:ambrio/features/import/data/spreadsheet_tables.dart';
import 'package:ambrio/features/import/data/xlsx_workbook.dart';
import 'package:ambrio/features/import/domain/build_import_plan.dart';
import 'package:ambrio/features/import/domain/import_plan.dart';
import 'package:ambrio/features/import/domain/parsed_row.dart';
import 'package:ambrio/features/settings/data/settings_repository.dart';

import 'header_table_locator.dart';

/// Uma conta ou cartão a criar. O [name] é como a planilha chama o banco.
class ContaSpec {
  const ContaSpec(this.name, this.kind, {this.closingDay, this.dueDay, this.ownerName});

  final String name;
  final AccountKind kind;
  final int? closingDay;
  final int? dueDay;

  /// Só cartão: o nome da **conta** dona (que paga a fatura).
  final String? ownerName;
}

class BancoRealConfig {
  const BancoRealConfig({
    required this.contas,
    required this.abas,
    required this.diaDeVirada,
    required this.hoje,
    this.saldoInicialEm,
    this.markTourDone = true,
    this.privacyNoticeVersion,
  });

  final List<ContaSpec> contas;

  /// As abas a importar, na ordem (a primeira dá o saldo inicial; a de maior data dá os recorrentes).
  final List<String> abas;
  final int diaDeVirada;

  /// "Hoje" do banco: decide o que os recorrentes já contam como lançado.
  final DateTime hoje;

  /// Data do ajuste que registra o saldo inicial de cada banco; nulo = não cria ajuste.
  final DateTime? saldoInicialEm;

  /// Marca o tour como concluído, para o app não abrir o passeio por cima do backup restaurado.
  final bool markTourDone;

  /// Versão do aviso de privacidade a marcar como vista; nulo = não marca.
  final int? privacyNoticeVersion;
}

class AbaResultado {
  AbaResultado(this.nome);

  final String nome;
  int linhasLidas = 0;
  int importadas = 0;
  int erros = 0;
  int duplicatas = 0;
  int suspeitas = 0;
  int deixadasPorEscolha = 0;
}

class BancoRealResultado {
  final abas = <AbaResultado>[];
  int contasCriadas = 0;
  int recorrentesCriados = 0;

  /// Faturas cuja linha não diz qual cartão foi pago: assumi o cartão do mesmo banco que pagou.
  int faturasSemCartao = 0;

  /// Para cada conta corrente: o saldo inicial foi encontrado no bloco "Bancos" da primeira aba?
  final saldoInicialAchado = <String, bool>{};
}

/// A chave `banco|tipo` -> id da conta, a partir dos nomes (sem acento nem caixa).
String _key(String name, SourceTipo tipo) => bankMappingKey(name, tipo);

/// Lê o bloco "Bancos" do topo da aba: nome do banco e o número da coluna ao lado, em centavos **com sinal**.
Map<String, int> lerSaldosDoBloco(SheetGrid grid) {
  final saldos = <String, int>{};
  for (var r = 1; r <= grid.maxRow && r <= 40; r++) {
    for (final col in grid.row(r).keys) {
      final cell = grid.cell(r, col);
      if (cell is! XlsxText || normalizeBankName(cell.value) != 'bancos') continue;
      for (var below = r + 1; below <= r + 10; below++) {
        final nome = grid.cell(below, col);
        final valor = grid.cell(below, col + 1);
        if (nome is! XlsxText) break;
        if (normalizeBankName(nome.value) == 'total') break;
        if (valor is XlsxNumber) saldos[normalizeBankName(nome.value)] = (valor.value * 100).round();
      }
      return saldos;
    }
  }
  return saldos;
}

Future<BancoRealResultado> gerarBancoReal(AppDatabase db, Uint8List planilha, BancoRealConfig config) async {
  final resultado = BancoRealResultado();
  final entries = EntriesRepository(db, now: () => config.hoje);
  final accounts = AccountsRepository(db, entries);
  final settings = SettingsRepository(db, entries);
  final workbook = XlsxWorkbook.open(planilha);

  await settings.setMonthStartDay(config.diaDeVirada);
  if (config.markTourDone) await settings.skipTour();
  if (config.privacyNoticeVersion != null) await settings.markPrivacyNoticeSeen(config.privacyNoticeVersion!);

  // Contas primeiro, depois os cartões (que apontam para a conta dona).
  final ids = <String, int>{};
  for (final spec in config.contas.where((c) => !c.kind.isCard)) {
    ids[_key(spec.name, SourceTipo.debito)] = await accounts.create(name: spec.name, kind: spec.kind);
    resultado.contasCriadas++;
  }
  for (final spec in config.contas.where((c) => c.kind.isCard)) {
    final owner = ids[_key(spec.ownerName!, SourceTipo.debito)];
    if (owner == null) throw StateError('O cartão ${spec.name} aponta para uma conta (${spec.ownerName}) que não existe.');
    ids[_key(spec.name, SourceTipo.credito)] = await accounts.create(
      name: spec.name,
      kind: spec.kind,
      closingDay: spec.closingDay,
      dueDay: spec.dueDay,
      linkedAccountId: owner,
    );
    resultado.contasCriadas++;
  }

  // Lê todas as abas antes de gravar: se alguma não bater com o layout, nada é gravado pela metade.
  final lidas = <String, ParsedSheetData>{};
  final grids = <String, SheetGrid>{};
  for (final aba in config.abas) {
    final grid = workbook.readSheet(aba);
    grids[aba] = grid;
    final locations = locateByHeaders(grid, sheetName: aba);
    final tables = SpreadsheetTables(
      despesasGerais: readTableRows(grid, locations.despesasGerais!.headerRow, locations.despesasGerais!.startCol, despesasGeraisHeader.length),
      entradaDeValor: readTableRows(grid, locations.entradaDeValor!.headerRow, locations.entradaDeValor!.startCol, entradaDeValorHeader.length),
      gastosRecorrentes: locations.gastosRecorrentes == null
          ? const []
          : readTableRows(grid, locations.gastosRecorrentes!.headerRow, locations.gastosRecorrentes!.startCol, despesasGeraisHeader.length),
    );
    lidas[aba] = parseSheet(tables);
  }

  // Mapeamento banco|tipo -> conta. Nome desconhecido para tudo e lista só os nomes de banco.
  int? mapOne(String nome, SourceTipo tipo) {
    final direct = ids[_key(nome, tipo)];
    if (direct != null) return direct;
    const prefix = 'fatura sem cartao · paga por ';
    final normalized = normalizeBankName(nome);
    if (tipo == SourceTipo.credito && normalized.startsWith(prefix)) {
      return ids[bankMappingKey(normalized.substring(prefix.length), SourceTipo.credito)];
    }
    return null;
  }

  final desconhecidos = <String>{};
  final mapped = <String, int>{};
  for (final parsed in lidas.values) {
    for (final (nome, tipo) in parsed.mappingPairs) {
      final id = mapOne(nome, tipo);
      if (id == null) {
        desconhecidos.add('${normalizeBankName(nome)} (${tipo.name})');
      } else {
        mapped[bankMappingKey(nome, tipo)] = id;
      }
    }
  }
  if (desconhecidos.isNotEmpty) {
    throw StateError('Banco sem conta correspondente: ${(desconhecidos.toList()..sort()).join(', ')}. Ajuste a lista de contas.');
  }

  // Saldo inicial: um ajuste por conta corrente, antes de qualquer lançamento.
  if (config.saldoInicialEm != null) {
    final saldos = lerSaldosDoBloco(grids[config.abas.first]!);
    for (final spec in config.contas.where((c) => !c.kind.isCard)) {
      final cents = saldos[normalizeBankName(spec.name)];
      resultado.saldoInicialAchado[spec.name] = cents != null;
      if (cents != null) {
        await entries.adjustBalance(
          accountId: ids[_key(spec.name, SourceTipo.debito)]!,
          target: cents,
          today: config.saldoInicialEm,
        );
      }
    }
  }

  ParsedSheetData? maisRecente;
  for (final aba in config.abas) {
    final parsed = lidas[aba]!;
    final r = AbaResultado(aba);
    final plan = await buildImportPlan(
      parsed: parsed,
      mapped: mapped,
      sheetName: aba,
      isDuplicate: (d) => entries.hasDuplicate(
        accountId: d.accountId,
        toAccountId: d.toAccountId,
        type: d.type,
        description: d.description,
        amountCents: d.amountCents,
        date: d.date,
      ),
    );
    final entrar = plan.rows.where((p) => p.include).toList();
    await entries.saveAll([for (final p in entrar) p.toDraft()]);

    r.linhasLidas = parsed.all.length + parsed.rowErrors.length;
    r.importadas = entrar.length;
    r.erros = parsed.rowErrors.length + plan.errors.length;
    r.duplicatas = plan.rows.where((p) => p.reason == ImportSkipReason.duplicate).length;
    r.suspeitas = plan.rows.where((p) => p.reason == ImportSkipReason.suspiciousDate).length;
    r.deixadasPorEscolha = plan.leftOutByChoice;
    resultado.abas.add(r);
    resultado.faturasSemCartao += parsed.billPayments.where((b) => b.cardUnknown).length;

    final fim = parsed.windowEnd;
    if (fim != null && (maisRecente?.windowEnd == null || fim.isAfter(maisRecente!.windowEnd!))) maisRecente = parsed;
  }

  // Recorrentes: só da aba mais recente, já contando como lançados até hoje (regra da 1.3.1).
  if (maisRecente != null) {
    final templates = await buildRecurrenceTemplates(
      parsed: maisRecente,
      mapped: mapped,
      exists: ({required accountId, required description, required dayOfMonth}) async => false,
    );
    for (final t in templates.where((t) => t.include)) {
      await entries.recurrences.save(
        RecurrenceDraft(
          accountId: t.accountId,
          type: EntryType.expense,
          description: t.description,
          amountCents: t.row.valorCents,
          dayOfMonth: t.dayOfMonth,
          startDate: t.importedDate,
          note: t.row.observacao,
        ),
        generatedThrough: t.generatedThroughFor(config.hoje),
      );
      resultado.recorrentesCriados++;
    }
  }
  return resultado;
}
