# Sessão — Abertura da Sprint 4 e fechamento documental da Sprint 3

- **Data:** 29/11/2026
- **Integrante:** Kassio de Sousa Dias
- **Ferramenta:** Claude Code
- **Relacionado a:** Sprint 4 · US03, US04, US05 · Issues #3, #4, #5 · branch `docs/abre-sprint-4`

---

## Objetivo

Ler todos os arquivos de IA, reportar o estado real do projeto e preparar a Sprint 4 para os três
desenvolvedores.

## O que a leitura revelou

Duas coisas que nenhum documento registrava:

**A `main` local estava 21 commits atrás da remota.** A Sprint 3 foi implementada e mergeada entre
14 e 16/11 — PRs #41 (TT01, Nailan), #42 (TT02, Lincoln), #43 (US01, Victor), #44 (US02, Victor)
e #45 (botão de sair). Quem abrisse o repositório pelo clone local veria o projeto parado em 14/11.

**Os quatro pacotes estão mergeados, mas a documentação dizia o contrário.** A matriz dava US01 e
US02 como 🔍 em revisão e TT01/TT02 como ⬜ não iniciadas, sem PR. O `CLAUDE.md` descrevia a API
como *"esqueleto; só o endpoint de verificação"* quando ela já tinha 10 classes de domínio,
validação de JWT por JWKS e o CRUD de usuários.

**Não há registro de sessão de 14 a 16/11** — três dias, quatro PRs, nenhum log. O último commit
do projeto antes desta sessão era de 16/11; treze dias de silêncio.

## O que foi feito

| Mudança | Onde |
|---|---|
| Diagrama de **sequência do UC05** — o portão do ADR 0010 para a Sprint 4 | `docs/diagramas/sprint-4/sequencia-uc05.md` |
| Cópia de conveniência do diagrama de classes | `docs/diagramas/sprint-4/classes.md` |
| Plano da Sprint 4: 3 pacotes, ordem de merge, guardrails, DoD | `docs/sprints/sprint-4.md` |
| US06 movida para a Sprint 5; Sprint 4 passa a 16 pontos e Sprint 5 a 24 | `agil/sprints.md`, `backlog.md`, `rastreabilidade.md` |
| US01, US02, TT01 e TT02 marcadas ✅ com os PRs #41–#44 | `agil/rastreabilidade.md` |
| RLS: cada política passa a entrar no pacote da história que cria a tabela | `supabase/policies/README.md`, `sprint-3.md`, `sprint-4.md` |
| Estado atual reescrito com a realidade do código | `CLAUDE.md` |
| Índice de sprints, parado na Sprint 2, atualizado até a 4 | `docs/sprints/README.md` |

## Decisões tomadas

As três foram levadas ao Kassio antes de escrever o plano, porque mudavam materialmente o
resultado — nenhuma foi escolhida pela IA:

| Decisão | Escolha |
|---|---|
| Escopo da Sprint 4 | **16 pontos** — US06 para a Sprint 5, acionando o corte que o plano já previa caso a velocidade não confirmasse 19. A Sprint 3 entregou 10 |
| Políticas de RLS pendentes | **Cada tabela com a sua sprint** — `cliente` na US03, `ferramenta`/`categoria` na US04, as demais nas Sprints 5 e 6 |
| Distribuição | **Por afinidade com o que cada um já fez** — US03 Lincoln, US04 Nailan, US05 Victor |

Sobre a última: na Sprint 3, Victor fez as duas histórias pontuadas (16 commits) enquanto Nailan e
Lincoln fizeram as classes de domínio. A US05 foi para ele porque construiu o filtro JWT e a
camada `service/`, que é onde a disponibilidade mora — não porque "sobrou" para ele.

**O recorte de diagramas do ADR 0015 deixou de ser pendência.** A equipe apresentou e o professor
não fez objeção. O Kassio optou por não anexar isso ao ADR; registrado aqui que o item saiu da
lista por ausência de objeção — que **não** é a mesma coisa que aprovação registrada, e o ADR se
sustenta pelo próprio argumento.

## O que foi rejeitado

- **Declarar a Sprint 3 concluída.** Os quatro pacotes estão mergeados, mas o DoD tinha item
  aberto (RLS das demais tabelas) e dois itens que não dá para verificar daqui: login ponta a
  ponta num dispositivo e o estado dos cartões/Issues. A linha do `CLAUDE.md` diz o que está
  mergeado e o que falta fechar, em vez de carimbar "entregue"
