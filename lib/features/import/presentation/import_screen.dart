import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/app_drawer.dart';
import '../../../core/widgets/double_back_to_exit.dart';
import '../../accounts/presentation/accounts_providers.dart';
import '../../settings/presentation/ai_consent_sheet.dart';
import '../data/llm_table_locator.dart';
import '../data/xlsx_workbook.dart';
import '../domain/import_error_message.dart';
import '../domain/import_plan.dart';
import '../domain/parsed_row.dart';
import 'import_banners.dart';
import 'import_done_step.dart';
import 'import_map_banks_step.dart';
import 'import_operations.dart';
import 'import_pick_file_step.dart';
import 'import_pick_sheet_step.dart';
import 'import_preview_step.dart';
import 'import_providers.dart';

/// Importar lançamentos de uma aba da planilha — uma aba (mês) por vez.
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

  /// Linhas que o mapeamento escolhido impede de importar (ex.: origem e
  /// destino da transferência na mesma conta) — somam-se aos erros de leitura.
  List<String> _planErrors = const [];

  XlsxWorkbook? _workbook;
  String? _sheetName;
  ParsedSheetData? _parsed;

  /// Chave de mapeamento (banco|tipo) -> conta escolhida.
  final Map<String, int> _mapped = {};

  /// Chaves que o usuário marcou "não importar": é assim que se importa só uma
  /// parte da aba. Sempre disjunto de [_mapped] (escolher um tira do outro).
  final Set<String> _skipped = {};

  /// Quantas linhas ficaram de fora por esses bancos pulados (para a prévia).
  int _leftOut = 0;

  /// Uma entrada por (banco, tipo) distinto encontrado na aba, na ordem em
  /// que apareceram.
  List<(String banco, SourceTipo tipo)> _pairs = [];

  List<ImportPlanRow> _plan = [];
  int _savedCount = 0;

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
            onPick: _pickSheet,
          ),
          _Step.mapBanks => ImportMapBanksStep(
            banner: banner,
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
            banner: banner,
            parsed: _parsed!,
            plan: _plan,
            planErrors: _planErrors,
            sheetName: _sheetName,
            leftOut: _leftOut,
            busy: _busy,
            onChanged: () => setState(() {}),
            onConfirm: _confirm,
          ),
          _Step.done => ImportDoneStep(savedCount: _savedCount),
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
      final bytes = await ref.read(importFilePickerProvider)();
      if (bytes == null) {
        setState(() => _busy = false);
        return;
      }
      final workbook = XlsxWorkbook.open(bytes);
      setState(() {
        _workbook = workbook;
        _busy = false;
        _step = _Step.pickSheet;
      });
    } catch (e) {
      _fail(e, 'abrir o arquivo');
    }
  }

  // --- Passo 2: escolher aba -----------------------------------------------

  Future<void> _pickSheet(String name) async {
    // Defesa em profundidade: a autorização já foi pedida ao escolher o arquivo;
    // aqui só confere (não pergunta de novo se estiver valendo).
    if (!await ensureAiConsent(context, ref)) return;
    if (!mounted) return;
    setState(() {
      _busy = true;
      _error = null;
      _errorDetail = null;
      _missingKey = false;
    });
    try {
      final load = await loadSheet(ref, _workbook!, name, _mapped);
      if (!mounted) return;
      setState(() {
        _skipped.clear(); // "não importar" vale só para a aba em que foi escolhido
        _sheetName = name;
        _parsed = load.parsed;
        _pairs = load.pairs;
        _fallbackNote = load.fallbackNote;
        _busy = false;
        _step = _Step.mapBanks;
      });
    } catch (e) {
      _fail(e, 'ler essa aba');
    }
  }

  // --- Passo 3: mapear banco/tipo -> conta ----------------------------------

  Future<void> _buildPlan() async {
    setState(() => _busy = true);
    final plan = await buildPlanFor(ref, parsed: _parsed!, mapped: _mapped, skipped: _skipped, pairs: _pairs);
    if (!mounted) return;
    setState(() {
      _plan = plan.rows;
      _planErrors = plan.errors;
      _leftOut = plan.leftOutByChoice;
      _busy = false;
      _step = _Step.preview;
    });
  }

  // --- Passo 4: prévia -------------------------------------------------------

  Future<void> _confirm() async {
    setState(() {
      _busy = true;
      _error = null;
      _errorDetail = null;
      _missingKey = false;
    });
    try {
      final saved = await saveImport(ref, _plan);
      if (!mounted) return;
      setState(() {
        _savedCount = saved;
        _busy = false;
        _step = _Step.done;
      });
    } catch (e) {
      _fail(e, 'gravar os lançamentos');
    }
  }
}
