import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/year_month.dart';
import '../../../core/widgets/tour_step.dart';
import '../../../core/widgets/tour_target.dart';
import '../../accounts/presentation/accounts_providers.dart';
import '../../settings/presentation/settings_providers.dart';
import '../domain/entry_type.dart';
import 'entry_form_fields.dart';
import 'entry_form_logic.dart';
import 'entry_form_model.dart';

/// O corpo do formulário ligado ao [EntryFormModel]: entrega ao [EntryFormFields] (que só desenha)
/// o que o modelo tem e leva de volta ao modelo cada escolha da pessoa.
class EntryFormBody extends ConsumerWidget {
  const EntryFormBody({
    super.key,
    required this.model,
    required this.accounts,
    required this.account,
    required this.toAccount,
    this.competence,
  });

  final EntryFormModel model;
  final List<Account> accounts;
  final Account? account;
  final Account? toAccount;

  /// A fatura (ou mês) em que cai a parcela escolhida, para a prévia das parcelas.
  final YearMonth? competence;

  /// Verdadeiro quando esta tela é a parada atual do tour guiado (feat 0026): sem foco automático
  /// em "Valor", senão o teclado sobe por cima da bolha.
  static bool tourIsHere(WidgetRef ref) =>
      ref.watch(tourEnabledProvider) && ref.watch(tourStepProvider).value == TourAnchor.entryTypeGrid.index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = model;
    return EntryFormFields(
      accounts: accounts,
      account: account,
      toAccount: toAccount,
      balances: ref.watch(accountBalancesProvider).value ?? const {},
      amount: m.amount,
      amountFocus: m.amountFocus,
      interest: m.interest,
      description: m.description,
      note: m.note,
      type: m.type,
      formTypes: m.isEditing && m.type == EntryType.billPayment ? entryFormTypesEditingBill : entryFormTypes,
      date: m.date,
      accountId: m.accountId,
      isEditing: m.isEditing,
      tourIsHere: tourIsHere(ref),
      submitted: m.submitted,
      amountError: m.shownAmountError,
      interestCents: m.interestCents,
      onAmountChanged: () => m.update(() => m.lastSaved = null),
      onTypeSelected: (type) => m.selectType(accounts, type),
      onFromSelected: (id) => m.selectFrom(accounts, id),
      onToSelected: (id) => m.selectTo(accounts, id),
      onCardSelected: (id) => m.selectCard(accounts, id),
      onInterestChanged: () => m.update(() {}),
      competence: competence,
      installments: m.installments,
      currentInstallment: m.currentInstallment,
      onInstallmentsChanged: m.setInstallments,
      onCurrentInstallmentChanged: (k) => m.update(() => m.currentInstallment = k),
      installmentNote: m.isEditing ? installmentNoteOf(m.original) : null,
      onPickDate: () async {
        final picked = await pickEntryDate(context, m.date);
        if (picked != null) m.update(() => m.date = picked);
      },
      // Só digitação do usuário chega aqui (mudar .text por código não chama onChanged): marca a
      // descrição como "dele" e para de sugerir.
      onDescriptionTyped: () => m.update(() => m.descriptionEdited = true),
    );
  }
}
