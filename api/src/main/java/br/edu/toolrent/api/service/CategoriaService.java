package br.edu.toolrent.api.service;

import java.util.List;
import java.util.UUID;

import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Service;

import br.edu.toolrent.api.domain.Categoria;
import br.edu.toolrent.api.domain.PerfilUsuario;
import br.edu.toolrent.api.domain.Usuario;
import br.edu.toolrent.api.repository.CategoriaRepository;

@Service
public class CategoriaService {

    private final UsuarioService usuarioService;
    private final CategoriaRepository categoriaRepository;

    public CategoriaService(UsuarioService usuarioService,
                            CategoriaRepository categoriaRepository) {
        this.usuarioService = usuarioService;
        this.categoriaRepository = categoriaRepository;
    }

    public List<Categoria> listar(UUID authUserId) {
        usuarioService.carregarSessao(authUserId);
        return categoriaRepository.listar();
    }

    public Categoria cadastrar(UUID authUserId, String nome, String descricao) {
        exigirAtendente(authUserId);
        if (categoriaRepository.existeNome(nome, null)) {
            throw new CatalogoConflitoException(
                    "Já existe uma categoria com o nome informado");
        }
        try {
            return categoriaRepository.inserir(new Categoria(null, nome, descricao, null));
        } catch (DataIntegrityViolationException excecao) {
            throw conflitoAoPersistir(nome, null);
        }
    }

    public Categoria editar(UUID authUserId, UUID id, String nome, String descricao) {
        exigirAtendente(authUserId);
        categoriaRepository.buscarPorId(id)
                .orElseThrow(() -> new CatalogoNaoEncontradoException("Categoria", id));
        if (categoriaRepository.existeNome(nome, id)) {
            throw new CatalogoConflitoException(
                    "Já existe uma categoria com o nome informado");
        }
        try {
            categoriaRepository.editar(id, nome, descricao);
        } catch (DataIntegrityViolationException excecao) {
            throw conflitoAoPersistir(nome, id);
        }
        return categoriaRepository.buscarPorId(id)
                .orElseThrow(() -> new CatalogoNaoEncontradoException("Categoria", id));
    }

    public void excluir(UUID authUserId, UUID id) {
        exigirAtendente(authUserId);
        categoriaRepository.buscarPorId(id)
                .orElseThrow(() -> new CatalogoNaoEncontradoException("Categoria", id));
        if (categoriaRepository.temFerramentas(id)) {
            throw categoriaEmUso();
        }
        try {
            categoriaRepository.excluir(id);
        } catch (DataIntegrityViolationException excecao) {
            if (categoriaRepository.temFerramentas(id)) {
                throw categoriaEmUso();
            }
            throw new CatalogoConflitoException(
                    "Não foi possível excluir a categoria devido a um vínculo existente");
        }
    }

    private void exigirAtendente(UUID authUserId) {
        Usuario usuario = usuarioService.carregarSessao(authUserId);
        if (usuario.getPerfil() != PerfilUsuario.ATENDENTE) {
            throw new NaoAtendenteException();
        }
    }

    private static CatalogoConflitoException categoriaEmUso() {
        return new CatalogoConflitoException(
                "Não é possível excluir uma categoria que possui ferramentas associadas");
    }

    private CatalogoConflitoException conflitoAoPersistir(
            String nome, UUID idExcluido) {
        if (categoriaRepository.existeNome(nome, idExcluido)) {
            return new CatalogoConflitoException(
                    "Já existe uma categoria com o nome informado");
        }
        return new CatalogoConflitoException(
                "Não foi possível salvar a categoria devido a um conflito nos dados");
    }
}
