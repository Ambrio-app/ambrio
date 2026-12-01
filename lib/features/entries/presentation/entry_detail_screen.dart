import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/repositories.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/money_text.dart';
import '../../accounts/presentation/account_label.dart';
import '../../accounts/presentation/accounts_providers.dart';
import '../domain/entry_type.dart';
import 'entry_detail_rows.dart';
import 'entry_form_logic.dart';
import 'entry_form_screen.dart';
import 'recurrences_screen.dart';

/// Detalhe de um lançamento (feat 0061): tudo o que se sabe dele, só para ler. Tocar na lista abre esta
/// tela; o botão Editar leva ao formulário, e Excluir fica aqui com o Desfazer de sempre.
class EntryDetailScreen extends ConsumerStatefulWidget {
  const EntryDetailScreen({super.key, required this.entryId});

  static const String pattern = '/lancamento/:id/detalhe';
  static String pathFor(int id) => '/lancamento/$id/detalhe';

  final int entryId;

  @override
  ConsumerState<EntryDetailScreen> createState() => _EntryDetailScreenState();
}

class _EntryDetailScreenState extends ConsumerState<EntryDetailScreen> {
  Entry? _entry;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final entry = await ref.read(entriesRepositoryProvider).find(widget.entryId);
    if (!mounted) return;
    if (entry == null) {
      context.pop(); // excluído em outro lugar
      return;
    }
    setState(() {
      _entry = entry;
      _loaded = true;
    });
  }

  Future<void> _edit() async {
    await context.push(EntryFormScreen.editPath(widget.entryId));
    if (mounted) await _load(); // o que foi editado já aparece aqui
  }

  @override
  Widget build(BuildContext context) {
    final entry = _entry;
    final accounts = ref.watch(accountsProvider).value ?? const <Account>[];
    final startDay = ref.watch(monthStartDayProvider).value;
    final theme = Theme.of(context);

    if (!_loaded || entry == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Lançamento')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    Account? byId(int? id) => accounts.where((a) => a.id == id).firstOrNull;
    final account = byId(entry.accountId);
    final toAccount = byId(entry.toAccountId);
    final adjustment = entry.type.isAdjustment;
    final sign = switch (entry.type) {
      EntryType.income || EntryType.adjustmentIncrease => '+ ',
      EntryType.adjustmentDecrease => '− ',
      _ => '',
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(adjustment ? 'Ajuste de saldo' : 'Lançamento'),
        actions: [
          const BalancesEyeButton(),
          IconButton(
            tooltip: 'Excluir lançamento',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => deleteEntryWithUndo(context, ref.read(entriesRepositoryProvider), entry),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Text(entry.description, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          MoneyText(entry.amountCents, prefix: sign, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 16),
          DetailRow(label: 'Tipo', value: entry.type.label),
          DetailRow(label: entry.type.hasDestination ? 'De' : 'Conta', value: account == null ? '?' : accountLabel(account, all: accounts)),
          if (entry.type.hasDestination)
            DetailRow(label: 'Para', value: toAccount == null ? '?' : accountLabel(toAccount, all: accounts)),
          DetailRow(label: 'Data', value: Formatters.date(entry.date)),
          if (!adjustment && account != null && startDay != null)
            DetailRow(label: 'Mês', value: _month(entry, account, startDay)),
          if (entry.installmentCount != null)
            DetailRow(label: 'Parcela', value: '${entry.installmentNumber} de ${entry.installmentCount}'),
          if (entry.recurrenceId != null)
            DetailRow(
              label: 'Origem',
              value: 'Recorrente (lançado sozinho)',
              onTap: () => context.push(RecurrencesScreen.path),
            ),
          if (entry.note case final note? when note.trim().isNotEmpty) DetailRow(label: 'Observação', value: note),
          DetailRow(label: 'Criado em', value: Formatters.date(entry.createdAt)),
          if (adjustment) ...[
            const SizedBox(height: 16),
            Text(
              'Ajustes são criados em Contas e cartões → conta → Ajustar saldo, para o saldo do app bater com o do banco. '
              'Para desfazer, exclua.',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
          if (entry.installmentCount != null || entry.recurrenceId != null) ...[
            const SizedBox(height: 16),
            Text(
              originNoteOf(entry) ?? '',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
      floatingActionButton: adjustment
          ? null
          : FloatingActionButton.extended(
              onPressed: _edit,
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Editar'),
            ),
    );
  }

  String _month(Entry entry, Account account, int startDay) => entryCompetence(account, startDay, entry.date).label;
}
