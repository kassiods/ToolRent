package br.edu.toolrent.api.repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.OffsetDateTime;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import br.edu.toolrent.api.domain.EstadoLocacao;
import br.edu.toolrent.api.domain.EstadoManutencao;
import br.edu.toolrent.api.domain.EstadoReserva;

/**
 * Leituras que a consulta de disponibilidade (UC05) precisa — US05.
 *
 * <p>Carrega apenas estados selecionados pelo serviço e janelas que cruzam o
 * período pedido. O serviço decide quais ocupações bloqueiam a ferramenta.
 *
 * <p>Nenhuma escrita: a pos-condicao do UC05 e explicita em que nada muda.
 */
@Repository
public class DisponibilidadeRepository {

    private static final String SQL_LOCACOES = """
            select l.estado,
                   l.data_inicio,
                   l.data_prevista_devolucao,
                   sum(i.quantidade) as quantidade
              from item_locacao i
              join locacao l on l.id = i.locacao_id
             where i.ferramenta_id = :ferramentaId
               and l.estado in (cast(:estadoAprovada as estado_locacao),
                                cast(:estadoEmAndamento as estado_locacao))
               and l.data_inicio < :fim
               and l.data_prevista_devolucao > :inicio
             group by l.id, l.estado, l.data_inicio, l.data_prevista_devolucao
            """;

    private static final String SQL_RESERVAS = """
            select estado, data_inicio, data_fim, quantidade
              from reserva
             where ferramenta_id = :ferramentaId
               and estado = cast(:estado as estado_reserva)
               and data_inicio < :fim
               and data_fim > :inicio
            """;

    private static final String SQL_MANUTENCOES = """
            select estado, aberta_em, concluida_em
              from manutencao
             where ferramenta_id = :ferramentaId
               and estado = cast(:estado as estado_manutencao)
               and aberta_em < :fim
               and (concluida_em is null or concluida_em > :inicio)
            """;

    private final NamedParameterJdbcTemplate jdbc;

    public DisponibilidadeRepository(NamedParameterJdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    /**
     * Uma linha por locacao que contem a ferramenta, com a quantidade de
     * unidades e a janela do contrato ({@code data_inicio} ate
     * {@code data_prevista_devolucao}).
     */
    public List<OcupacaoDeLocacao> ocupacoesDeLocacao(UUID ferramentaId,
            OffsetDateTime inicio, OffsetDateTime fim, EstadoLocacao estadoAprovada,
            EstadoLocacao estadoEmAndamento) {
        return jdbc.query(SQL_LOCACOES,
                Map.of("ferramentaId", ferramentaId, "inicio", inicio, "fim", fim,
                        "estadoAprovada", estadoAprovada.name(),
                        "estadoEmAndamento", estadoEmAndamento.name()),
                (rs, linha) -> new OcupacaoDeLocacao(
                        EstadoLocacao.valueOf(rs.getString("estado")),
                        rs.getObject("data_inicio", OffsetDateTime.class),
                        rs.getObject("data_prevista_devolucao", OffsetDateTime.class),
                        rs.getInt("quantidade")));
    }

    public List<OcupacaoDeReserva> ocupacoesDeReserva(UUID ferramentaId,
            OffsetDateTime inicio, OffsetDateTime fim, EstadoReserva estado) {
        return jdbc.query(SQL_RESERVAS,
                Map.of("ferramentaId", ferramentaId, "inicio", inicio, "fim", fim,
                        "estado", estado.name()),
                (rs, linha) -> new OcupacaoDeReserva(
                        EstadoReserva.valueOf(rs.getString("estado")),
                        rs.getObject("data_inicio", OffsetDateTime.class),
                        rs.getObject("data_fim", OffsetDateTime.class),
                        rs.getInt("quantidade")));
    }

    /**
     * Manutencao aberta nao tem fim: o segundo campo desta janela e nulo
     * enquanto ela nao for concluida.
     */
    public List<OcupacaoDeManutencao> ocupacoesDeManutencao(UUID ferramentaId,
            OffsetDateTime inicio, OffsetDateTime fim, EstadoManutencao estado) {
        return jdbc.query(SQL_MANUTENCOES,
                Map.of("ferramentaId", ferramentaId, "inicio", inicio, "fim", fim,
                        "estado", estado.name()),
                new ManutencaoRowMapper());
    }

    /** Janela de uma locacao que usa a ferramenta consultada. */
    public record OcupacaoDeLocacao(EstadoLocacao estado, OffsetDateTime inicio,
                                    OffsetDateTime fim, int quantidade) {
    }

    /** Janela de uma reserva que pede a ferramenta consultada. */
    public record OcupacaoDeReserva(EstadoReserva estado, OffsetDateTime inicio,
                                    OffsetDateTime fim, int quantidade) {
    }

    /** Janela de uma manutencao; {@code fim} nulo enquanto estiver aberta. */
    public record OcupacaoDeManutencao(EstadoManutencao estado, OffsetDateTime inicio,
                                       OffsetDateTime fim) {
    }

    private static final class ManutencaoRowMapper
            implements RowMapper<OcupacaoDeManutencao> {

        @Override
        public OcupacaoDeManutencao mapRow(ResultSet rs, int linha) throws SQLException {
            return new OcupacaoDeManutencao(
                    EstadoManutencao.valueOf(rs.getString("estado")),
                    rs.getObject("aberta_em", OffsetDateTime.class),
                    rs.getObject("concluida_em", OffsetDateTime.class));
        }
    }
}
