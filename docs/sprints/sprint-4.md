# Sprint 4 — Cadastros e catálogo

> **Escopo:** cadastro de clientes (US03), de ferramentas e categorias (US04) e a consulta de
> disponibilidade por período (US05). · **16 pontos**
> **Quadro:** [ToolRent — Backlog](https://trello.com/b/m3gakhP8/toolrent-backlog)
> **Situação:** aberta em 29/11/2026. **Todos os diagramas já estão desenhados** — o portão do
> [ADR 0010](../decisoes/0010-diagrama-antes-da-implementacao.md) está cumprido antes da sprint
> começar, e nenhum pacote passa pela lista 📐.

---

## Objetivo

Dar ao sistema **o que existe para alugar e para quem**. A entrega demonstrável é: cadastrar um
cliente, cadastrar uma ferramenta com tarifa e categoria, e consultar quantas unidades dela estão
livres num período — com o motivo, quando não estiverem.

US05 é o coração da sprint e a primeira regra de negócio de verdade do projeto. Ela também é a
mais reaproveitada: **UC07 e UC09 a incluem**, então o contrato entregue aqui é o que as Sprints 5
e 6 vão consumir. Entregá-la mal custa duas sprints, não uma.

### Por que US06 não está aqui

A Sprint 4 fechava em 19 pontos contra capacidade estimada de 10 a 13, e o
[plano de sprints](../agil/sprints.md#sprint-4--cadastros-e-catálogo--16-pontos) já previa o
corte caso a velocidade medida não confirmasse os 19 — a Sprint 3 entregou 10. US06 foi para a
Sprint 5 porque é consulta somente-leitura que reaproveita o que a US04 cria: adiá-la não bloqueia
nenhuma outra história. Restam 16 pontos — **ainda acima de 13**, e é por isso que a ordem de
merge abaixo importa.

---

## Pacotes de trabalho

Uma Issue, um cartão, uma branch por pacote. **Ninguém edita arquivo do outro pacote.**

### 📦 US03 — Cadastrar e consultar clientes · 3 pontos

**Responsável:** Lincoln · **Issue:** [#3](https://github.com/kassiods/ToolRent/issues/3) · **Branch:** `feat/US03-gerenciar-clientes`
**Diagramas:** [`classes.md`](../diagramas/sprint-4/classes.md) (`Cliente`) · [`sequencia-uc01.md`](../diagramas/sprint-3/sequencia-uc01.md) (o contrato 401/403 que todo endpoint segue)

CRUD de `Cliente` na API + tela no app. Critérios de aceite na
[US03 do backlog](../backlog.md#us03) — destaque: busca por nome **ou** documento, documento
duplicado oferece abrir o cadastro existente, e cliente com histórico é **inativado, nunca
excluído** (RN11).

Pontos críticos:

- O vínculo `Cliente ↔ Usuario` é **opcional** ([ADR 0005](../decisoes/0005-login-proprio-do-cliente.md)) — cadastro de balcão não exige conta
- Perfil `ATENDENTE` cadastra; `CLIENTE` não acessa estes endpoints (RN09)
- **Políticas de RLS da tabela `cliente` entram neste pacote**, em migration própria (`0004_*.sql`) — ver [decisão de RLS](#onde-as-políticas-de-rls-entram)
- Os dados de demonstração têm de estar identificados como fictícios (critério da US03)

**Sem dependência — pode entrar primeiro.**

### 📦 US04 — Cadastrar ferramentas e categorias · 5 pontos

**Responsável:** Nailan · **Issue:** [#4](https://github.com/kassiods/ToolRent/issues/4) · **Branch:** `feat/US04-gerenciar-ferramentas`
**Diagrama:** [`classes.md`](../diagramas/sprint-4/classes.md) (`Ferramenta`, `Categoria`)

CRUD de `Ferramenta` e de `Categoria` na API + telas no app. Critérios na
[US04 do backlog](../backlog.md#us04).

Pontos críticos:

- **`tarifaDiaria` é `BigDecimal`** — nunca `double`/`float` (RN12). Tarifa menor ou igual a zero é rejeitada
- `codigo` de ferramenta é **único**; duplicado é rejeitado informando o conflito
- Categoria com ferramentas associadas **não** pode ser excluída; ferramenta com histórico é inativada (RN11)
- **Alterar a tarifa não altera o valor de locações já formalizadas** — este critério é o que impede modelar valor como referência à tarifa atual. O valor da locação é copiado no momento da formalização (Sprint 5)
- **Políticas de RLS de `ferramenta` e `categoria` entram neste pacote** (`0005_*.sql`)

**Sem dependência de código com a US03 — as duas podem escrever e entrar em paralelo.**

### 📦 US05 — Consultar disponibilidade por período · 8 pontos

**Responsável:** Victor · **Issue:** [#5](https://github.com/kassiods/ToolRent/issues/5) · **Branch:** `feat/US05-consultar-disponibilidade`
**Diagrama:** [`sequencia-uc05.md`](../diagramas/sprint-4/sequencia-uc05.md) — **leia antes de escrever qualquer linha**

Endpoint de consulta na API + tela de consulta no app. O diagrama de sequência especifica o fluxo
inteiro, inclusive os códigos de resposta; a tabela "o que bloqueia e o que não bloqueia" dentro
dele **é** a especificação do cálculo.

Pontos críticos:

- **Só reserva `APROVADA` bloqueia.** `SOLICITADA` não ([ADR 0006](../decisoes/0006-reserva-bloqueia-apenas-apos-aprovacao.md)) — é o erro mais fácil de cometer aqui
- Locação bloqueia em `APROVADA` e `EM_ANDAMENTO`; `DEVOLVIDA` e `CANCELADA` não (RN02)
- Sobreposição é `inicio_A < fim_B` **e** `inicio_B < fim_A`. Períodos que só se tocam **não** conflitam
- RN01 é validada **antes** de qualquer consulta ao banco; início ≥ fim recebe 400
- Manutenção aberta e `situacao` diferente de `DISPONIVEL` tornam a ferramenta indisponível (RN03)
- O resultado informa **o motivo** da indisponibilidade — não só o número
- `ATRASADA` não é consultada: é estado derivado, não persistido ([ADR 0003](../decisoes/0003-estado-atrasada-derivado.md))
- **Nenhuma escrita.** A pós-condição do UC05 é explícita em que nada muda

**Testes obrigatórios** (critério de aceite da US05): sobreposição no início, no fim, total e sem
sobreposição. Quatro casos, não três.

**Depende da US04** (precisa de `Ferramenta` persistida para consultar). Pode escrever em paralelo
— o diagrama fixa o contrato — e **é a última a entrar**.

---

## Ordem de integração

```mermaid
flowchart LR
    US03["US03 - clientes<br/>Lincoln - 3 pts"] --> FIM["Sprint 4 fechada"]
    US04["US04 - ferramentas e<br/>categorias - Nailan - 5 pts"] --> US05["US05 - disponibilidade<br/>Victor - 8 pts"]
    US05 --> FIM

    classDef pacote fill:#F8FAFC,stroke:#1E40AF,color:#0F172A
    classDef final fill:#FEF3C7,stroke:#B45309,color:#7C2D12
    class US03,US04,US05 pacote
    class FIM final
```

Como nas Sprints 2 e 3: todos **escrevem** em paralelo desde já, porque os diagramas fixam os
contratos. O que precisa de ordem é o **merge**. US05 entra por último porque consulta a tabela
que a US04 popula — quem terminar antes espera, rebaseia e confirma o build.

---

## Onde as políticas de RLS entram

Decidido em 29/11/2026: **a política de cada tabela entra no pacote da história que cria aquela
tabela**, não num pacote separado de infraestrutura.

| Tabela | Política | Onde entra |
|---|---|---|
| `usuario` | ✅ aplicada em 16/11/2026 (`0003`) | Sprint 3 — US02 |
| `cliente` | O perfil CLIENTE lê apenas o próprio registro | **Sprint 4 — US03** |
| `ferramenta`, `categoria` | Leitura liberada a autenticados; escrita por ATENDENTE | **Sprint 4 — US04** |
| `reserva`, `locacao`, `pagamento` | Ver [`policies/README.md`](../../supabase/policies/README.md) | Sprints 5 e 6 |

O motivo: escrever política para `reserva` ou `locacao` agora significaria escrever regra de acesso
para tabela que nenhum endpoint ainda usa — impossível de testar de verdade e fácil de ficar
errada. O RLS é a **última** linha de defesa, não a primeira: a autorização real é a RN09 no
`service/` ([ADR 0004](../decisoes/0004-regra-de-negocio-na-api.md)).

**Migration aplicada não se edita.** Cada pacote cria a sua: `0004_*.sql` (US03) e `0005_*.sql`
(US04). Combine o número antes de abrir o PR para não colidir.

---

## Guardrails — leia antes de pedir código a uma IA

1. **Regra de negócio fica na API** ([ADR 0004](../decisoes/0004-regra-de-negocio-na-api.md)). O
   app Flutter não decide permissão nem calcula disponibilidade. Esconder botão não é controle de
   acesso (RN09).
2. **Dinheiro é `BigDecimal`** — nunca `double`/`float` (RN12).
3. **As classes de domínio já existem e não mudam nesta sprint.** Elas foram entregues na Sprint 3
   como objetos Java puros. Se a IA sugerir `@Entity` nelas, ou mover regra para dentro delas,
   está adiantando escopo: recuse. A persistência é feita no `repository/`.
4. **Nada de cálculo de valor.** RN04, RN05 e RN06 — valor-base, multa e dano — são **Sprint 6**.
   Esta sprint não soma dinheiro, só guarda a `tarifaDiaria`.
5. **Nada de criar reserva ou locação.** UC07 e UC09 são **Sprint 5**. US05 apenas **consulta**.
6. **Nada de validar transição de estado.** RN08 é Sprint 5. Os enums existem; a máquina de
   estados não é implementada aqui.
7. **Diagrama manda.** Divergiu do [`classes.md`](../diagramas/sprint-4/classes.md) ou do
   [`sequencia-uc05.md`](../diagramas/sprint-4/sequencia-uc05.md)? O diagrama muda primeiro, em PR
   próprio ([ADR 0010](../decisoes/0010-diagrama-antes-da-implementacao.md)) — editando a fonte em
   `sprint-2/` **e** a cópia em `sprint-4/` no mesmo PR.
8. **Migration aplicada não se edita.** Mudança de schema é migration nova.
9. **Nunca commite credencial** nem direto na `main`. Uma branch por Issue, PR com revisão de um colega.
10. `./mvnw clean verify` na API e `flutter analyze` + `flutter test` no app, **verdes antes do PR**.

> O app precisa de `app/.env` para compilar — `flutter test` falha sem ele, porque o arquivo é
> declarado como asset no `pubspec.yaml`. Rode `cp .env.example .env` em `app/` na primeira vez;
> o `.env` é gitignored e a CI faz exatamente isso.

---

## Definition of Done da Sprint 4

- [ ] Cliente pode ser cadastrado, editado, buscado por nome ou documento e **inativado** (nunca excluído)
- [ ] Ferramenta e categoria podem ser cadastradas e editadas, com `codigo` único e tarifa positiva
- [ ] Categoria com ferramentas associadas não pode ser excluída
- [ ] A consulta de disponibilidade devolve quantidade **e motivo**, respeitando RN01, RN02 e RN03
- [ ] Reserva `SOLICITADA` **não** reduz a disponibilidade; `APROVADA` reduz
- [ ] Testes cobrem os quatro casos de sobreposição: início, fim, total e sem sobreposição
- [ ] Todo endpoint novo responde 401 sem token e 403 para perfil insuficiente (RN09)
- [ ] Políticas de RLS de `cliente`, `ferramenta` e `categoria` escritas e **aplicadas**
- [ ] `./mvnw clean verify` passa na `main`
- [ ] `flutter analyze` sem avisos e `flutter test` verde na `main`
- [ ] Nenhum valor monetário em `double`/`float` (RN12)
- [ ] [Matriz de rastreabilidade](../agil/rastreabilidade.md) atualizada com PRs e status
- [ ] Cartões em ✅ no quadro e Issues #3, #4 e #5 fechadas
- [ ] Sessão de IA registrada em `arquivos-de-ia/sessoes/<seu-nome>/` por quem usou IA
