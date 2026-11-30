import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/repositories.dart';
import '../../../core/utils/cents_input_formatter.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/formatters.dart';
import '../../accounts/presentation/accounts_providers.dart';
import '../data/recurrences_repository.dart';
import '../domain/entry_type.dart';
import '../domain/recurrence.dart';
import 'entry_account_chips.dart';
import 'entry_amount_field.dart';
import 'recurrence_dates_fields.dart';
import 'recurrence_sync.dart';

/// Criar ou editar um recorrente (feat 0032).
///
/// O app lança sozinho, no dia, um lançamento comum com estes dados. Editar o recorrente vale
/// para os próximos; o que já foi lançado não muda.
class RecurrenceFormScreen extends ConsumerStatefulWidget {
  const RecurrenceFormScreen({super.key, this.recurrenceId});

  static const String newPath = '/recorrentes/novo';
  static const String editPattern = '/recorrentes/:id';
  static String editPath(int id) => '/recorrentes/$id';

  final int? recurrenceId;

  @override
  ConsumerState<RecurrenceFormScreen> createState() => _RecurrenceFormScreenState();
}

class _RecurrenceFormScreenState extends ConsumerState<RecurrenceFormScreen> {
  final _amount = TextEditingController();
  final _amountFocus = FocusNode();
  final _description = TextEditingController();
  final _note = TextEditingController();

  EntryType _type = EntryType.expense;
  int? _accountId;
  int _day = 5;
  late DateTime _start;
  DateTime? _end;
  bool _active = true;
  bool _loading = false;
  bool _saving = false;
  bool _submitted = false;

  bool get _isEditing => widget.recurrenceId != null;

  @override
  void initState() {
    super.initState();
    final today = ref.read(clockProvider)();
    _start = DateTime(today.year, today.month, today.day);
    _day = today.day;
    if (_isEditing) _load(widget.recurrenceId!);
  }

  Future<void> _load(int id) async {
    setState(() => _loading = true);
    final r = await ref.read(entriesRepositoryProvider).recurrences.find(id);
    if (!mounted) return;
    if (r == null) {
      context.pop();
      return;
    }
    setState(() {
      _type = r.type;
      _accountId = r.accountId;
      _day = r.dayOfMonth;
      _start = r.startDate;
      _end = r.endDate;
      _active = r.active;
      _amount.text = CentsInputFormatter.format(r.amountCents);
      _description.text = r.description;
      _note.text = r.note ?? '';
      _loading = false;
    });
  }

  @override
  void dispose() {
    _amount.dispose();
    _amountFocus.dispose();
    _description.dispose();
    _note.dispose();
    super.dispose();
  }

  int get _cents => CentsInputFormatter.parse(_amount.text);

  DateTime get _today {
    final t = ref.read(clockProvider)();
    return DateTime(t.year, t.month, t.day);
  }

  String? get _amountError => _submitted && _cents <= 0 ? 'Informe o valor' : null;
  String? get _descriptionError => _submitted && _description.text.trim().isEmpty ? 'Informe a descrição' : null;
  String? get _accountError => _submitted && _accountId == null ? 'Escolha a conta ou o cartão' : null;

  /// O início não pode ser mais antigo que o que o app recupera de uma vez.
  String? get _startError {
    final limit = DateTime(_today.year, _today.month - kMaxRecurrenceBacklogMonths, _today.day);
    return _start.isBefore(limit) ? 'O início pode ser de até $kMaxRecurrenceBacklogMonths meses atrás' : null;
  }

  String? get _endError => _end != null && _end!.isBefore(_start) ? 'O fim não pode ser antes do início' : null;

