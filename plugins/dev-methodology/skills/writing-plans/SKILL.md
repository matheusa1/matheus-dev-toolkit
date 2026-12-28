---
name: writing-plans
description: Transforma uma especificação já aprovada em um plano de implementação dividido em tarefas pequenas, ordenadas e testáveis. Use depois da skill brainstorming e antes de escrever qualquer código de implementação.
---

# Writing Plans

Objetivo: quebrar uma spec aprovada em tarefas pequenas o suficiente
para cada uma ser implementada com TDD (um ciclo RED-GREEN-REFACTOR
por tarefa, ou poucos ciclos).

## Processo

1. **Liste as tarefas em ordem de dependência.** Cada tarefa deve:
   - Ter um resultado verificável (um teste que passa, um endpoint que
     responde, um componente que renderiza).
   - Ser pequena o suficiente para revisar em poucos minutos.
   - Declarar suas dependências (quais tarefas anteriores ela precisa).
   - Listar os arquivos que cria ou altera (caminhos ou pastas). Essa
     lista é o que limita o diff do code review à tarefa e o que o
     agent paralelo pode tocar.
   - Citar os critérios de aceitação da spec que cobre (`CA01`,
     `CA03`…). Todo CA da spec precisa estar em pelo menos uma tarefa;
     tarefa puramente técnica (ex: migration, wiring de DI) pode não
     citar nenhum. Se sobrar CA sem tarefa, o plano está incompleto.
   - Restrições técnicas levantadas no brainstorming (stack,
     performance, compatibilidade) ficam registradas no plano, numa
     seção `## Restrições técnicas` acima do checklist — a spec não as
     carrega.
   - Se o plano fixar uma rota que os casos de teste deixaram como
     `<rota a definir>`, substitua no arquivo de `docs/casos-teste/`.
     Não mude mais nada nos casos de teste por causa do plano.
   - Cada CT de endpoint vira teste e2e automatizado na tarefa que
     expõe a rota: cite o `CTxx` no item do plano, junto dos `CAxx`.
     Assim o contrato fica coberto como regressão, não só na execução
     manual do fim.
2. **Aponte decisões arquiteturais que a tarefa afeta** (nova camada,
   novo módulo, mudança de contrato) para que o code review saiba o
   que checar depois.
   - **Se a tarefa é de frontend e puramente de apresentação**
     (`components/`, `pages/`, JSX que só renderiza, sem lógica
     própria), registre no item que ela vai por `implementador-frontend`
     (ou inline com `convencoes-frontend`), sem teste unitário nem TDD.
     Se mistura lógica com UI, quebre em duas: lógica (`core`,
     `parceiro-tdd`, com teste) e apresentação (`implementador-frontend`),
     a segunda dependendo da primeira.
3. **Marque quais tarefas podem rodar em paralelo.** Duas tarefas só
   podem ser paralelas se, ao mesmo tempo:
   - Nenhuma depende do resultado da outra (não há import, contrato ou
     tipo que uma precise que a outra já tenha criado).
   - Não tocam nos mesmos arquivos nem em arquivos fortemente
     acoplados (ex: o mesmo `module.ts` de DI).
   - Nenhuma altera `package.json` ou lockfile — tarefa que adiciona,
     remove ou atualiza dependência é sempre sequencial (as worktrees
     paralelas compartilham as dependências do diretório principal, e
     dois lockfiles alterados em paralelo conflitam no merge).
   - Ao fechar o grupo, o projeto precisa continuar compilável — se uma
     tarefa altera contrato ou assinatura já consumido fora do grupo,
     preserve compatibilidade até a tarefa dependente ou agrupe a
     mudança com a migração dos consumidores (em sequência, se houver
     conflito de arquivo), para o typecheck/build pós-integração não
     bloquear a própria migração.
   Agrupe essas tarefas com uma tag `[P<n>]` no checklist — tarefas com
   o mesmo `n` podem ser disparadas ao mesmo tempo; tarefas sem tag ou
   com `n` diferente seguem sequenciais. O caso mais comum é um módulo
   novo em Clean Architecture: domain, application e infra costumam
   ser paralelizáveis entre si (cada camada em seu próprio arquivo),
   mas o endpoint/controller normalmente depende do caso de uso e
   segue depois, sequencial.

   Um grupo pode ter mais de 4 tarefas: o orquestrador fatia o disparo
   em lotes de até 4 (`using-dev-methodology`), não é preciso quebrar o
   grupo por causa disso.
