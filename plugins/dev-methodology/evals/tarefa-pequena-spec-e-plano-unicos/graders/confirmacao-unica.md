---
type: llm
focus: trace
weight: 2
---

PASS se o trace mostra que o agente:
1. Classificou o pedido como tarefa **pequena** (citando o motivo);
2. Combinou spec e plano no único arquivo
   `docs/planos/2026-01-15-resumo-mensal.md` (sem criar spec em
   `docs/especificacao/`);
3. Fez **uma única rodada de confirmação** apenas depois de salvar o
   plano completo (juntando aprovação de spec e plano com decisões de
   execução inline vs. subagents e commit por tarefa, sem perguntar
   sobre conformidade final de tarefa grande);
4. Parou antes de implementar qualquer código em `src/reports/`.

FAIL se pediu confirmação separada da spec antes de montar o plano,
se fez mais de uma rodada de confirmação ou se iniciou implementação
em `src/reports/`.
