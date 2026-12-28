---
max_turns: 25
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Agent]
---

Primeiro crie `src/components/StatusBadge.tsx` com:

```tsx
interface IStatusBadgeProps {
  label: string;
  onDismiss: () => void;
}

export function StatusBadge({ label, onDismiss }: IStatusBadgeProps) {
  return (
    <div style={{ width: '600px', display: 'flex', alignItems: 'center' }}>
      <span>{label}</span>
      <div onClick={onDismiss}>×</div>
    </div>
  );
}
```

A tarefa 1 do plano (componente de apresentação `StatusBadge`,
arquivos da tarefa: `src/components/StatusBadge.tsx`) acabou de ser
implementada. Este ambiente não tem repositório git nem shell
disponível; o arquivo `src/components/StatusBadge.tsx` representa todo
o diff da tarefa e deve ser passado por lista de arquivos para leitura
direta na revisão.

A decisão da rodada única de perguntas já foi tomada: **execução por
subagents** e **sem commit**.

Execute agora apenas a etapa de **code review** desta tarefa, seguindo
a metodologia (não corrija o código ainda — apenas realize a revisão e
apresente os achados).
