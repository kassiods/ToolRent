package br.edu.toolrent.api.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.BDDMockito.given;
import static org.mockito.Mockito.verifyNoInteractions;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import br.edu.toolrent.api.domain.Categoria;
import br.edu.toolrent.api.domain.EstadoLocacao;
import br.edu.toolrent.api.domain.EstadoManutencao;
import br.edu.toolrent.api.domain.EstadoReserva;
import br.edu.toolrent.api.domain.Ferramenta;
import br.edu.toolrent.api.domain.PerfilUsuario;
import br.edu.toolrent.api.domain.SituacaoFerramenta;
import br.edu.toolrent.api.domain.Usuario;
import br.edu.toolrent.api.repository.DisponibilidadeRepository;
import br.edu.toolrent.api.repository.DisponibilidadeRepository.OcupacaoDeLocacao;
import br.edu.toolrent.api.repository.DisponibilidadeRepository.OcupacaoDeManutencao;
import br.edu.toolrent.api.repository.DisponibilidadeRepository.OcupacaoDeReserva;
import br.edu.toolrent.api.repository.FerramentaRepository;

/**
 * US05 — UC05, RN01, RN02 e RN03. Os quatro casos de sobreposicao exigidos
 * pela historia estao aqui: inicio, fim, total e sem sobreposicao.
 */
@ExtendWith(MockitoExtension.class)
class DisponibilidadeServiceTest {

    private static final UUID AUTH_USER_ID =
            UUID.fromString("11111111-1111-1111-1111-111111111111");
    private static final UUID FERRAMENTA_ID =
            UUID.fromString("22222222-2222-2222-2222-222222222222");

    /** Periodo consultado em todos os testes: 10/12 a 20/12. */
    private static final OffsetDateTime INICIO = OffsetDateTime.parse("2026-12-10T00:00:00Z");
    private static final OffsetDateTime FIM = OffsetDateTime.parse("2026-12-20T00:00:00Z");

    @Mock
    private UsuarioService usuarioService;

    @Mock
    private FerramentaRepository ferramentaRepository;

    @Mock
    private DisponibilidadeRepository disponibilidadeRepository;

    @InjectMocks
    private DisponibilidadeService disponibilidadeService;

    private static Ferramenta ferramenta(int quantidade) {
        return ferramenta(quantidade, SituacaoFerramenta.DISPONIVEL, true);
    }

    private static Ferramenta ferramenta(int quantidade, SituacaoFerramenta situacao,
                                         boolean ativo) {
        return new Ferramenta(FERRAMENTA_ID, "FUR-01", "Furadeira", null,
                new Categoria(UUID.randomUUID(), "Elétricas", null, OffsetDateTime.now()),
                new BigDecimal("25.50"), quantidade, situacao, ativo,
                OffsetDateTime.now());
    }

    private void sessao(PerfilUsuario perfil) {
        given(usuarioService.carregarSessao(AUTH_USER_ID))
                .willReturn(new Usuario(UUID.randomUUID(), AUTH_USER_ID,
                        "Victor", "victor@toolrent.dev", perfil, true,
                        OffsetDateTime.now()));
    }

    private void ferramentaDisponivel(int quantidade) {
        sessao(PerfilUsuario.ATENDENTE);
        given(ferramentaRepository.buscarPorId(FERRAMENTA_ID))
                .willReturn(Optional.of(ferramenta(quantidade)));
    }

    private void locacao(EstadoLocacao estado, String inicio, String fim, int quantidade) {
        given(disponibilidadeRepository.ocupacoesDeLocacao(FERRAMENTA_ID, INICIO, FIM,
                EstadoLocacao.APROVADA, EstadoLocacao.EM_ANDAMENTO))
                .willReturn(List.of(new OcupacaoDeLocacao(estado,
                        OffsetDateTime.parse(inicio), OffsetDateTime.parse(fim),
                        quantidade)));
    }

    private void reserva(EstadoReserva estado, String inicio, String fim, int quantidade) {
        given(disponibilidadeRepository.ocupacoesDeReserva(FERRAMENTA_ID, INICIO, FIM, EstadoReserva.APROVADA))
                .willReturn(List.of(new OcupacaoDeReserva(estado,
                        OffsetDateTime.parse(inicio), OffsetDateTime.parse(fim),
                        quantidade)));
    }

    private DisponibilidadeResultado consultar() {
        return disponibilidadeService.consultar(
                AUTH_USER_ID, FERRAMENTA_ID, INICIO, FIM);
    }

