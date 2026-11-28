// Verifica as camadas do app (docs/ARQUITETURA.md).
//
// Regras:
//   1. `domain` não importa Flutter, Riverpod nem go_router (é Dart puro, testável sem widget).
//   2. `domain` não importa `data` nem `presentation`; `data` não importa `presentation`.
//   3. `core` não importa nenhuma feature.
//   4. Uma feature só importa features "de baixo": núcleo (accounts e entries, que dependem uma da outra por natureza) < import < settings (as telas
//      de Configurações consomem tudo). Exceção da regra: qualquer feature pode importar de settings o que é
//      base de preferências (domain, data e *_providers.dart).
//
// O que já violava quando a regra nasceu fica em tool/camadas_excecoes.txt, uma linha por
// violação. A lista SÓ ENCOLHE: violação nova falha, e a que foi consertada precisa sair da lista.
//
// Uso: dart run tool/camadas.dart   (sai com 1 se algo falhar)
import 'dart:io';

const _rank = {'accounts': 0, 'entries': 0, 'import': 1, 'settings': 2};

/// Cada violação vira uma linha estável: `arquivo -> import (regra)`.
List<String> violations() {
  final found = <String>[];
  for (final entity in Directory('lib').listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final path = entity.path.replaceAll(r'\', '/');
    if (path.endsWith('.g.dart') || path.endsWith('.drift.dart') || path.endsWith('.steps.dart')) continue;

    final place = RegExp(r'^lib/features/([a-z]+)/(domain|data|presentation)/').firstMatch(path);
    final feature = place?.group(1);
    final layer = place?.group(2);
    final isCore = path.startsWith('lib/core/');

    for (final raw in entity.readAsLinesSync()) {
      final m = RegExp(r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''').firstMatch(raw);
      if (m == null) continue;
      final target = m.group(1)!;

      if (layer == 'domain' &&
          (target.startsWith('package:flutter/') ||
              target.startsWith('package:flutter_riverpod/') ||
              target.startsWith('package:riverpod') ||
              target.startsWith('package:go_router/'))) {
        found.add('$path -> $target (domain importa framework)');
      }

      final resolved = _resolve(path, target);
      if (resolved == null) continue;
      final to = RegExp(r'^lib/features/([a-z]+)/(domain|data|presentation)/').firstMatch(resolved);

      // O casco do app (banco, router, menu, guia) conhece as features; utils e theme, não.
      final coreBase = path.startsWith('lib/core/utils/') || path.startsWith('lib/core/theme/');
      if (isCore && coreBase && resolved.startsWith('lib/features/')) {
        found.add('$path -> $resolved (core importa feature)');
      }
      if (to == null) continue;
      final toFeature = to.group(1)!;
      final toLayer = to.group(2)!;

      if (feature == toFeature && layer != null) {
        if (layer == 'domain' && (toLayer == 'data' || toLayer == 'presentation')) {
          found.add('$path -> $resolved (domain importa $toLayer)');
        }
        if (layer == 'data' && toLayer == 'presentation') {
          found.add('$path -> $resolved (data importa presentation)');
        }
      }
      if (feature != null && feature != toFeature) {
        if (layer == 'data' && toLayer == 'presentation') {
          found.add('$path -> $resolved (data importa presentation)');
        }
        final sharedSettings = toFeature == 'settings' && (toLayer != 'presentation' || resolved.endsWith('_providers.dart'));
        final a = _rank[feature];
        final b = _rank[toFeature];
        if (a != null && b != null && b > a && !sharedSettings) {
          found.add('$path -> $resolved (feature de baixo importa a de cima)');
        }
      }
    }
  }
  found.sort();
  return found;
}

/// O caminho de um import relativo (ou `package:ambrio/`) a partir de lib/, ou `null` se não for nosso.
String? _resolve(String from, String target) {
  if (target.startsWith('package:ambrio/')) return 'lib/${target.substring('package:ambrio/'.length)}';
  if (target.startsWith('package:') || target.startsWith('dart:')) return null;
  final parts = from.split('/')..removeLast();
  for (final piece in target.split('/')) {
    if (piece == '..') {
      if (parts.isNotEmpty) parts.removeLast();
    } else if (piece != '.') {
      parts.add(piece);
    }
  }
  return parts.join('/');
}

Set<String> _exceptions() {
  final file = File('tool/camadas_excecoes.txt');
  if (!file.existsSync()) return {};
  return {
    for (final raw in file.readAsLinesSync())
      if (raw.split('#').first.trim().isNotEmpty) raw.split('#').first.trim(),
  };
}

/// Devolve as falhas (vazio = tudo certo).
List<String> check() {
  final now = violations().toSet();
  final allowed = _exceptions();
  return [
    for (final v in now.difference(allowed)) 'violação nova: $v',
    for (final v in allowed.difference(now)) 'já foi consertada, tire de camadas_excecoes.txt: $v',
  ]..sort();
}

void main(List<String> args) {
  if (args.contains('--listar')) {
    violations().forEach(stdout.writeln);
    return;
  }
  final failures = check();
  for (final f in failures) {
    stdout.writeln('  ✗ $f');
  }
  stdout.writeln(failures.isEmpty ? 'camadas ok (${_exceptions().length} exceções)' : '${failures.length} problema(s)');
  exitCode = failures.isEmpty ? 0 : 1;
}
