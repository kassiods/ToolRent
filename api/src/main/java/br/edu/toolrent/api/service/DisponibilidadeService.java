package br.edu.toolrent.api.service;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

import org.springframework.stereotype.Service;

import br.edu.toolrent.api.domain.EstadoLocacao;
import br.edu.toolrent.api.domain.EstadoManutencao;
import br.edu.toolrent.api.domain.EstadoReserva;
import br.edu.toolrent.api.domain.Ferramenta;
import br.edu.toolrent.api.domain.PerfilUsuario;
import br.edu.toolrent.api.domain.SituacaoFerramenta;
import br.edu.toolrent.api.repository.DisponibilidadeRepository;
import br.edu.toolrent.api.repository.DisponibilidadeRepository.OcupacaoDeLocacao;
import br.edu.toolrent.api.repository.DisponibilidadeRepository.OcupacaoDeManutencao;
import br.edu.toolrent.api.repository.DisponibilidadeRepository.OcupacaoDeReserva;
import br.edu.toolrent.api.repository.FerramentaRepository;

/**
 * Disponibilidade por periodo — US05, UC05, RN01, RN02 e RN03.
 *
 * <p>Especificado por {@code docs/diagramas/sprint-4/sequencia-uc05.md}: o
 * servico valida o periodo antes de tocar no banco, carrega as janelas da
 * ferramenta e decide o que bloqueia. O app nao calcula nada (ADR 0004).
 *
 * <p>A consulta e somente-leitura: nenhum metodo daqui grava.
 */
@Service
public class DisponibilidadeService {

    private final UsuarioService usuarioService;
    private final FerramentaRepository ferramentaRepository;
    private final DisponibilidadeRepository disponibilidadeRepository;

    public DisponibilidadeService(UsuarioService usuarioService,
                                  FerramentaRepository ferramentaRepository,
                                  DisponibilidadeRepository disponibilidadeRepository) {
        this.usuarioService = usuarioService;
        this.ferramentaRepository = ferramentaRepository;
        this.disponibilidadeRepository = disponibilidadeRepository;
    }

    /**
     * Responde quantas unidades da ferramenta estao livres no periodo.
     *
     * @throws ConsultaDisponibilidadeNaoPermitidaException se o perfil e
     *         CLIENTE (RN09)
     * @throws PeriodoInvalidoException se inicio ou fim faltam, ou se
     *         {@code inicio >= fim} (RN01)
     * @throws CatalogoNaoEncontradoException se a ferramenta nao existe
     */
    public DisponibilidadeResultado consultar(UUID authUserId, UUID ferramentaId,
                                              OffsetDateTime inicio, OffsetDateTime fim) {
        // RN09 — decidida no servico; esconder a tela no app nao e controle
        var solicitante = usuarioService.carregarSessao(authUserId);
        if (solicitante.getPerfil() == PerfilUsuario.CLIENTE) {
            throw new ConsultaDisponibilidadeNaoPermitidaException();
        }

        // RN01 — antes de qualquer consulta as tabelas de locacao/reserva
        validarPeriodo(inicio, fim);

        Ferramenta ferramenta = ferramentaRepository.buscarPorId(ferramentaId)
                .orElseThrow(() -> new CatalogoNaoEncontradoException(
                        "Ferramenta", ferramentaId));

        String motivoFixo = motivoDaFerramenta(ferramenta);
        if (motivoFixo != null) {
            return new DisponibilidadeResultado(
                    ferramenta.getId(), ferramenta.getQuantidade(), 0, motivoFixo);
        }

        // RN03 — manutencao aberta no periodo torna a ferramenta indisponivel
        if (temManutencaoAbertaNoPeriodo(ferramentaId, inicio, fim)) {
            return new DisponibilidadeResultado(ferramenta.getId(),
                    ferramenta.getQuantidade(), 0,
                    "Há manutenção aberta para esta ferramenta no período.");
        }

        int emLocacao = unidadesEmLocacao(ferramentaId, inicio, fim);
        int emReserva = unidadesEmReserva(ferramentaId, inicio, fim);
        int total = ferramenta.getQuantidade();
        int disponivel = Math.max(0, total - emLocacao - emReserva);

        String motivo = disponivel > 0 ? null
                : "Nenhuma unidade disponível no período: "
                        + emLocacao + " em locação e " + emReserva
                        + " em reserva aprovada, de " + total + " no total.";

        return new DisponibilidadeResultado(
                ferramenta.getId(), total, disponivel, motivo);
    }

