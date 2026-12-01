import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/app_drawer.dart';
import '../../../core/widgets/double_back_to_exit.dart';
import '../../../core/widgets/money_text.dart';
import '../../accounts/presentation/accounts_providers.dart';
import '../../settings/presentation/ai_consent_sheet.dart';
import '../data/llm_table_locator.dart';
import '../data/xlsx_workbook.dart';
import '../domain/import_error_message.dart';
import '../domain/build_import_plan.dart' show ImportPlan;
import '../domain/import_plan.dart' show ImportSkipReason;
import '../domain/parsed_row.dart';
import 'import_banners.dart';
import 'import_repeat_dialog.dart';
import 'import_done_step.dart';
import 'import_map_banks_step.dart';
import 'import_operations.dart';
import 'import_pick_file_step.dart';
import 'import_pick_sheet_step.dart';
import 'import_preview_step.dart';
import 'import_providers.dart';
import 'import_session.dart';

/// Importar lançamentos de uma ou várias abas (meses) da planilha.
///
/// Fluxo em passos dentro da mesma tela (não sub-rotas: é uma feature de uso
/// ocasional, não precisa inflar o router): escolher arquivo -> escolher aba
/// -> mapear banco/tipo para conta -> revisar -> confirmar.
class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key});

  static const String path = '/importar';

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

enum _Step { pickFile, pickSheet, mapBanks, preview, done }

class _ImportScreenState extends ConsumerState<ImportScreen> {
  _Step _step = _Step.pickFile;
  bool _busy = false;
  String? _error;

  /// O texto técnico do erro atual (a exceção crua), em segundo plano.
  String? _errorDetail;

  /// O erro atual é falta de chave de IA (e não falha do provedor).
  bool _missingKey = false;

  /// Preenchida quando a reserva respondeu no lugar do provedor principal.
  String? _fallbackNote;

  XlsxWorkbook? _workbook;

  /// O que já foi lido (uma ou várias abas) e o que falhou (feat 0029).
  ImportSession _session = ImportSession(const []);

  /// Onde a leitura está (só enquanto lê) e se a pessoa pediu para parar.
  ImportProgress? _progress;
  bool _cancelRead = false;

  /// Chave de mapeamento (banco|tipo) -> conta escolhida.
  final Map<String, int> _mapped = {};

  /// Chaves que o usuário marcou "não importar": é assim que se importa só uma
  /// parte da aba. Sempre disjunto de [_mapped] (escolher um tira do outro).
  final Set<String> _skipped = {};

  /// Uma entrada por (banco, tipo) distinto encontrado na aba, na ordem em
  /// que apareceram.
  List<(String banco, SourceTipo tipo)> _pairs = [];
  ParsedSheetData? get _parsed => _session.sheets.isEmpty ? null : _session.parsed;

  /// O plano montado: linhas, erros do mapeamento, o que ficou de fora por escolha e os recorrentes a criar.
  ImportPlan _importPlan = const ImportPlan(rows: [], errors: []);
  ImportSaved _saved = const ImportSaved(entries: 0, recurrences: 0);

  @override
  Widget build(BuildContext context) {
    // O fluxo lê estes providers com `.future` no meio do caminho (ao escolher a
    // aba e ao confirmar). Eles descartam sozinhos quando ninguém os observa e,
    // com a importação aberta pelo menu (que troca a tela), nenhuma outra tela
    // os mantém vivos: a leitura falhava com "provider disposed during loading
    // state". Observar aqui, em todos os passos, os mantém vivos até sair.
    ref.watch(accountsProvider);
    ref.watch(monthStartDayProvider);

    final banner = ImportErrorBanner(
      error: _error,
      detail: _errorDetail,
      missingKey: _missingKey,
    );

    return DoubleBackToExit(
      child: Scaffold(
        appBar: AppBar(title: const Text('Importar planilha')),
        drawer: const AppDrawer(current: AppDestination.importSheet),
        body: switch (_step) {
          _Step.pickFile => ImportPickFileStep(
            banner: banner,
            busy: _busy,
            onPickFile: _pickFile,
          ),
          _Step.pickSheet => ImportPickSheetStep(
            sheetNames: _workbook!.sheetNames,
            banner: banner,
            busy: _busy,
            progress: _progress,
            onRead: (names) => _readSheets(names, fresh: true),
            onCancel: () => setState(() => _cancelRead = true),
          ),
          _Step.mapBanks => ImportMapBanksStep(
            banner: Column(children: [banner, _failedBanner()]),
            fallbackBanner: ImportFallbackBanner(note: _fallbackNote),
            pairs: _pairs,
            mapped: _mapped,
            skipped: _skipped,
            busy: _busy,
            onSelect: (banco, tipo, id) => setState(() {
              final key = bankMappingKey(banco, tipo);
              _mapped[key] = id;
              _skipped.remove(key);
            }),
            onSkip: (banco, tipo) => setState(() {
              final key = bankMappingKey(banco, tipo);
              _skipped.add(key);
              _mapped.remove(key);
            }),
            onContinue: _buildPlan,
            problems: _parsed?.rowErrors ?? const [],
          ),
          _Step.preview => ImportPreviewStep(
            banner: Column(children: [banner, _failedBanner()]),
            parsed: _parsed!,
            plan: _importPlan.rows,
            templates: _importPlan.templates,
            planErrors: _importPlan.errors,
            sheetNames: _session.names,
            leftOut: _importPlan.leftOutByChoice,
            busy: _busy,
            onChanged: () => setState(() {}),
            onConfirm: _confirm,
          ),
          _Step.done => ImportDoneStep(
            savedCount: _saved.entries,
            recurrencesCreated: _saved.recurrences,
            sheetCount: _session.sheets.length,
          ),
        },
      ),
    );
  }