  Future<void> _pick(DateTime initial, ValueChanged<DateTime> onPicked) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) setState(() => onPicked(picked));
  }

  Future<void> _save() async {
    setState(() => _submitted = true);
    if (_cents <= 0 || _description.text.trim().isEmpty || _accountId == null) return;
    if (_startError != null || _endError != null) return;

    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final repo = ref.read(entriesRepositoryProvider);
    try {
      await repo.recurrences.save(
        RecurrenceDraft(
          id: widget.recurrenceId,
          accountId: _accountId!,
          type: _type,
          description: _description.text,
          amountCents: _cents,
          dayOfMonth: _day,
          startDate: _start,
          endDate: _end,
          note: _note.text,
        ),
      );
      if (_isEditing) await repo.recurrences.setActive(widget.recurrenceId!, _active);
      // Início no passado: os lançamentos que já venceram nascem agora.
      final created = await repo.recurrences.generateDue();
      if (!mounted) return;
      router.pop();
      if (created.isNotEmpty) messenger.showSnackBar(SnackBar(content: Text(generatedMessage(created))));
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text('Não foi possível salvar: $e')));
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir o recorrente?'),
        content: const Text('Os lançamentos que ele já criou continuam.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Excluir')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await ref.read(entriesRepositoryProvider).recurrences.delete(widget.recurrenceId!);
    if (mounted) context.pop();
  }

  /// "Primeiro lançamento: 05/12/2026" e, se o início é no passado, quantos nascem agora.
  String get _preview {
    final first = firstRecurrenceDate(dayOfMonth: _day, startDate: _start);
    final due = recurrenceDueDates(dayOfMonth: _day, startDate: _start, endDate: _end, today: _today);
    if (_isEditing) return 'Os próximos lançamentos caem no dia $_day de cada mês.';
    if (due.isEmpty) return 'Primeiro lançamento: ${Formatters.date(first)}.';
    if (due.length == 1) return 'Ao salvar, 1 lançamento de ${Formatters.date(due.first)} será criado.';
    return 'Ao salvar, ${Formatters.count(due.length, 'lançamento', 'lançamentos')} '
        'de ${Formatters.date(due.first)} até ${Formatters.date(due.last)} '
        '${due.length == 1 ? 'será criado' : 'serão criados'}.';
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsProvider).value ?? const [];
    final theme = Theme.of(context);
    final chosen = [for (final a in accounts) if (a.id == _accountId) a];
    final isCard = chosen.isNotEmpty && chosen.first.kind.isCard;
    final options = _type == EntryType.income ? [for (final a in accounts) if (!a.kind.isCard) a] : accounts;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar recorrente' : 'Novo recorrente'),
        actions: [
          if (_isEditing)
            IconButton(tooltip: 'Excluir recorrente', icon: const Icon(Icons.delete_outline), onPressed: _delete),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                EntryAmountField(
                  controller: _amount,
                  focusNode: _amountFocus,
                  autofocus: !_isEditing,
                  errorText: _amountError,
                  onChanged: () => setState(() {}),
                ),
                const SizedBox(height: 16),
                SegmentedButton<EntryType>(
                  segments: [
                    const ButtonSegment(value: EntryType.expense, label: Text('Despesa')),
                    ButtonSegment(value: EntryType.income, label: const Text('Entrada'), enabled: !isCard),
                  ],
                  selected: {_type},
                  onSelectionChanged: (s) => setState(() {
                    _type = s.first;
                    if (_type == EntryType.income && isCard) _accountId = null;
                  }),
                ),
                const SizedBox(height: 16),
                EntryAccountChips(
                  label: _type == EntryType.income ? 'Conta' : 'Onde',
                  options: options,
                  allAccounts: accounts,
                  selected: _accountId,
                  onSelect: (id) => setState(() => _accountId = id),
                ),
                if (_accountError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(_accountError!, style: TextStyle(color: theme.colorScheme.error)),
                  ),
                const SizedBox(height: 16),
                TextField(
                  controller: _description,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: 120,
                  decoration: InputDecoration(labelText: 'Descrição', errorText: _descriptionError),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  initialValue: _day,
                  decoration: const InputDecoration(labelText: 'Todo dia'),
                  items: [for (var d = 1; d <= 31; d++) DropdownMenuItem(value: d, child: Text('$d'))],
                  onChanged: (d) => setState(() => _day = d ?? _day),
                ),
                if (_day > 28)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Em meses sem o dia $_day, vale o último dia do mês.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                const SizedBox(height: 16),
                RecurrenceDatesFields(
                  start: _start,
                  end: _end,
                  startError: _startError,
                  endError: _endError,
                  onPickStart: () => _pick(_start, (d) => _start = d),
                  onPickEnd: () => _pick(_end ?? _start, (d) => _end = d),
                  onClearEnd: () => setState(() => _end = null),
                ),
                const SizedBox(height: 12),
                Text(_preview, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 16),
                TextField(
                  controller: _note,
                  decoration: const InputDecoration(labelText: 'Observação (opcional)'),
                ),
                if (_isEditing)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Lançar todo mês'),
                    subtitle: const Text('Desligue para pausar sem excluir.'),
                    value: _active,
                    onChanged: (v) => setState(() => _active = v),
                  ),
                const SizedBox(height: 24),
                FilledButton(onPressed: _saving ? null : _save, child: const Text('Salvar')),
              ],
            ),
    );
  }
}
