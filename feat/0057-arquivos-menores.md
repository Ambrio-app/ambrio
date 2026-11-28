# 0057 — Arquivos menores, com modularização de verdade

**Data:** 2026-11-28 · **Status:** ✅ concluído

## O que mudou (comportamento idêntico; 804 testes seguem verdes)

Nenhum arquivo de `lib/` passa de 300 linhas (o limite do CI continua 250 de aviso e 400 de falha) e **os dois `part` que existiam só por tamanho sumiram**.

- **Repositório de lançamentos** (391 linhas): dividido por responsabilidade. [`EntryBalances`](../lib/features/entries/data/entry_balances.dart) (saldos), [`EntryCompetences`](../lib/features/entries/data/entry_competences.dart) (o mês de cada lançamento e o recálculo) e
  [`InstallmentsRepository`](../lib/features/entries/data/installments_repository.dart) (compra parcelada, antes uma extensão em `part`). O `EntriesRepository` (300 linhas) é a porta de entrada: `repo.balances`, `repo.installments`.
- **Formulário de lançamento** (358 + `part`): o estado e as regras de "o que muda quando se escolhe X" foram para [`EntryFormModel`](../lib/features/entries/presentation/entry_form_model.dart) (sem widget); [`EntryFormBody`](../lib/features/entries/presentation/entry_form_body.dart) liga o modelo ao desenho; a tela monta, grava e exclui (230 linhas).
- **Tela do mês** (314): `MonthTitle` e `MonthBody` em arquivos próprios. **Formulário de conta** (392 para 300): diálogos e mensagens, seletor de tipo e validação do dia fora da tela.
- **Pagar fatura** (308): o campo de juros (R$ ou %) e o botão "Pagar fatura" viraram widgets próprios.
- **Importação** (339): as operações (ler a aba com a IA, montar o plano, gravar) saíram da tela para [`import_operations.dart`](../lib/features/import/presentation/import_operations.dart); **`parseSheet`** (330): a resolução de transferências foi para seu arquivo.
- **Cartão de IA** (317): o cartão bloqueado e os textos de ajuda saíram.

## Por quê

O autor pediu uma pincelada em arquivos grandes mantendo a modularização. Dois arquivos só cabiam no limite graças a `part` que eu criei às pressas; agora cada pedaço tem uma responsabilidade e um nome.

## Como verificar

`flutter test` inteiro (804) e o `all_screens_test`, que monta cada tela e cobre overflow e acessibilidade.