    /**
     * RN03 — ferramenta fora do catalogo nao tem unidade alguma a oferecer,
     * independentemente do periodo.
     */
    private static String motivoDaFerramenta(Ferramenta ferramenta) {
        if (!ferramenta.isAtivo() || ferramenta.getSituacao() == SituacaoFerramenta.INATIVA) {
            return "Ferramenta inativa — não está disponível para locação.";
        }
        if (ferramenta.getSituacao() == SituacaoFerramenta.EM_MANUTENCAO) {
            return "Ferramenta em manutenção.";
        }
        return null;
    }

    private static void validarPeriodo(OffsetDateTime inicio, OffsetDateTime fim) {
        if (inicio == null || fim == null) {
            throw new PeriodoInvalidoException(
                    "Informe a data inicial e a data final da consulta");
        }
        if (!inicio.isBefore(fim)) {
            throw new PeriodoInvalidoException(
                    "A data inicial deve ser anterior à final");
        }
    }

    /**
     * RN02 — locacao bloqueia em {@code APROVADA} e {@code EM_ANDAMENTO};
     * devolvida e cancelada nao ocupam mais a ferramenta.
     */
    private int unidadesEmLocacao(UUID ferramentaId, OffsetDateTime inicio,
                                  OffsetDateTime fim) {
        List<OcupacaoDeLocacao> locacoes =
                disponibilidadeRepository.ocupacoesDeLocacao(
                        ferramentaId, inicio, fim, EstadoLocacao.APROVADA,
                        EstadoLocacao.EM_ANDAMENTO);
        return locacoes.stream()
                .filter(ocupacao -> ocupacao.estado() == EstadoLocacao.APROVADA
                        || ocupacao.estado() == EstadoLocacao.EM_ANDAMENTO)
                .filter(ocupacao -> sobrepoe(ocupacao.inicio(), ocupacao.fim(),
                        inicio, fim))
                .mapToInt(OcupacaoDeLocacao::quantidade)
                .sum();
    }

    /**
     * RN02 — so reserva {@code APROVADA} bloqueia. {@code SOLICITADA} e
     * pedido, nao compromisso (ADR 0006).
     */
    private int unidadesEmReserva(UUID ferramentaId, OffsetDateTime inicio,
                                  OffsetDateTime fim) {
        List<OcupacaoDeReserva> reservas =
                disponibilidadeRepository.ocupacoesDeReserva(
                        ferramentaId, inicio, fim, EstadoReserva.APROVADA);
        return reservas.stream()
                .filter(ocupacao -> ocupacao.estado() == EstadoReserva.APROVADA)
                .filter(ocupacao -> sobrepoe(ocupacao.inicio(), ocupacao.fim(),
                        inicio, fim))
                .mapToInt(OcupacaoDeReserva::quantidade)
                .sum();
    }

    private boolean temManutencaoAbertaNoPeriodo(UUID ferramentaId,
                                                 OffsetDateTime inicio,
                                                 OffsetDateTime fim) {
        List<OcupacaoDeManutencao> manutencoes =
                disponibilidadeRepository.ocupacoesDeManutencao(
                        ferramentaId, inicio, fim, EstadoManutencao.ABERTA);
        return manutencoes.stream()
                .filter(ocupacao -> ocupacao.estado() == EstadoManutencao.ABERTA)
                .anyMatch(ocupacao -> sobrepoe(ocupacao.inicio(), ocupacao.fim(),
                        inicio, fim));
    }

    /**
     * RN02 — dois periodos se sobrepoem quando {@code inicio_A < fim_B} e
     * {@code inicio_B < fim_A}. Períodos que apenas se tocam nao conflitam.
     *
     * @param fimExistente nulo quando a janela nao tem fim (manutencao aberta)
     */
    private static boolean sobrepoe(OffsetDateTime inicioExistente,
                                    OffsetDateTime fimExistente,
                                    OffsetDateTime inicioConsulta,
                                    OffsetDateTime fimConsulta) {
        return (fimExistente == null || inicioConsulta.isBefore(fimExistente))
                && inicioExistente.isBefore(fimConsulta);
    }
}
