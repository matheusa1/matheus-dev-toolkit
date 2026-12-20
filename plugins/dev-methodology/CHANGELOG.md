# Changelog

Versões do plugin `dev-methodology` (semver). A versão vale para as
duas manifests (`.claude-plugin/plugin.json` e
`.codex-plugin/plugin.json`), que sobem sempre juntas. O Release Please
atualiza este arquivo e os manifestos no PR de release.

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
