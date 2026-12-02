# Sessão — US03, cadastrar e consultar clientes

- **Data** 01/12/2026
- **Integrante** Lincoln Gustavo de Brito Soares
- **Ferramenta** Codex
- **Relacionado a** US03 · UC03 · RN09, RN11 · Issue #3
- **Branch** `feat/US03-gerenciar-clientes`
- **PR** [#49](https://github.com/kassiods/ToolRent/pull/49), pronto para revisão

## Objetivo

Implementar a parte de Lincoln na Sprint 4, conforme a atribuição enviada pelo Scrum Master.
O plano `docs/sprints/sprint-4.md` e os diagramas aprovados da classe Cliente e da sequência
UC01 foram consultados antes da implementação. A base foi a main com a US04 já integrada.

## O que foi feito

- API em `repository/ClienteRepository.java`, `service/ClienteService.java` e
  `web/ClienteController.java`, com DTOs e tratamento de erros específicos.
- `GET /api/clientes?busca=...` pesquisa nome ou documento, incluindo inativos.
  `GET /api/clientes/{id}` abre um cadastro. POST cadastra, PUT edita e DELETE inativa.
- RN09 no serviço exige sessão ativa e perfil ATENDENTE para todas as operações.
- Nome e documento são obrigatórios. Documento repetido retorna 409 com o cadastro existente.
  A constraint de unicidade também trata a disputa entre duas gravações simultâneas.
- SQL parametrizado, vínculo com Usuario opcional e preservado na edição, sem alteração das
  classes de domínio. A inativação preserva registro e vínculos.
- App com entidade Cliente, repositório HTTP autenticado e tela de busca, cadastro, edição,
  confirmação de inativação e abertura do cadastro existente em caso de duplicidade.
  O menu Clientes da tela do Atendente abre a funcionalidade.
- Migration `0004_politicas_cliente.sql`, número reservado à US03 pelo plano da sprint.
  Atendente ativo lê e escreve, Cliente ativo lê apenas o próprio registro e não há DELETE.
- Testes de serviço, segurança HTTP, comunicação do app e fluxos de tela.
- Atualização da rastreabilidade e do status das políticas.

## Decisões tomadas

Foram seguidos os ADRs e os contratos existentes. Nome e documento são os campos obrigatórios
conforme o schema atual. Telefone, e-mail, endereço e vínculo de usuário são opcionais.
Documentos são comparados após remover espaços externos, preservando seu formato.
Todos os clientes são inativados, conforme o DoD da Sprint 4, preservando o histórico.

## O que foi rejeitado

Não houve sugestão rejeitada explicitamente pelo integrante nesta sessão.
As propostas e alterações ficaram no escopo US03.

## Verificação

- Java 21, `./mvnw clean verify`, com cache Maven na pasta de trabalho.
  BUILD SUCCESS, 66 testes, zero falhas e erros.
- Flutter 3.44.9, `flutter analyze` sem avisos e `flutter test` com 51 testes aprovados.
- Checagem JDBC em PostgreSQL temporário com dados identificados como fictícios
  validou inserir, pesquisar por nome e documento, editar e inativar.
- Migrations 0001–0004 executadas em PostgreSQL temporário, com identidade JWT simulada.
  Cliente leu apenas sua linha e não alterou/excluiu, Atendente leu e escreveu, exclusão
  permaneceu bloqueada e usuário inativo perdeu acesso. Isso verifica SQL e RLS localmente.
- A primeira tentativa Maven esbarrou na rede restrita. A seguinte esbarrou na restrição
  de anexação do agente Mockito. A execução autorizada fora dessas restrições passou.
- O SDK Flutter instalado era 3.47.9. A verificação foi repetida com 3.44.9, fixado pela CI.
- `app/.env` local criado a partir do exemplo para atender ao asset declarado.
  Nenhuma credencial foi incluída no diff.

## Aplicação no Supabase

Lincoln executou a migration 0004 no SQL Editor do projeto compartilhado em 01/12/2026
e informou o retorno “Success. No rows returned”. A aplicação foi registrada com base nessa
confirmação. A validação funcional no ambiente da equipe segue pendente.

## Pendências

- Conferir o comportamento das políticas no ambiente compartilhado.
- Testar a operação com as credenciais e os dados do ambiente da equipe.
- Revisão de colega e merge do PR. A Issue permanece pendente até a entrega completa.
