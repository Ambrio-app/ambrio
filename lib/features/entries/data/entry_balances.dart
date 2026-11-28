import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/clock.dart';

/// Os saldos de cada conta e cartão: uma consulta só, somada no SQL (depois da importação da
/// planilha são milhares de linhas). Vive à parte do [EntriesRepository] porque é uma
/// responsabilidade própria (ler saldos) e a regra de data (só o que já aconteceu) é dela.
class EntryBalances {
  EntryBalances(this._db, this._now);

  final AppDatabase _db;
  final Clock _now;

  /// Saldo de cada conta, em centavos, com sinal, até [today] (inclusive).
  ///
  /// Uma fórmula só para conta e cartão:
  /// `+ entradas + ajustes de aumento + transferências/pagamentos que chegam`
  /// `- despesas - ajustes de redução - transferências/pagamentos que saem`.
  /// No cartão o resultado fica negativo (é dívida); a tela mostra o oposto
  /// como "em aberto" (ou, se for positivo, como crédito).
  ///
  /// Lançamento com data futura não entra. [today] é fixado na hora de assinar o
  /// Stream — app aberto virando a meia-noite só atualiza na próxima mudança.
  Stream<Map<int, int>> watch({DateTime? today}) => _query(today).watch().map(_toMap);

  Future<int> of(int accountId, {DateTime? today}) async => _toMap(await _query(today).get())[accountId] ?? 0;

  Selectable<QueryRow> _query(DateTime? today) {
    final now = today ?? _now();
    final cutoff = Variable<DateTime>(DateTime(now.year, now.month, now.day));
    return _db.customSelect(
      '''
      SELECT a.id AS account_id,
        COALESCE((
          SELECT SUM(CASE e.type
            WHEN 'income'             THEN  e.amount_cents
            WHEN 'adjustmentIncrease' THEN  e.amount_cents
            WHEN 'expense'            THEN -e.amount_cents
            WHEN 'adjustmentDecrease' THEN -e.amount_cents
            WHEN 'transfer'           THEN -e.amount_cents
            WHEN 'billPayment'        THEN -e.amount_cents
            ELSE 0 END)
          FROM entries e WHERE e.account_id = a.id AND e.date <= ?1
        ), 0)
        + COALESCE((
          SELECT SUM(e.amount_cents) FROM entries e
          WHERE e.to_account_id = a.id
            AND e.type IN ('transfer', 'billPayment')
            AND e.date <= ?1
        ), 0) AS balance
      FROM accounts a
      ''',
      variables: [cutoff],
      readsFrom: {_db.entries, _db.accounts},
    );
  }

  Map<int, int> _toMap(List<QueryRow> rows) => {
    for (final row in rows) row.read<int>('account_id'): row.read<int>('balance'),
  };
}
