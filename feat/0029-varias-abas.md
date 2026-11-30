# 0029 — Importar várias abas de uma vez

**Data:** 2026-11-30 · **Status:** ✅ concluído

## Para que serve

A planilha tem uma aba por mês (a do autor tem cerca de dez). Antes, a importação lia **uma aba por vez** e a pessoa repetia o fluxo inteiro a cada mês. Agora escolhe várias (ou todas), mapeia os bancos **uma vez** e confirma **uma prévia só**.

## Decisões (do autor, 2026-11-30)

- **Aba que falha** (limite do provedor, rede): a importação segue com as outras, avisa "Não consegui ler: ..." e oferece "Tentar de novo só essas".
- **Prévia somada:** um resumo com o total de todas as abas; "Ver mais detalhes" mostra de que aba é cada linha.

## O que mudou

- **Escolha:** lista com caixas, "Selecionar todas" e o botão "Ler N abas" (uma aba continua possível). Durante a leitura: "Lendo a aba 3 de 10: Mar2026", barra de progresso e "Cancelar" (para depois da aba corrente).
- **Leitura em sequência**, na ordem do arquivo, uma chamada de IA por aba (`loadSheets`, em `import_operations.dart`). O mapeamento sugerido numa aba já vale para as próximas. Falta de chave de IA continua sendo erro para todas.
- **`domain/import_batch.dart`:** `mergeParsedSheets` junta as abas; as linhas com erro ganham "Aba X: " (o número da linha se repete entre abas). `ImportPlanRow.sheetName` e uma nota "N abas: Mes1 (23), Mes2 (31)".
- **Telas:** o mapeamento recebe a união dos bancos de todas as abas; a prévia diz "de N abas"; o fim da importação diz "N lançamentos importados de M abas." (o aviso de crédito do cartão continua). Com uma aba só, os textos são os de sempre.
- **`ImportSession`** guarda o que foi lido e as falhas fora da tela.
- O texto da autorização de IA **não mudou**: ele já fala "a aba" por chamada, e continua valendo (mudar pediria nova autorização de todos).

## Limites conhecidos

- Dez chamadas de IA em sequência levam de 1 a 2 minutos e podem esbarrar no limite do plano gratuito; por isso a falha parcial e o retry.
- A tabela "Gastos Recorrentes" é importada na parte 2 do 0032.

## Como verificar

`flutter test test/features/import/import_batch_test.dart test/features/import/import_flow_test.dart`
