package br.edu.toolrent.api.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.BDDMockito.given;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;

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
import br.edu.toolrent.api.domain.PerfilUsuario;
import br.edu.toolrent.api.domain.Usuario;
import br.edu.toolrent.api.repository.CategoriaRepository;

@ExtendWith(MockitoExtension.class)
class CategoriaServiceTest {

    private static final UUID AUTH_USER_ID =
            UUID.fromString("11111111-1111-1111-1111-111111111111");
    private static final UUID CATEGORIA_ID =
            UUID.fromString("22222222-2222-2222-2222-222222222222");

    @Mock
    private UsuarioService usuarioService;

    @Mock
    private CategoriaRepository categoriaRepository;

    @InjectMocks
    private CategoriaService categoriaService;

    private void atendenteAutenticado() {
        given(usuarioService.carregarSessao(AUTH_USER_ID))
                .willReturn(new Usuario(UUID.randomUUID(), AUTH_USER_ID,
                        "Nailan", "atendente@toolrent.dev",
                        PerfilUsuario.ATENDENTE, true, OffsetDateTime.now()));
    }

    @Test
    @DisplayName("cadastra categoria com descrição opcional")
    void cadastraCategoria() {
        atendenteAutenticado();
        given(categoriaRepository.existeNome("Elétricas", null)).willReturn(false);
        given(categoriaRepository.inserir(any(Categoria.class)))
                .willAnswer(invocacao -> {
                    Categoria categoria = invocacao.getArgument(0);
                    return new Categoria(CATEGORIA_ID, categoria.getNome(),
                            categoria.getDescricao(), OffsetDateTime.now());
                });

        Categoria criada = categoriaService.cadastrar(
                AUTH_USER_ID, "Elétricas", null);

        assertThat(criada.getId()).isEqualTo(CATEGORIA_ID);
        assertThat(criada.getNome()).isEqualTo("Elétricas");
        assertThat(criada.getDescricao()).isNull();
    }

    @Test
    @DisplayName("edita categoria sem tratar o próprio nome como duplicado")
    void editaCategoria() {
        atendenteAutenticado();
        Categoria existente = new Categoria(
                CATEGORIA_ID, "Elétricas", null, OffsetDateTime.now());
        Categoria atualizada = new Categoria(
                CATEGORIA_ID, "Elétricas profissionais", "Uso intenso",
                existente.getCriadoEm());
        given(categoriaRepository.buscarPorId(CATEGORIA_ID))
                .willReturn(Optional.of(existente), Optional.of(atualizada));
        given(categoriaRepository.existeNome(
                "Elétricas profissionais", CATEGORIA_ID)).willReturn(false);

        Categoria resultado = categoriaService.editar(AUTH_USER_ID,
                CATEGORIA_ID, "Elétricas profissionais", "Uso intenso");

        assertThat(resultado.getNome()).isEqualTo("Elétricas profissionais");
        assertThat(resultado.getDescricao()).isEqualTo("Uso intenso");
        verify(categoriaRepository).editar(
                CATEGORIA_ID, "Elétricas profissionais", "Uso intenso");
    }

    @Test
    @DisplayName("impede excluir categoria que possui ferramentas")
    void impedeExcluirCategoriaEmUso() {
        atendenteAutenticado();
        given(categoriaRepository.buscarPorId(CATEGORIA_ID))
                .willReturn(Optional.of(new Categoria(
                        CATEGORIA_ID, "Elétricas", null, OffsetDateTime.now())));
        given(categoriaRepository.temFerramentas(CATEGORIA_ID)).willReturn(true);

        assertThatThrownBy(() -> categoriaService.excluir(AUTH_USER_ID, CATEGORIA_ID))
                .isInstanceOf(CatalogoConflitoException.class)
                .hasMessageContaining("ferramentas associadas");

        verify(categoriaRepository, never()).excluir(CATEGORIA_ID);
    }

    @Test
    @DisplayName("atendente pode excluir categoria vazia")
    void excluiCategoriaSemFerramentas() {
        atendenteAutenticado();
        given(categoriaRepository.buscarPorId(CATEGORIA_ID))
                .willReturn(Optional.of(new Categoria(
                        CATEGORIA_ID, "Elétricas", null, OffsetDateTime.now())));
        given(categoriaRepository.temFerramentas(CATEGORIA_ID)).willReturn(false);

        categoriaService.excluir(AUTH_USER_ID, CATEGORIA_ID);

        verify(categoriaRepository).excluir(CATEGORIA_ID);
    }
}
