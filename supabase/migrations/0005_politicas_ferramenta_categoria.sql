-- =====================================================================
-- ToolRent — Migration 0005: políticas RLS de ferramenta e categoria (US04)
--
-- Leitura para usuários autenticados; escrita somente para ATENDENTE.
-- A autorização principal continua na API Java (RN09, ADR 0004).
-- Aplicar após a migration 0004 da US03.
--
-- NUNCA edite uma migration já aplicada. Crie a próxima.
-- =====================================================================

create policy "categoria_leitura_autenticados"
    on public.categoria
    for select
    to authenticated
    using (true);

create policy "categoria_insercao_atendente"
    on public.categoria
    for insert
    to authenticated
    with check (public.perfil_do_usuario_logado() = 'ATENDENTE');

create policy "categoria_atualizacao_atendente"
    on public.categoria
    for update
    to authenticated
    using (public.perfil_do_usuario_logado() = 'ATENDENTE')
    with check (public.perfil_do_usuario_logado() = 'ATENDENTE');

create policy "categoria_exclusao_atendente"
    on public.categoria
    for delete
    to authenticated
    using (public.perfil_do_usuario_logado() = 'ATENDENTE');

create policy "ferramenta_leitura_autenticados"
    on public.ferramenta
    for select
    to authenticated
    using (true);

create policy "ferramenta_insercao_atendente"
    on public.ferramenta
    for insert
    to authenticated
    with check (public.perfil_do_usuario_logado() = 'ATENDENTE');

create policy "ferramenta_atualizacao_atendente"
    on public.ferramenta
    for update
    to authenticated
    using (public.perfil_do_usuario_logado() = 'ATENDENTE')
    with check (public.perfil_do_usuario_logado() = 'ATENDENTE');

create policy "ferramenta_exclusao_atendente"
    on public.ferramenta
    for delete
    to authenticated
    using (public.perfil_do_usuario_logado() = 'ATENDENTE');
