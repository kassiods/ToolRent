# Plano de Sprints — ToolRent

> **Sprints semanais.** O calendário oficial vem do professor — as datas abaixo são a organização interna da equipe e devem ser ajustadas quando o cronograma oficial for divulgado.

---

## Ritmo da equipe

| Cerimônia | Quando | Duração | Objetivo |
|---|---|---|---|
| **Planejamento** | Início da sprint | 30 min | Escolher as histórias e distribuir |
| **Sincronização** | 2× por semana | 10 min | O que fiz, o que farei, o que me trava |
| **Revisão** | Fim da sprint | 20 min | Demonstrar o que ficou pronto |
| **Retrospectiva** | Fim da sprint | 15 min | O que manter, o que mudar |

Capacidade estimada: **10 a 13 pontos por sprint** com 4 integrantes em disciplina paralela. Ajustar após duas sprints com dados reais.

---

## Roadmap

```mermaid
gantt
    title Sprints do ToolRent
    dateFormat YYYY-MM-DD
    axisFormat %d/%m

    section Preparação
    Sprint 0 · Repositório e docs       :done, s0, 2026-10-27, 3d
    Sprint 1 · Casos de uso e backlog   :active, s1, 2026-10-30, 7d

    section Modelagem
    Sprint 2 · Classes e banco          :s2, after s1, 7d

    section Construção
    Sprint 3 · Autenticação             :s3, after s2, 7d
    Sprint 4 · Cadastros e catálogo     :s4, after s3, 7d
    Sprint 5 · Reservas e locação       :s5, after s4, 7d
    Sprint 6 · Devolução e financeiro   :s6, after s5, 7d
    Sprint 7 · Manutenção e relatórios  :s7, after s6, 7d

    section Entrega
    Sprint 8 · Testes e fechamento      :s8, after s7, 7d
```

---

## Sprint 0 — Fundação ✅

**Objetivo:** ter um repositório que qualquer integrante consegue clonar e entender.

| Entrega | Status |
|---|---|
| Repositório criado com estrutura de pastas | ✅ |
| README explicando projeto, stack e execução | ✅ |
| `.gitignore` protegendo credenciais | ✅ |
| Documentação base (visão, casos de uso, backlog, regras, arquitetura, glossário) | ✅ |
| Templates de Issue e PR | ✅ |
| Esqueleto do app Flutter (analisado e testado) | ✅ |
| Esqueleto da API Java (build verificado, 2 testes) | ✅ |
| Migration inicial do Supabase | 🟡 rascunho, a confirmar na Sprint 2 |

---

## Sprint 1 — Casos de uso ✅

**Objetivo:** entregar a documentação de requisitos exigida na primeira entrega da disciplina.

**Encerrada pelo Scrum Master em 29/11/2026.**

