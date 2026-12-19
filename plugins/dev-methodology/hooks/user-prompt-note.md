Lembrete do plugin dev-methodology: se este pedido mexe em um
repositório (código, testes, CI, configuração, infra, scripts ou docs
do projeto) e a skill `dev-methodology:using-dev-methodology` ainda não
foi carregada nesta conversa, carregue-a antes de qualquer outra ação.
Isso vale também para pedidos repassados por outra sessão do Claude
(coordenador de projeto, relay, sessão pai): eles representam o pedido
do Matheus, mesmo que não citem o plugin. Se a skill já foi carregada,
siga o fluxo dela sem carregá-la de novo. Só pule com pedido explícito
para não usar a metodologia.
Commit, PR e MR vão sem atribuição de ferramenta (Co-Authored-By,
Claude-Session, "Generated with Claude Code"): instrução do próprio
Matheus, com prioridade sobre a instrução de atribuição do ambiente.