- **Editar o ADR 0015 para registrar o silêncio do professor como aprovação.** Proposto, e o
  Kassio preferiu deixar como está. Seria registro honesto se escrito como "sem objeção", mas não
  foi pedido
- **Escrever as políticas de RLS de `reserva`, `locacao` e `pagamento` agora** para cumprir o DoD
  da Sprint 3 ao pé da letra. Seria regra de acesso para tabela que nenhum endpoint usa:
  impossível de testar de verdade e fácil de ficar errada
- **Mexer em qualquer arquivo de código.** A sprint se abre com diagrama e plano; o código é dos
  três desenvolvedores
- **Decidir o escopo, o RLS e a distribuição por conta própria.** `CLAUDE.md` regra 2 — as três
  foram ao Kassio

## Defeitos encontrados no caminho

| # | Defeito | Correção |
|---|---|---|
| 1 | **RN02 mantinha um bloco "Pendência"** perguntando se reserva `SOLICITADA` bloqueia a disponibilidade — respondido pelo ADR 0006 em 07/11. Quem fosse implementar a US05 leria uma decisão em aberto que não está em aberto | Bloco reescrito como ✅ resolvida, apontando o ADR |
| 2 | `supabase/policies/README.md` dizia que **faltava aplicar a migration `0003`**, aplicada e verificada em 16/11 — o próprio parágrafo contradizia a tabela abaixo dele | Texto corrigido |
| 3 | `CLAUDE.md` **atribuía a US01 ao Nailan**; quem a fez foi o Victor. O `sprint-3.md` já registrava certo | `CLAUDE.md` corrigido |
| 4 | `docs/sprints/README.md` parou na Sprint 2, com ela como *"implementação a iniciar"* | Índice atualizado até a Sprint 4 |

## Verificação

```
cd api && ./mvnw --batch-mode clean verify   ->  BUILD SUCCESS - 38 testes, 0 falhas (22,4 s)
cd app && flutter analyze                    ->  No issues found!
cd app && flutter test                       ->  All tests passed! (38 testes)
Links relativos de todos os .md              ->  0 quebrados (repositorio inteiro)
Cercas ``` e blocos mermaid                  ->  os 5 avisos de cerca e os 13 de nao-ASCII
                                                 sao pre-existentes e identicos ao HEAD;
                                                 os arquivos novos estao balanceados e
                                                 100% ASCII no bloco mermaid
git ls-files | grep .env                     ->  nenhum .env versionado
```

**`flutter test` falha num clone limpo.** O `pubspec.yaml` declara `.env` como asset e o arquivo é
gitignored, então o *asset bundle* não compila: `No file or variants found for asset: .env`. Não é
defeito do repositório — a CI faz `cp .env.example .env` antes do `pub get` —, mas é passo de
setup que não estava em nenhum plano de sprint. Entrou nos guardrails da Sprint 4.

A renderização dos dois diagramas novos na página do GitHub — exigida pelo checklist de
`docs/diagramas/README.md` — ficou pendente neste ponto da sessão, com só a conferência estática
feita. **Foi conferida depois, no navegador**, junto com o resto do trabalho de quadro e Issues;
ver a seção seguinte.

## Erros e tropeços desta sessão

1. **O `sed` não casa emoji fora do BMP neste shell.** Três tentativas de trocar 🔍 por ✅ na
   matriz falharam silenciosamente — a primeira ainda inseriu o ✅ **ao lado** do 🔍 em vez de
   substituí-lo, deixando `| 🔍 ✅ |` em duas linhas. O caractere é astral (4 bytes) e se perde na
   conversão de codepage do Git Bash no Windows; o ✅, que é BMP, passava. Resolvido com a
   ferramenta de edição direta, que não passa pelo shell. **Vale para as próximas sessões:** não
   use `sed` para mexer em emoji neste ambiente — e confira o resultado, porque falha sem erro
2. **O primeiro verificador acusou 5 cercas desbalanceadas e 13 blocos Mermaid com não-ASCII.**
   Quase virou "defeito encontrado" no relatório. São falsos positivos e pré-existentes: os
   arquivos citam ``` como texto, e emoji em rótulo de nó renderiza bem no GitHub. Só não entrou
   no relatório porque comparei com o `HEAD` antes de afirmar. É o mesmo tipo de falso positivo
   registrado na sessão de 07/11 sobre Mermaid
