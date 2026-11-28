# 0056 — Cartão com crédito deixa de aparecer como "em aberto" negativo

**Data:** 2026-11-28 · **Status:** ✅ concluído

## O que aconteceu

Relato do autor, num banco zerado: importou o `espelho-do-real`, lançou R$ 19,50 no crédito e a compra "não apareceu na fatura"; na tela do cartão ficou "Em aberto hoje -R$ 195,60" e o botão "Pagar fatura" dizia "nada em aberto".
Reproduzido no emulador. **Não era erro de conta:** o mês importado trazia R$ 84,90 de compras no cartão e um pagamento de fatura de R$ 300,00 (que quita compras do mês anterior, não importadas); com a compra de R$ 19,50 são R$ 104,40 de compras para R$ 300,00 pagos,
isto é, **crédito de R$ 195,60**. A compra entrou e só abateu esse crédito. O defeito era de exibição.

## O que mudou (só exibição; saldo, competência e regras de pagamento ficaram como estavam)

- **Tela do cartão:** com saldo positivo vira **"Crédito no cartão"**, valor positivo e a frase "Você pagou R$ X a mais do que as compras lançadas até hoje. Compras novas abatem esse crédito antes de entrar na fatura."
- **Pagar fatura:** sem nada em aberto mas com crédito, explica: "Este cartão está com R$ X de crédito… não há nada a pagar agora; compras novas abatem esse crédito." Sem crédito, o texto de sempre.
- **Lista de contas e cartões:** "crédito R$ X" (com o olhinho) no lugar de "sem fatura".
- **Situação:** o cartão com crédito aparece como "Crédito R$ X", com a explicação, e não como valor negativo em "O que você deve".
- **Tela final da importação:** se algum cartão terminou com crédito, avisa qual e quanto, e sugere importar também o mês anterior ou ajustar o saldo do cartão.
- O painel da tela inicial não mudou de propósito (sem elemento novo).

## Como verificar

`flutter test test/features/accounts/card_credit_test.dart` (9 casos: crédito e sem crédito nas quatro telas, a tela final da importação e o cartão que volta ao "em aberto" normal quando a compra passa do crédito).
