package br.edu.toolrent.api.web;

import static org.mockito.BDDMockito.given;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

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
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.web.servlet.MockMvc;

import br.edu.toolrent.api.config.SecurityConfig;
import br.edu.toolrent.api.service.ConsultaDisponibilidadeNaoPermitidaException;
import br.edu.toolrent.api.service.DisponibilidadeResultado;
import br.edu.toolrent.api.service.DisponibilidadeService;
import br.edu.toolrent.api.service.PeriodoInvalidoException;

@WebMvcTest(DisponibilidadeController.class)
@Import(SecurityConfig.class)
@TestPropertySource(properties = "toolrent.supabase.url=http://localhost")
class DisponibilidadeControllerSegurancaTest {

    private static final String SUB = "22222222-2222-2222-2222-222222222222";
    private static final String TOKEN = "token-valido";
    private static final UUID FERRAMENTA_ID = UUID.fromString(
            "33333333-3333-3333-3333-333333333333");
    private static final String INICIO = "2026-12-10T00:00:00Z";
    private static final String FIM = "2026-12-20T00:00:00Z";

    @Autowired
    private MockMvc mockMvc;

    @MockBean
    private DisponibilidadeService disponibilidadeService;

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

    private org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder
            consulta() {
        return get("/api/disponibilidade")
                .param("ferramentaId", FERRAMENTA_ID.toString())
                .param("inicio", INICIO)
                .param("fim", FIM)
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + TOKEN);
    }

    @Test
    @DisplayName("consulta sem token recebe 401")
    void semTokenRecebe401() throws Exception {
        mockMvc.perform(get("/api/disponibilidade")
                        .param("ferramentaId", FERRAMENTA_ID.toString())
                        .param("inicio", INICIO)
                        .param("fim", FIM))
                .andExpect(status().isUnauthorized());
    }

    @Test
    @DisplayName("perfil CLIENTE recebe 403")
    void perfilSemPermissaoRecebe403() throws Exception {
        autenticar();
        given(disponibilidadeService.consultar(UUID.fromString(SUB),
                FERRAMENTA_ID, OffsetDateTime.parse(INICIO),
                OffsetDateTime.parse(FIM)))
                .willThrow(new ConsultaDisponibilidadeNaoPermitidaException());

        mockMvc.perform(consulta())
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.mensagem").value(
                        "Apenas atendentes e administradores podem consultar a disponibilidade"));
    }

    @Test
    @DisplayName("período inválido recebe 400 com a mensagem da RN01")
    void periodoInvalidoRecebe400() throws Exception {
        autenticar();
        given(disponibilidadeService.consultar(UUID.fromString(SUB),
                FERRAMENTA_ID, OffsetDateTime.parse(INICIO),
                OffsetDateTime.parse(FIM)))
                .willThrow(new PeriodoInvalidoException(
                        "A data inicial deve ser anterior à final"));

        mockMvc.perform(consulta())
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.mensagem")
                        .value("A data inicial deve ser anterior à final"));
    }

    @Test
    @DisplayName("consulta devolve quantidade e motivo")
    void consultaDevolveContrato() throws Exception {
        autenticar();
        given(disponibilidadeService.consultar(UUID.fromString(SUB),
                FERRAMENTA_ID, OffsetDateTime.parse(INICIO),
                OffsetDateTime.parse(FIM)))
                .willReturn(new DisponibilidadeResultado(FERRAMENTA_ID, 2, 0,
                        "Nenhuma unidade disponível no período: 2 em locação e 0 "
                                + "em reserva aprovada, de 2 no total."));

        mockMvc.perform(consulta())
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.ferramentaId").value(FERRAMENTA_ID.toString()))
                .andExpect(jsonPath("$.quantidadeTotal").value(2))
                .andExpect(jsonPath("$.quantidadeDisponivel").value(0))
                .andExpect(jsonPath("$.motivo").isString());
    }
}