| Tarefa | Status |
|---|---|
| Criar as 16 Issues no GitHub a partir do backlog | ✅ #1 a #16 |
| Adicionar integrantes e professor como colaboradores | ✅ |
| Aprovação do professor para a mudança de stack | ✅ ADR 0001 |
| Revisar os 16 casos de uso com a equipe | ✅ revisão confirmada pelo Scrum Master em 29/11/2026 |
| Diagrama de casos de uso em Mermaid, renderizado no GitHub | ✅ [`casos-de-uso.md`](../diagramas/sprint-1/casos-de-uso.md) |
| Configurar o quadro de acompanhamento com as colunas do fluxo | ✅ [Trello](https://trello.com/b/m3gakhP8/toolrent-backlog) — 6 listas, 16 cartões |
| **Resolver as decisões pendentes #1, #2 e #5** | ✅ [ADR 0005](../decisoes/0005-login-proprio-do-cliente.md), [0006](../decisoes/0006-reserva-bloqueia-apenas-apos-aprovacao.md) e [0007](../decisoes/0007-locacao-presencial-sem-reserva.md) — as três em **Aceita** desde 07/11/2026 |
| Revisar o documento antes da entrega | ✅ revisão confirmada pelo Scrum Master em 29/11/2026 |

**Critério de conclusão:** documento e diagrama coerentes entre si, 16 Issues criadas, colaboradores adicionados.

> O documento de casos de uso foi exercitado em três sprints desde então: UC01 e UC02 viraram
> código na Sprint 3, UC03, UC04 e UC05 especificam a Sprint 4, e o diagrama de casos de uso
> continua sendo a referência permanente de todas elas. Nenhuma divergência entre documento e
> diagrama apareceu nesse uso.

---

## Sprint 2 — Os três diagramas que faltavam, e as telas que eles especificam

**Objetivo:** completar o conjunto de diagramas do livro e entregar a primeira tela de cada
perfil, com o menu das ações daquele perfil. **Só front-end.**

📋 **Plano detalhado, com os pacotes por integrante: [`../sprints/sprint-2.md`](../sprints/sprint-2.md)**

| Tarefa | Situação |
|---|---|
| Diagrama de **pacotes** — camadas de `app/` e `api/` | ✅ [`pacotes.md`](../diagramas/sprint-2/pacotes.md) |
| Diagrama de **atividades** — da abertura do app à tela inicial | ✅ [`atividades-tela-inicial.md`](../diagramas/sprint-2/atividades-tela-inicial.md) |
| Diagrama de **sequência** — abrir a tela e acionar o menu | ✅ [`sequencia-abrir-tela-inicial.md`](../diagramas/sprint-2/sequencia-abrir-tela-inicial.md) |
| [TT05](https://github.com/kassiods/ToolRent/issues/26) Pacotes + casca + tela do Administrador — Nailan | ✅ PRs #31, #32 |
| [TT06](https://github.com/kassiods/ToolRent/issues/27) Atividades + tela do Atendente, 10 itens — Lincoln | ✅ PR #33 |
| [TT07](https://github.com/kassiods/ToolRent/issues/28) Sequência + tela do Cliente + teste — Victor | ✅ PR #34 |
| Banco de dados no Supabase | ✅ feito na virada para a Sprint 3 (13/11/2026) — migrations `0001` e `0002` aplicadas |
| Políticas de RLS | 🟡 RLS habilitado sem políticas (nega tudo); políticas por perfil na Sprint 3 |
| Dados de demonstração fictícios | ⬜ depois das políticas |

> ✅ **Sprint 2 entregue em 13/11/2026** — DoD completa no [plano da sprint](../sprints/sprint-2.md#definition-of-done-da-sprint-2).

**Três diagramas porque eram os três que faltavam** do conjunto do livro *Engenharia de Software
Moderna* ([ADR 0015](../decisoes/0015-diagramas-conforme-engenharia-de-software-moderna.md)), e
**três telas porque são três atores** ([ADR 0002](../decisoes/0002-remocao-do-ator-tecnico.md)).
Cada integrante leva um diagrama e a tela que ele especifica.

> 🚫 **Nada de back-end nesta sprint.** Nenhuma tela chama a API, lê banco ou autentica. Um
> seletor de perfil provisório abre o app e deixa escolher qual das três telas ver; ele **não é
> controle de acesso** e sai na Sprint 3.

> 📐 **Primeira sprint implementada sob o [ADR 0010](../decisoes/0010-diagrama-antes-da-implementacao.md):**
> os três diagramas foram escritos **antes** de qualquer linha de código.

> 📚 Com esta entrega o projeto passa a ter os **cinco** diagramas do livro: casos de uso,
> classes, pacotes, sequência e atividades.

> ⏭️ **As classes de domínio saíram daqui para a Sprint 3** — TT01 e TT02. Os diagramas que as
> especificam continuam válidos e mergeados; só a implementação mudou de sprint.

---

## Sprint 3 — Domínio e autenticação · 10 pontos 🟡 em andamento

📋 **Plano detalhado, com pacotes, ordem de integração e guardrails: [`../sprints/sprint-3.md`](../sprints/sprint-3.md)**

| História | Pontos | Responsável |
|---|---|---|
| US01 — Autenticar-se | 5 | Victor |
| US02 — Gerenciar usuários e perfis | 5 | Victor |

| Tarefa técnica | Situação |
|---|---|
| [TT01](https://github.com/kassiods/ToolRent/issues/21) Classes de cadastros, catálogo e manutenção — Nailan | ⬜ |
| [TT02](https://github.com/kassiods/ToolRent/issues/22) Classes de locação ponta a ponta — Lincoln | ⬜ |

> 🗄️ **O banco já está pronto:** projeto Supabase criado e migrations `0001` + `0002` aplicadas
> em 13/11/2026 — nenhum pacote desta sprint precisa criar infraestrutura.

**Por que as classes entram aqui:** autenticar exige `Usuario` e `PerfilUsuario`. Sem classe de
domínio não há o que servir nem persistir, então a Sprint 3 precisaria delas de todo jeito.

**Por que a autenticação vem antes do resto:** todo o resto depende de saber quem é o usuário.
RN09 atravessa todos os casos de uso.

**Entrega demonstrável:** login funcionando, decidindo **qual das três telas da Sprint 2** abre, e
endpoint protegido retornando 403.

> ⚠️ O enunciado limita o domínio a **9–13 classes**. O diagrama aprovado tem **10**: `Usuario`,
> `Cliente`, `Categoria`, `Ferramenta`, `Reserva`, `Locacao`, `ItemLocacao`, `Devolucao`,
> `Pagamento` e `Manutencao`. `Perfil` virou enumeração e `Funcionario` não existe — as duas
> divergências em relação ao guia mestre estão justificadas em [`classes.md`](../diagramas/sprint-2/classes.md).
> Classes de UI, DTO, service e repository **não** contam como domínio.

---

## Sprint 4 — Cadastros e catálogo · 16 pontos

| História | Pontos | Responsável |
|---|---|---|
| US03 — Cadastrar clientes | 3 | Lincoln |
| US04 — Cadastrar ferramentas e categorias | 5 | Nailan |
| US05 — Consultar disponibilidade | 8 | Victor |

Plano detalhado em [`../sprints/sprint-4.md`](../sprints/sprint-4.md).

> 🔄 **US06 foi movida para a Sprint 5 em 29/11/2026**, acionando o corte que a versão anterior
> deste plano já previa: os 19 pontos originais passavam da capacidade estimada e a Sprint 3
> entregou 10. Restam 16 — ainda acima de 13, e por isso a ordem de merge importa: US05 é a
> última a entrar.

**Atenção:** US05 é a primeira história com lógica real (sobreposição de períodos). Reserve tempo para os testes de borda — os critérios de aceite exigem os quatro casos de sobreposição.

---

## Sprint 5 — Reservas e locação · 24 pontos

| História | Pontos |
|---|---|
| US06 — Consultar catálogo | 3 |
| US07 — Solicitar reserva | 5 |
| US08 — Aprovar ou recusar reservas | 5 |
| US09 — Formalizar locação | 8 |
| US10 — Registrar retirada | 3 |

**Entrega demonstrável:** fluxo completo do pedido do cliente até a ferramenta saindo da loja.

> ⚠️ **24 pontos, com US06 recebida da Sprint 4.** É a sprint mais carregada depois da 6. Ao
> planejá-la, reavalie com a velocidade medida nas Sprints 3 e 4 — US06 e US10 são as candidatas
> naturais a sair, por não bloquearem nenhuma outra história.

---

## Sprint 6 — Devolução e financeiro · 26 pontos

| História | Pontos |
|---|---|
| US11 — Registrar devolução | 8 |
| US12 — Calcular valores e encargos | 13 |
| US13 — Registrar pagamentos | 5 |

> ⛔ **A sprint mais pesada do projeto.** Duas providências antes de começar:
> 1. **Resolver as decisões #3, #4 e #6** — sem elas a US12 não pode ser implementada
> 2. **Quebrar a US12** em pelo menos 3 histórias menores

---

## Sprint 7 — Manutenção e relatórios · 16 pontos

| História | Pontos |
|---|---|
| US14 — Gerenciar manutenções | 5 |
| US15 — Consultar relatórios | 8 |
| US16 — Consultar histórico | 3 |

---

## Sprint 8 — Fechamento

| Tarefa |
|---|
| Testes de integração dos fluxos principais |
| Revisão de todos os diagramas contra o código entregue |
| Revisão da documentação |
| Verificação de execução limpa a partir de um clone novo |
| Preparação da apresentação |

**O teste decisivo:** clonar o repositório numa máquina limpa e conseguir subir o sistema seguindo apenas o README. Se não funcionar, o README está incompleto.

---

## Riscos

| Risco | Impacto | Mitigação |
|---|---|---|
| Decisões pendentes travarem a Sprint 6 | Alto | Resolver #3 e #4 até o fim da Sprint 4 |
| US12 ser maior que o estimado | Alto | Quebrar em 3+ histórias antes de começar |
| Sprints 4, 5 e 6 acima da capacidade | Médio | Medir velocidade real nas Sprints 2 e 3 e replanejar |
| Diagrama divergir do código | Alto | Atualizar o diagrama **no mesmo PR** da implementação |
| Ambiente de desenvolvimento inconsistente | Baixo | Maven Wrapper (`./mvnw`) elimina a instalação do Maven; resta conferir JDK 21 e Flutter em cada máquina |
| Credencial do Supabase vazar em commit | Alto | `.gitignore` configurado e `git diff` antes de cada commit |
