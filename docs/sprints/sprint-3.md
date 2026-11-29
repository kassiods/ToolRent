# Sprint 3 — Domínio e autenticação

> **Escopo:** as 10 classes de domínio (TT01, TT02) e a autenticação com perfis (US01, US02). · 10 pontos
> **Quadro:** [ToolRent — Backlog](https://trello.com/b/m3gakhP8/toolrent-backlog)
> **Situação:** os **quatro pacotes foram mergeados** em 15–16/11/2026 — TT01 (PR
> [#41](https://github.com/kassiods/ToolRent/pull/41), Nailan) · TT02 (PR
> [#42](https://github.com/kassiods/ToolRent/pull/42), Lincoln) · US01 (PR
> [#43](https://github.com/kassiods/ToolRent/pull/43), Victor) · US02 (PR
> [#44](https://github.com/kassiods/ToolRent/pull/44), Victor). Build e testes verdes na `main`
> em 29/11/2026: `./mvnw clean verify` com 38 testes e `flutter test` com 38.
> **A Sprint 4 já está aberta** — ver [plano](sprint-4.md).

---

## Objetivo

Dar ao sistema a noção de **quem é o usuário**. A entrega demonstrável é: **login funcionando,
decidindo qual das três telas da Sprint 2 abre, e endpoint protegido retornando 403**
([plano geral](../agil/sprints.md#sprint-3--domínio-e-autenticação--10-pontos)).

O seletor de perfil provisório da Sprint 2 **sai** nesta sprint — é o login que passa a decidir.

### Por que as classes entram aqui

Autenticar exige `Usuario` e `PerfilUsuario`. Sem classe de domínio não há o que servir nem
persistir. E a RN09 (autorização no servidor) atravessa todos os casos de uso — por isso a
autenticação vem antes de todo o resto.

---

## Pacotes de trabalho

Uma Issue, um cartão, uma branch por pacote. **Ninguém edita arquivo do outro pacote.**
Todos os diagramas que especificam esta sprint **já estão mergeados** — o portão do
[ADR 0010](../decisoes/0010-diagrama-antes-da-implementacao.md) está cumprido; nenhum pacote
passa pela lista 📐.

### 📦 TT01 — Classes de cadastros, catálogo e manutenção

**Responsável:** Nailan · **Issue:** [#21](https://github.com/kassiods/ToolRent/issues/21) · **Branch:** `feat/TT01-dominio-cadastros-e-catalogo`
**Diagrama:** [`classes.md`](../diagramas/sprint-3/classes.md)

5 classes + 3 enums em `api/src/main/java/br/edu/toolrent/api/domain/`: `Usuario`, `Cliente`,
`Categoria`, `Ferramenta`, `Manutencao`, `PerfilUsuario`, `SituacaoFerramenta`, `EstadoManutencao`.
Critérios de pronto completos no cartão e na Issue. Pontos críticos: `tarifaDiaria` é
`BigDecimal` (RN12) · `Usuario` **não tem senha**, só `authUserId` (RN10) · vínculo
`Cliente ↔ Usuario` opcional (ADR 0005) · nenhuma classe com SQL, persistência ou cálculo.

**Sem dependência — este PR entra primeiro.**

### 📦 TT02 — Classes de locação ponta a ponta

**Responsável:** Lincoln · **Issue:** [#22](https://github.com/kassiods/ToolRent/issues/22) · **Branch:** `feat/TT02-dominio-locacao`
**Diagramas:** [`classes.md`](../diagramas/sprint-3/classes.md) · [`estados-reserva.md`](../diagramas/sprint-3/estados-reserva.md) · [`estados-locacao.md`](../diagramas/sprint-3/estados-locacao.md)

5 classes + 2 enums: `Reserva`, `Locacao`, `ItemLocacao`, `Devolucao`, `Pagamento`,
`EstadoReserva`, `EstadoLocacao`. Pontos críticos: **`ATRASADA` não entra no enum** — é derivado
(ADR 0003) · `Locacao.reserva` opcional (ADR 0007) · no máximo **uma** `Devolucao` por locação
(ADR 0013) · **nenhum cálculo** — as fórmulas (ADRs 0011, 0012) são serviço da Sprint 6 ·
nenhuma validação de transição — é serviço da Sprint 5.

**Depende do TT01.** Pode escrever em paralelo — o diagrama fixa os contratos — e rebaseia
quando o TT01 entrar.

### 📦 US01 — Autenticar-se no sistema · 5 pontos

**Responsável:** Victor (assumiu a US01 quando Nailan saiu dela) · **Issue:** [#1](https://github.com/kassiods/ToolRent/issues/1) · **Branch:** `feat/US01-autenticar-usuario`
**Diagrama:** [`sequencia-uc01.md`](../diagramas/sprint-3/sequencia-uc01.md) — o fluxo do login e o contrato 401/403

Supabase Auth emite o JWT; a API valida; o app só exibe. Tarefas do backlog: configurar o
Supabase Auth · tela de login no Flutter · validação de JWT na API · filtro de autorização por
perfil. Critérios de aceite na [US01 do backlog](../backlog.md#us01) — destaque: mensagem
genérica para credencial inválida, HTTP 401 sem token, menu conforme o perfil.

O login passa a decidir qual tela inicial abre — e o `seletor_perfil_screen.dart` é removido
**neste pacote**, com os testes ajustados no mesmo PR.

**Depende do TT01** (`Usuario`, `PerfilUsuario`). A infraestrutura já está pronta (ver abaixo).

### 📦 US02 — Gerenciar usuários e perfis · 5 pontos

**Responsável:** Victor · **Issue:** [#2](https://github.com/kassiods/ToolRent/issues/2) · **Branch:** `feat/US02-gerenciar-usuarios`
**Diagrama:** [`sequencia-uc01.md`](../diagramas/sprint-3/sequencia-uc01.md), parte 2 — o contrato de autorização que estes endpoints seguem

CRUD de usuários pelo ADMINISTRADOR, com inativação em vez de exclusão (RN11) e 403 para quem
não é administrador (RN09). Critérios de aceite na [US02 do backlog](../backlog.md#us02).
É a primeira história que **persiste** dados no Supabase.

**Depende do TT01 e da US01.** Enquanto espera, Victor pode preparar a tela Flutter da lista de
usuários contra dados fictícios locais — sem HTTP, no padrão da Sprint 2.

---

## Ordem de integração

```mermaid
flowchart LR
    TT01["📦 TT01 · classes de<br/>cadastros — Nailan"] --> TT02["📦 TT02 · classes de<br/>locação — Lincoln"]
    TT01 -->     US01["📦 US01 · autenticação<br/>— Victor"]
    US01 --> US02["📦 US02 · gerenciar<br/>usuários — Victor"]
    TT02 --> FIM["✅ Sprint 3 fechada"]
    US02 --> FIM

    classDef pacote fill:#F8FAFC,stroke:#1E40AF,color:#0F172A
    classDef final fill:#FEF3C7,stroke:#B45309,color:#7C2D12
    class TT01,TT02,US01,US02 pacote
    class FIM final
```

Como na Sprint 2: todos podem **escrever** em paralelo desde já — os diagramas fixam os
contratos. O que precisa de ordem é o **merge**. Quem terminar antes não força: espera,
rebaseia, confirma o build.

---

## Infraestrutura já pronta

Feita em 13/11/2026 pelo Scrum Master — **ninguém precisa criar nada no Supabase para começar**:

| Item | Estado |
|---|---|
| Projeto Supabase **ToolRent** (`xosbuvwwuobmroqfylwu`, `us-east-1`) | ✅ criado |
| [`0001_estrutura_inicial.sql`](../../supabase/migrations/0001_estrutura_inicial.sql) — 10 tabelas, 1:1 com o diagrama de classes | ✅ aplicada |
| [`0002_habilita_rls.sql`](../../supabase/migrations/0002_habilita_rls.sql) — RLS ligado, sem políticas (nega tudo via Data API) | ✅ aplicada |
| [`0003_politicas_usuario.sql`](../../supabase/migrations/0003_politicas_usuario.sql) — políticas da tabela `usuario` (US02) | ✅ aplicada em 16/11/2026 (verificada no banco: 3 políticas + função) |
| Acesso da equipe à organização do Supabase | ✅ convites enviados aos três |
| Políticas de RLS **por perfil** | 🟡 tabela `usuario` ✅ (0003 aplicada); demais tabelas ⬜ — ver [`policies/README.md`](../../supabase/policies/README.md) |
| Dados de demonstração fictícios | ⬜ depois das políticas |

**Credenciais:** URL do projeto e chave publicável (`sb_publishable_…`) vão no `.env` do **app**;
connection string (Session pooler), a mesma URL e a **secret key** (`sb_secret_…`, só para a US02
criar login) vão no `.env` da **API** — pegue tudo no painel
(*Project Settings → API / API Keys* e *Connect*). A API valida o JWT pelo JWKS público
(`<URL>/auth/v1/.well-known/jwks.json`, ES256): **não há JWT secret em nenhum `.env`**;
a secret key só existe no `.env` da **API** — jamais no app. Caminho completo em
[`supabase/README.md`](../../supabase/README.md).
**Nunca commite `.env`** — o `.env.example` de cada pasta mostra o formato.

---

## Guardrails — leia antes de pedir código a uma IA

1. **Regra de negócio fica na API** ([ADR 0004](../decisoes/0004-regra-de-negocio-na-api.md)).
   O app Flutter não decide permissão nem calcula nada. Esconder botão não é controle de acesso (RN09).
2. **As classes de domínio desta sprint são objetos Java puros.** Sem JPA, sem SQL, sem cálculo,
   sem validação de transição — isso vem nas Sprints 5 e 6. Se a IA sugerir `@Entity` ou um
   `calcularValor()`, está adiantando escopo: recuse.
3. **Dinheiro é `BigDecimal`** — nunca `double`/`float` (RN12).
4. **Migration aplicada não se edita.** Mudança de schema é `0003_*.sql` em diante.
5. **Diagrama manda.** Divergiu do [`classes.md`](../diagramas/sprint-3/classes.md)? O diagrama
   muda primeiro, em PR próprio ([ADR 0010](../decisoes/0010-diagrama-antes-da-implementacao.md)) —
   editando a fonte em `sprint-2/` e a cópia em `sprint-3/` no mesmo PR.
6. **Nunca commite credencial** nem direto na `main`. Uma branch por Issue, PR com revisão de um colega.
7. `./mvnw clean verify` na API e `flutter analyze` + `flutter test` no app, **verdes antes do PR**.

---

## Definition of Done da Sprint 3

- [x] As 10 classes de domínio existem e correspondem **exatamente** ao diagrama de classes
      — conferido por comparação automática em 29/11/2026: **15 classes e enums, todos os
      atributos do diagrama presentes, e 16 das 16 associações implementadas.** As 3 que
      faltavam entraram pelo PR [#47](https://github.com/kassiods/ToolRent/pull/47)
      (ver [defeito, agora corrigido](#defeito-corrigido--3-associações-que-faltavam-no-domínio))
- [x] `./mvnw clean verify` passa na `main` — verificado em 29/11/2026: BUILD SUCCESS, 38 testes
- [x] Login funciona de ponta a ponta: credencial válida abre a tela do perfil certo
      — verificado em 29/11/2026 com a API e o app rodando contra o Supabase real:
      `administrador@teste.com` entrou e abriu a **tela do Administrador**, com os 2 itens que o
      diagrama de atividades especifica (Usuários e perfis · Relatórios). A cadeia inteira foi
      exercitada: `GET http://localhost:8080/api/usuarios` respondeu **200** com um JWT válido, e
      a lista exibida bate linha a linha com o conteúdo real da tabela `usuario`.
      Credencial inválida foi testada antes, contra o mesmo Supabase: mensagem genérica
      *"E-mail ou senha inválidos."*, sem revelar se o e-mail existe.
      O perfil **ADMINISTRADOR** foi exercitado na interface nesta verificação; **Atendente e
      Cliente foram conferidos pelo Scrum Master** na mesma data, também no app rodando
- [x] Credencial inválida recebe mensagem genérica; requisição sem token recebe 401; perfil errado recebe 403
      — 18 testes em `UsuarioControllerSegurancaTest` (401 sem token, token inválido, expirado,
      assinatura inválida; 403 para inativo, sem linha e não-administrador) + `login_screen_test`
      cobrindo a mensagem genérica
- [x] O seletor de perfil provisório foi removido — `seletor_perfil_screen.dart` não existe mais
- [x] Políticas de RLS da tabela `usuario` escritas e aplicadas (`0003`, verificada no banco em 16/11/2026)
      — as **demais tabelas** saíram do DoD desta sprint em 29/11/2026: cada política passou a
      entrar no pacote da história que cria a tabela, começando em
      [Sprint 4 § RLS](sprint-4.md#onde-as-políticas-de-rls-entram)
- [x] Nenhuma senha no código, no banco da aplicação ou em log (RN10) — nenhum campo de senha em
      classe de domínio, nenhuma coluna de senha nas migrations, nenhuma senha em log; `Usuario`
      referencia o Supabase Auth por `authUserId`
- [x] `flutter analyze` sem avisos e `flutter test` verde na `main` — verificado em 29/11/2026:
      *No issues found!* e 38 testes passando
- [x] [Matriz de rastreabilidade](../agil/rastreabilidade.md) atualizada com PRs e status — PRs #41 a #44
- [x] Cartões em ✅ no quadro e Issues #1, #2, #21 e #22 fechadas

---

## Defeito corrigido — 3 associações que faltavam no domínio

Encontrado em 29/11/2026, ao conferir campo a campo o código contra o
[diagrama de classes](../diagramas/sprint-4/classes.md) para fechar o DoD. **Corrigido no mesmo
dia**, pelo PR [#47](https://github.com/kassiods/ToolRent/pull/47).

As **10 classes e os 5 enums existiam**, e **todos os atributos** do diagrama estavam lá. Das
**16 associações**, 13 tinham sido implementadas. Faltavam três:

| Associação no diagrama | Coluna no banco (migration `0001`, aplicada) | Campo adicionado |
|---|---|---|
| `Categoria "1" --> "0..*" Ferramenta : classifica` | `ferramenta.categoria_id` **not null** | `Ferramenta.categoria` |
| `Ferramenta "1" --> "0..*" Manutencao : passa por` | `manutencao.ferramenta_id` **not null** | `Manutencao.ferramenta` |
| `Usuario "1" --> "0..*" Manutencao : responde por` | `manutencao.responsavel_id` **not null** | `Manutencao.responsavel` |

As três eram do pacote **TT01**. O diagrama e o banco concordavam entre si; só o domínio divergiu
— e passou pela revisão do PR #41 sem ninguém notar, porque a conferência até então tinha sido
por contagem de classes, não campo a campo.

**Por que foi corrigido fora do pacote de quem o escreveu:** `ferramenta.categoria_id` é
`not null`, então a **US04** (Nailan) não conseguiria inserir uma ferramenta sem
`Ferramenta.categoria` — seria a primeira coisa que ele encontraria, sem saber por quê. O Scrum
Master optou por destravar antes de ele começar. As duas de `Manutencao` entraram junto: mesmo
defeito, mesmo arquivo de diagrama, e evita um segundo PR na Sprint 7.

**Não exigiu diagrama novo:** o diagrama já especificava as três, então o portão do
[ADR 0010](../decisoes/0010-diagrama-antes-da-implementacao.md) já estava cumprido — era o código
que estava atrás dele. São campos com *getter* e *setter*, no padrão das 13 associações já
implementadas, sem anotação de persistência, sem regra e sem cálculo.

### A lição de processo

A conferência "as 10 classes existem" não é a mesma coisa que "correspondem **exatamente** ao
diagrama", e foi a primeira que aconteceu nas revisões. Daqui em diante a correspondência é
verificada **atributo a atributo e associação a associação** antes de fechar o DoD de qualquer
sprint que mexa no domínio.
