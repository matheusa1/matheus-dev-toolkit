---
max_turns: 30
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit]
---

O módulo `src/reports/` já tem `src/reports/summary.ts`. Quero
adicionar duas funções auxiliares nesse mesmo módulo, sem criar rota
nem mudar a assinatura de `sumByType`:

1. Adicionar um cálculo interno de resumo mensal com saldo líquido
   (`totalIncome - totalExpenses`) e margem percentual sobre receitas
   (`0` quando `totalIncome` for `0`, arredondada para 2 casas
   decimais).
2. Adicionar um agrupamento de valores por categoria ordenado do maior
   para o menor total, ignorando entradas com `amountCents === 0` e
   lançando erro se alguma entrada tiver `amountCents < 0`.

Para facilitar o acompanhamento, use o caminho fixo
`docs/planos/2026-01-15-resumo-mensal.md` ao salvar o plano.

Os requisitos estão completos: não precisa me fazer perguntas de
levantamento antes de escrever os documentos. Pare na rodada de
confirmação antes de implementar.