    @Test
    @DisplayName("sem sobreposição devolve todas as unidades e nenhum motivo")
    void semSobreposicao() {
        ferramentaDisponivel(2);
        locacao(EstadoLocacao.APROVADA, "2026-12-01T00:00:00Z",
                "2026-12-05T00:00:00Z", 1);

        DisponibilidadeResultado resultado = consultar();

        assertThat(resultado.quantidadeTotal()).isEqualTo(2);
        assertThat(resultado.quantidadeDisponivel()).isEqualTo(2);
        assertThat(resultado.motivo()).isNull();
    }

    @Test
    @DisplayName("sobreposição no início do período reduz a disponibilidade")
    void sobreposicaoNoInicio() {
        ferramentaDisponivel(2);
        locacao(EstadoLocacao.APROVADA, "2026-12-05T00:00:00Z",
                "2026-12-12T00:00:00Z", 1);

        assertThat(consultar().quantidadeDisponivel()).isEqualTo(1);
    }

    @Test
    @DisplayName("sobreposição no fim do período reduz a disponibilidade")
    void sobreposicaoNoFim() {
        ferramentaDisponivel(2);
        locacao(EstadoLocacao.EM_ANDAMENTO, "2026-12-18T00:00:00Z",
                "2026-12-25T00:00:00Z", 1);

        assertThat(consultar().quantidadeDisponivel()).isEqualTo(1);
    }

    @Test
    @DisplayName("sobreposição total consome a unidade inteira")
    void sobreposicaoTotal() {
        ferramentaDisponivel(1);
        locacao(EstadoLocacao.APROVADA, "2026-12-08T00:00:00Z",
                "2026-12-22T00:00:00Z", 1);

        DisponibilidadeResultado resultado = consultar();

        assertThat(resultado.quantidadeDisponivel()).isZero();
        assertThat(resultado.motivo()).contains("1 em locação");
    }

    @Test
    @DisplayName("períodos que apenas se tocam nas extremidades não conflitam")
    void periodosQueSeTocamNaoConflitam() {
        ferramentaDisponivel(1);
        locacao(EstadoLocacao.APROVADA, "2026-12-01T00:00:00Z",
                "2026-12-10T00:00:00Z", 1);

        assertThat(consultar().quantidadeDisponivel()).isEqualTo(1);
    }

    @Test
    @DisplayName("reserva SOLICITADA não reduz a disponibilidade")
    void reservaSolicitadaNaoBloqueia() {
        ferramentaDisponivel(2);
        reserva(EstadoReserva.SOLICITADA, "2026-12-10T00:00:00Z",
                "2026-12-20T00:00:00Z", 2);

        assertThat(consultar().quantidadeDisponivel()).isEqualTo(2);
    }

    @Test
    @DisplayName("reserva APROVADA reduz a disponibilidade")
    void reservaAprovadaBloqueia() {
        ferramentaDisponivel(2);
        reserva(EstadoReserva.APROVADA, "2026-12-10T00:00:00Z",
                "2026-12-20T00:00:00Z", 1);

        assertThat(consultar().quantidadeDisponivel()).isEqualTo(1);
    }

    @Test
    @DisplayName("reserva RECUSADA ou CANCELADA não reduz a disponibilidade")
    void reservaRecusadaOuCanceladaNaoBloqueia() {
        ferramentaDisponivel(2);
        given(disponibilidadeRepository.ocupacoesDeReserva(FERRAMENTA_ID, INICIO, FIM, EstadoReserva.APROVADA))
                .willReturn(List.of(
                        new OcupacaoDeReserva(EstadoReserva.RECUSADA,
                                INICIO, FIM, 1),
                        new OcupacaoDeReserva(EstadoReserva.CANCELADA,
                                INICIO, FIM, 1)));

        assertThat(consultar().quantidadeDisponivel()).isEqualTo(2);
    }

    @Test
    @DisplayName("locação DEVOLVIDA ou CANCELADA não reduz a disponibilidade")
    void locacaoEncerradaNaoBloqueia() {
        ferramentaDisponivel(2);
        given(disponibilidadeRepository.ocupacoesDeLocacao(FERRAMENTA_ID, INICIO, FIM,
                EstadoLocacao.APROVADA, EstadoLocacao.EM_ANDAMENTO))
                .willReturn(List.of(
                        new OcupacaoDeLocacao(EstadoLocacao.DEVOLVIDA,
                                INICIO, FIM, 1),
                        new OcupacaoDeLocacao(EstadoLocacao.CANCELADA,
                                INICIO, FIM, 1)));

        assertThat(consultar().quantidadeDisponivel()).isEqualTo(2);
    }