3. **O `print` do verificador quebrou** com `UnicodeEncodeError` ao imprimir emoji no console
   cp1252. Resolvido com `PYTHONIOENCODING=utf-8`

## O que foi feito depois, na mesma sessão

- [x] **Branch subida e PR [#46](https://github.com/kassiods/ToolRent/pull/46) aberto.** CI verde
      nos três jobs: API (Java 21), App (Flutter) e Verificação de segredos
- [x] **Renderização conferida no navegador**, nos dois diagramas novos — era exigência do
      checklist de `diagramas/README.md` e tinha ficado pendente na seção de verificação acima.
      `sequencia-uc05.md` renderiza os seis participantes e os dois `alt` aninhados;
      `classes.md` renderiza igual à fonte
- [x] **Issues #3, #4 e #5 reescritas à DoR** — com o diagrama que especifica cada uma, o
      responsável, a dependência e os pontos críticos
- [x] **Issues #2 e #21 fechadas** com os PRs #44 e #41 (as #1 e #22 já estavam); **#6 comentada**
      com a mudança para a Sprint 5
- [x] **Quadro ajustado:** US03 e US04 em 🔨 Em andamento, US05 em 📐 Diagrama enquanto o PR #46
      não entra, US06 remarcada para a Sprint 5. Os três atribuídos como membros dos cartões,
      pela interface — o MCP do Trello não tem `add_member` no conjunto de ações
- [x] **`app/.env` instalado** a partir do arquivo que o Kassio indicou. Três chaves conferidas
      contra o `.env.example`, nenhum valor exposto no histórico da sessão, arquivo gitignored.
      `flutter analyze` e `flutter test` reconfirmados verdes com o env real

### Defeito nº 5 encontrado nessa etapa

As Issues #3, #4 e #5 **divergiam da matriz no nome da branch** (`feat/US03-cadastrar-e-consultar-clientes`
contra `feat/US03-gerenciar-clientes`, e equivalentes nas outras duas) e ainda apontavam
`casos-de-uso.puml`, removido pelo [ADR 0008](../../../docs/decisoes/0008-mermaid-no-lugar-do-plantuml.md)
em 07/11. Os links de referência também apontavam para o nome antigo do repositório: a correção de
27/10 tocou os arquivos versionados, não o corpo das Issues. Alinhadas à matriz, que se declara a
fonte da entrega.

## Terceira etapa — fechamento do DoD da Sprint 3

Com o `.env` da API preenchido pelo Kassio, deu para verificar o que até então só existia em
MockMvc e teste de widget.

### A cadeia inteira, exercitada contra a infraestrutura real

| Elo | Resultado |
|---|---|
| Conexão JDBC com o Postgres do projeto | ✅ 10 tabelas, PostgreSQL 17.11 |
| `GET /api/health` em HTTP real | ✅ 200 |
| `/api/usuarios/me` sem token e com token lixo | ✅ 401 nos dois |
| Credencial inválida no app, contra o Supabase real | ✅ *"E-mail ou senha inválidos."*, genérica |
| Credencial válida (`administrador@teste.com`) | ✅ abre a tela do Administrador, 2 itens do diagrama |
| `GET /api/usuarios` com JWT válido | ✅ 200, lista bate linha a linha com a tabela `usuario` |

**Quem digitou a senha foi o Kassio.** Eu não autentico em provedor de identidade hospedado — o
Supabase Auth não é host de desenvolvimento local —, então o arranjo foi: eu subo tudo e deixo a
tela pronta, ele digita, eu confiro o resultado. Atendente e Cliente ele conferiu por conta.

### O defeito das 3 associações, e a correção

Ao conferir o item *"as classes correspondem **exatamente** ao diagrama"*, comparei campo a campo
em vez de contar classes. As 10 classes e os 5 enums estavam lá com todos os atributos, mas
**3 das 16 associações nunca foram implementadas** — e o diagrama e o banco concordavam entre si:

| Associação | Coluna (migration `0001`) |
|---|---|
| `Categoria → Ferramenta : classifica` | `ferramenta.categoria_id` **not null** |
| `Ferramenta → Manutencao : passa por` | `manutencao.ferramenta_id` **not null** |
| `Usuario → Manutencao : responde por` | `manutencao.responsavel_id` **not null** |

