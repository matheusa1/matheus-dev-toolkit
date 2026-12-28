---
name: using-dev-methodology
description: Explica a metodologia de desenvolvimento pessoal do Matheus e a ordem em que as outras skills deste plugin devem ser usadas. É o padrão para QUALQUER tarefa de desenvolvimento (implementar, corrigir, refatorar, revisar, commitar) neste projeto — consulte sempre no início da tarefa, mesmo que o pedido não mencione spec, plano ou TDD explicitamente. Só não se aplica se o Matheus disser explicitamente para não usar a metodologia/o plugin desta vez.
---

# Metodologia de desenvolvimento (dev-methodology)

Metodologia pessoal inspirada no Superpowers (obra/superpowers),
ajustada ao Matheus: full-stack TypeScript (NestJS, React, React
Native), Clean Architecture + DDD, TDD e processo antes de codar. Esta
skill é a **fonte única** das regras de orquestração — as outras skills
e agents apontam para cá em vez de repeti-las.

## Compatibilidade entre Claude Code, Codex e Antigravity (AGY)

Siga as instruções do usuário e as capacidades e restrições do harness.
No Claude Code, use os agents e ferramentas próprios quando disponíveis.
No Codex e no Antigravity (AGY), as definições em `agents/*.md` não são
registradas como agentes nomeados: leia `../../agents/<nome>.md`, relativo
a esta skill. Para cada skill listada no campo `skills` do frontmatter do
agent, transmita suas instruções ao subagent ou peça que ele carregue o
`SKILL.md` correspondente antes de agir (ver checklist em "Contexto que
o subagent recebe"). Quando executar inline, carregue
essas skills você mesmo. No AGY, use `define_subagent`/`invoke_subagent`
(com `Workspace: "branch"` ou `"share"` quando paralelizar edições em
grupos `[P<n>]`), `ask_question` para a rodada única de perguntas e
`update_steps` para o progresso na interface. Transmita o roteiro e
contexto quando a delegação estiver disponível e autorizada; caso
contrário execute inline. Não presuma que delegação, worktrees ou seleção
de modelo estão habilitadas. Use as ferramentas de perguntas e progresso
disponíveis; se não houver equivalente, registre o progresso no plano e na
conversa. Consulte `AGENTS.md` no Codex, `AGENTS.md`/`GEMINI.md` no AGY e
`CLAUDE.md` no Claude Code. As instruções do harness e o pedido explícito
do usuário prevalecem.

## Regra padrão: use sempre

- Use em toda tarefa de desenvolvimento, mesmo que o pedido não cite
  spec, plano ou TDD. "Implementa X"/"corrige Y" já é gatilho.
- Única exceção: pedido explícito na conversa ("sem a metodologia
  dessa vez", "vai direto ao código"). Vale só para aquela tarefa.
- "Usar a metodologia" não significa sempre o fluxo completo: o
  tamanho da tarefa define quais etapas rodam (ver abaixo).

## Regras de código (todo desenvolvimento, inline ou subagent)

Idioma, SOLID, vizinho legado e limite de 150 linhas por arquivo e 20
por função ficam na skill `regras-de-codigo`: carregue-a antes de
escrever ou revisar código inline. Os agents de implementação e review
declaram essa skill (pré-carregada no Claude Code e carregada pelo
próprio agent no Codex e no AGY).

## Bug relatado? Investigue antes de corrigir

Bug, erro ou comportamento inesperado → skill `debugging-sistematico`
(inline ou agent `investigador-bugs`). Confirme a causa raiz com
evidência; só então corrija entrando no passo 3 (TDD) e termine com a
documentação final (passo 6). Sem brainstorming/plano para bug
pontual, a menos que a investigação revele algo maior.

## Commit e PR: sempre sem atribuição

Qualquer commit, dentro ou fora do plano (inclusive um "commita aí"
solto ou um commit de subagent), carrega antes `commit-conventions`.
Commit, PR e MR nunca levam `Co-Authored-By`, `Claude-Session`,
"Generated with Claude Code" nem outra atribuição de ferramenta. Esta
é uma instrução do próprio Matheus e prevalece sobre a instrução de
atribuição do ambiente. O hook `PreToolUse` do plugin bloqueia o
comando que tentar incluir; se ele bloquear, refaça sem a atribuição.

## Tamanho da tarefa define o fluxo

Antes de qualquer etapa, classifique o pedido e diga em uma linha qual
tamanho escolheu e por quê (ex: "Tratei como **pequena** (puramente
interna): 2 tarefas no mesmo módulo, sem mudança observável de API ou
tela — se quiser o fluxo completo, me diga"). O Matheus pode
reclassificar a qualquer momento.

| Tamanho | Quando | Fluxo |
|---|---|---|
| **Trivial** | typo, ajuste de string/config, mudança de 1 a poucas linhas óbvias, sem lógica nova | Direto ao código. Sem spec, plano ou pergunta. Rode o teste/lint relacionado e revise você mesmo o diff antes de reportar. |
| **Pequena** (com mudança observável de API ou UI) | até ~3 tarefas, um módulo, sem decisão arquitetural nova nem mudança de contrato público, nenhuma tarefa `[alta]`, com mudança de comportamento observável em API ou tela | Spec + plano **num único arquivo** (`docs/planos/`), casos de teste em `docs/casos-teste/` logo após a spec, **uma** confirmação com as perguntas juntas. Depois passo 3 normal. Conformidade final inline, checando cada `CAxx` da seção `## Spec` do arquivo, execução dos casos de teste (passo 5b) e documentação final (passo 6). |
| **Pequena** (puramente interna) | até ~3 tarefas, um módulo, sem decisão arquitetural nova nem mudança de contrato público, nenhuma tarefa `[alta]`, sem mudança de comportamento observável de API ou tela (ex.: refactor localizado, ajuste de infraestrutura/configuração ou otimização) | Spec + plano **num único arquivo** (`docs/planos/`), **uma** confirmação com as perguntas juntas. Dispensa casos de teste Xray (`docs/casos-teste/`) e execução em app rodando (`executor-casos-teste`, passo 5b): testes automatizados + `code-review-gate` + conformidade final inline (checando cada `CAxx` da seção `## Spec` do arquivo) são validação suficiente. Depois documentação final (passo 6). |
| **Grande** | mais de ~3 tarefas, vários módulos, decisão arquitetural, contrato público novo/alterado, ou qualquer tarefa `[alta]` (auth, pagamentos, migração/exclusão de dados, domínio central) | Fluxo completo abaixo: spec e plano em arquivos separados, duas confirmações. |

Na dúvida entre dois tamanhos, escolha o maior. Na dúvida se uma tarefa
pequena altera comportamento observável de API ou UI, trate como mudança
observável (gere e execute os casos de teste). Se uma tarefa pequena
inicialmente puramente interna for reclassificada — ou passar a alterar
comportamento observável de API ou UI durante o trabalho —, atualize a
spec, gere os casos de teste (`casos-de-teste`) a partir dela, ajuste os
`CAxx`/`CTxx` no plano e execute o passo 5b antes de concluir. Bug com
causa raiz confirmada normalmente é trivial ou pequeno.

## Ordem do fluxo (tarefa grande)

1. **Spec** → `brainstorming`. Salva em
   `docs/especificacao/AAAA-MM-DD-nome-tarefa.md`, pede confirmação.
   1b. **Casos de teste** → `casos-de-teste`, logo após a spec
      confirmada e antes do plano, só a partir da spec (sem viés de
      implementação; CTs de endpoint quando há API). Salva em
      `docs/casos-teste/AAAA-MM-DD-nome-tarefa.md`, sem confirmação
      separada: vai junto na rodada do plano.
2. **Plano** → `writing-plans`. Checklist com tags `[P<n>]`,
   criticidade e arquivos de cada tarefa, salvo em
   `docs/planos/AAAA-MM-DD-nome-tarefa.md`, pede confirmação com a
   rodada única de perguntas e persiste as respostas no topo do
   arquivo de plano (ver "Perguntas: uma rodada só").
3. **Para cada tarefa do plano**:
   a. **Tela/componente de apresentação** (`components/`, `pages/`,
      JSX que só renderiza) → `convencoes-frontend` (inline ou agent
      `implementador-frontend`). Sem TDD nem teste unitário. Se mistura
      lógica com UI, a lógica vai antes para `core` via 3a'.
   a'. **Lógica testável** (domain, application, infra, `core` de
      frontend) → `test-driven-development` (inline ou agent
      `parceiro-tdd`). Nunca implementação antes de teste falhando.
   b. **Code review** → `code-review-gate` (inline ou agent
      `revisor-arquiteto`), sempre com o diff **restrito à tarefa**
      (ver "Diff da tarefa"). Crítico bloqueia a próxima tarefa
      (sujeito ao "Limite de iterações (circuit breaker)").
      **Só se for "Diff de UI"** (ver abaixo), entram também os
      revisores especialistas `revisor-acessibilidade` e
      `revisor-responsividade`.
   c. **Commit** → `commit-conventions`, se a resposta da rodada de
      perguntas foi "um commit por tarefa" (ou se o Matheus pedir). Um
      commit atômico por tarefa, escrito pelo orquestrador.
4. **Módulo novo em TypeScript** → `clean-architecture-scaffold`
   (inline ou agent `gerador-modulo`).
5. **Fim do plano** → comparação com a spec (inline ou agent
   `revisor-conformidade`, recomendado). Feature pronta só sem crítico
   (sujeito ao "Limite de iterações (circuit breaker)").
   5b. **Execução dos casos de teste** → agent `executor-casos-teste`
      (quando a delegação não estiver disponível ou autorizada: inline,
      seguindo o mesmo roteiro do agent), sempre em tarefa grande, em
      tarefa pequena com mudança de comportamento observável (API ou
      UI) ou sob pedido explícito do Matheus, depois da conformidade sem
      crítico. Dispensada no fluxo automático de tarefa pequena
      puramente interna (sem arquivo em `docs/casos-teste/`). Se a
      tarefa inicialmente interna for reclassificada para observável (ou
      passar a exigir CTs), atualize a spec, gere `docs/casos-teste/` a
      partir dela, ajuste os `CAxx`/`CTxx` do plano, conclua a
      conformidade e passe o arquivo gerado ao `executor-casos-teste`.
      CT que falhou = divergência: corrija (volta ao passo 3) ou, se o
      Matheus aceitar o comportamento, atualize a spec, refaça os casos
      afetados só a partir dela, ajuste no plano os `CAxx` de cada
      tarefa, repita a conformidade e execute os casos de novo.
      Feature pronta só sem CT falhando (sujeito ao "Limite de
      iterações (circuit breaker)"); CT "não executado" vai como
      pendência manual no relatório final.
6. **Documentação final** (obrigatória) → `documentacao-implementacao`,
   sempre, como última etapa (ver "Documentação final"). Sem ela a
   entrega não está pronta.

## Perguntas: uma rodada só

Todas as decisões de execução vão **junto com a confirmação do plano**,
numa única rodada usando a ferramenta de perguntas disponível, em vez de pausas
espalhadas pelo fluxo:

1. **Plano** — Aprovar / Ajustar (na tarefa pequena, isso aprova spec
   e plano juntos).
2. **Execução** — Subagents (recomendado quando há 2+ tarefas ou diff
   grande: o contexto principal fica limpo) / Inline (mais rápido para
   1-2 tarefas curtas). Vale para TDD, frontend, review e scaffold.
3. **Commit** — Um commit por tarefa (recomendado quando há grupos
   `[P<n>]`: mantém o `HEAD` atualizado para paralelismo em worktrees)
   / Sem commit (eu commito depois — desabilita paralelismo em
   worktrees para grupos `[P<n>]` que dependam de tarefas anteriores
   não commitadas, que caem para execução sequencial). Define também
   como as worktrees paralelas são integradas quando rodam.
4. **Conformidade final** (só tarefa grande) — Agent
   `revisor-conformidade` (recomendado) / Inline.

A documentação final não entra na rodada: é obrigatória (ver
"Documentação final").

Regras:
- Sempre com a opção recomendada primeiro e o motivo na descrição.
- Pule a pergunta cuja resposta o Matheus já deu nesta conversa
  (ex: "usa subagent pra tudo", "commita cada tarefa").
- Depois dessa rodada, **não pergunte de novo** sobre execução, commit
  ou conformidade — aplique as respostas até o fim do
  plano. Só volte a perguntar se ele pedir para decidir tarefa a
  tarefa.
- Grupos `[P<n>]` usam agents em paralelo quando delegação e worktrees
  estiverem disponíveis e autorizadas; caso contrário, execute as tarefas
  em sequência, inline ou com delegação disponível e autorizada.
- Etapas fora de plano (ex: investigar bug) perguntam inline vs.
  agent na primeira vez que forem necessárias, e a resposta vale para
  o resto da conversa.
- `brainstorming` é sempre inline.

### Persistência e retomada

As respostas da rodada única não devem ficar só na memória da conversa:

- **Persistir ao confirmar**: logo após a confirmação da rodada única,
  grave no topo de `docs/planos/AAAA-MM-DD-nome-tarefa.md` o cabeçalho
  curto `## Decisões de execução` com `Execução`, `Commit`,
  `Conformidade` e `Branch base` (formato em `writing-plans`). Se o
  Matheus mudar alguma preferência durante a execução, atualize o
  cabeçalho no arquivo.
- **Confirmar aprovação antes de retomar**: como `writing-plans` salva
  o arquivo antes da rodada única, existir um arquivo em `docs/planos/`
  não prova que o plano foi aprovado. Só retome a execução com
  evidência de aprovação (cabeçalho `## Decisões de execução` já
  gravado, tarefas já iniciadas/concluídas ou confirmação explícita do
  Matheus). Sem essa evidência — inclusive quando o cabeçalho faltar
  por interrupção antes da confirmação —, não comece a implementar:
  peça a aprovação do plano/spec junto apenas das preferências ainda
  desconhecidas e grave o cabeçalho ao confirmar.
- **Ler e persistir lacunas na retomada**: em um plano já aprovado
  retomado após compactação de contexto ou em outra sessão, leia o
  cabeçalho `## Decisões de execução` antes de agir e reutilize as
  decisões registradas **sem perguntar novamente**. Se o cabeçalho
  estiver ausente ou incompleto, pergunte apenas os campos faltantes e
  **crie ou atualize imediatamente** o cabeçalho no arquivo com todos
  os valores recuperados/confirmados (o mesmo vale se o Matheus
  informar uma preferência diferente na retomada).
- **Reconciliar checklist com o Git**: antes de iniciar o próximo item
  pendente (sobretudo tarefas dependentes), verifique o estado real do
  repositório (`git status`, `git log` e `git worktree list` quando
  houver grupos `[P<n>]`). Se uma tarefa anterior ainda tiver worktree
  não integrada, commit pendente (com `Commit: por tarefa`) ou
  alterações inacabadas, conclua a integração/commit — ou ajuste o
  checklist para refletir o estado real — antes de avançar.

## Limite de iterações (circuit breaker)

Os gates de revisão e validação (`code-review-gate` — incluindo os
revisores de UI quando disparados —, `revisor-conformidade` e
`executor-casos-teste`) têm um teto explícito para evitar loops de
ping-pong em código legado ou requisitos com trade-offs:

- **Limite por gate**: **máximo 2 tentativas de correção** após o
  primeiro achado crítico (`🔴`) ou CT falhando (`❌`) — ou seja:
  avaliação inicial → tentativa 1 de correção + reavaliação →
  tentativa 2 de correção + reavaliação.
- **Escopo do contador**: independente por gate (cada tarefa no
  `code-review-gate` tem seu próprio limite; `revisor-conformidade` e
  `executor-casos-teste` têm os seus).
- **Ao atingir o limite**: se **qualquer** achado crítico (`🔴`) ou CT
  falhando (`❌`) aparecer na reavaliação após a 2ª tentativa de
  correção — seja o bloqueio original ou um novo introduzido na
  correção —, **pare automaticamente** (não inicie uma 3ª correção) e
  escale para o Matheus com:
  1. **Resumo do impasse**: qual gate bloqueou, quais achados críticos
     (`🔴`) ou `CTxx`/`CAxx` permanecem (ou surgiram) e o que foi
     tentado nas 2 rodadas.
  2. **Arquivos envolvidos**: caminhos com `arquivo:linha` (e spec/CT
     afetados, quando aplicável).
  3. **Opções objetivas de decisão**: caminhos concretos para destravar
     (ex.: aceitar o trade-off e seguir, ajustar a spec/CT, autorizar
     nova rodada com orientação explícita ou intervir manualmente).
- **Retomada**: só avance ou volte a editar após a decisão do Matheus:
  - Se ele **autorizar nova rodada** com direção explícita, o gate
    **continua bloqueado** até corrigir e reavaliar (o contador
    reinicia para aquela direção).
  - No **`code-review-gate`** (e na conformidade quando for trade-off
    aceito sem divergência em CT), só considere o gate liberado/tarefa
    concluída com pendência quando o Matheus **aceitar explicitamente o
    crítico específico**, registrando a decisão no plano (ou na spec,
    se for decisão de escopo).
  - No **`executor-casos-teste` (passo 5b)**, aceitar o comportamento
    divergente **não libera o gate imediatamente**: inicia o fluxo do
    passo 5b (atualizar a spec, refazer os CTs afetados, ajustar os
    `CAxx` no plano, repetir a conformidade e re-executar os CTs; o
    contador reinicia para essa nova validação).

## Documentação final

`documentacao-implementacao` gera um markdown da entrega (contratos,
rotas, comportamento de tela, impacto) a partir do diff real. É
**obrigatória** ao fim de toda implementação, sem oferta nem pergunta:

| Fluxo | Quando gerar |
|---|---|
| **Trivial** | Não gera. Só se o Matheus pedir. |
| **Pequena** | Depois da conformidade inline (e dos casos de teste executados, quando houver mudança de comportamento observável de API ou UI). |
| **Grande** | Depois da conformidade sem crítico e dos casos de teste executados. |
| **Bug** | Depois da correção revisada (e commitada, se for o caso). |

- Crítico aberto no review, na conformidade ou CT falhando → resolva
  antes; a documentação descreve a entrega final.
- Pule só com pedido explícito nesta conversa ("sem documentação
  dessa vez"), e só naquela tarefa.
- O relatório final cita o caminho do documento gerado.
- Título e descrição do MR/PR saem desse documento, sem "Generated
  with Claude Code" nem outra atribuição (ver "Texto do MR" em
  `documentacao-implementacao`).
- Roda inline: quem orquestrou acompanhou a entrega inteira.

## Diff da tarefa

O review de uma tarefa olha **só** o que ela mudou. Os comandos (worktree
ou diretório principal) estão em "Diff da tarefa" de `regras-de-codigo`.
Ao disparar o `revisor-arquiteto` (e os revisores de UI), passe no
prompt o comando exato de diff (ou a worktree + lista de arquivos) —
eles não adivinham o escopo.

## Diff de UI: revisores de acessibilidade e responsividade

Tarefa cujo diff cria ou muda componente/tela, estilo ou tema dispara,
com execução por subagents, o `revisor-acessibilidade` e o
`revisor-responsividade` no mesmo turno do `revisor-arquiteto`. Sem
diff de UI, não dispare nenhum dos dois. Antes de revisar uma tarefa
com arquivo de frontend, leia [`diff-de-ui.md`](diff-de-ui.md): o que
conta como diff de UI, as regras de disparo e a validação no navegador.

## Execução em paralelo

Quando delegação e worktrees estiverem disponíveis e autorizadas, tarefas
do mesmo grupo `[P<n>]` rodam ao mesmo tempo, um agent por tarefa, no
máximo 4 por vez, cada uma em worktree própria. Caso contrário, execute
as tarefas em sequência. Antes de disparar um grupo, leia
[`execucao-paralela.md`](execucao-paralela.md): o que cada agent
recebe, o preparo da worktree por gerenciador de pacotes e como
integrar e limpar depois.

## Modelo por criticidade

No Claude Code, agents herdam o modelo da conversa (`model: inherit`);
passe `model` no `Agent` conforme a tag de criticidade do plano. No AGY,
herde o modelo da conversa (`Model: "inherit"`) por padrão — só passe
`flash` (`[baixa]`) ou `pro` (`[alta]`) se o usuário pedir explicitamente
para variar o modelo. No Codex, herde o modelo da conversa, salvo pedido
explícito do usuário:

- `[baixa]` (mecânica, sem regra de negócio) → `haiku` (Claude Code).
- média (padrão, sem tag) → não passe `model` / `inherit`.
- `[alta]` (auth, pagamentos, migração/exclusão de dados, domínio
  central) → `opus` (Claude Code).

Criticidade incerta = média.

## Contexto que o subagent recebe

- **Instruções do projeto**: `CLAUDE.md` no Claude Code; `AGENTS.md`
  no Codex; `AGENTS.md` e `GEMINI.md` no AGY. Confirme quais instruções
  o harness fornece ao subagent.
- **Precisa ler o repo**: padrões que só existem no código.
- **Só se estiver no prompt**: tudo que foi combinado nesta conversa e
  não está em arquivo. Na dúvida, inclua.

Checklist mínimo ao disparar subagent fora do Claude Code (Codex e AGY):

- **Roteiro do agent e localização do plugin**: passe o caminho
  resolvível de `agents/<nome>.md`. Se colar o conteúdo do roteiro no
  prompt em vez do caminho, inclua também a raiz instalada do plugin
  sempre que o subagent precisar ler skills sob demanda (incluindo
  skills condicionais, como `convencoes-frontend` no
  `revisor-arquiteto`).
- **Skills do frontmatter**: todas as skills listadas em `skills:` do
  agent — injetadas diretamente no prompt ou carregadas pelo subagent
  antes de agir a partir de um caminho resolvível do plugin/catálogo de
  skills (cada `agents/*.md` também as lista no início do corpo).
- **`CAxx` aplicáveis**: texto completo dos critérios de aceitação,
  regras de negócio, restrições técnicas e decisões combinadas na
  conversa relevantes para a tarefa.
- **Escopo de diff**: comando exato de diff ou worktree + lista de
  arquivos da tarefa (obrigatório para revisores).

## Retorno enxuto dos agents

O resumo do agent entra inteiro no contexto principal. Todos os agents
deste plugin devolvem só o essencial, sem repetir o diff nem colar
saída de ferramenta:

- Implementação: arquivos criados/alterados, testes adicionados (1
  linha cada), resultado final dos testes, pendências.
- Review: `✅ Sem achados.` quando limpo; senão só os achados
  (severidade, `arquivo:linha`, correção sugerida).

## Quando pular etapas

- Tarefa trivial → direto ao ponto (ver "Tamanho da tarefa").
- Spec/plano já dados pelo Matheus → confirme e siga, sem refazer.
- Retomada de plano já aprovado em `docs/planos/` → leia o cabeçalho
  `## Decisões de execução`, reconcilie o checklist com o Git e siga do
  próximo item pendente sem repetir a rodada única (ver "Persistência e
  retomada").
- Pedido explícito para pular uma etapa → respeite naquela tarefa.

## Progresso na interface

Plano com mais de uma tarefa → use as ferramentas de progresso disponíveis
no harness, espelhando o checklist de `docs/planos/` (detalhes em
`writing-plans`). Se não houver ferramenta equivalente, mantenha o checklist.

## Subagents disponíveis

Todos respondem em português do Brasil:

- `parceiro-tdd` — TDD de uma tarefa de lógica.
- `implementador-frontend` — tela/componente de apresentação, sem TDD.
- `revisor-arquiteto` — `code-review-gate` read-only.
- `revisor-acessibilidade` — acessibilidade do diff, só em diff de UI.
- `revisor-responsividade` — responsividade/mobile first do diff, só
  em diff de UI.
- `gerador-modulo` — `clean-architecture-scaffold`.
- `revisor-conformidade` — implementação vs. spec, no fim do plano.
- `executor-casos-teste` — executa os casos de teste de
  `docs/casos-teste/` (endpoints e telas), depois da conformidade
  (dispensado em tarefa pequena puramente interna).
- `investigador-bugs` — causa raiz de bug relatado.

Mensagem de commit não usa subagent: o orquestrador escreve.