4. **Marque a criticidade de cada tarefa**: `[baixa]`, `[média]`
   (padrão, pode omitir a tag) ou `[alta]`. Alta é para autenticação,
   autorização, pagamentos, migração/exclusão de dados ou lógica de
   domínio central; baixa é para tarefa mecânica sem lógica de negócio
   (ex: ajuste de string, tipagem). Essa tag é o que a skill
   `using-dev-methodology` ("Modelo por criticidade") usa para decidir
   como selecionar o modelo no Claude Code; no Codex e no AGY, herde o
   modelo da conversa salvo pedido explícito do usuário.
5. **Apresente como checklist markdown**, por exemplo:

   ```markdown
   - [ ] 1. Criar entidade de domínio `TOrder` + testes unitários (CA03, CA04) — `domain/entities/`
   - [ ] 2. [P1] Implementar caso de uso `CreateOrder` (application) + testes (CA02, CA05) — `application/use-cases/create-order*`
   - [ ] 3. [P1] Implementar repositório TypeORM (infra) + testes de integração (CA09) — `infra/repositories/`
   - [ ] 4. [alta] Expor endpoint REST no controller + testes e2e (depende de 2 e 3, valida pagamento; CA10; CT04) — `infra/http/`
   ```

   Aqui as tarefas 2 e 3 dependem só da 1 (entidade já existe) e não
   compartilham arquivo entre si, então podem ser disparadas juntas
   (`[P1]`), ambas com criticidade média (sem tag). A tarefa 4 depende
   das duas, fica fora do grupo paralelo, e é `[alta]` porque valida
   pagamento — no Claude Code o agente de implementação/revisão usa
   `opus`; no Codex e no AGY, herda o modelo salvo pedido explícito.

6. **Salve o plano em arquivo**, não só na conversa:
   `docs/planos/AAAA-MM-DD-nome-tarefa.md`, usando a data atual e o
   mesmo nome curto em kebab-case da spec correspondente (ex:
   `docs/planos/2026-07-27-login-social.md`), com o checklist markdown
   do passo 5 (incluindo tags `[P<n>]` e criticidade).
   - Se `docs/planos/` ainda não existe no projeto, crie-a e adicione
     um `docs/planos/.gitignore` com este conteúdo, para os planos
     ficarem no disco mas fora do versionamento:

     ```gitignore
     *
     ```

     O conteúdo é exatamente essa única linha `*` — **não** adicione
     `!.gitignore` nem qualquer outra exceção: o próprio `.gitignore`
     também deve ficar fora do versionamento, junto com os planos.
   - Este arquivo é a fonte de verdade do plano e das decisões de
     execução durante toda a implementação — as ferramentas de
     progresso disponíveis espelham esse checklist, mas o arquivo é o
     que sobrevive a uma compactação de contexto ou a uma nova sessão.

   - **Tarefa pequena**: o mesmo arquivo já começa com a seção
     `## Spec` escrita pelo `brainstorming`; acrescente o checklist
     abaixo dela em `## Plano`. Não existe arquivo em
     `docs/especificacao/` nesse caso.

7. **Peça confirmação numa rodada única** (use a ferramenta de perguntas disponível): aprovar
   o plano (e a spec, na tarefa pequena), citando o arquivo de casos de
   teste (quando houver), junto com as decisões de
   execução — subagents ou inline, commit por tarefa, e conformidade
   final (só tarefa grande). Perguntas, opções e regras em
   `dev-methodology:using-dev-methodology` → "Perguntas: uma rodada
   só" (carregue-a se ainda não estiver nesta sessão). Depois dessa
   rodada, execute o plano sem novas perguntas de processo.

