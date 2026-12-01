# 0061 — Detalhe do lançamento, bloqueio de captura e acertos (versão 1.4.0)

**Data:** 2026-12-01 · **Status:** ✅ concluído

## O que aconteceu

O júri da 1.3.0 deixou quatro itens de backlog e o autor pediu para conferir se o tutorial acompanhava as versões. Esta entrega leva todos juntos.

## O que mudou

1. **Tela de detalhe do lançamento.** Tocar num lançamento da lista abre uma leitura com tudo: tipo, conta (origem e destino), data, mês de competência, parcela, origem recorrente, observação inteira e quando foi criado. **Editar** (botão) vai ao formulário e, ao voltar, o detalhe mostra o que mudou; **Excluir** mantém o Desfazer e a pergunta "só esta ou todas" das parcelas. O ajuste de saldo mostra o mesmo detalhe, sem Editar. O valor respeita o olhinho. Rota `/lancamento/:id/detalhe` (`entry_detail_screen.dart`, `entry_detail_rows.dart`).
2. **Bloqueio de captura de tela**, em Configurações › Geral, desligado por padrão. Ligado, o Android impede print e gravação e deixa o app em branco na lista de apps recentes (`FLAG_SECURE`, canal `ambrio/captura` em `MainActivity.kt`, `core/platform/screen_capture.dart`). Não impede fotografar a tela com outro aparelho.
3. **Pergunta antes de lançar vários meses.** Um recorrente com 3 meses ou mais sem lançar não grava mais em silêncio: o app pergunta "Lançar N meses de X?" com **Lançar todos**, **Só o último** ou **Pular os atrasados** (`BacklogChoice`, `RecurrencesRepository.backlog`, `generateDue(choices:)`). Com 1 ou 2 meses, lança direto como antes.
4. **Dica do olhinho.** Na primeira abertura com os valores escondidos, uma faixa explica o ícone ("Os valores começam escondidos. Toque no olho para ver."). Some com "Entendi" ou ao tocar no olho e não volta.
5. **Tutorial em dia.** O passo da importação dizia "um mês (uma aba) por vez", o que era falso desde a 1.3.0; agora fala de várias abas, das três tabelas (gastos, entradas e recorrentes) e da prévia única. O passo do tipo de lançamento cita o campo **Parcelas**. O tour segue com 8 paradas.

## Banco

Schema **v12**: duas colunas em `app_settings` (`eye_hint_seen` e `block_capture`, ambas com padrão `false`). Migração só adiciona; teste com dados em `migration_v11_v12_test.dart`.

## Limites conhecidos

- `FLAG_SECURE` também bloqueia o `adb screencap` e o mobile-mcp enquanto estiver ligado: a verificação visual precisa dele desligado.
- O detalhe soma um toque para editar (é o pedido do autor).
- Quem já viu a dica do olhinho em outro momento não a vê de novo; quem atualiza vê uma vez.
- O tour não ganhou passo próprio de Recorrentes.

## Como verificar

`flutter test test/features/entries/entry_detail_test.dart test/features/entries/recurrence_backlog_test.dart test/features/settings/eye_hint_and_capture_test.dart test/drift`
