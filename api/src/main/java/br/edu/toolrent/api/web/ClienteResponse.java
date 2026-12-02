package br.edu.toolrent.api.web;

import java.time.OffsetDateTime;
import java.util.UUID;

import br.edu.toolrent.api.domain.Cliente;

public record ClienteResponse(UUID id, String nome, String documento, String telefone,
                              String email, String endereco, boolean ativo,
                              OffsetDateTime criadoEm, UUID usuarioId) {
    public static ClienteResponse de(Cliente cliente) {
        UUID usuarioId = cliente.getUsuario() == null ? null : cliente.getUsuario().getId();
        return new ClienteResponse(cliente.getId(), cliente.getNome(), cliente.getDocumento(),
                cliente.getTelefone(), cliente.getEmail(), cliente.getEndereco(),
                cliente.isAtivo(), cliente.getCriadoEm(), usuarioId);
    }
}
