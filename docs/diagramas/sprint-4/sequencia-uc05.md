# Diagrama de Sequência — Consultar disponibilidade por período (UC05)

> **Especificação da US05.**
> Documento correspondente: [`casos-de-uso.md`](../../casos-de-uso.md) (UC05) ·
> [`backlog.md`](../../backlog.md#us05) · regras RN01, RN02, RN03 e RN09 ·
> [ADR 0004](../../decisoes/0004-regra-de-negocio-na-api.md) ·
> [ADR 0006](../../decisoes/0006-reserva-bloqueia-apenas-apos-aprovacao.md)
>
> Nasceu na Sprint 4, para implementação na Sprint 4 — ver [plano](../../sprints/sprint-4.md).

> 👤 **Quem implementa:** **Victor Rennan Alves Sátiro** — US05, Issue #5, 8 pontos.
> Depende da US04 (Nailan), que persiste a `Ferramenta` que esta consulta lê.

UC05 é **consulta**: a pós-condição do caso de uso é explícita em que nenhum dado é alterado. O
serviço lê, calcula e responde — não grava. É também o caso de uso mais reaproveitado do sistema:
UC07 e UC09 o incluem, então o contrato desenhado aqui é o que as Sprints 5 e 6 vão consumir.

Quem decide disponibilidade é a **API** (ADR 0004). O app envia ferramenta e período, exibe o que
voltar e não calcula nada.

## Fluxo da consulta

```mermaid
sequenceDiagram
    autonumber
    actor A as Atendente
    participant DS as DisponibilidadeScreen
    participant DR as DisponibilidadeRepository
    participant W as Filtro JWT (web)
    participant S as DisponibilidadeService
    participant R as Repository (dados)

    A->>DS: seleciona ferramenta, data inicial e data final
    DS->>DR: consultar(ferramentaId, inicio, fim)
    %% O widget nunca chama HTTP direto - o repositorio e a unica porta de rede
    DR->>W: GET /api/disponibilidade (Authorization: Bearer JWT)

    alt sem token ou token invalido
        W-->>DR: 401 nao autenticado
        %% Mesmo contrato do sequencia-uc01: consulta tambem e endpoint protegido
    else token valido
        W->>S: consulta com identidade do usuario
        %% web/ nao contem regra - o filtro so estabelece QUEM e

        alt perfil nao autorizado
            S-->>DR: 403 perfil sem permissao
            %% RN09: ATENDENTE e ADMINISTRADOR consultam; CLIENTE nao
        else periodo invalido
            S-->>DR: 400 data inicial deve ser anterior a final
            %% RN01 validado ANTES de qualquer consulta ao banco
        else periodo valido
            S->>R: carrega ferramenta por id
            R-->>S: ferramenta (quantidade, situacao, ativo)
            S->>R: locacoes APROVADA ou EM_ANDAMENTO que sobrepoem o periodo
            R-->>S: quantidade comprometida por locacao
            S->>R: reservas APROVADA que sobrepoem o periodo
            R-->>S: quantidade comprometida por reserva
            S->>R: manutencoes abertas que sobrepoem o periodo
            R-->>S: ha manutencao no periodo
            S->>S: calcula o disponivel e monta o motivo
            S-->>DR: 200 quantidade disponivel e motivo
            DR-->>DS: resultado da consulta
            DS-->>A: exibe a quantidade e, quando zero, o motivo
        end
    end
```

## O que bloqueia e o que não bloqueia (RN02, RN03)

A tabela é a especificação do passo `calcula o disponivel`. Implementar diferente disso é divergir
do diagrama.

| Situação | Bloqueia? | Regra |
|---|---|---|
| Locação em `APROVADA` ou `EM_ANDAMENTO` sobreposta | **sim** | RN02 |
| Reserva em `APROVADA` sobreposta | **sim** | RN02 · [ADR 0006](../../decisoes/0006-reserva-bloqueia-apenas-apos-aprovacao.md) |
| Reserva em `SOLICITADA` sobreposta | **não** | RN02 — pedido pode ser recusado |
| Reserva em `RECUSADA` ou `CANCELADA` | **não** | RN02 |
| Locação em `DEVOLVIDA` ou `CANCELADA` | **não** | RN02 |
| Manutenção aberta sobreposta | **sim** | RN03 |
| `situacao` diferente de `DISPONIVEL` (`EM_MANUTENCAO`, `INATIVA`) | **sim** | RN03 |
| Ferramenta com `ativo = false` | **sim** | RN03 · não aparece no catálogo (US06) |

### A regra de sobreposição

Dois períodos se sobrepõem quando `inicio_A < fim_B` **e** `inicio_B < fim_A`. Períodos que apenas
se tocam nas extremidades **não** conflitam (RN02).

```
A: |-------|
B:         |-------|     -> nao conflita (toca na extremidade)

A: |-------|
B:     |-------|         -> CONFLITA (sobreposicao parcial)

A: |-----------|
B:    |----|             -> CONFLITA (contido)
```

Os critérios de aceite da [US05](../../backlog.md#us05) exigem teste para os quatro casos:
sobreposição no início, no fim, total e sem sobreposição.

## Legenda

| Participante | O que é | Onde mora |
|---|---|---|
| `DisponibilidadeScreen` | Tela de consulta — ferramenta, período e resultado | `app/lib/ui/screens/` |
| `DisponibilidadeRepository` | Única porta de saída de rede do fluxo | `app/lib/data/repositories/` |
| `Filtro JWT` | Valida assinatura e estabelece a identidade — **sem regra** | `api/.../web/` |
| `DisponibilidadeService` | RN01, RN02, RN03 e RN09 — é aqui que a disponibilidade é decidida | `api/.../service/` |
| `Repository (dados)` | Consultas a `ferramenta`, `locacao`, `reserva` e `manutencao` — **sem regra** | `api/.../repository/` |

## Decisões que este diagrama aplica

| Ponto | Decisão |
|---|---|
| Disponibilidade é calculada na API; o app só exibe | [ADR 0004](../../decisoes/0004-regra-de-negocio-na-api.md) · RN09 |
| Só reserva `APROVADA` bloqueia — `SOLICITADA` não | [ADR 0006](../../decisoes/0006-reserva-bloqueia-apenas-apos-aprovacao.md) |
| RN01 é validada antes de qualquer consulta ao banco | RN01 · fluxo A1 do UC05 |
| O resultado informa o **motivo** da indisponibilidade | fluxo A2 do UC05 · critério da US05 |
| Nenhuma escrita: consulta não altera dado algum | pós-condição do UC05 |
| `ATRASADA` não é consultada — é estado derivado, não persistido | [ADR 0003](../../decisoes/0003-estado-atrasada-derivado.md) |

> ⚠️ **Fora do escopo deste diagrama:** cálculo de valor (RN04, Sprint 6), criação de reserva
> (UC07, Sprint 5) e validação de transição de estado (RN08, Sprint 5). UC05 responde *"quantas
> unidades estão livres neste período, e se não estão, por quê"* — nada além.
