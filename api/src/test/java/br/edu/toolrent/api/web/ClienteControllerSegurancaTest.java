package br.edu.toolrent.api.web;

import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

import java.time.Instant;
import java.util.Map;
import java.util.UUID;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.web.servlet.MockMvc;

import br.edu.toolrent.api.config.SecurityConfig;
import br.edu.toolrent.api.domain.Cliente;
import br.edu.toolrent.api.domain.PerfilUsuario;
import br.edu.toolrent.api.domain.Usuario;
import br.edu.toolrent.api.repository.ClienteRepository;
import br.edu.toolrent.api.service.ClienteService;
import br.edu.toolrent.api.service.UsuarioService;

@WebMvcTest(ClienteController.class)
@Import({SecurityConfig.class, ClienteService.class})
@TestPropertySource(properties = "toolrent.supabase.url=http://localhost")
class ClienteControllerSegurancaTest {
    private static final UUID AUTH = UUID.randomUUID();
    private static final UUID ID = UUID.randomUUID();
    private static final String DADOS = """
            {"nome":"Cliente Fictício","documento":"DEMO-001"}
            """;
    @Autowired private MockMvc mvc;
    @MockBean private UsuarioService usuarios;
    @MockBean private ClienteRepository clientes;
    @MockBean private JwtDecoder decoder;

    private void autenticar(PerfilUsuario perfil) {
        when(decoder.decode("valido")).thenReturn(new Jwt("valido",
                Instant.now().minusSeconds(10), Instant.now().plusSeconds(300),
                Map.of("alg", "ES256"), Map.of("sub", AUTH.toString())));
        Usuario usuario = new Usuario();
        usuario.setPerfil(perfil);
        when(usuarios.carregarSessao(AUTH)).thenReturn(usuario);
    }

    @Test
    void todosEndpointsSemTokenRecebem401() throws Exception {
        mvc.perform(get("/api/clientes")).andExpect(status().isUnauthorized());
        mvc.perform(get("/api/clientes/{id}", ID)).andExpect(status().isUnauthorized());
        mvc.perform(post("/api/clientes")).andExpect(status().isUnauthorized());
        mvc.perform(put("/api/clientes/{id}", ID)).andExpect(status().isUnauthorized());
        mvc.perform(delete("/api/clientes/{id}", ID)).andExpect(status().isUnauthorized());
        verifyNoInteractions(clientes);
    }

    @Test
    void perfilClienteRecebe403EmTodasOperacoes() throws Exception {
        autenticar(PerfilUsuario.CLIENTE);
        mvc.perform(get("/api/clientes").header("Authorization", "Bearer valido"))
                .andExpect(status().isForbidden());
        mvc.perform(get("/api/clientes/{id}", ID).header("Authorization", "Bearer valido"))
                .andExpect(status().isForbidden());
        mvc.perform(post("/api/clientes").header("Authorization", "Bearer valido")
                .contentType(MediaType.APPLICATION_JSON).content(DADOS))
                .andExpect(status().isForbidden());
        mvc.perform(put("/api/clientes/{id}", ID).header("Authorization", "Bearer valido")
                .contentType(MediaType.APPLICATION_JSON).content(DADOS))
                .andExpect(status().isForbidden());
        mvc.perform(delete("/api/clientes/{id}", ID).header("Authorization", "Bearer valido"))
                .andExpect(status().isForbidden());
        verifyNoInteractions(clientes);
    }

    @Test
    void obrigatorioAusenteRetorna400AntesDeSalvar() throws Exception {
        autenticar(PerfilUsuario.ATENDENTE);
        mvc.perform(post("/api/clientes").header("Authorization", "Bearer valido")
                .contentType(MediaType.APPLICATION_JSON).content("{\"nome\":\"   \"}"))
                .andExpect(status().isBadRequest());
        verifyNoInteractions(clientes);
    }

    @Test
    void duplicadoRetorna409ComClienteParaAbrir() throws Exception {
        autenticar(PerfilUsuario.ATENDENTE);
        when(clientes.buscarPorDocumento("DEMO-001")).thenReturn(java.util.Optional.of(
                new Cliente(ID, "Cliente Fictício", "DEMO-001", null, null, null,
                        true, null, null)));
        mvc.perform(post("/api/clientes").header("Authorization", "Bearer valido")
                .contentType(MediaType.APPLICATION_JSON).content(DADOS))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.clienteExistente.id").value(ID.toString()));
    }
}
