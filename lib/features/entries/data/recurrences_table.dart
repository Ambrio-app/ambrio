// O drift le as expressoes de .check() na geracao de codigo; a auto-referencia
// do getter e o padrao documentado dele e nunca executa em runtime.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import '../../accounts/data/accounts_table.dart';
import '../domain/entry_type.dart';

/// Lançamentos que se repetem todo mês (feat 0032): aluguel, assinatura, salário.
///
/// É um **modelo**: o app grava os lançamentos de verdade (tabela `entries`, coluna
/// `recurrence_id`) quando o dia chega. Depois de criado, o lançamento é comum:
/// editar ou excluir um deles não mexe no modelo.
@DataClassName('Recurrence')
class Recurrences extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// RESTRICT: conta com recorrente não pode ser excluída.
  IntColumn get accountId =>
      integer().references(Accounts, #id, onDelete: KeyAction.restrict)();

  /// Só despesa ou entrada (entrada não existe em cartão).
  TextColumn get type => textEnum<EntryType>()();

  TextColumn get description => text().withLength(min: 1, max: 120)();

  /// Sempre positivo; é o [type] que diz se soma ou subtrai.
  IntColumn get amountCents =>
      integer().check(amountCents.isBiggerThanValue(0))();

  /// Dia do mês, de 1 a 31. Em mês mais curto vale o último dia.
  IntColumn get dayOfMonth =>
      integer().check(dayOfMonth.isBetweenValues(1, 31))();

  /// Primeiro dia em que um lançamento pode nascer.
  DateTimeColumn get startDate => dateTime()();

  /// Último dia em que um lançamento pode nascer; nulo = sem fim.
  DateTimeColumn get endDate => dateTime().nullable()();

  /// Falso = pausado (não lança até voltar).
  BoolColumn get active => boolean().withDefault(const Constant(true))();

  /// Vai para a "Observação" de cada lançamento criado.
  TextColumn get note => text().nullable()();

  /// A data do último lançamento criado: daí em diante só nascem os seguintes.
  DateTimeColumn get generatedThrough => dateTime().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
