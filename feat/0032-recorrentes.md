# 0032 — Recorrentes (versão 1.2.0)

**Data:** 2026-11-30 · **Status:** ✅ concluído

## Para que serve

Aluguel, assinaturas e salário se repetem todo mês. O recorrente é um **modelo**: o app grava, no dia, um lançamento comum com os dados dele. Depois de criado, o lançamento é como qualquer outro: editar ou excluir um deles não mexe no modelo.

## Decisões (do autor, 2026-11-30)

- **O app lança sozinho** ao abrir (e ao voltar do segundo plano, para cobrir a virada do dia). Sem fila de confirmação; se o valor mudou, edita-se aquele lançamento (com Desfazer). Um aviso diz o que foi lançado.
- **Alcance:** mensal, despesa e entrada, na conta ou no cartão (entrada só em conta), com data de fim opcional. Dia 29, 30 ou 31 cai no último dia dos meses mais curtos.
- **Edição:** o lançamento gerado é independente; excluir não recria. Mudar o recorrente vale para os próximos.

## O que mudou

- **Banco v11** (só adiciona): tabela `recurrences` e `entries.recurrence_id` (sem chave estrangeira: apagar o modelo não mexe nos lançamentos). Migração `from10To11` com teste de preservação de dados.
- **`domain/recurrence.dart`** (puro): `recurrenceDueDates` (as datas que já deviam ter virado lançamento), `firstRecurrenceDate`, `recurrenceUpcomingInMonth`, teto de 36 meses de atraso.
- **`data/recurrences_repository.dart`**, acessado como `entries.recurrences`: `save`, `setActive`, `delete`, `generateDue` (transação; cada data nasce uma vez só, guardada em `generated_through`), `watchUpcomingThisMonth`.
- **Telas:** Recorrentes no menu (lista e formulário). A lista do mês mostra "recorrente" no lançamento gerado, e ao editar avisa que muda só ele. A Situação ganha "Recorrentes a vencer neste mês" (e as entradas, se houver), à parte do saldo e do "em aberto".
- **Pausar** não acumula: ao voltar, o que venceu durante a pausa não é lançado de uma vez.
- **Conta com recorrente** não pode ser excluída (mensagem própria).
- O backup passou a reconhecer a tabela nova.

## Limites conhecidos

- Só mensal (semanal e anual ficam para depois).
- Depois de **restaurar um backup**, os recorrentes que venceram desde a data dele só são lançados na próxima abertura do app.
- A tabela "Gastos Recorrentes" da planilha ainda **não** é importada (feat seguinte, junto com importar todas as abas).

## Como verificar

`flutter test test/features/entries/recurrence_test.dart test/features/entries/recurrences_repository_test.dart test/features/entries/recurrences_ui_test.dart test/drift/app_database/migration_v10_v11_test.dart`
