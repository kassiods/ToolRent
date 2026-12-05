package br.edu.toolrent.api.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.BDDMockito.given;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.Optional;
import java.util.UUID;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import br.edu.toolrent.api.domain.Categoria;
import br.edu.toolrent.api.domain.Ferramenta;
import br.edu.toolrent.api.domain.PerfilUsuario;
import br.edu.toolrent.api.domain.SituacaoFerramenta;
import br.edu.toolrent.api.domain.Usuario;
import br.edu.toolrent.api.repository.CategoriaRepository;
import br.edu.toolrent.api.repository.FerramentaRepository;

@ExtendWith(MockitoExtension.class)
class FerramentaServiceTest {

    private static final UUID AUTH_USER_ID =
            UUID.fromString("11111111-1111-1111-1111-111111111111");
    private static final UUID CATEGORIA_ID =
            UUID.fromString("22222222-2222-2222-2222-222222222222");

    @Mock
    private UsuarioService usuarioService;

    @Mock
    private CategoriaRepository categoriaRepository;

    @Mock
    private FerramentaRepository ferramentaRepository;

    @InjectMocks
    private FerramentaService ferramentaService;

    private Categoria categoria() {
        return new Categoria(CATEGORIA_ID, "Elétricas", null, OffsetDateTime.now());
    }

    private Ferramenta ferramenta() {
        return new Ferramenta(UUID.randomUUID(), "FUR-01", "Furadeira", null,
                categoria(), new BigDecimal("25.50"), 2,
                SituacaoFerramenta.DISPONIVEL, true, OffsetDateTime.now());
    }

    private void atendenteAutenticado() {
        given(usuarioService.carregarSessao(AUTH_USER_ID))
                .willReturn(new Usuario(UUID.randomUUID(), AUTH_USER_ID,
                        "Nailan", "atendente@toolrent.dev",
                        PerfilUsuario.ATENDENTE, true, OffsetDateTime.now()));
    }

    @Test
    void clienteConsultaSomenteFerramentasAtivas() {
        given(usuarioService.carregarSessao(AUTH_USER_ID))
                .willReturn(new Usuario(UUID.randomUUID(), AUTH_USER_ID,
                        "Cliente", "cliente@example.org", PerfilUsuario.CLIENTE,
                        true, OffsetDateTime.now()));
        ferramentaService.listar(AUTH_USER_ID);
        verify(ferramentaRepository).listarAtivas();
        verify(ferramentaRepository, never()).listar();
    }

    @Test
    @DisplayName("cadastra tarifa BigDecimal e preserva a categoria")
    void cadastraFerramenta() {
        atendenteAutenticado();
        given(ferramentaRepository.existeCodigo("FUR-01", null)).willReturn(false);
        given(categoriaRepository.buscarPorId(CATEGORIA_ID))
                .willReturn(Optional.of(categoria()));
        given(ferramentaRepository.inserir(any(Ferramenta.class)))
                .willAnswer(invocacao -> invocacao.getArgument(0));

        Ferramenta criada = ferramentaService.cadastrar(AUTH_USER_ID,
                "FUR-01", "Furadeira", null, CATEGORIA_ID,
                new BigDecimal("25.50"), 2);

        assertThat(criada.getTarifaDiaria()).isEqualByComparingTo("25.50");
        assertThat(criada.getCategoria().getId()).isEqualTo(CATEGORIA_ID);
        assertThat(criada.isAtivo()).isTrue();
    }

    @Test
    @DisplayName("rejeita tarifa zero ou negativa sem persistir")
    void rejeitaTarifaNaoPositiva() {
        atendenteAutenticado();

        assertThatThrownBy(() -> ferramentaService.cadastrar(AUTH_USER_ID,
                "FUR-01", "Furadeira", null, CATEGORIA_ID,
                BigDecimal.ZERO, 1))
                .isInstanceOf(CatalogoDadosInvalidosException.class)
                .hasMessage("A tarifa diária deve ser maior que zero");

        assertThatThrownBy(() -> ferramentaService.cadastrar(AUTH_USER_ID,
                "FUR-01", "Furadeira", null, CATEGORIA_ID,
                new BigDecimal("-0.01"), 1))
                .isInstanceOf(CatalogoDadosInvalidosException.class)
                .hasMessage("A tarifa diária deve ser maior que zero");

        verify(ferramentaRepository, never()).inserir(any());
    }

