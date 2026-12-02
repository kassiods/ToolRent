# Row Level Security (RLS)

Políticas de acesso por linha, no PostgreSQL.

## Status

🟡 **Primeira política aplicada na US02** ([`0003_politicas_usuario.sql`](../migrations/0003_politicas_usuario.sql)):
a tabela `usuario` já tem as regras — leitura para autenticados, escrita só para ADMINISTRADOR,
sem política de delete (RN11). A migration foi **aplicada e verificada no banco em 16/11/2026**
(3 políticas + a função de perfil). Faltam as **demais tabelas**, listadas abaixo.

Desde 13/11/2026 o RLS está **habilitado em todas as tabelas**
([`0002_habilita_rls.sql`](../migrations/0002_habilita_rls.sql)): sem política, a Data API nega
tudo por padrão. A API Java não é afetada.

## O papel do RLS neste projeto

O RLS é a **última** linha de defesa, não a primeira.

A autorização principal acontece na camada de serviço da API ([ADR 0004](../../docs/decisoes/0004-regra-de-negocio-na-api.md)): é lá que a RN09 é verificada, com regra de negócio completa e mensagem de erro em português.

O RLS existe para o caso de algo escapar — uma consulta mal escrita, um endpoint novo sem checagem, um acesso direto ao banco. Ele **não substitui** a verificação na API.

## Políticas

**Cada política entra no pacote da história que cria a tabela** — decidido em 29/11/2026, ao abrir
a Sprint 4. Escrever política para uma tabela que nenhum endpoint ainda usa é impossível de testar
de verdade e fácil de ficar errada.

| Tabela | Política | Entra em | Status |
|---|---|---|---|
| `usuario` | Leitura para autenticados; escrita só ADMINISTRADOR; sem delete (RN11) | Sprint 3 · US02 | ✅ [`0003_politicas_usuario.sql`](../migrations/0003_politicas_usuario.sql) — aplicada em 16/11/2026 |
| `cliente` | O perfil CLIENTE lê apenas o próprio registro | **Sprint 4 · US03** | 🟡 [`0004_politicas_cliente.sql`](../migrations/0004_politicas_cliente.sql) — aplicação no SQL Editor confirmada por Lincoln em 01/12/2026; políticas testadas localmente |
| `ferramenta`, `categoria` | Leitura liberada a autenticados; escrita por ATENDENTE | **Sprint 4 · US04** | 🟡 [`0005_politicas_ferramenta_categoria.sql`](../migrations/0005_politicas_ferramenta_categoria.sql) — aguarda aplicação após `0004` |
| `reserva` | O perfil CLIENTE lê e cria apenas reservas próprias | Sprint 5 · US07 | ⬜ |
| `locacao` | O perfil CLIENTE lê apenas locações próprias | Sprint 5 · US09 | ⬜ |
| `pagamento` | Somente ADMINISTRADOR e ATENDENTE | Sprint 6 · US12 | ⬜ |

A checagem de perfil em `usuario` usa a função `perfil_do_usuario_logado()` (`SECURITY DEFINER`):
é ela que permite a política consultar a própria tabela sem recursão de RLS, e que devolve `NULL`
para quem não tem linha ativa — negando a escrita.

> A secret key (`sb_secret_…`, antiga `service_role`) ignora todas as políticas de RLS — e por isso
> jamais pode sair do servidor. Desde a US02 ela é usada **só pela API Java** para criar login no
> Supabase Auth (Admin API), no `.env` da API. A API valida o JWT pelo JWKS público e consulta o
> banco com as credenciais normais de conexão.
