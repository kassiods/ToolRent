package br.edu.toolrent.api.repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.OffsetDateTime;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import br.edu.toolrent.api.domain.Cliente;
import br.edu.toolrent.api.domain.PerfilUsuario;
import br.edu.toolrent.api.domain.Usuario;

@Repository
public class ClienteRepository {

    private static final String COLUNAS = """
            c.id, c.nome, c.documento, c.telefone, c.email, c.endereco, c.ativo, c.criado_em,
            u.id as usuario_id, u.auth_user_id, u.nome as usuario_nome,
            u.email as usuario_email, u.perfil, u.ativo as usuario_ativo,
            u.criado_em as usuario_criado_em
            """;
    private static final String CONSULTA = "select " + COLUNAS
            + " from cliente c left join usuario u on u.id = c.usuario_id ";
    private static final RowMapper<Cliente> MAPPER = ClienteRepository::mapear;

    private final NamedParameterJdbcTemplate jdbc;

    public ClienteRepository(NamedParameterJdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public List<Cliente> buscar(String termo) {
        return jdbc.query(CONSULTA + """
                where :termo = '' or strpos(lower(c.nome), lower(:termo)) > 0
                   or strpos(lower(c.documento), lower(:termo)) > 0
                order by c.nome, c.id
                """, Map.of("termo", termo), MAPPER);
    }

    public Optional<Cliente> buscarPorId(UUID id) {
        return jdbc.query(CONSULTA + " where c.id = :id",
                Map.of("id", id), MAPPER).stream().findFirst();
    }

    public Optional<Cliente> buscarPorDocumento(String documento) {
        return jdbc.query(CONSULTA + " where c.documento = :documento",
                Map.of("documento", documento), MAPPER).stream().findFirst();
    }

    public Cliente inserir(Cliente cliente) {
        UUID id = jdbc.queryForObject("""
                insert into cliente (nome, documento, telefone, email, endereco)
                values (:nome, :documento, :telefone, :email, :endereco)
                returning id
                """, parametros(cliente), UUID.class);
        return buscarPorId(id).orElseThrow();
    }

    public Optional<Cliente> editar(UUID id, Cliente cliente) {
        int alterados = jdbc.update("""
                update cliente set nome = :nome, documento = :documento,
                    telefone = :telefone, email = :email, endereco = :endereco
                where id = :id
                """, parametros(cliente).addValue("id", id));
        return alterados == 0 ? Optional.empty() : buscarPorId(id);
    }

    public Optional<Cliente> inativar(UUID id) {
        int alterados = jdbc.update("update cliente set ativo = false where id = :id",
                Map.of("id", id));
        return alterados == 0 ? Optional.empty() : buscarPorId(id);
    }

    private static MapSqlParameterSource parametros(Cliente cliente) {
        return new MapSqlParameterSource()
                .addValue("nome", cliente.getNome())
                .addValue("documento", cliente.getDocumento())
                .addValue("telefone", cliente.getTelefone())
                .addValue("email", cliente.getEmail())
                .addValue("endereco", cliente.getEndereco());
    }

    private static Cliente mapear(ResultSet rs, int numero) throws SQLException {
        UUID usuarioId = rs.getObject("usuario_id", UUID.class);
        Usuario usuario = null;
        if (usuarioId != null) {
            usuario = new Usuario(usuarioId, rs.getObject("auth_user_id", UUID.class),
                    rs.getString("usuario_nome"), rs.getString("usuario_email"),
                    PerfilUsuario.valueOf(rs.getString("perfil")), rs.getBoolean("usuario_ativo"),
                    rs.getObject("usuario_criado_em", OffsetDateTime.class));
        }
        return new Cliente(rs.getObject("id", UUID.class), rs.getString("nome"),
                rs.getString("documento"), rs.getString("telefone"), rs.getString("email"),
                rs.getString("endereco"), rs.getBoolean("ativo"),
                rs.getObject("criado_em", OffsetDateTime.class), usuario);
    }
}
