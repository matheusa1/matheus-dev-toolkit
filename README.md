# matheus-toolkit

Marketplace pessoal de plugins para o Claude Code e para o Codex CLI.

## Plugins

- **dev-methodology** — metodologia de desenvolvimento agnóstica de
  projeto: brainstorm→spec, casos de teste derivados da spec e
  executados no fim, TDD forçado, code review com gate de
  severidade (+ revisores de acessibilidade e responsividade em diff de
  UI), debugging sistemático, execução paralela em worktrees, commits
  em Conventional Commits, scaffolding de Clean Architecture/DDD e
  documentação final da implementação. Ver
  `plugins/dev-methodology/README.md`.

## Instalar (Claude Code)

O marketplace já está publicado em
[`matheusa1/matheus-dev-toolkit`](https://github.com/matheusa1/matheus-dev-toolkit)
(branch `main`).

1. Registre o marketplace (uma vez por máquina):

   ```bash
   /plugin marketplace add matheusa1/matheus-dev-toolkit
   ```

2. Instale o plugin:

   ```bash
   /plugin install dev-methodology@matheus-toolkit
   /reload-plugins
   ```

3. Para deixar ativo em todo projeto sem instalar de novo, declare no
   `~/.claude/settings.json` (todos os projetos) ou no
   `.claude/settings.json` de um projeto:

   ```json
   {
     "extraKnownMarketplaces": {
       "matheus-toolkit": {
         "source": { "source": "github", "repo": "matheusa1/matheus-dev-toolkit" }
       }
     },
     "enabledPlugins": {
       "dev-methodology@matheus-toolkit": true
     }
   }
   ```

## Desenvolver o plugin

### Testar uma mudança local antes de publicar

Dentro de qualquer projeto, aponte para o clone deste repo:

```bash
claude --plugin-dir /caminho/para/matheus-dev-toolkit/plugins/dev-methodology
```

Isso carrega a versão local só nessa sessão, sem passar pelo
marketplace.

### Versionar

O Release Please usa os Conventional Commits da `main` para propor
a próxima versão em um PR. Use `fix` para correções, `feat` para
funcionalidades e marque mudanças incompatíveis com `!` ou
`BREAKING CHANGE`. Em merges com squash, mantenha esse padrão no
título ou na mensagem do commit que entra na `main`.

O Claude Code usa o campo `version` para saber se há atualização:
**mudança sem subir a versão não chega a quem já tem o plugin
instalado.** Commits como `docs`, `refactor` e `chore`, sozinhos, não
geram release. Se a mudança altera o comportamento de uma skill, agent
ou hook, use `fix` ou `feat`, mesmo que o arquivo seja Markdown.

O PR de release atualiza a versão dos dois manifestos e o
`plugins/dev-methodology/CHANGELOG.md`. Após o merge, a automação
publica a tag e a GitHub Release correspondentes.

Para iniciar o fluxo, publique a tag `v1.0.0` no commit da `main` que
introduziu a versão 1.0.0 em ambos os manifestos. A automação roda
no próximo push à `main` ou por execução manual nessa branch.

O workflow usa o `GITHUB_TOKEN` gerado pelo GitHub Actions. O
repositório precisa ter a opção **Allow GitHub Actions to create and
approve pull requests** habilitada. Nos PRs de release, alguém com
acesso de escrita precisa clicar em **Approve workflows to run** para
iniciar os checks. [Permissões do token padrão no GitHub Actions](https://docs.github.com/en/actions/concepts/security/github_token)

### Validar antes de subir

```bash
claude plugin validate .
claude plugin validate plugins/dev-methodology
python3 scripts/validate-codex-plugin.py
sh scripts/test-block-attribution.sh
```

O CI (`.github/workflows/validate.yml`) roda isso em todo pull
request, junto com a checagem dos JSON, das versões Claude Code ×
Codex iguais, da entrada no CHANGELOG e das skills pré-carregadas pelos
agents, além do marketplace, hooks e metadados das skills do Codex, e
dos testes do hook que bloqueia atribuição em commit e PR.
Mudou uma regra do fluxo? Rode também as evals do plugin (ver
"Evals" no README do plugin).

### Publicar uma mudança

Depois do merge do PR de release, atualize o marketplace em cada
máquina:

```bash
/plugin marketplace update matheus-toolkit
/reload-plugins
```

## Codex

Este repo também expõe um marketplace pro [Codex CLI](https://developers.openai.com/codex)
(`.agents/plugins/marketplace.json` na raiz + `.codex-plugin/plugin.json`
dentro de cada plugin, ex. `plugins/dev-methodology/.codex-plugin/plugin.json`).

### Instalar

```bash
codex plugin marketplace add matheusa1/matheus-dev-toolkit
codex plugin add dev-methodology@matheus-toolkit
```

### Testar uma mudança local

```bash
codex plugin marketplace add /caminho/para/matheus-dev-toolkit
codex plugin add dev-methodology@matheus-toolkit
```

### Atualizar depois do merge

```bash
codex plugin marketplace upgrade matheus-toolkit
codex plugin add dev-methodology@matheus-toolkit
```

### Compatibilidade e limitações

As skills são compartilhadas. No Claude Code, o plugin carrega os agents
nomeados e seus hooks (início de sessão e lembrete a cada mensagem). No
Codex, os roteiros em `agents/*.md` são consultados pelas skills e podem
ser repassados a subagentes disponíveis e autorizados, ou executados
inline. A disponibilidade de ferramentas e de modelos depende do ambiente.

O Codex desktop suporta o hook de sessão de plugins locais após revisão e
confiança explícita na definição do hook. A disponibilidade em outras
superfícies pode variar; sem o hook, invoque `using-dev-methodology`
explicitamente no início da tarefa. Inicie uma nova conversa após instalar.

O caminho de `source.path` do marketplace é relativo à raiz do repositório.
Depois de alterar o plugin, atualize a instalação e reinicie o aplicativo
para carregar a cópia atualizada.