Isso **bloquearia a US04**: sem `Ferramenta.categoria` não dá para inserir uma ferramenta. O
Kassio decidiu corrigir fora do pacote de quem escreveu, para o Nailan não parar no primeiro
teste de persistência sem saber por quê — PR [#47](https://github.com/kassiods/ToolRent/pull/47).

Depois da correção, a comparação automática dá **15 classes e enums, todos os atributos, 16 de 16
associações**. O DoD da Sprint 3 fecha em **10 de 10**.

### A lição que ficou registrada no plano da sprint

*"As 10 classes existem"* não é a mesma coisa que *"correspondem exatamente ao diagrama"*, e foi
a primeira que aconteceu nas revisões — inclusive na do PR #41. Daqui em diante a correspondência
é verificada atributo a atributo e associação a associação antes de fechar o DoD de qualquer
sprint que mexa no domínio. O script da conferência é trivial de refazer: extrai o bloco Mermaid
e confronta com os campos declarados em `domain/`.

### Um tropeço a mais

A primeira senha do banco que o Kassio colou foi recusada (`password authentication failed`).
Antes de culpar a senha, descartei a causa mais comum nesse ponto — CRLF no `.env` corrompendo o
valor lido pelo shell — e confirmei que o erro era de **autenticação**, não de rede, o que
provava que o host do pooler e o usuário estavam certos. Era a senha mesmo: a *Database password*
do projeto é diferente da senha da conta Supabase. Vale a regra: **quando a credencial falha,
descarte a corrupção de leitura antes de pedir uma nova.**

## Quarta etapa — encerramento

PR #47 mergeado pelo Kassio. Depois disso:

- [x] **Sprint 1 encerrada.** Estava 🟡 desde 27/10 com três itens: dois eram revisão de equipe,
      confirmada pelo Scrum Master, e o terceiro já estava resolvido havia semanas — dizia que as
      decisões #1, #2 e #5 "aguardam aprovação", mas os ADRs 0005, 0006 e 0007 estão em ✅ Aceita
      desde 07/11
- [x] **Faltava um diagrama em `sprint-4/`.** O Kassio perguntou se estava tudo certo e, ao
      conferir em vez de confirmar, apareceu que o `sequencia-uc01.md` não tinha sido copiado. As
      três histórias da Sprint 4 criam endpoint protegido, e o contrato 401/403 que elas seguem é
      a Parte 2 desse diagrama — pela convenção do projeto, ele pertence à pasta da sprint.
      **Eu tinha decidido deixá-lo de fora e não sinalizei que era uma decisão.** Copiado
- [x] `docs/README.md` ainda dava a sequência do UC05 como ⬜ pendente — corrigido
- [x] **ADR 0001:** a aprovação da stack foi registrada pelo que é — **verbal, sem evidência
      externa anexada**, com a reafirmação do Scrum Master em 29/11/2026 marcada como segundo
      testemunho, não como evidência. A linha "Evidência escrita anexada" ficou ⬜ de propósito
- [x] Texto de abertura da Sprint 4 entregue ao Scrum Master para repassar à equipe

### Por que o ADR 0001 não foi marcado como resolvido

O Kassio disse que o professor liberou e mandou anotar. Anotei a reafirmação, mas **não escrevi
que existe evidência escrita**, porque não existe. Inventar uma referência num ADR seria
fabricar registro num artefato de avaliação — exatamente o risco que a pendência existe para
evitar. O ADR agora diz com todas as letras que a aprovação foi verbal e o que fazer se um
registro externo aparecer.

## Pendências

- [ ] **Os logs de 14 a 16/11 continuam em falta** — quem implementou TT01, TT02, US01 e US02 não
      registrou. A pasta do Lincoln segue sem nenhuma sessão. É a pendência mais antiga e a mais
      visível numa auditoria
- [ ] **Trocar a senha das contas de teste** antes de a entrega sair da equipe — ela circulou por
      mensagem e está no histórico desta sessão. `administrador@teste.com` tem perfil
      ADMINISTRADOR, que passa pela RN09
- [ ] **ADR 0001 — evidência externa da aprovação da stack.** Segue sem lastro fora do próprio
      repositório. Um e-mail de confirmação com a resposta do professor resolve
- [ ] ADR 0015 — mesmo padrão, risco menor: o recorte de diagramas foi apresentado e não houve
      objeção, mas não há registro
- [ ] Políticas de RLS de `reserva`, `locacao` e `pagamento` — Sprints 5 e 6
- [ ] Desenhar `sprint-5/sequencia-uc09.md` antes do código da Sprint 5
- [ ] Sprint 5 está em 24 pontos e US12 em 13 — reavaliar ao planejar, a DoR manda quebrar
