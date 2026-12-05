package br.edu.toolrent.api.repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.OffsetDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import br.edu.toolrent.api.domain.Categoria;
import br.edu.toolrent.api.domain.Ferramenta;
import br.edu.toolrent.api.domain.SituacaoFerramenta;

@Repository
public class FerramentaRepository {

    private static final String SELECT_COM_CATEGORIA = """
            select f.id, f.codigo, f.nome, f.descricao, f.tarifa_diaria,
                   f.quantidade, f.situacao, f.ativo, f.criado_em,
                   c.id as categoria_id, c.nome as categoria_nome,
                   c.descricao as categoria_descricao,
                   c.criado_em as categoria_criado_em
              from ferramenta f
              join categoria c on c.id = f.categoria_id
            """;

    private static final String SQL_LISTAR = SELECT_COM_CATEGORIA
            + " order by f.nome, f.codigo";

    private static final String SQL_POR_ID = SELECT_COM_CATEGORIA
            + " where f.id = :id";

    private static final String SQL_EXISTE_CODIGO = """
            select exists (
                select 1
                  from ferramenta
                 where codigo = :codigo
            )
            """;

    private static final String SQL_EXISTE_CODIGO_EXCETO = """
            select exists (
                select 1
                  from ferramenta
                 where codigo = :codigo
                   and id <> :id
            )
            """;

    private static final String SQL_INSERIR = """
            insert into ferramenta
                (codigo, nome, descricao, categoria_id, tarifa_diaria, quantidade)
            values
                (:codigo, :nome, :descricao, :categoriaId, :tarifaDiaria, :quantidade)
            returning id
            """;

    private static final String SQL_EDITAR = """
            update ferramenta
               set codigo = :codigo,
                   nome = :nome,
                   descricao = :descricao,
                   categoria_id = :categoriaId,
                   tarifa_diaria = :tarifaDiaria,
                   quantidade = :quantidade
             where id = :id
            """;

    private static final String SQL_INATIVAR = """
            update ferramenta
               set ativo = false, situacao = 'INATIVA'
             where id = :id
            """;

    private final NamedParameterJdbcTemplate jdbc;

    public FerramentaRepository(NamedParameterJdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public List<Ferramenta> listar() {
        return jdbc.query(SQL_LISTAR, Map.of(), new FerramentaRowMapper());
    }

    public List<Ferramenta> listarAtivas() {
        return jdbc.query(SELECT_COM_CATEGORIA + " where f.ativo order by f.nome, f.codigo",
                Map.of(), new FerramentaRowMapper());
    }

    public Optional<Ferramenta> buscarPorId(UUID id) {
        List<Ferramenta> encontradas = jdbc.query(
                SQL_POR_ID, Map.of("id", id), new FerramentaRowMapper());
        return encontradas.stream().findFirst();
    }

    public boolean existeCodigo(String codigo, UUID idExcluido) {
        String sql = idExcluido == null
                ? SQL_EXISTE_CODIGO : SQL_EXISTE_CODIGO_EXCETO;
        Map<String, Object> parametros = new HashMap<>();
        parametros.put("codigo", codigo);
        if (idExcluido != null) {
            parametros.put("id", idExcluido);
        }
        Boolean existe = jdbc.queryForObject(sql, parametros, Boolean.class);
        return Boolean.TRUE.equals(existe);
    }

    public Ferramenta inserir(Ferramenta ferramenta) {
        UUID id = jdbc.queryForObject(SQL_INSERIR,
                parametros(ferramenta), UUID.class);
        return buscarPorId(id).orElseThrow();
    }

    public void editar(UUID id, Ferramenta ferramenta) {
        Map<String, Object> parametros = new HashMap<>(parametros(ferramenta));
        parametros.put("id", id);
        jdbc.update(SQL_EDITAR, parametros);
    }

    public void inativar(UUID id) {
        jdbc.update(SQL_INATIVAR, Map.of("id", id));
    }

    private static Map<String, Object> parametros(Ferramenta ferramenta) {
        Map<String, Object> parametros = new HashMap<>();
        parametros.put("codigo", ferramenta.getCodigo());
        parametros.put("nome", ferramenta.getNome());
        parametros.put("descricao", ferramenta.getDescricao());
        parametros.put("categoriaId", ferramenta.getCategoria().getId());
        parametros.put("tarifaDiaria", ferramenta.getTarifaDiaria());
        parametros.put("quantidade", ferramenta.getQuantidade());
        return parametros;
    }

    private static final class FerramentaRowMapper implements RowMapper<Ferramenta> {

        @Override
        public Ferramenta mapRow(ResultSet rs, int rowNum) throws SQLException {
            Categoria categoria = new Categoria(
                    rs.getObject("categoria_id", UUID.class),
                    rs.getString("categoria_nome"),
                    rs.getString("categoria_descricao"),
                    rs.getObject("categoria_criado_em", OffsetDateTime.class));
            return new Ferramenta(
                    rs.getObject("id", UUID.class),
                    rs.getString("codigo"),
                    rs.getString("nome"),
                    rs.getString("descricao"),
                    categoria,
                    rs.getBigDecimal("tarifa_diaria"),
                    rs.getInt("quantidade"),
                    SituacaoFerramenta.valueOf(rs.getString("situacao")),
                    rs.getBoolean("ativo"),
                    rs.getObject("criado_em", OffsetDateTime.class));
        }
    }
}
