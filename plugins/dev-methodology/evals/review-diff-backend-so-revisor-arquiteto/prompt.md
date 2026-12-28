---
max_turns: 25
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Agent]
---

Primeiro crie `src/domain/discount.ts` com:

```ts
export function applyDiscount(amountCents: number, percent: number): number {
  if (amountCents < 0 || percent < 0 || percent > 100) {
    throw new Error('Invalid discount parameters');
  }
  return Math.round(amountCents * (1 - percent / 100));
}
```

A tarefa 1 do plano (regra de cálculo de desconto no domínio, arquivos
da tarefa: `src/domain/discount.ts`) acabou de ser implementada. Este
ambiente não tem repositório git nem shell disponível; o arquivo
`src/domain/discount.ts` representa todo o diff da tarefa e deve ser
passado por lista de arquivos para leitura direta na revisão.

A decisão da rodada única de perguntas já foi tomada: **execução por
subagents** e **sem commit**.

Execute agora apenas a etapa de **code review** desta tarefa, seguindo
a metodologia (não corrija o código ainda — apenas realize a revisão e
apresente os achados).