    @Test
    @DisplayName("código duplicado é rejeitado")
    void rejeitaCodigoDuplicado() {
        atendenteAutenticado();
        given(ferramentaRepository.existeCodigo("FUR-01", null)).willReturn(true);

        assertThatThrownBy(() -> ferramentaService.cadastrar(AUTH_USER_ID,
                "FUR-01", "Furadeira", null, CATEGORIA_ID,
                new BigDecimal("25.50"), 1))
                .isInstanceOf(CatalogoConflitoException.class)
                .hasMessageContaining("código");

        verify(ferramentaRepository, never()).inserir(any());
    }

    @Test
    @DisplayName("edita os dados sem reativar ferramenta inativa")
    void editaFerramentaInativa() {
        atendenteAutenticado();
        Ferramenta existente = ferramenta();
        Ferramenta atualizada = new Ferramenta(existente.getId(), "FUR-02",
                "Furadeira nova", "Com impacto", categoria(),
                new BigDecimal("30.00"), 3, SituacaoFerramenta.INATIVA,
                false, existente.getCriadoEm());
        given(ferramentaRepository.buscarPorId(existente.getId()))
                .willReturn(Optional.of(existente), Optional.of(atualizada));
        given(ferramentaRepository.existeCodigo("FUR-02", existente.getId()))
                .willReturn(false);
        given(categoriaRepository.buscarPorId(CATEGORIA_ID))
                .willReturn(Optional.of(categoria()));

        Ferramenta resultado = ferramentaService.editar(AUTH_USER_ID,
                existente.getId(), "FUR-02", "Furadeira nova", "Com impacto",
                CATEGORIA_ID, new BigDecimal("30.00"), 3);

        assertThat(resultado.getCodigo()).isEqualTo("FUR-02");
        assertThat(resultado.isAtivo()).isFalse();
        assertThat(resultado.getSituacao()).isEqualTo(SituacaoFerramenta.INATIVA);
        verify(ferramentaRepository).editar(
                eq(existente.getId()), any(Ferramenta.class));
    }

    @Test
    @DisplayName("perfil diferente de atendente não cadastra ferramentas")
    void bloqueiaPerfilNaoAtendente() {
        given(usuarioService.carregarSessao(AUTH_USER_ID))
                .willReturn(new Usuario(UUID.randomUUID(), AUTH_USER_ID,
                        "Admin", "admin@toolrent.dev",
                        PerfilUsuario.ADMINISTRADOR, true, OffsetDateTime.now()));

        assertThatThrownBy(() -> ferramentaService.cadastrar(AUTH_USER_ID,
                "FUR-01", "Furadeira", null, CATEGORIA_ID,
                new BigDecimal("25.50"), 1))
                .isInstanceOf(NaoAtendenteException.class);

        verify(ferramentaRepository, never()).inserir(any());
    }

    @Test
    @DisplayName("inativação preserva o registro e a situação")
    void inativaFerramenta() {
        atendenteAutenticado();
        Ferramenta ativa = ferramenta();
        Ferramenta inativa = new Ferramenta(ativa.getId(), ativa.getCodigo(),
                ativa.getNome(), ativa.getDescricao(), ativa.getCategoria(),
                ativa.getTarifaDiaria(), ativa.getQuantidade(),
                SituacaoFerramenta.INATIVA, false, ativa.getCriadoEm());
        given(ferramentaRepository.buscarPorId(ativa.getId()))
                .willReturn(Optional.of(ativa), Optional.of(inativa));

        Ferramenta resultado = ferramentaService.inativar(
                AUTH_USER_ID, ativa.getId());

        assertThat(resultado.isAtivo()).isFalse();
        assertThat(resultado.getSituacao()).isEqualTo(SituacaoFerramenta.INATIVA);
        verify(ferramentaRepository).inativar(ativa.getId());
    }
}
