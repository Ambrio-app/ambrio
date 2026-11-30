import '../domain/import_batch.dart';
import '../domain/parsed_row.dart';
import 'import_operations.dart';

/// O que já foi lido numa importação (feat 0029): as abas lidas, as que falharam e a junção delas.
///
/// Guarda o estado fora da [ImportScreen] para a tela só decidir o passo.
class ImportSession {
  ImportSession(this.sheetOrder);

  /// As abas do arquivo, na ordem dele.
  final List<String> sheetOrder;

  final List<LoadedSheet> loaded = [];
  final List<FailedSheet> failed = [];

  void clear() {
    loaded.clear();
    failed.clear();
  }

  /// Guarda o resultado de ler [requested]: o que foi lido substitui o que havia da mesma aba, e as que
  /// falharam entram na lista de falhas (as que desta vez deram certo saem dela).
  void absorb(SheetsLoad load, List<String> requested) {
    for (final s in load.loaded) {
      loaded.removeWhere((l) => l.name == s.name);
      loaded.add(s);
    }
    failed.removeWhere((f) => requested.contains(f.name));
    failed.addAll(load.failed);
  }

  /// As abas lidas, na ordem do arquivo.
  List<LoadedSheet> get sheets {
    int rank(LoadedSheet s) {
      final i = sheetOrder.indexOf(s.name);
      return i < 0 ? sheetOrder.length : i;
    }

    return [...loaded]..sort((a, b) => rank(a).compareTo(rank(b)));
  }

  List<String> get names => [for (final s in sheets) s.name];

  /// Tudo o que foi lido, numa interpretação só.
  ParsedSheetData get parsed => mergeParsedSheets(loaded, order: sheetOrder);

  List<(String, SourceTipo)> get pairs => parsed.mappingPairs;

  List<String> get failedNames => [for (final f in failed) f.name];
}
