package br.edu.toolrent.api.web;

import static org.mockito.BDDMockito.given;
import static org.mockito.Mockito.doThrow;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.util.Map;
import java.util.UUID;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.context.annotation.Import;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.web.servlet.MockMvc;

import br.edu.toolrent.api.config.SecurityConfig;
import br.edu.toolrent.api.domain.Categoria;
import br.edu.toolrent.api.domain.Ferramenta;
import br.edu.toolrent.api.domain.SituacaoFerramenta;
import br.edu.toolrent.api.service.CategoriaService;
import br.edu.toolrent.api.service.CatalogoConflitoException;
import br.edu.toolrent.api.service.FerramentaService;
import br.edu.toolrent.api.service.NaoAtendenteException;

@WebMvcTest({CategoriaController.class, FerramentaController.class})
@Import(SecurityConfig.class)
@TestPropertySource(properties = "toolrent.supabase.url=http://localhost")
class CatalogoControllerSegurancaTest {

    private static final String SUB = "22222222-2222-2222-2222-222222222222";
    private static final String TOKEN = "token-valido";
    private static final UUID CATEGORIA_ID = UUID.fromString(
            "33333333-3333-3333-3333-333333333333");

    @Autowired
    private MockMvc mockMvc;

    @MockBean
    private CategoriaService categoriaService;

    @MockBean
    private FerramentaService ferramentaService;

    @MockBean
    private JwtDecoder jwtDecoder;

    private void autenticar() {
        given(jwtDecoder.decode(TOKEN)).willReturn(new Jwt(
                TOKEN,
                Instant.now().minusSeconds(60),
                Instant.now().plusSeconds(3600),
                Map.of("alg", "ES256"),
                Map.of("sub", SUB)));
    }

    @Test
    @DisplayName("endpoints de categoria e ferramenta exigem token")
    void endpointsSemTokenRecebem401() throws Exception {
        UUID ferramentaId = UUID.randomUUID();

        mockMvc.perform(get("/api/categorias"))
                .andExpect(status().isUnauthorized());
        mockMvc.perform(post("/api/categorias"))
                .andExpect(status().isUnauthorized());
        mockMvc.perform(put("/api/categorias/{id}", CATEGORIA_ID))
                .andExpect(status().isUnauthorized());
        mockMvc.perform(delete("/api/categorias/{id}", CATEGORIA_ID))
                .andExpect(status().isUnauthorized());

        mockMvc.perform(get("/api/ferramentas"))
                .andExpect(status().isUnauthorized());
        mockMvc.perform(post("/api/ferramentas"))
                .andExpect(status().isUnauthorized());
        mockMvc.perform(put("/api/ferramentas/{id}", ferramentaId))
                .andExpect(status().isUnauthorized());
        mockMvc.perform(delete("/api/ferramentas/{id}", ferramentaId))
                .andExpect(status().isUnauthorized());
    }

    @Test
    @DisplayName("perfil sem permissão recebe 403 em todas as operações de escrita")
    void perfilSemPermissaoRecebe403() throws Exception {
        autenticar();
        UUID ferramentaId = UUID.randomUUID();
        String dadosCategoria = "{\"nome\":\"Elétricas\"}";
        String dadosFerramenta = """
                {"codigo":"FUR-01","nome":"Furadeira",
                 "categoriaId":"33333333-3333-3333-3333-333333333333",
                 "tarifaDiaria":"25.50","quantidade":2}""";

        given(categoriaService.cadastrar(UUID.fromString(SUB), "Elétricas", null))
                .willThrow(new NaoAtendenteException());
        given(categoriaService.editar(
                UUID.fromString(SUB), CATEGORIA_ID, "Elétricas", null))
                .willThrow(new NaoAtendenteException());
        doThrow(new NaoAtendenteException())
                .when(categoriaService).excluir(UUID.fromString(SUB), CATEGORIA_ID);
        given(ferramentaService.cadastrar(UUID.fromString(SUB), "FUR-01",
                "Furadeira", null, CATEGORIA_ID, new BigDecimal("25.50"), 2))
                .willThrow(new NaoAtendenteException());
        given(ferramentaService.editar(UUID.fromString(SUB), ferramentaId,
                "FUR-01", "Furadeira", null, CATEGORIA_ID,
                new BigDecimal("25.50"), 2))
                .willThrow(new NaoAtendenteException());
        given(ferramentaService.inativar(UUID.fromString(SUB), ferramentaId))
                .willThrow(new NaoAtendenteException());

        mockMvc.perform(post("/api/categorias")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + TOKEN)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(dadosCategoria))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.mensagem")
                        .value("Apenas atendentes podem gerenciar o catálogo"));
        mockMvc.perform(put("/api/categorias/{id}", CATEGORIA_ID)
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + TOKEN)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(dadosCategoria))
                .andExpect(status().isForbidden());
        mockMvc.perform(delete("/api/categorias/{id}", CATEGORIA_ID)
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + TOKEN))
                .andExpect(status().isForbidden());
        mockMvc.perform(post("/api/ferramentas")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + TOKEN)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(dadosFerramenta))
                .andExpect(status().isForbidden());
        mockMvc.perform(put("/api/ferramentas/{id}", ferramentaId)
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + TOKEN)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(dadosFerramenta))
                .andExpect(status().isForbidden());
        mockMvc.perform(delete("/api/ferramentas/{id}", ferramentaId)
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + TOKEN))
                .andExpect(status().isForbidden());
    }

    @Test
    @DisplayName("cadastro de ferramenta devolve tarifa decimal e categoria")
    void cadastroDeFerramentaRetornaContrato() throws Exception {
        autenticar();
        Categoria categoria = new Categoria(CATEGORIA_ID,
                "Elétricas", null, OffsetDateTime.now());
        Ferramenta ferramenta = new Ferramenta(UUID.randomUUID(), "FUR-01",
                "Furadeira", null, categoria, new BigDecimal("25.50"), 2,
                SituacaoFerramenta.DISPONIVEL, true, OffsetDateTime.now());
        given(ferramentaService.cadastrar(UUID.fromString(SUB), "FUR-01",
                "Furadeira", null, CATEGORIA_ID, new BigDecimal("25.50"), 2))
                .willReturn(ferramenta);

        mockMvc.perform(post("/api/ferramentas")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + TOKEN)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"codigo":"FUR-01","nome":"Furadeira",
                                 "categoriaId":"33333333-3333-3333-3333-333333333333",
                                 "tarifaDiaria":"25.50","quantidade":2}"""))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.tarifaDiaria").value(25.50))
                .andExpect(jsonPath("$.categoria.nome").value("Elétricas"))
                .andExpect(jsonPath("$.situacao").value("DISPONIVEL"));
    }

    @Test
    @DisplayName("código duplicado responde 409 com mensagem")
    void codigoDuplicadoRecebe409() throws Exception {
        autenticar();
        given(ferramentaService.cadastrar(UUID.fromString(SUB), "FUR-01",
                "Furadeira", null, CATEGORIA_ID, new BigDecimal("25.50"), 2))
                .willThrow(new CatalogoConflitoException(
                        "O código da ferramenta já está em uso: FUR-01"));

        mockMvc.perform(post("/api/ferramentas")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + TOKEN)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"codigo":"FUR-01","nome":"Furadeira",
                                 "categoriaId":"33333333-3333-3333-3333-333333333333",
                                 "tarifaDiaria":"25.50","quantidade":2}"""))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.mensagem").isString());
    }
}
