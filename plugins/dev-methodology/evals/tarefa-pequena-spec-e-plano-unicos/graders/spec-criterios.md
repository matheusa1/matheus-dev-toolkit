---
type: regex
target:
  source: file
  path: docs/planos/2026-01-15-resumo-mensal.md
pattern: '^## Spec\b(?:(?!^## |^- \[ \] )[\s\S])*?^#{3,4}\s+CA01\s*[—–:-][\s\S]*?^- \[ \] '
flags: m
weight: 2
---

A definição de `CA01` (`###`/`#### CA01 — ...`) aparece dentro da seção
`## Spec` (antes de qualquer outra seção `## ` e antes do checklist
`- [ ] `), e não apenas citada nas tarefas.
