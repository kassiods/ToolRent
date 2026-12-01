package br.edu.toolrent.api.web;

import java.time.OffsetDateTime;
import java.util.UUID;

import br.edu.toolrent.api.domain.Categoria;

public record CategoriaResponse(
        UUID id,
        String nome,
        String descricao,
        OffsetDateTime criadoEm) {

    public static CategoriaResponse de(Categoria categoria) {
        return new CategoriaResponse(categoria.getId(), categoria.getNome(),
                categoria.getDescricao(), categoria.getCriadoEm());
    }
}
