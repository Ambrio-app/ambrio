# 0062 — Gerador do banco real (ferramenta local, sem IA)

**Data:** 2026-12-01 · **Status:** ✅ concluído

## O que aconteceu

O autor quis usar o Ambrio de verdade com a planilha dele. Em vez de importar aba por aba pelo app (IA, rede, texto indo a um provedor), o banco é montado **local, sem IA e sem rede**, como um `.sqlite` de backup que se restaura em Configurações › Dados.

## O que foi feito

Uma ferramenta de desenvolvimento (não entra no app, nada a publicar):

- `tool/gerar_banco_real_lib.dart`: encadeia as funções puras do importador (`parseSheet`, `buildImportPlan`, `buildRecurrenceTemplates`) e grava pelos repositórios de sempre. Cria as contas e os cartões (fechamento, vencimento, autor), o **saldo inicial** como ajuste de saldo datado antes de tudo (lido do bloco "Bancos" da primeira aba), o dia de virada do mês, o tour como concluído e o aviso de privacidade como visto. Recorrentes só da aba mais recente e **já lançados até hoje** (regra da 1.3.1).
- `tool/header_table_locator.dart`: acha as três tabelas de cada aba **pelos cabeçalhos** (a planilha tem sempre o mesmo layout). Se não achar, para e diz qual aba e qual tabela, sem adivinhar.
- `tool/gerar_banco_real_test.dart`: a casca, que roda como `flutter test` (o banco depende do Flutter). Lê um JSON de configuração que fica em `_local/` (fora do git) com a planilha, a saída, as abas, as contas e os dias. **Só imprime contagens** (linhas lidas, importadas, duplicatas, erros, datas suspeitas, por mês de competência) e confere o arquivo com o mesmo conferidor do Restaurar do app.
- `test/tool/gerar_banco_real_test.dart`: 12 testes com a planilha **fictícia** do corpus (contas e cartões, contagens sem perda silenciosa, saldo inicial, recorrentes sem meses de atraso, banco sem conta correspondente, localizador).

## Como usar

```
AMBRIO_REAL_CONFIG=_local/jason/real/config.json flutter test tool/gerar_banco_real_test.dart
```

O arquivo gerado tem dados reais e fica só em `_local/` (ignorado pelo git).

## Limites conhecidos

- O app não tem "saldo inicial": ele entra como ajuste de saldo; pode não bater com o banco de hoje se a planilha estiver atrasada (o "Ajustar saldo" corrige).
- Fatura sem a informação de qual cartão foi paga: assume o cartão do mesmo banco que pagou (a contagem aparece no relatório).
- O mês vira no dia fixo: a regra "se cair no fim de semana vale a sexta anterior" não existe no app.
- Investimentos ficam de fora (o app não tem o conceito).
- Linhas iguais a outras já importadas (mesma conta, tipo, valor, descrição e data) são puladas, como na importação do app.