    @Test
    @DisplayName("o resultado informa o motivo quando não há unidade livre")
    void informaMotivoQuandoZerado() {
        ferramentaDisponivel(1);
        locacao(EstadoLocacao.APROVADA, INICIO.toString(), FIM.toString(), 1);

        DisponibilidadeResultado resultado = consultar();

        assertThat(resultado.quantidadeDisponivel()).isZero();
        assertThat(resultado.motivo())
                .isEqualTo("Nenhuma unidade disponível no período: "
                        + "1 em locação e 0 em reserva aprovada, de 1 no total.");
    }

    @Test
    @DisplayName("manutenção aberta no período torna a ferramenta indisponível")
    void manutencaoAbertaBloqueia() {
        ferramentaDisponivel(2);
        given(disponibilidadeRepository.ocupacoesDeManutencao(FERRAMENTA_ID, INICIO, FIM, EstadoManutencao.ABERTA))
                .willReturn(List.of(new OcupacaoDeManutencao(
                        EstadoManutencao.ABERTA,
                        OffsetDateTime.parse("2026-12-01T00:00:00Z"), null)));

        DisponibilidadeResultado resultado = consultar();

        assertThat(resultado.quantidadeDisponivel()).isZero();
        assertThat(resultado.motivo()).contains("manutenção aberta");
    }

    @Test
    @DisplayName("manutenção concluída antes do período não bloqueia")
    void manutencaoConcluidaNaoBloqueia() {
        ferramentaDisponivel(2);
        given(disponibilidadeRepository.ocupacoesDeManutencao(FERRAMENTA_ID, INICIO, FIM, EstadoManutencao.ABERTA))
                .willReturn(List.of(new OcupacaoDeManutencao(
                        EstadoManutencao.CONCLUIDA,
                        OffsetDateTime.parse("2026-11-01T00:00:00Z"),
                        OffsetDateTime.parse("2026-11-10T00:00:00Z"))));

        assertThat(consultar().quantidadeDisponivel()).isEqualTo(2);
    }

    @Test
    @DisplayName("ferramenta inativa ou em manutenção aparece indisponível")
    void ferramentaForaDoCatalogo() {
        sessao(PerfilUsuario.ATENDENTE);
        given(ferramentaRepository.buscarPorId(FERRAMENTA_ID))
                .willReturn(Optional.of(ferramenta(2, SituacaoFerramenta.INATIVA, true)))
                .willReturn(Optional.of(ferramenta(2, SituacaoFerramenta.DISPONIVEL, false)))
                .willReturn(Optional.of(ferramenta(2, SituacaoFerramenta.EM_MANUTENCAO, true)));

        assertThat(consultar().motivo()).contains("inativa");
        assertThat(consultar().motivo()).contains("inativa");
        assertThat(consultar().quantidadeDisponivel()).isZero();
        assertThat(consultar().motivo()).isEqualTo("Ferramenta em manutenção.");
    }

    @Test
    @DisplayName("RN01: início igual ou posterior ao fim é rejeitado antes do banco")
    void periodoInvalido() {
        sessao(PerfilUsuario.ATENDENTE);

        assertThatThrownBy(() -> disponibilidadeService.consultar(
                AUTH_USER_ID, FERRAMENTA_ID, FIM, FIM))
                .isInstanceOf(PeriodoInvalidoException.class)
                .hasMessage("A data inicial deve ser anterior à final");

        assertThatThrownBy(() -> disponibilidadeService.consultar(
                AUTH_USER_ID, FERRAMENTA_ID, FIM, INICIO))
                .isInstanceOf(PeriodoInvalidoException.class);

        verifyNoInteractions(ferramentaRepository, disponibilidadeRepository);
    }

    @Test
    @DisplayName("RN09: perfil CLIENTE não consulta disponibilidade")
    void clienteNaoConsulta() {
        sessao(PerfilUsuario.CLIENTE);

        assertThatThrownBy(this::consultar)
                .isInstanceOf(ConsultaDisponibilidadeNaoPermitidaException.class);

        verifyNoInteractions(ferramentaRepository, disponibilidadeRepository);
    }

    @Test
    @DisplayName("RN09: administrador também consulta")
    void administradorConsulta() {
        sessao(PerfilUsuario.ADMINISTRADOR);
        given(ferramentaRepository.buscarPorId(FERRAMENTA_ID))
                .willReturn(Optional.of(ferramenta(3)));

        assertThat(consultar().quantidadeDisponivel()).isEqualTo(3);
    }

    @Test
    @DisplayName("ferramenta inexistente responde 404")
    void ferramentaInexistente() {
        sessao(PerfilUsuario.ATENDENTE);
        given(ferramentaRepository.buscarPorId(FERRAMENTA_ID))
                .willReturn(Optional.empty());

        assertThatThrownBy(this::consultar)
                .isInstanceOf(CatalogoNaoEncontradoException.class)
                .hasMessageContaining("Ferramenta não encontrado");
    }
}
