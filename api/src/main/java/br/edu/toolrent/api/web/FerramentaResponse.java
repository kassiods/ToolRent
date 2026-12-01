package br.edu.toolrent.api.web;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

import br.edu.toolrent.api.domain.Ferramenta;
import br.edu.toolrent.api.domain.SituacaoFerramenta;

public record FerramentaResponse(
        UUID id,
        String codigo,
        String nome,
        String descricao,
        CategoriaResponse categoria,
        BigDecimal tarifaDiaria,
        int quantidade,
        SituacaoFerramenta situacao,
        boolean ativo,
        OffsetDateTime criadoEm) {

    public static FerramentaResponse de(Ferramenta ferramenta) {
        return new FerramentaResponse(
                ferramenta.getId(),
                ferramenta.getCodigo(),
                ferramenta.getNome(),
                ferramenta.getDescricao(),
                CategoriaResponse.de(ferramenta.getCategoria()),
                ferramenta.getTarifaDiaria(),
                ferramenta.getQuantidade(),
                ferramenta.getSituacao(),
                ferramenta.isAtivo(),
                ferramenta.getCriadoEm());
    }
}