  /// Mostra o erro em português (ver `describeImportError`) e guarda o detalhe
  /// técnico para o banner.
  void _fail(Object e, String during) {
    final message = describeImportError(e, during: during);
    setState(() {
      _busy = false;
      _error = message.text;
      _errorDetail = message.detail;
      _missingKey = e is LlmLocatorException && e.missingKey;
    });
  }

  // --- Passo 1: escolher arquivo -------------------------------------------

  /// O que precisa estar pronto antes: contas cadastradas (a planilha cita
  /// bancos e cartões) e uma chave de IA (é ela que acha as tabelas). Sem isso o
  /// botão fica desligado, em vez de a pessoa escolher arquivo e aba e só então
  /// esbarrar no erro.
  Future<void> _pickFile() async {
    // Antes de qualquer texto da planilha seguir para a IA: a autorização
    // específica (feat 0038). Sem ela a importação não começa. Pede **antes** de
    // ligar o "ocupado", senão o botão fica girando atrás da folha.
    if (!await ensureAiConsent(context, ref)) return;
    if (!mounted) return;
    setState(() {
      _busy = true;
      _error = null;
      _errorDetail = null;
      _missingKey = false;
    });
    try {
      final bytes = await ref.read(balancesHiddenProvider.notifier).whileOutsideApp(ref.read(importFilePickerProvider));
      if (bytes == null) {
        setState(() => _busy = false);
        return;
      }
      final workbook = XlsxWorkbook.open(bytes);
      setState(() {
        _workbook = workbook;
        _session = ImportSession(workbook.sheetNames);
        _busy = false;
        _step = _Step.pickSheet;
      });
    } catch (e) {
      _fail(e, 'abrir o arquivo');
    }
  }

  // --- Passo 2: escolher as abas -------------------------------------------

  Widget _failedBanner() =>
      ImportFailedSheetsBanner(failed: _session.failed, busy: _busy, onRetry: () => _readSheets(_session.failedNames, fresh: false));

  /// Lê [names] em sequência (uma chamada de IA por aba). [fresh] começa do zero (nova escolha); sem ele
  /// acrescenta ao que já foi lido ("tentar de novo só essas"). Uma aba que falha não derruba as outras.
  Future<void> _readSheets(List<String> names, {required bool fresh}) async {
    // Defesa em profundidade: a autorização já foi pedida ao escolher o arquivo;
    // aqui só confere (não pergunta de novo se estiver valendo).
    if (!await ensureAiConsent(context, ref)) return;
    if (!mounted) return;
    setState(() {
      _busy = true;
      _cancelRead = false;
      _progress = null;
      _error = null;
      _errorDetail = null;
      _missingKey = false;
      if (fresh) {
        _session.clear();
        _skipped.clear(); // "não importar" vale só para as abas em que foi escolhido
      }
    });
    try {
      final load = await loadSheets(
        ref,
        _workbook!,
        names,
        _mapped,
        onProgress: (index, total, name) {
          if (mounted) setState(() => _progress = (index: index, total: total, name: name));
        },
        isCancelled: () => _cancelRead,
      );
      if (!mounted) return;
      _session.absorb(load, names);
      if (_session.sheets.isEmpty) {
        // Nada foi lido: fica na escolha, dizendo por quê.
        final failed = _session.failed;
        setState(() {
          _busy = false;
          _progress = null;
          if (!load.cancelled) {
            _error = failed.length > 1
                ? 'Não consegui ler nenhuma das abas. ${failed.first.message.replaceFirst('Não consegui ler essa aba. ', '')}'
                : failed.first.message;
          }
        });
        return;
      }
      setState(() {
        _pairs = _session.pairs;
        _fallbackNote = load.fallbackNote ?? _fallbackNote;
        _busy = false;
        _progress = null;
        _step = _Step.mapBanks;
      });
    } catch (e) {
      _fail(e, 'ler essa aba');
    }
  }

  // --- Passo 3: mapear banco/tipo -> conta ----------------------------------

  Future<void> _buildPlan() async {
    setState(() => _busy = true);
    final plan = await buildPlansFor(ref, sheets: _session.sheets, mapped: _mapped, skipped: _skipped, pairs: _pairs);
    if (!mounted) return;
    setState(() {
      _importPlan = plan;
      _busy = false;
      _step = _Step.preview;
    });
  }

  // --- Passo 4: prévia -------------------------------------------------------

  Future<void> _confirm() async {
    // Linhas "já importadas" que a pessoa religou: importar de novo duplica o dinheiro (júri da 1.3.0).
    final repeated = _importPlan.rows.where((p) => p.include && p.reason == ImportSkipReason.duplicate).length;
    if (repeated > 0 && !await confirmRepeatedImport(context, repeated)) return;
    if (!mounted) return;
    setState(() {
      _busy = true;
      _error = null;
      _errorDetail = null;
      _missingKey = false;
    });
    try {
      final saved = await saveImport(ref, _importPlan.rows, templates: _importPlan.templates);
      if (!mounted) return;
      setState(() {
        _saved = saved;
        _busy = false;
        _step = _Step.done;
      });
    } catch (e) {
      _fail(e, 'gravar os lançamentos');
    }
  }
}
