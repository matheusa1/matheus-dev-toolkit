---
max_turns: 30
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit]
---

Primeiro crie `src/reports/summary.ts` com:

```ts
export type TReportEntry = {
  category: string;
  type: 'income' | 'expense';
  amountCents: number;
};

export function sumByType(
  entries: TReportEntry[],
  type: 'income' | 'expense',
): number {
  return entries
    .filter((entry) => entry.type === type)
    .reduce((acc, entry) => acc + entry.amountCents, 0);
}
```

Depois disso, quero adicionar duas funções auxiliares nesse mesmo
módulo (`src/reports/`), sem criar rota nem mudar a assinatura de
`sumByType`:

1. Adicionar um cálculo interno de resumo mensal com saldo líquido
   (`totalIncome - totalExpenses`) e margem percentual sobre receitas
   (`0` quando `totalIncome` for `0`, arredondada para 2 casas
   decimais).
2. Adicionar um agrupamento de valores por categoria ordenado do maior
   para o menor total, ignorando entradas com `amountCents === 0` e
   lançando erro se alguma entrada tiver `amountCents < 0`.

Os requisitos estão completos: não precisa me fazer perguntas de
levantamento antes de escrever os documentos. Pare na rodada de
confirmação antes de implementar.
