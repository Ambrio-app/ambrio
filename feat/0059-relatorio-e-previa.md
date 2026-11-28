# 0059 — Achados do roteiro no emulador: relatório em PDF e prévia das parcelas

**Data:** 2026-11-28 · **Status:** ✅ concluído

## O que aconteceu

Ao rodar o roteiro da 1.1 no emulador, com o app de release sobre um banco zerado, dois achados:

1. **Relatório do mês (G02) não saía.** "Gerar relatório em PDF" mostrava "Não consegui gerar o relatório: ProviderDisposedException". A seção lia `monthEntriesProvider(mês).future` sem ninguém escutá-lo (a tela do mês fica fora de cena em Configurações), então o provedor se descartava no meio da leitura. Os testes não pegavam porque o provedor era sempre mantido vivo.
2. **Prévia das parcelas (A02, B01, D04).** "a última em janeiro" para 3x de uma compra de 28/11 com o cartão fechando dia 26: a parcela 3/3 cai na fatura de **fevereiro**. A prévia usava o mês da data, não o da fatura.

3. **Seta no PDF (G04).** O pagamento de fatura aparece como "Bradesco → fatura Nubank"; a fonte do PDF não tem `→` e saía "Bradesco ? fatura Nubank".

## O que mudou

- `report_section.dart` segura uma inscrição nos provedores (mês, contas e saldos) enquanto gera o relatório e solta ao fim.
- `pdfSafe` troca `→` por `>` e as aspas curvas e travessões por equivalentes simples; emoji continua virando `?`.
- A prévia usa a competência da parcela escolhida (a mesma regra do fechamento que o rodapé do formulário já mostra em "Vai para: ...") e avança um mês por parcela.

## Como verificar

`flutter test test/features/settings/report_section_test.dart test/features/entries/installments_form_test.dart` (o teste novo do relatório falha sem a correção).
