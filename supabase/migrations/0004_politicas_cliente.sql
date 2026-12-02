-- US03 / UC03 / RN09 e RN11. Numeração reservada pelo plano da Sprint 4.
-- Atendente ativo gerencia clientes. Cliente ativo lê somente o próprio cadastro.
-- Sem política DELETE: inativar preserva os vínculos e o histórico.
create policy "cliente_leitura_atendente_ou_proprio"
    on public.cliente for select to authenticated
    using (
        public.perfil_do_usuario_logado() = 'ATENDENTE'
        or (
            public.perfil_do_usuario_logado() = 'CLIENTE'
            and usuario_id in (
                select id from public.usuario where auth_user_id = auth.uid() and ativo
            )
        )
    );

create policy "cliente_insercao_atendente"
    on public.cliente for insert to authenticated
    with check (public.perfil_do_usuario_logado() = 'ATENDENTE');

create policy "cliente_atualizacao_atendente"
    on public.cliente for update to authenticated
    using (public.perfil_do_usuario_logado() = 'ATENDENTE')
    with check (public.perfil_do_usuario_logado() = 'ATENDENTE');