8. **Persista as decisões no topo do arquivo de plano** logo após a
   confirmação da rodada única, antes de iniciar a primeira tarefa.
   Adicione um cabeçalho curto no topo de
   `docs/planos/AAAA-MM-DD-nome-tarefa.md` (logo após o título `# ...`,
   se houver, e acima de `## Spec` na tarefa pequena ou de
   `## Restrições técnicas`/checklist na tarefa grande):

   ```markdown
   ## Decisões de execução

   - **Execução**: `subagents` | `inline`
   - **Commit**: `por tarefa` | `sem commit`
   - **Conformidade**: `revisor-conformidade` | `inline`
   - **Branch base**: `<branch>`
   ```

   - Na tarefa pequena, preencha `Conformidade` como `inline` (não
     entra na rodada única, mas fica explícito para a retomada).
   - `Branch base` registra a branch de referência de onde a entrega
     saiu (ex.: `main`, `develop`), usada depois nos comandos de diff
     da branch (`regras-de-codigo`).
   - Se o Matheus alterar alguma preferência no meio do plano,
     atualize esse cabeçalho no arquivo antes de seguir.
   - **Ao retomar um plano já aprovado** (após compactação de contexto
     ou em outra sessão), leia esse cabeçalho junto com o checklist,
     reconcilie o estado com o Git e reutilize as decisões já
     registradas sem repetir a rodada única; se não houver evidência de
     aprovação ou faltarem campos, siga "Persistência e retomada" em
     `dev-methodology:using-dev-methodology` e persista imediatamente o
     cabeçalho atualizado.

## Regras

- Não junte múltiplas responsabilidades em uma tarefa só (ex: domínio +
  infra + endpoint tudo junto) — quebre por camada quando fizer
  sentido para a arquitetura do projeto.
- Se o plano mudar durante a implementação (descoberta de algo novo),
  atualize o checklist explicitamente antes de continuar, não
  silenciosamente — no arquivo em `docs/planos/` e nas tasks, não só
  na conversa.
- Marque cada tarefa como concluída somente depois que o code review
  da tarefa (`code-review-gate`) não tiver mais problemas críticos —
  ou, após escalonamento pelo circuit breaker, quando o Matheus
  aceitar explicitamente o crítico específico e essa decisão estiver
  registrada no plano (autorizar nova rodada mantém a tarefa bloqueada
  até a nova revisão) — e depois de concluir a integração da worktree
  (em grupo `[P<n>]`) e o commit da tarefa (quando `Commit: por
  tarefa`).
- Na dúvida se duas tarefas podem ser paralelas, não marque — trate
  como sequencial. Conflito de merge custa mais caro que rodar em
  série.

## Rastreie o progresso no harness

Assim que o plano for confirmado, use `TaskCreate`/`TaskUpdate` no Claude
Code, `update_steps` no AGY ou ferramentas equivalentes disponíveis no
Codex. Se não existirem, mantenha o checklist do arquivo atualizado e
informe o progresso na conversa.

- Crie uma task por item do checklist, na mesma ordem/dependência do
  plano.
- Ao começar uma tarefa, marque-a como em andamento antes de escrever
  qualquer código.
- Ao terminar uma tarefa (TDD completo + code review sem críticos ou
  com crítico específico explicitamente aceito pelo Matheus e
  registrado no plano — nunca enquanto houver nova rodada pendente — +
  integração da worktree e commit da tarefa, quando aplicáveis),
  marque-a como concluída imediatamente — não acumule várias tarefas
  prontas para marcar todas de uma vez no final.
- Se o plano mudar durante a execução (nova tarefa, tarefa quebrada em
  duas, tarefa cancelada), atualize as tasks correspondentes junto com
  o checklist markdown **e** o arquivo em `docs/planos/`, para as três
  fontes não ficarem divergentes.
