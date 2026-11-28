import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/clock.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/repositories.dart';
import '../../../core/utils/cents_input_formatter.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/year_month.dart';
import '../../accounts/presentation/accounts_providers.dart';
import '../data/entries_repository.dart';
import '../domain/entry_type.dart';
import 'adjustment_entry_view.dart';
import 'entry_form_body.dart';
import 'entry_form_footer.dart';
import 'entry_form_logic.dart';
import 'entry_form_model.dart';
import 'entry_money_rule.dart';
import 'entry_persistence.dart';
import 'month_providers.dart';

/// Criar ou editar um lançamento.
///
/// O valor vem primeiro e com foco: é o que se sabe na hora de lançar. Embaixo
/// fica o aviso `Vai para: dezembro de 2025`, para a regra de virada nunca ser
/// surpresa. O estado e as regras de escolha ficam no [EntryFormModel]; a tela monta, grava e exclui.
class EntryFormScreen extends ConsumerStatefulWidget {
  const EntryFormScreen({super.key, this.entryId});

  static const String newPath = '/lancamento/novo';
  static const String editPattern = '/lancamento/:id';
  static String editPath(int id) => '/lancamento/$id';

  final int? entryId;

  @override
  ConsumerState<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends ConsumerState<EntryFormScreen> {
  late final EntryFormModel _m = EntryFormModel(
    isEditing: widget.entryId != null,
    today: DateUtils.dateOnly(ref.read(clockProvider)()),
  );

  @override
  void initState() {
    super.initState();
    if (_m.isEditing) _load(widget.entryId!);
  }

  Future<void> _load(int id) async {
    _m.update(() => _m.loading = true);
    final entry = await ref.read(entriesRepositoryProvider).find(id);
    if (!mounted) return;
    if (entry == null) {
      context.pop(); // excluído em outro lugar
      return;
    }
    _m.load(entry);
  }

  @override
  void dispose() {
    _m.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: _m, builder: (context, _) => _form(context));

  Widget _form(BuildContext context) {
    final accounts = ref.watch(accountsProvider).value ?? const <Account>[];
    final startDay = ref.watch(monthStartDayProvider).value;
    final m = _m;

    final hasDestination = m.type.hasDestination;

    // Com uma conta só, não faz sentido obrigar a escolher.
    if (!m.isEditing && !hasDestination && m.accountId == null && accounts.length == 1) {
      m.accountId = accounts.single.id;
    }
    var account = accounts.where((a) => a.id == m.accountId).firstOrNull;
    // Transferência e pagamento de fatura saem de conta: cartão como origem não vale.
    if (hasDestination && account != null && account.kind.isCard) {
      account = null;
    }
    if (!hasDestination && account != null && account.kind.isCard) {
      m.type = EntryType.expense;
    }

    final toAccount = resolveToAccount(m.type, accounts, m.toAccountId, account);

    // O mês segue a conta de origem, também na transferência e no pagamento.
    final competence = (account == null || startDay == null) ? null : entryCompetence(account, startDay, m.date);

    final adjustment = m.adjustment;
    if (adjustment != null) {
      return AdjustmentEntryView(
        entry: adjustment,
        account: accounts.where((a) => a.id == adjustment.accountId).firstOrNull,
        onDelete: m.saving ? null : _deleteWithUndo,
      );
    }

    void save({bool andNew = false}) => _save(account, toAccount, competence, accounts, andNew: andNew);

    return Scaffold(
      appBar: AppBar(
        title: Text(m.isEditing ? 'Editar lançamento' : 'Novo lançamento'),
        actions: [
          if (m.isEditing)
            IconButton(
              tooltip: 'Excluir lançamento',
              icon: const Icon(Icons.delete_outline),
              onPressed: m.saving ? null : _deleteWithUndo,
            ),
        ],
      ),
      // Rodapé dentro do body, e não em bottomNavigationBar: o body encolhe quando o teclado abre, o
      // bottomNavigationBar fica atrás dele. Assim o Salvar sobe junto com o teclado e nunca fica escondido.
      body: m.loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: EntryFormBody(model: m, accounts: accounts, account: account, toAccount: toAccount, competence: competence),
                ),
                EntryFormFooter(
                  competence: competence,
                  onSave: m.saving ? null : save,
                  // Lançar vários seguidos: só ao criar (editar volta à lista).
                  onSaveAndNew: m.saving || m.isEditing ? null : () => save(andNew: true),
                  showSaveAndNew: !m.isEditing,
                  lastSaved: m.lastSaved,
                ),
              ],
            ),
    );
  }

  Future<void> _save(
    Account? account,
    Account? toAccount,
    YearMonth? competence,
    List<Account> accounts, {
    bool andNew = false,
  }) async {
    final m = _m;
    m.update(() => m.submitted = true);
    final cents = CentsInputFormatter.parse(m.amount.text);
    final hasDestination = m.type.hasDestination;
    if (account == null || (hasDestination && toAccount == null) || cents == 0 || m.description.text.trim().isEmpty) {
      return;
    }

    final blocked = await entryMoneyRuleReason(
      repo: ref.read(entriesRepositoryProvider),
      type: m.type,
      date: m.date,
      original: m.original,
      account: account,
      toAccount: toAccount,
      cents: cents,
      interestCents: m.interestCents,
    );
    if (blocked != null) {
      if (!mounted) return;
      m.update(() {
        m.amountError = blocked;
        m.amountErrorFor = m.situation;
      });
      return;
    }

    m.update(() => m.saving = true);
    try {
      final draft = EntryDraft(
        id: widget.entryId,
        accountId: account.id,
        toAccountId: hasDestination ? toAccount!.id : null,
        type: m.type,
        description: m.description.text,
        amountCents: cents,
        date: m.date,
        note: m.note.text,
      );
      // Compra parcelada: uma parcela por fatura (só ao criar despesa no cartão).
      final splitting = !m.isEditing && m.type == EntryType.expense && account.kind.isCard && m.installments > 1;
      await saveEntryWithInterest(
        ref.read(entriesRepositoryProvider),
        draft,
        interestCents: m.interestCents,
        cardId: toAccount?.id,
        installments: splitting ? m.installments : 1,
        currentInstallment: m.currentInstallment,
      );
      // Leva a tela do mês para onde o lançamento foi parar: reforça a regra de virada em vez de o
      // lançamento "sumir" do mês que estava aberto.
      if (competence != null) {
        ref.read(selectedMonthProvider.notifier).select(competence);
      }
      if (!mounted) return;
      if (andNew) {
        // Confirmação no rodapé, e não num SnackBar: o SnackBar cobriria o próprio botão "Salvar e novo"
        // bem quando se quer tocar nele de novo.
        final saved =
            'Salvo: ${draft.description.trim()} · ${Formatters.money(cents)}'
            '${splitting ? ' em ${m.installments}x' : ''}';
        m.resetForNext(accounts);
        m.update(() => m.lastSaved = saved);
        m.amountFocus.requestFocus();
      } else {
        context.pop();
      }
    } catch (e) {
      if (!mounted) return;
      m.update(() => m.saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Não foi possível salvar: $e')));
    }
  }

  Future<void> _deleteWithUndo() async {
    final entry = _m.original;
    if (entry == null) return;
    await deleteEntryWithUndo(context, ref.read(entriesRepositoryProvider), entry);
  }
}
