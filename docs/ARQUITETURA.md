# Arquitetura

Regras curtas para o código do Ambrio ficar fácil de achar e de mudar. O que dá para checar por máquina é checado em `dart run tool/camadas.dart` (roda no `validar` e no CI).

## Pastas

- `lib/core/`: o que é de todo mundo. `utils` e `theme` não conhecem nenhuma feature; `database` (as tabelas e os repositórios), `router`, o menu e o guia são o **casco do app** e podem conhecer as features.
- `lib/features/<feature>/` com três camadas:
  - **`domain/`**: regra de negócio em Dart puro, **sem Flutter, Riverpod nem go_router**, testável sem widget (ex.: `installments.dart`, `month_report.dart`, `payment_rules.dart`).
  - **`data/`**: banco, repositórios, arquivos, serviços de fora. Não importa `presentation`.
  - **`presentation/`**: telas, widgets e providers do Riverpod. Tela só desenha e liga eventos; estado e regra de escolha ficam num modelo ou controlador (`EntryFormModel`), e operações longas em arquivos próprios (`import_operations.dart`).

## Features e a ordem entre elas

`núcleo` (accounts e entries, que dependem uma da outra por natureza: lançamento pertence a conta, e conta só se exclui sem lançamentos) → `import` → `settings`.
Uma feature só importa as de baixo. A exceção prevista: qualquer feature pode usar de `settings` o que é **base de preferências** (`domain`, `data` e `*_providers.dart`), como o dia em que o mês começa.
As telas de Configurações ficam no topo porque consomem tudo (backup, relatório, IA).

## Tamanho

Arquivo de `lib/` com **até 300 linhas** (a meta); o CI avisa acima de 250 e falha acima de 400 (`tool/tamanho_arquivos.dart`). Um arquivo que cresce se divide por **responsabilidade** (classe própria, widget próprio, função pura), nunca com `part` só para caber no limite.

## O que ainda viola (lista que só encolhe)

`tool/camadas_excecoes.txt` guarda as 15 violações que já existiam. Cada uma tem um caminho de conserto:
1. O domínio da importação lê tipos da planilha que estão em `data`: mover `SheetGrid` e afins para `domain`.
2. O pedaço "IA" (consentimento, cartões de configuração) mora em `settings` e a importação depende dele: extrair uma feature `ai`.
3. A tela do mês usa o aviso de privacidade e atalhos para Configurações e Importar: levar o aviso para `entries` e navegar por rota.
4. `appearance.dart` usa `ThemeMode` do Flutter no domínio.

Violação **nova** falha o CI; a que for consertada precisa sair da lista.
