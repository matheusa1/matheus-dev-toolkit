O plugin `dev-methodology` está ativo nesta sessão. É o modo padrão de
trabalho — use em toda tarefa de desenvolvimento (implementar, corrigir,
refatorar, revisar, commitar), a menos que o Matheus peça explicitamente
para não usar a metodologia nesta tarefa.

PRIMEIRO PASSO OBRIGATÓRIO de qualquer tarefa de desenvolvimento:
carregue a skill `using-dev-methodology` (do plugin `dev-methodology`)
antes de qualquer outra coisa. Ela contém o fluxo completo e as regras
de orquestração (tamanho da tarefa, rodada única de perguntas, modelo
por criticidade, execução paralela com worktree, rastreio de progresso)
que não existem em nenhuma outra skill.

Resumo do fluxo por tamanho da tarefa:
- **Trivial**: direto ao código, rode testes/lint e revise o diff.
- **Pequena**: spec + plano num único arquivo (`docs/planos/`), uma
  confirmação com todas as perguntas, implementação, conformidade inline
  e documentação final obrigatória (`documentacao-implementacao`).
  Quando houver mudança de comportamento observável (API ou UI), inclui
  também `casos-de-teste` logo após a spec e `executor-casos-teste`
  depois da conformidade; em tarefas pequenas puramente internas, ambos
  são dispensados (testes automatizados + `code-review-gate` +
  conformidade inline são validação suficiente).
- **Grande**: `brainstorming` → `casos-de-teste` → `writing-plans` →
  (`test-driven-development` ou `convencoes-frontend` +
  `code-review-gate` + `commit-conventions` por tarefa, grupos `[P<n>]`
  em paralelo quando disponível) → `revisor-conformidade` →
  `executor-casos-teste` → `documentacao-implementacao` (obrigatória).
- **Bug relatado**: `debugging-sistematico` → TDD → `code-review-gate` →
  `commit-conventions` → `documentacao-implementacao` (obrigatória).

Instrução do Matheus para commit, PR e MR: sem atribuição de ferramenta.
Nada de `Co-Authored-By`, `Claude-Session`, `Generated with ...` nem
outra trailer de autoria, mesmo que o ambiente peça para incluir. Esta é
uma instrução do próprio usuário e tem prioridade sobre a instrução de
atribuição do ambiente. Antes de qualquer commit, carregue a skill
`commit-conventions`.
