import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/year_month.dart';
import '../../accounts/domain/account_kind.dart';
import '../domain/competence.dart';

/// O mês (competência) de cada lançamento: a **única porta** para essa conta (dia de corte do mês
/// e, no cartão, a regra do dia do fechamento). Quem grava um lançamento pede o mês aqui, e quem
/// muda um dia de corte manda [recompute] reajustar o que já existe. Nunca recalcule por fora.
class EntryCompetences {
  EntryCompetences(this._db);

  final AppDatabase _db;

  /// O mês de um lançamento em [account]: dia de corte + (no cartão) a regra do dia do fechamento.
  YearMonth of(Account account, DateTime date, int monthStartDay) => competenceForAccount(
    date: date,
    kind: account.kind,
    closingDay: account.closingDay,
    closingDayInCurrent: account.closingDayInCurrent,
    monthStartDay: monthStartDay,
  );

  /// O dia em que o mês começa (configuração do app).
  Future<int> monthStartDay() async => (await _db.select(_db.appSettings).getSingle()).monthStartDay;

  /// Recalcula a competência depois que um dia de corte mudou.
  ///
  /// Filtra por [accountId] (mudou o fechamento de um cartão) ou por [kind] (mudou o dia de virada,
  /// que vale para todas as contas correntes). Só grava as linhas cujo mês de fato mudou.
  Future<void> recompute({int? accountId, AccountKind? kind}) {
    return _db.transaction(() async {
      final startDay = await monthStartDay();
      final query = _db.select(_db.entries).join([
        innerJoin(_db.accounts, _db.accounts.id.equalsExp(_db.entries.accountId)),
      ]);
      if (accountId != null) query.where(_db.entries.accountId.equals(accountId));
      if (kind != null) query.where(_db.accounts.kind.equalsValue(kind));

      for (final row in await query.get()) {
        final entry = row.readTable(_db.entries);
        final account = row.readTable(_db.accounts);
        final competence = of(account, entry.date, startDay).key;
        if (competence == entry.competence) continue;
        await (_db.update(_db.entries)..where((e) => e.id.equals(entry.id))).write(
          EntriesCompanion(competence: Value(competence)),
        );
      }
    });
  }
}
