
import 'package:drift/drift.dart';

import '../../../core/utils/clock.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/year_month.dart';
import '../../accounts/domain/account_kind.dart';
import '../domain/entry_type.dart';
import '../domain/entry_with_account.dart';
import 'entry_balances.dart';
import 'entry_competences.dart';
import 'installments_repository.dart';
import 'recurrences_repository.dart';


/// O que o formulário manda gravar. `id == null` cria; senão, atualiza.
class EntryDraft {
  const EntryDraft({
    this.id,
    required this.accountId,
    this.toAccountId,
    required this.type,
    required this.description,
    required this.amountCents,
    required this.date,
    this.note,
    this.installmentGroupId,
    this.installmentNumber,
    this.installmentCount,
    this.recurrenceId,
  });

  final int? id;

  /// A conta do lançamento. Em transferência, a **origem**.
  final int accountId;

  /// Só em transferência: o destino.
  final int? toAccountId;

  final EntryType type;
  final String description;
  final int amountCents;
  final DateTime date;
  final String? note;

  /// Parcela de uma compra parcelada (feat 0031); quem não é parcela deixa nulo. Ao
  /// **editar** (`id != null`), nulo significa "não mexer" (a parcela continua parcela).
  final String? installmentGroupId;
  final int? installmentNumber;
  final int? installmentCount;

  /// Lançamento criado por um recorrente (feat 0032). Ao **editar**, nulo significa "não mexer".
  final int? recurrenceId;
}

class EntriesRepository {
  // ignore: prefer_initializing_formals
  EntriesRepository(this._db, {Clock now = systemClock}) : _now = now;

  final AppDatabase _db;
  final Clock _now;

  /// Saldos, parcelas e recorrentes vivem em classes próprias; o repositório é a porta de entrada.
  late final EntryBalances balances = EntryBalances(_db, _now);
  late final EntryCompetences _competences = EntryCompetences(_db);
  late final InstallmentsRepository installments = InstallmentsRepository(this, _db, _now);
  late final RecurrencesRepository recurrences = RecurrencesRepository(this, _db, _now);

  /// Lançamentos de um mês de competência, mais recentes primeiro, com a conta e o destino.
  Stream<List<EntryWithAccount>> watchMonth(YearMonth month) {
    final destination = _db.alias(_db.accounts, 'destination');
    final query =
        _db.select(_db.entries).join([
            innerJoin(
              _db.accounts,
              _db.accounts.id.equalsExp(_db.entries.accountId),
            ),
            leftOuterJoin(
              destination,
              destination.id.equalsExp(_db.entries.toAccountId),
            ),
          ])
          ..where(_db.entries.competence.equals(month.key))
          ..orderBy([
            OrderingTerm.desc(_db.entries.date),
            OrderingTerm.desc(_db.entries.id),
          ]);

    return query.watch().map(
      (rows) => [
        for (final row in rows)
          EntryWithAccount(
            row.readTable(_db.entries),
            row.readTable(_db.accounts),
            toAccount: row.readTableOrNull(destination),
          ),
      ],
    );
  }

  Future<Entry?> find(int id) => (_db.select(
    _db.entries,
  )..where((e) => e.id.equals(id))).getSingleOrNull();

  /// Grava o lançamento calculando a competência. Devolve o id.
  ///
  /// Ajustes de saldo não passam por aqui: use [adjustBalance].
  Future<int> save(EntryDraft draft) async {
    if (draft.type.isAdjustment) {
      throw ArgumentError('Ajuste de saldo é criado por adjustBalance.');
    }
    final account = await _account(draft.accountId);

    if (draft.type.hasDestination) {
      await _checkDestination(draft.type, account, draft.toAccountId);
    } else {
      if (draft.toAccountId != null) {
        throw ArgumentError(
          'Só transferência e pagamento de fatura têm destino.',
        );
      }
      if (account.kind.isCard && draft.type == EntryType.income) {
        // Estorno/cashback em cartão ainda não é suportado.
        throw ArgumentError('Cartão só aceita despesa.');
      }
    }

    final date = DateTime(draft.date.year, draft.date.month, draft.date.day);
    final note = draft.note?.trim();
    final companion = EntriesCompanion(
      accountId: Value(draft.accountId),
      toAccountId: Value(draft.toAccountId),
      type: Value(draft.type),
      description: Value(draft.description.trim()),
      amountCents: Value(draft.amountCents),
      date: Value(date),
      note: Value(note == null || note.isEmpty ? null : note),
      installmentGroupId: Value.absentIfNull(draft.installmentGroupId),
      installmentNumber: Value.absentIfNull(draft.installmentNumber),
      installmentCount: Value.absentIfNull(draft.installmentCount),
      recurrenceId: Value.absentIfNull(draft.recurrenceId),
      // Transferência segue a regra da origem — o dinheiro sai de lá.
      competence: Value(
        _competences.of(account, date, await _competences.monthStartDay()).key,
      ),
    );

    final id = draft.id;
    if (id == null) return _db.into(_db.entries).insert(companion);
    await (_db.update(
      _db.entries,
    )..where((e) => e.id.equals(id))).write(companion);
    return id;
  }

