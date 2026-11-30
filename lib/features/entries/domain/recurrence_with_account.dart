import '../../../core/database/app_database.dart';

/// Um recorrente com a conta (ou cartão) onde ele lança.
class RecurrenceWithAccount {
  const RecurrenceWithAccount(this.recurrence, this.account);

  final Recurrence recurrence;
  final Account account;
}
