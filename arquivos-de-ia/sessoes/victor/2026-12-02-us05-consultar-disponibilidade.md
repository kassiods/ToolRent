# Sessão — implementação da US05 (consultar disponibilidade)

- **Data:** 02/12/2026
- **Integrante:** Victor Rennan Alves Sátiro
- **Ferramenta:** Buffy (agente de IA no editor)
- **Relacionado a:** US05 / UC05 / Issue #5 / RN01, RN02, RN03, RN09

## Objetivo

Implementar a consulta de disponibilidade por período na API e a tela de consulta
no app, conforme o plano da Sprint 4 e o diagrama
`docs/diagramas/sprint-4/sequencia-uc05.md`, que já estava mergeado.

## O que foi feito

- **API — leitura:** `repository/DisponibilidadeRepository` carrega as janelas de
  locação, reserva e manutenção da ferramenta. Nenhuma escrita.
- **API — regras:** `service/DisponibilidadeService` valida RN01 antes de consultar
  as tabelas, nega o perfil CLIENTE (RN09), trata ferramenta inativa/em manutenção
  (RN03) e soma o que bloqueia (RN02). A sobreposição é decidida em Java, no
  service: `inicio_A < fim_B` e `inicio_B < fim_A`, com fim nulo para manutenção
  aberta.
- **API — contrato:** `GET /api/disponibilidade?ferramentaId=&inicio=&fim=` devolve
  `ferramentaId`, `quantidadeTotal`, `quantidadeDisponivel` e `motivo` (nulo quando
  há unidade livre). `DisponibilidadeExceptionHandler` mapeia 400 (RN01) e 403 (RN09).
- **App:** `domain/entities/disponibilidade.dart`,
  `data/repositories/disponibilidade_repository.dart` e
  `ui/screens/disponibilidade_screen.dart` (dropdown de ferramenta, seleção de
  período e cartão de resultado). O cartão de UC05 no menu do Atendente passou a
  abrir a tela em vez da tela de construção.
- **Testes:** 17 testes de serviço (incluindo os quatro casos de sobreposição
  exigidos pela história) e 4 de contrato HTTP na API; 4 testes de widget no app.
- `docs/agil/rastreabilidade.md` atualizado com o status da US05.

## Decisões tomadas

- **A sobreposição ficou no service, não no SQL.** O diagrama mostra o repository
  devolvendo "o que sobrepõe", mas quem decide o que bloqueia é regra de negócio
  (RN02) e a constituição do projeto manda regra para `service/` (ADR 0004). Como
  efeito, os quatro casos de sobreposição são testáveis sem banco — critério de
  aceite explícito da US05. O repository filtra só por ferramenta; estado e
  período são decididos no service.
- **O motivo só vem preenchido quando não há unidade livre.** É o que o diagrama
  manda exibir ("a quantidade e, quando zero, o motivo"). Com unidade livre o
  campo é nulo e a tela mostra apenas os números.
- **Só reserva `APROVADA` conta.** `SOLICITADA`, `RECUSADA` e `CANCELADA` não
  reduzem nada (ADR 0006) — há teste específico para o caso `SOLICITADA`.
- **O fim da janela de manutenção aberta é nulo.** Uma manutenção `ABERTA` não tem
  `concluida_em`; tratar o nulo como "sem fim" evita inventar uma data limite.
- **A tela injeta o seletor de período.** O padrão abre o seletor de datas do
  Material; o teste passa um período fixo. Sem essa costura, o teste de widget
  dependeria de clicar em dias do calendário.

## O que foi rejeitado

- **Calcular disponibilidade no app.** Rejeitado: a regra é da API (ADR 0004) e o
  app só exibe o que voltar.
- **Colocar a sobreposição no `WHERE` do SQL.** Funcionaria e seria mais rápido,
  mas deixaria a RN02 dentro do `repository/` e os testes de sobreposição sem
  como verificar o comportamento.
- **Criar `@Entity`/JPA nas classes de domínio.** Fora de escopo; a persistência
  continua no `repository/`, como nas US03 e US04.
- **Qualquer cálculo de valor (RN04–RN06).** É Sprint 6. A consulta não soma
  dinheiro em momento algum.

## Verificação

- `cd api && ./mvnw -q clean verify` — BUILD SUCCESS. `DisponibilidadeServiceTest`
  com 17 testes e `DisponibilidadeControllerSegurancaTest` com 4, zero falhas
  (relatórios do Surefire conferidos).
- `cd app && flutter analyze` — `No issues found!`
- `cd app && flutter test` — `All tests passed!` (55 testes).
- Não subi a API contra o Supabase nesta sessão: os testes de repositório usam
  mocks e as consultas SQL novas não foram executadas contra o banco real.

## Pendências

- Abrir o PR e pedir revisão de um colega; registrar o número na matriz de
  rastreabilidade.
- A US05 entra **depois** de US03 e US04 (ordem de merge do plano da sprint) —
  depende da tabela `ferramenta` populada.
- Nenhuma migration nesta história: o schema de `0001` já cobre a consulta.
- As consultas SQL de `DisponibilidadeRepository` ainda não rodaram contra o
  banco; vale um teste manual com dados de demonstração antes de fechar a Issue.
