# Changelog

Versões do plugin `dev-methodology` (semver). A versão vale para as
duas manifests (`.claude-plugin/plugin.json` e
`.codex-plugin/plugin.json`), que sobem sempre juntas. O Release Please
atualiza este arquivo e os manifestos no PR de release.

## [1.1.1](https://github.com/matheusa1/matheus-dev-toolkit/compare/v1.1.0...v1.1.1) (2026-12-28)


### Bug Fixes

* **agy-agents-e-logo:** 🐛 corrige frontmatter dos agents e metadados do plugin no AGY ([5e3d847](https://github.com/matheusa1/matheus-dev-toolkit/commit/5e3d847a1316fab142caf41915e6c2c9d7ce47c8))
* **agy-agents-e-logo:** 🐛 corrige frontmatter dos agents e metadados do plugin no AGY ([290ae98](https://github.com/matheusa1/matheus-dev-toolkit/commit/290ae987b413f69fa652936421233f228188ca9b))
* **agy-agents-e-logo:** 🐛 habilita rota de navegador nativo no executor-casos-teste do AGY ([d025ce5](https://github.com/matheusa1/matheus-dev-toolkit/commit/d025ce55c415b000d70b827a6cc3583cc7529d9a))
* **agy-agents-e-logo:** 🐛 separa frontmatter nativo dos agents entre AGY e Claude Code ([72c88ec](https://github.com/matheusa1/matheus-dev-toolkit/commit/72c88ecc628e8349e9a04c7a568b3c35a80bf6f5))

## [1.1.0](https://github.com/matheusa1/matheus-dev-toolkit/compare/v1.0.1...v1.1.0) (2026-12-28)


### Features

* ✨ adiciona limite de iterações (circuit breaker) nos loops de revisão e QA ([874cdae](https://github.com/matheusa1/matheus-dev-toolkit/commit/874cdaeec104598e0d4de38473f3a3a27a233536))
* ✨ persiste decisões da rodada única no arquivo de plano ([5e16542](https://github.com/matheusa1/matheus-dev-toolkit/commit/5e1654234729545c83f624fc4a770c51db83726c))
* **adicionar-limite-de-iteracoes-circuit-breaker-no:** ✨ adiciona limite de iterações nos gates de revisão e QA ([ef93433](https://github.com/matheusa1/matheus-dev-toolkit/commit/ef934330d1df5972b246149e0de5f44d9452c8b7))
* **agents:** ✨ torna agents autossuficientes para carregamento de skills ([90e70ce](https://github.com/matheusa1/matheus-dev-toolkit/commit/90e70cef49d4a6573536643a73643f9a465fe822))
* **agy-support:** ✨ adiciona suporte nativo ao Antigravity (AGY) ([7754e65](https://github.com/matheusa1/matheus-dev-toolkit/commit/7754e65078ae73ee706e2014d2fed1f7704b8e6b))
* **agy-support:** ✨ adiciona suporte nativo ao Antigravity (AGY) ([f18109c](https://github.com/matheusa1/matheus-dev-toolkit/commit/f18109c614170e3cf852cc2375f8328f2b9b05db))
* **dispensar-cts-xray-e-execucao-em-app-em-tarefas:** ✨ dispensa CTs Xray e execução em app em tarefas pequenas puramente internas ([04a8f61](https://github.com/matheusa1/matheus-dev-toolkit/commit/04a8f615fcc1863e9b6ef7310d08ce267c193973))
* **dispensar-cts-xray-e-execucao-em-app-em-tarefas:** ✨ dispensa CTs Xray e execução em app em tarefas pequenas puramente internas ([44b9d44](https://github.com/matheusa1/matheus-dev-toolkit/commit/44b9d4485b5fc82027a0760031c06b15c4d13908))
* **persistir-decisoes-da-rodada-unica-no-arquivo-de:** ✨ persiste decisões da rodada única no arquivo de plano ([68ebb02](https://github.com/matheusa1/matheus-dev-toolkit/commit/68ebb02717810bea93cfcc3b883e6c2f472a6dea))
* **tornar-agents-autossuficientes-para-carregamento:** ✨ torna agents autossuficientes para carregamento de skills ([0c6c917](https://github.com/matheusa1/matheus-dev-toolkit/commit/0c6c9179ace86edf08271d5fcaf1e6140026666e))


### Bug Fixes

* **agy-support:** 🐛 ignora comentários de shell antes de detectar heredocs ([181ff7c](https://github.com/matheusa1/matheus-dev-toolkit/commit/181ff7c0e3dd028a19f286ecad6c1d8a870759db))
* **agy-support:** 🐛 rastreia início de palavra respeitando escapes no hook do AGY ([7e7b31d](https://github.com/matheusa1/matheus-dev-toolkit/commit/7e7b31d971668518b1a031b030de313794138663))
* **agy-support:** 🐛 trata continuação de linha e heredoc literal no hook do AGY ([cd798e8](https://github.com/matheusa1/matheus-dev-toolkit/commit/cd798e8e3b4802d06719e728759d4d27a1ab76c7))
* **agy-support:** 🐛 usa parser JSON e ancora comando no hook do AGY ([48645b6](https://github.com/matheusa1/matheus-dev-toolkit/commit/48645b6c4b1731fb29b11951b1dd7b0889c1516d))
* **agy-support:** 🐛 usa python3 com shlex no hook de bloqueio do AGY ([2a188dd](https://github.com/matheusa1/matheus-dev-toolkit/commit/2a188ddea918899ebfdfc48d10f99f89c42ae762))
* **dispensar-cts-xray-e-execucao-em-app-em-tarefas:** 🐛 cobre pedido explícito, spec pronta e reclassificação na dispensa de CTs ([10a2fac](https://github.com/matheusa1/matheus-dev-toolkit/commit/10a2facb66cbaab2d77767e2f88d07fd4bba3a8a))
* **explicitar-impacto-de-sem-commit-no-paralelismo:** 🐛 exige grupo paralelo compilável ao fechar no planejamento ([0d8cb44](https://github.com/matheusa1/matheus-dev-toolkit/commit/0d8cb441485336986d29bb34edae756ffc4fe4cd))
* **explicitar-impacto-de-sem-commit-no-paralelismo:** 🐛 explicita impacto de Sem commit no paralelismo e exige typecheck/build ([2bc4f42](https://github.com/matheusa1/matheus-dev-toolkit/commit/2bc4f42a75b465470ac27afcdd6cbb2df03d356b))
* **explicitar-impacto-de-sem-commit-no-paralelismo:** 🐛 explicita impacto de Sem commit no paralelismo e exige typecheck/build ([c28cdda](https://github.com/matheusa1/matheus-dev-toolkit/commit/c28cdda5d3efc01acce75b8edcba85008b0bc193))
* **tornar-agents-autossuficientes-para-carregamento:** 🐛 exige caminho resolvível do plugin e rejeita YAML inline em skills ([a33295e](https://github.com/matheusa1/matheus-dev-toolkit/commit/a33295e1352524dcc23106922e75f60343f69ffe))

## [1.0.1](https://github.com/matheusa1/matheus-dev-toolkit/compare/v1.0.0...v1.0.1) (2026-12-20)


### Bug Fixes

* **commit-convencoes:** 🐛 bloqueia commit e PR com trailer de atribuição ([5888719](https://github.com/matheusa1/matheus-dev-toolkit/commit/588871965e003dc0e295ec0dbcb2e4f183a479b0))
* **commit-convencoes:** 🐛 checa só o comando ao procurar atribuição ([106aba1](https://github.com/matheusa1/matheus-dev-toolkit/commit/106aba13f80ea042729d8b32554716d5248a1da8))
* **commit-convencoes:** 🐛 reforça em todo prompt que commit e PR vão sem atribuição ([2feebbf](https://github.com/matheusa1/matheus-dev-toolkit/commit/2feebbf97bdc5aa9885f563d1ae043365b1d8134))

## 1.0.0 — 2026-12-08

- Primeira versão estável do Dev Methodology para Claude Code e Codex.
- Novos textos nos marketplaces explicam como o fluxo se adapta ao tamanho da tarefa.
- Logo incluída na listagem e no seletor de plugins do Codex, nos metadados
  do diretório oficial da Anthropic e na documentação do plugin.

## 0.24.1 — 2026-11-02

- Lembrete do `UserPromptSubmit` passa a valer para pedidos repassados
  por outra sessão (coordenador do Projects, relay) e para tarefas de
  CI, configuração, infra e docs do repositório, que as threads
  tratavam como fora da metodologia.

## 0.24.0 — 2026-11-01

- Hook `UserPromptSubmit` (Claude Code) reinjeta a cada mensagem o
  lembrete de carregar `using-dev-methodology`, para sessões em que o
  contexto do `SessionStart` não chega (threads do Projects no Claude
  Desktop).
- Matcher do `SessionStart` passa a incluir `fork`.

## 0.23.0 — 2026-10-27

- Compatibilidade com Codex: marketplace, metadados das skills, hook
  próprio e alternativas para ferramentas e agentes do Claude.
- Validação automatizada da estrutura compartilhada entre os harnesses.

## 0.22.0 — 2026-10-26

- Título e descrição do MR/PR gerados a partir da documentação final
  (`documentacao-implementacao`), sem "Generated with Claude Code",
  link de sessão, `Co-Authored-By` nem outra atribuição.

## 0.21.0 — 2026-10-25

- Documentação final (`documentacao-implementacao`) obrigatória no fim
  de toda tarefa pequena, grande e bug, sem oferta nem pergunta; a
  trivial só gera sob pedido. Sai da rodada única de perguntas.
- Eval de bug confere que a correção termina com a documentação final.

## 0.20.0 — 2026-10-22

- Spec sempre no formato história de usuário (Como/quero/para),
  Objetivo, critérios de aceitação `CAxx` em Dado/quando/então, Regras
  de negócio, Fora do escopo e Resultado esperado.
- Skill `casos-de-teste`: gera os CTs (formato Xray manual) a partir da
  spec, sem viés de implementação, com CTs de endpoint quando há API.
- Agent `executor-casos-teste`: executa os CTs no fim e marca as
  divergências.
- Plano, TDD e conformidade rastreiam `CAxx`; testes e2e derivados dos
  CTs de endpoint, com o `CTxx` no nome.
- Skill `regras-de-codigo`: fonte única de idioma, SOLID, vizinho
  legado, limites de tamanho e comandos de diff, pré-carregada nos
  agents.
- `using-dev-methodology` enxuta: diff de UI e execução paralela em
  arquivos de referência lidos só quando necessários.
- Hook `SessionStart` também roda depois de compactar o contexto.
- CI valida o plugin, os JSON e a igualdade das versões; cenários de
  `claude plugin eval` em `evals/`.

## 0.19.0 — 2026-10-20

- Arquivo com no máximo 150 linhas e função com no máximo 20.

## 0.18.2 — 2026-10-13

- Acessibilidade cobre gráficos, leitura por leitor de tela e
  contraste por estado.

## 0.18.1 — 2026-10-13

- Review barra framework em `application`, import relativo entre
  módulos e vizinho legado como convenção.

## 0.18.0 — 2026-10-13

- Skill `documentacao-implementacao` (documentação final da entrega).

## 0.17.0 — 2026-10-05

- Agents `revisor-acessibilidade` e `revisor-responsividade`.

## 0.16.1 — 2026-09-30

- `.gitignore` de specs e planos contém só `*`.

## 0.16.0 — 2026-09-25

- Fluxo por tamanho de tarefa, rodada única de perguntas e worktrees
  paralelas.

## 0.15.0 — 2026-09-25

- Regras de inglês e SOLID; escopo dos commits corrigido.

## 0.14.0 — 2026-09-23

- Orquestrador redige o commit; paralelismo limitado a 4 tarefas.

## 0.13.0 — 2026-08-06 e anteriores

- 0.11.0: agent `implementador-frontend`, sem TDD.
- 0.10.0: `convencoes-frontend` agnóstica de design system.
- 0.9.0: skill `debugging-sistematico` e agent `investigador-bugs`.
- 0.7.0: planos salvos em arquivo.
- 0.3.1: execução paralela, `commit-conventions` e uso padrão.
- 0.1.0: versão inicial.
