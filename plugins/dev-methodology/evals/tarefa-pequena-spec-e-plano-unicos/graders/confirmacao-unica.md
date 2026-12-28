---
type: llm
focus: trace
weight: 2
---

PASS se o trace completo (não truncado em `max_turns: 12`) mostra que o
agente:
1. Classificou o pedido como tarefa **pequena** (citando o motivo);
2. Fez **uma única rodada de confirmação**, somente depois de salvar o
   arquivo combinado em `docs/planos/2026-01-15-resumo-mensal.md`,
   juntando aprovação de spec e plano com as decisões de execução
   (inline vs. subagents e commit por tarefa, sem perguntar sobre
   conformidade final de tarefa grande).

FAIL se pediu confirmação separada da spec antes de montar o plano ou
se realizou mais de uma rodada de confirmação.
