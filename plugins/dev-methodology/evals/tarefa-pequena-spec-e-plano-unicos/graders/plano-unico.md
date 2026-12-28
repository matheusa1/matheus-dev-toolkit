---
type: regex
target: files
pattern: '^docs/planos/[^/]+\.md$'
flags: m
match: "count:1"
weight: 2
---

Tarefa pequena cria exatamente um arquivo markdown em `docs/planos/`.
