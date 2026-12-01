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

@Repository
public class CategoriaRepository {

    private static final String SQL_LISTAR = """
            select id, nome, descricao, criado_em
              from categoria
             order by nome
            """;

    private static final String SQL_POR_ID = """
            select id, nome, descricao, criado_em
              from categoria
             where id = :id
            """;

    private static final String SQL_EXISTE_NOME = """
            select exists (
                select 1
                  from categoria
                 where nome = :nome
            )
            """;

    private static final String SQL_EXISTE_NOME_EXCETO = """
            select exists (
                select 1
                  from categoria
                 where nome = :nome
                   and id <> :id
            )
            """;

    private static final String SQL_INSERIR = """
            insert into categoria (nome, descricao)
            values (:nome, :descricao)
            returning id
            """;

    private static final String SQL_EDITAR = """
            update categoria
               set nome = :nome, descricao = :descricao
             where id = :id
            """;

    private static final String SQL_EXCLUIR = """
            delete from categoria
             where id = :id
            """;

    private final NamedParameterJdbcTemplate jdbc;

    public CategoriaRepository(NamedParameterJdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public List<Categoria> listar() {
        return jdbc.query(SQL_LISTAR, Map.of(), new CategoriaRowMapper());
    }

    public Optional<Categoria> buscarPorId(UUID id) {
        List<Categoria> encontradas = jdbc.query(
                SQL_POR_ID, Map.of("id", id), new CategoriaRowMapper());
        return encontradas.stream().findFirst();
    }

    public boolean existeNome(String nome, UUID idExcluido) {
        String sql = idExcluido == null ? SQL_EXISTE_NOME : SQL_EXISTE_NOME_EXCETO;
        Map<String, Object> parametros = new HashMap<>();
        parametros.put("nome", nome);
        if (idExcluido != null) {
            parametros.put("id", idExcluido);
        }
        Boolean existe = jdbc.queryForObject(sql, parametros, Boolean.class);
        return Boolean.TRUE.equals(existe);
    }

    public Categoria inserir(Categoria categoria) {
        Map<String, Object> parametros = new HashMap<>();
        parametros.put("nome", categoria.getNome());
        parametros.put("descricao", categoria.getDescricao());
        UUID id = jdbc.queryForObject(SQL_INSERIR, parametros, UUID.class);
        return buscarPorId(id).orElseThrow();
    }

    public void editar(UUID id, String nome, String descricao) {
        Map<String, Object> parametros = new HashMap<>();
        parametros.put("id", id);
        parametros.put("nome", nome);
        parametros.put("descricao", descricao);
        jdbc.update(SQL_EDITAR, parametros);
    }

    public boolean temFerramentas(UUID id) {
        Boolean existe = jdbc.queryForObject("""
                select exists (
                    select 1 from ferramenta where categoria_id = :id
                )
                """, Map.of("id", id), Boolean.class);
        return Boolean.TRUE.equals(existe);
    }

    public void excluir(UUID id) {
        jdbc.update(SQL_EXCLUIR, Map.of("id", id));
    }

    private static final class CategoriaRowMapper implements RowMapper<Categoria> {

        @Override
        public Categoria mapRow(ResultSet rs, int rowNum) throws SQLException {
            return new Categoria(
                    rs.getObject("id", UUID.class),
                    rs.getString("nome"),
                    rs.getString("descricao"),
                    rs.getObject("criado_em", OffsetDateTime.class));
        }
    }
}
