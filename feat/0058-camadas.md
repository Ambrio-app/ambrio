# 0058 — Regras de camadas, escritas e verificadas

**Data:** 2026-11-28 · **Status:** ✅ concluído

## O que mudou

- [`docs/ARQUITETURA.md`](../docs/ARQUITETURA.md): as regras curtas do projeto. `domain` em Dart puro (sem Flutter, Riverpod nem go_router), `data` sem `presentation`, `core/utils` e `core/theme` sem features, e a ordem entre features:
  núcleo (contas e lançamentos) → importação → Configurações, com a exceção de que qualquer feature pode usar a base de preferências de `settings` (`domain`, `data`, `*_providers.dart`).
- [`tool/camadas.dart`](../tool/camadas.dart), ligado ao `validar` (e portanto ao CI): reprova violação **nova**. As 15 que já existiam estão em `tool/camadas_excecoes.txt`, **uma lista que só encolhe** (quem for consertado precisa sair dela), no mesmo molde da lista de tamanho de arquivo.

## O que a varredura achou (e ficou para depois, com caminho de conserto na lista)

- O pedaço "IA" (consentimento, cartões e controlador de configuração) mora em `settings` e a importação depende dele: um ciclo `import` ↔ `settings`. Extrair uma feature `ai` desfaz (≈12 arquivos).
- O domínio da importação lê tipos da planilha que estão em `data`; a tela do mês usa o aviso de privacidade e atalhos de `settings` e `import`; `appearance.dart` usa `ThemeMode`.
- Contas e lançamentos dependem um do outro por natureza (lançamento pertence a conta; conta só se exclui sem lançamentos): tratados como um **núcleo**, não como violação.

## Como verificar

`dart run tool/camadas.dart` (sai com 1 se algo falhar) e `dart run tool/validar.dart`.
