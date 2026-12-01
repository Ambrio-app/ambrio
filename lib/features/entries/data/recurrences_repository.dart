import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/clock.dart';
import '../domain/entry_type.dart';
import '../domain/recurrence.dart';
import '../domain/recurrence_with_account.dart';
import 'entries_repository.dart';

/// O que o formulário de recorrente entrega ao repositório.
class RecurrenceDraft {
  const RecurrenceDraft({
    this.id,
    required this.accountId,
    required this.type,
    required this.description,
    required this.amountCents,
    required this.dayOfMonth,
    required this.startDate,
    this.endDate,
    this.note,
  });

  final int? id;
  final int accountId;
  final EntryType type;
  final String description;
  final int amountCents;
  final int dayOfMonth;
  final DateTime startDate;
  final DateTime? endDate;
  final String? note;
}

/// Um lançamento que acabou de nascer de um recorrente.
class GeneratedRecurrence {
  const GeneratedRecurrence(this.description, this.date);

  final String description;
  final DateTime date;
}

/// O que fazer com um recorrente que ficou vários meses sem lançar (feat 0061).
enum BacklogChoice {
  /// Lança todos os meses em atraso.
  all,

  /// Lança só o mais recente e segue dali.
  last,

  /// Não lança nenhum dos atrasados e segue do próximo vencimento.
  skip,
}

/// Um recorrente com [months] meses por lançar de uma vez.
class RecurrenceBacklog {
  const RecurrenceBacklog(this.id, this.description, this.months);

  final int id;
  final String description;
  final int months;
}

/// A partir de quantos meses em atraso o app pergunta antes de lançar (feat 0061).
const int kBacklogAskFrom = 3;

/// Lançamentos recorrentes (feat 0032): guarda os modelos e, quando o dia chega, grava os
/// lançamentos pelo [EntriesRepository] (competência, validação e saldo são os de sempre).
class RecurrencesRepository {
  RecurrencesRepository(this._entries, this._db, this._now);

  final EntriesRepository _entries;
  final AppDatabase _db;
  final Clock _now;

  /// Todos os modelos, por dia do mês, com a conta.
  Stream<List<RecurrenceWithAccount>> watchAll() {
    final query = _db.select(_db.recurrences).join([
      innerJoin(_db.accounts, _db.accounts.id.equalsExp(_db.recurrences.accountId)),
    ])..orderBy([OrderingTerm.asc(_db.recurrences.dayOfMonth), OrderingTerm.asc(_db.recurrences.id)]);
    return query.watch().map(
      (rows) => [
        for (final row in rows) RecurrenceWithAccount(row.readTable(_db.recurrences), row.readTable(_db.accounts)),
      ],
    );
  }

  Future<Recurrence?> find(int id) =>
      (_db.select(_db.recurrences)..where((r) => r.id.equals(id))).getSingleOrNull();

  /// Cria (ou edita, com [RecurrenceDraft.id]) um modelo. Devolve o id.
  ///
  /// Editar não refaz o passado: só valem as datas depois do último lançamento criado.
  ///
  /// [generatedThrough] (só ao criar) diz que as datas até ela já foram lançadas, como quando o
  /// recorrente vem da importação da planilha: o app continua do mês seguinte.
  Future<int> save(RecurrenceDraft draft, {DateTime? generatedThrough}) async {
    if (draft.type != EntryType.expense && draft.type != EntryType.income) {
      throw ArgumentError('Recorrente é despesa ou entrada.');
    }
    final account = await (_db.select(_db.accounts)..where((a) => a.id.equals(draft.accountId))).getSingle();
    if (account.kind.isCard && draft.type == EntryType.income) {
      throw ArgumentError('Cartão só aceita despesa.');
    }
    if (draft.description.trim().isEmpty) throw ArgumentError('Informe a descrição.');
    if (draft.amountCents <= 0) throw ArgumentError('O valor precisa ser maior que zero.');
    if (draft.dayOfMonth < 1 || draft.dayOfMonth > 31) throw ArgumentError('O dia vai de 1 a 31.');
    final start = DateTime(draft.startDate.year, draft.startDate.month, draft.startDate.day);
    final end = draft.endDate == null
        ? null
        : DateTime(draft.endDate!.year, draft.endDate!.month, draft.endDate!.day);
    if (end != null && end.isBefore(start)) throw ArgumentError('O fim não pode ser antes do início.');
    final note = draft.note?.trim();
    final companion = RecurrencesCompanion(
      accountId: Value(draft.accountId),
      type: Value(draft.type),
      description: Value(draft.description.trim()),
      amountCents: Value(draft.amountCents),
      dayOfMonth: Value(draft.dayOfMonth),
      startDate: Value(start),
      endDate: Value(end),
      note: Value(note == null || note.isEmpty ? null : note),
    );
    final id = draft.id;
    if (id == null) {
      return _db.into(_db.recurrences).insert(
        companion.copyWith(
          generatedThrough: Value(
            generatedThrough == null ? null : DateTime(generatedThrough.year, generatedThrough.month, generatedThrough.day),
          ),
        ),
      );
    }
    await (_db.update(_db.recurrences)..where((r) => r.id.equals(id))).write(companion);
    return id;
  }

