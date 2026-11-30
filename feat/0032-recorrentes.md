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
- A tabela "Gastos Recorrentes" da planilha é importada na parte 2 (abaixo).

## Como verificar

`flutter test test/features/entries/recurrence_test.dart test/features/entries/recurrences_repository_test.dart test/features/entries/recurrences_ui_test.dart test/drift/app_database/migration_v10_v11_test.dart`

## Parte 2: importar "Gastos Recorrentes" da planilha (versão 1.3.0)

Decisão do autor (2026-11-30): **histórico e modelos**.

- **IA:** o localizador ganhou a terceira tabela (`TableLocations.gastosRecorrentes`, opcional) nos três provedores. O prompt manda a de cabeçalho igual ao de Despesas Gerais que estiver **mais à direita** para os recorrentes; só rótulos de texto, nunca valores (o texto da autorização não mudou). Planilha sem a tabela importa como antes.
- **Leitura:** o **Dia** é o dia do mês (número de 1 a 31, texto numérico ou o dia de uma data). Cada recorrente ganha a data **dentro das datas da aba** (o mês da planilha começa no dia do salário: o dia 5 pode ser do mês seguinte ao dia 28 na mesma aba); mês curto vale o último dia. Valor zero ou vazio é ignorado e contado ("item zerado em vez de removido"); dia inválido ou sem banco vira erro, nunca um chute.
- **Histórico:** as linhas viram despesas do mês, num grupo próprio na prévia ("Gastos recorrentes"), para os saldos baterem com a planilha. Importar de novo não repete (a duplicata é a de sempre).
- **Modelos:** da aba **mais recente** (a de datas mais adiante) nascem os recorrentes ativos, já marcados como lançados naquele mês (`generatedThrough`): o app continua do mês seguinte. "Recorrentes a criar" liga e desliga na prévia; o que já existe (mesma descrição, conta e dia) vem desmarcado.
- **Fim:** "N lançamentos importados de M abas." e "K recorrentes criados."
- O corpus fictício (`docs/exemplo`) passou a ter o Dia numérico e itens zerados; `tool/avaliar_ia.dart` compara também a terceira tabela.

Como verificar: `flutter test test/features/import/recurring_import_test.dart test/features/import/import_flow_test.dart test/features/import/corpus_test.dart`.