  /// Transferência: conta -> outra conta. Pagar fatura: conta -> cartão.
  /// Nos dois casos o dinheiro sai de uma conta, nunca de cartão.
  Future<void> _checkDestination(
    EntryType type,
    Account from,
    int? toAccountId,
  ) async {
    if (from.kind.isCard) {
      throw ArgumentError('O dinheiro sai de uma conta, não de cartão.');
    }
    if (toAccountId == null) throw ArgumentError('Falta o destino.');
    if (toAccountId == from.id) {
      throw ArgumentError('Origem e destino são a mesma conta.');
    }
    final to = await _account(toAccountId); // lança se não existir
    if (type == EntryType.transfer && to.kind.isCard) {
      throw ArgumentError(
        'Transferência é entre contas. Para cartão, use Pagar fatura.',
      );
    }
    if (type == EntryType.billPayment && !to.kind.isCard) {
      throw ArgumentError('Pagar fatura precisa de um cartão como destino.');
    }
  }

  Future<void> delete(int id) =>
      (_db.delete(_db.entries)..where((e) => e.id.equals(id))).go();

  /// Quantos lançamentos existem no total (todos os meses). A home usa para saber
  /// se a pessoa já começou (guia de primeiros passos) e se vale lembrar do backup.
  Stream<int> watchCount() {
    final count = _db.entries.id.count();
    return (_db.selectOnly(_db.entries)..addColumns([count]))
        .map((row) => row.read(count) ?? 0)
        .watchSingle();
  }

  /// Devolve um lançamento excluído, **idêntico** ao que era (mesmo id, data,
  /// competência e criação) — é o "Desfazer" da exclusão. Não recalcula nada:
  /// a linha volta como estava.
  Future<void> restore(Entry entry) =>
      _db.into(_db.entries).insert(entry, mode: InsertMode.insertOrReplace);

  /// Grava vários lançamentos de uma vez — tudo numa transação: ou entram
  /// todos, ou nenhum. Usado pela importação da planilha (feat 0007), que
  /// reaproveita [save] linha a linha para herdar a mesma validação e o
  /// mesmo cálculo de competência de um lançamento manual.
  Future<int> saveAll(List<EntryDraft> drafts) {
    return _db.transaction(() async {
      var count = 0;
      for (final draft in drafts) {
        await save(draft);
        count++;
      }
      return count;
    });
  }

  /// Já existe um lançamento igual a este (mesma conta, tipo, valor,
  /// descrição e data)? Usado pela importação para não duplicar ao
  /// reimportar a mesma aba — a planilha não tem um id estável de linha, só
  /// dá para comparar pelo conteúdo.
  ///
  /// [toAccountId] é o destino de transferência/pagamento de fatura; sem ele,
  /// só casa com lançamento que também não tem destino (despesa, entrada) — duas
  /// transferências do mesmo valor no mesmo dia para contas diferentes não são
  /// duplicata uma da outra.
  Future<bool> hasDuplicate({
    required int accountId,
    int? toAccountId,
    required EntryType type,
    required String description,
    required int amountCents,
    required DateTime date,
  }) async {
    final day = DateTime(date.year, date.month, date.day);
    final query = _db.select(_db.entries)
      ..where(
        (e) =>
            e.accountId.equals(accountId) &
            (toAccountId == null ? e.toAccountId.isNull() : e.toAccountId.equals(toAccountId)) &
            e.type.equalsValue(type) &
            e.description.equals(description.trim()) &
            e.amountCents.equals(amountCents) &
            e.date.equals(day),
      )
      ..limit(1);
    return (await query.get()).isNotEmpty;
  }

  /// Lançamentos que usam a conta — como origem **ou** destino.
  Future<int> countForAccount(int accountId) async {
    final count = _db.entries.id.count();
    final query = _db.selectOnly(_db.entries)
      ..addColumns([count])
      ..where(
        _db.entries.accountId.equals(accountId) |
            _db.entries.toAccountId.equals(accountId),
      );
    return (await query.getSingle()).read(count) ?? 0;
  }

  /// Saldos (ver [EntryBalances]).
  Stream<Map<int, int>> watchBalances({DateTime? today}) => balances.watch(today: today);
  Future<int> balanceOf(int accountId, {DateTime? today}) => balances.of(accountId, today: today);

  /// Ajusta o saldo para bater com o banco, registrando a diferença.
  ///
  /// [target] é o que o usuário vê no banco: o saldo da conta corrente (pode
  /// ser negativo) ou, no cartão, o valor **em aberto**. Devolve a diferença
  /// registrada, em centavos com sinal; 0 quando já batia (nada é gravado).
  Future<int> adjustBalance({
    required int accountId,
    required int target,
    DateTime? today,
  }) async {
    final account = await _account(accountId);
    final now = today ?? _now();
    final date = DateTime(now.year, now.month, now.day);

    // Cartão: "em aberto" é dívida, e dívida é saldo negativo.
    final targetBalance = account.kind.isCard ? -target : target;
    final delta = targetBalance - await balances.of(accountId, today: date);
    if (delta == 0) return 0;

    await _db.into(_db.entries).insert(
      EntriesCompanion.insert(
        accountId: accountId,
        type: delta > 0 ? EntryType.adjustmentIncrease : EntryType.adjustmentDecrease,
        description: 'Ajuste de saldo',
        amountCents: delta.abs(),
        date: date,
        competence: _competences.of(account, date, await _competences.monthStartDay()).key,
      ),
    );
    return delta;
  }

  /// Recalcula a competência depois que um dia de corte mudou (ver [EntryCompetences.recompute]).
  Future<void> recompute({int? accountId, AccountKind? kind}) => _competences.recompute(accountId: accountId, kind: kind);

  Future<Account> _account(int id) =>
      (_db.select(_db.accounts)..where((a) => a.id.equals(id))).getSingle();
}