  /// Já existe um recorrente igual? (mesma descrição, sem diferenciar maiúsculas, mesma conta e mesmo dia.)
  Future<bool> exists({required int accountId, required String description, required int dayOfMonth}) async {
    final rows = await (_db.select(_db.recurrences)
          ..where((r) => r.accountId.equals(accountId) & r.dayOfMonth.equals(dayOfMonth)))
        .get();
    final wanted = description.trim().toLowerCase();
    return rows.any((r) => r.description.trim().toLowerCase() == wanted);
  }

  /// Pausa ou volta a lançar. Ao voltar, o que venceu durante a pausa **não** é lançado
  /// de uma vez: o marco de "já lançado" avança até o último dia vencido antes de voltar.
  Future<void> setActive(int id, bool active) async {
    final row = await find(id);
    if (row == null) return;
    DateTime? through = row.generatedThrough;
    if (active && !row.active) {
      final missed = recurrenceDueDates(
        dayOfMonth: row.dayOfMonth,
        startDate: row.startDate,
        endDate: row.endDate,
        generatedThrough: row.generatedThrough,
        today: _now(),
      );
      if (missed.isNotEmpty) through = missed.last;
    }
    await (_db.update(_db.recurrences)..where((r) => r.id.equals(id))).write(
      RecurrencesCompanion(active: Value(active), generatedThrough: Value(through)),
    );
  }

  /// Exclui o modelo. Os lançamentos que ele já criou ficam como estão.
  Future<void> delete(int id) => (_db.delete(_db.recurrences)..where((r) => r.id.equals(id))).go();

  /// Quantos modelos usam a conta (a conta com recorrente não pode ser excluída).
  Future<int> countForAccount(int accountId) async {
    final count = _db.recurrences.id.count();
    final query = _db.selectOnly(_db.recurrences)
      ..addColumns([count])
      ..where(_db.recurrences.accountId.equals(accountId));
    return (await query.getSingle()).read(count) ?? 0;
  }

  /// Os recorrentes que lançariam [minMonths] meses ou mais de uma vez só: o app pergunta antes (feat 0061).
  Future<List<RecurrenceBacklog>> backlog({int minMonths = kBacklogAskFrom}) async {
    final today = _now();
    final models = await (_db.select(_db.recurrences)..where((r) => r.active.equals(true))).get();
    return [
      for (final model in models)
        if (_dueDates(model, today) case final dates when dates.length >= minMonths)
          RecurrenceBacklog(model.id, model.description, dates.length),
    ];
  }

  List<DateTime> _dueDates(Recurrence model, DateTime today) => recurrenceDueDates(
    dayOfMonth: model.dayOfMonth,
    startDate: model.startDate,
    endDate: model.endDate,
    generatedThrough: model.generatedThrough,
    today: today,
  );

  /// Grava os lançamentos que já deviam existir até hoje. Pode rodar quantas vezes quiser:
  /// cada data nasce uma vez só, e o que a pessoa excluir não volta. Para um recorrente com muitos meses
  /// em atraso, [choices] diz o que fazer (sem escolha, lança todos, como sempre).
  Future<List<GeneratedRecurrence>> generateDue({Map<int, BacklogChoice> choices = const {}}) {
    final today = _now();
    return _db.transaction(() async {
      final models = await (_db.select(_db.recurrences)..where((r) => r.active.equals(true))).get();
      final created = <GeneratedRecurrence>[];
      for (final model in models) {
        final due = _dueDates(model, today);
        if (due.isEmpty) continue;
        final choice = choices[model.id] ?? BacklogChoice.all;
        final dates = choice == BacklogChoice.last ? [due.last] : (choice == BacklogChoice.skip ? const <DateTime>[] : due);
        for (final date in dates) {
          await _entries.save(
            EntryDraft(
              accountId: model.accountId,
              type: model.type,
              description: model.description,
              amountCents: model.amountCents,
              date: date,
              note: model.note,
              recurrenceId: model.id,
            ),
          );
          created.add(GeneratedRecurrence(model.description, date));
        }
        await (_db.update(_db.recurrences)..where((r) => r.id.equals(model.id))).write(
          RecurrencesCompanion(generatedThrough: Value(due.last)),
        );
      }
      return created;
    });
  }

  /// O que ainda vai cair neste mês, em centavos: despesas e entradas separadas
  /// (a Situação mostra o que vai sair).
  Stream<({int expenses, int incomes})> watchUpcomingThisMonth() {
    return _db.select(_db.recurrences).watch().map((rows) {
      var expenses = 0;
      var incomes = 0;
      for (final r in rows) {
        if (!r.active) continue;
        final upcoming = recurrenceUpcomingInMonth(
          dayOfMonth: r.dayOfMonth,
          startDate: r.startDate,
          endDate: r.endDate,
          generatedThrough: r.generatedThrough,
          today: _now(),
        );
        if (upcoming.isEmpty) continue;
        if (r.type == EntryType.expense) {
          expenses += r.amountCents;
        } else {
          incomes += r.amountCents;
        }
      }
      return (expenses: expenses, incomes: incomes);
    });
  }
}
