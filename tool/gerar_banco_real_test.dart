// Casca do gerador do banco real (feat 0062). Roda como teste porque o banco do app depende do Flutter:
//
//   AMBRIO_REAL_CONFIG=_local/jason/real/config.json flutter test tool/gerar_banco_real_test.dart
//
// O JSON de configuração fica em `_local/` (fora do git) e diz a planilha, a saída, as contas e os dias.
// Só imprime CONTAGENS: nenhum valor, descrição ou saldo chega à tela.
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'package:ambrio/core/database/app_database.dart';
import 'package:ambrio/features/accounts/domain/account_kind.dart';
import 'package:ambrio/features/settings/data/backup_service.dart';
import 'package:ambrio/features/settings/domain/privacy_text.dart' show kPrivacyVersion;
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'gerar_banco_real_lib.dart';

DateTime _date(String iso) => DateTime.parse(iso);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('gera o banco real a partir da planilha', () async {
    final configPath = Platform.environment['AMBRIO_REAL_CONFIG'];
    if (configPath == null || !File(configPath).existsSync()) {
      fail('Defina AMBRIO_REAL_CONFIG com o caminho do JSON de configuração (em _local/, fora do git).');
    }
    final json = jsonDecode(File(configPath).readAsStringSync()) as Map<String, dynamic>;
    final planilha = File(json['planilha'] as String);
    final saida = File(json['saida'] as String);

    final contas = [
      for (final c in json['contas'] as List)
        ContaSpec(
          c['nome'] as String,
          (c['tipo'] as String) == 'cartao' ? AccountKind.creditCard : AccountKind.checking,
          closingDay: c['fecha'] as int?,
          dueDay: c['vence'] as int?,
          ownerName: c['dono'] as String?,
        ),
    ];
    final config = BancoRealConfig(
      contas: contas,
      abas: [for (final a in json['abas'] as List) a as String],
      diaDeVirada: json['diaDeVirada'] as int,
      hoje: _date(json['hoje'] as String),
      saldoInicialEm: json['saldoInicialEm'] == null ? null : _date(json['saldoInicialEm'] as String),
      privacyNoticeVersion: kPrivacyVersion,
    );

    if (saida.existsSync()) saida.deleteSync();
    final db = AppDatabase(NativeDatabase(saida));
    final r = await gerarBancoReal(db, planilha.readAsBytesSync(), config);

    final integridade = await db.customSelect('PRAGMA integrity_check').getSingle();
    final versao = await db.customSelect('PRAGMA user_version').getSingle();
    final todos = await db.select(db.entries).get();
    final lancamentos = todos.length;
    final porMes = <int, int>{};
    for (final e in todos) {
      porMes[e.competence] = (porMes[e.competence] ?? 0) + 1;
    }
    await db.close();

    print('--- banco real gerado (só contagens) ---');
    print('contas e cartões criados: ${r.contasCriadas}');
    for (final a in r.abas) {
      print(
        '${a.nome.padRight(14)} lidas ${a.linhasLidas.toString().padLeft(3)} | importadas ${a.importadas.toString().padLeft(3)} '
        '| erros ${a.erros} | duplicatas ${a.duplicatas} | datas suspeitas ${a.suspeitas} | por escolha ${a.deixadasPorEscolha}',
      );
    }
    print('lançamentos no banco (com ajustes de saldo): $lancamentos');
    print('lançamentos por mês de competência: ${(porMes.entries.toList()..sort((x, y) => x.key.compareTo(y.key))).map((e) => '${e.key}=${e.value}').join(' ')}');
    print('recorrentes criados: ${r.recorrentesCriados}');
    print('faturas sem cartão (assumi o cartão do mesmo banco): ${r.faturasSemCartao}');
    print('saldo inicial achado no bloco "Bancos": ${r.saldoInicialAchado.entries.map((e) => '${e.key}=${e.value ? 'sim' : 'NÃO'}').join(', ')}');
    // O mesmo conferidor que o app usa ao escolher o arquivo em Restaurar.
    final inspecao = await BackupService(
      databaseFile: () async => saida,
      workDir: () async => saida.parent,
      currentSchemaVersion: AppDatabase.currentSchemaVersion,
    ).inspect(saida.readAsBytesSync());
    print('conferência do Restaurar do app: ${inspecao is BackupValid ? 'arquivo válido (schema ${inspecao.schemaVersion})' : 'RECUSADO: ${(inspecao as BackupInvalid).reason}'}');
    expect(inspecao, isA<BackupValid>());
    print('integrity_check: ${integridade.data.values.first} | user_version: ${versao.data.values.first} | arquivo: ${saida.lengthSync()} bytes');
    expect(integridade.data.values.first, 'ok');
  });
}
