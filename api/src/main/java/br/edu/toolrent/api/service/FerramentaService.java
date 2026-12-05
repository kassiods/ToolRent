package br.edu.toolrent.api.service;

import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;

import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Service;

import br.edu.toolrent.api.domain.Categoria;
import br.edu.toolrent.api.domain.Ferramenta;
import br.edu.toolrent.api.domain.PerfilUsuario;
import br.edu.toolrent.api.domain.SituacaoFerramenta;
import br.edu.toolrent.api.domain.Usuario;
import br.edu.toolrent.api.repository.CategoriaRepository;
import br.edu.toolrent.api.repository.FerramentaRepository;

@Service
public class FerramentaService {

    private final UsuarioService usuarioService;
    private final CategoriaRepository categoriaRepository;
    private final FerramentaRepository ferramentaRepository;

    public FerramentaService(UsuarioService usuarioService,
                             CategoriaRepository categoriaRepository,
                             FerramentaRepository ferramentaRepository) {
        this.usuarioService = usuarioService;
        this.categoriaRepository = categoriaRepository;
        this.ferramentaRepository = ferramentaRepository;
    }

    public List<Ferramenta> listar(UUID authUserId) {
        Usuario solicitante = usuarioService.carregarSessao(authUserId);
        if (solicitante.getPerfil() == PerfilUsuario.CLIENTE) {
            return ferramentaRepository.listarAtivas();
        }
        return ferramentaRepository.listar();
    }

    public Ferramenta cadastrar(UUID authUserId, String codigo, String nome,
                                String descricao, UUID categoriaId,
                                BigDecimal tarifaDiaria, int quantidade) {
        exigirAtendente(authUserId);
        validar(codigo, nome, categoriaId, tarifaDiaria, quantidade, null);
        Categoria categoria = buscarCategoria(categoriaId);
        Ferramenta nova = new Ferramenta(null, codigo, nome, descricao, categoria,
                tarifaDiaria, quantidade, SituacaoFerramenta.DISPONIVEL, true, null);
        try {
            return ferramentaRepository.inserir(nova);
        } catch (DataIntegrityViolationException excecao) {
            throw conflitoAoPersistir(codigo, null);
        }
    }

    public Ferramenta editar(UUID authUserId, UUID id, String codigo, String nome,
                             String descricao, UUID categoriaId,
                             BigDecimal tarifaDiaria, int quantidade) {
        exigirAtendente(authUserId);
        Ferramenta ferramenta = ferramentaRepository.buscarPorId(id)
                .orElseThrow(() -> new CatalogoNaoEncontradoException("Ferramenta", id));
        validar(codigo, nome, categoriaId, tarifaDiaria, quantidade, id);
        Categoria categoria = buscarCategoria(categoriaId);
        Ferramenta atualizada = new Ferramenta(id, codigo, nome, descricao, categoria,
                tarifaDiaria, quantidade, ferramenta.getSituacao(),
                ferramenta.isAtivo(), ferramenta.getCriadoEm());
        try {
            ferramentaRepository.editar(id, atualizada);
        } catch (DataIntegrityViolationException excecao) {
            throw conflitoAoPersistir(codigo, id);
        }
        return ferramentaRepository.buscarPorId(id)
                .orElseThrow(() -> new CatalogoNaoEncontradoException("Ferramenta", id));
    }

    public Ferramenta inativar(UUID authUserId, UUID id) {
        exigirAtendente(authUserId);
        Ferramenta ferramenta = ferramentaRepository.buscarPorId(id)
                .orElseThrow(() -> new CatalogoNaoEncontradoException("Ferramenta", id));
        if (ferramenta.isAtivo()) {
            ferramentaRepository.inativar(id);
        }
        return ferramentaRepository.buscarPorId(id)
                .orElseThrow(() -> new CatalogoNaoEncontradoException("Ferramenta", id));
    }

    private void validar(String codigo, String nome, UUID categoriaId,
                         BigDecimal tarifaDiaria, int quantidade, UUID idExcluido) {
        if (tarifaDiaria == null || tarifaDiaria.compareTo(BigDecimal.ZERO) <= 0) {
            throw new CatalogoDadosInvalidosException(
                    "A tarifa diária deve ser maior que zero");
        }
        if (quantidade <= 0) {
            throw new CatalogoDadosInvalidosException(
                    "A quantidade deve ser maior que zero");
        }
        if (ferramentaRepository.existeCodigo(codigo, idExcluido)) {
            throw conflitoDeFerramenta(codigo);
        }
        if (categoriaId == null) {
            throw new CatalogoDadosInvalidosException("Selecione uma categoria");
        }
    }

    private Categoria buscarCategoria(UUID id) {
        return categoriaRepository.buscarPorId(id)
                .orElseThrow(() -> new CatalogoNaoEncontradoException("Categoria", id));
    }

    private void exigirAtendente(UUID authUserId) {
        Usuario usuario = usuarioService.carregarSessao(authUserId);
        if (usuario.getPerfil() != PerfilUsuario.ATENDENTE) {
            throw new NaoAtendenteException();
        }
    }

    private static CatalogoConflitoException conflitoDeFerramenta(String codigo) {
        return new CatalogoConflitoException(
                "O código da ferramenta já está em uso: " + codigo);
    }

    private CatalogoConflitoException conflitoAoPersistir(
            String codigo, UUID idExcluido) {
        if (ferramentaRepository.existeCodigo(codigo, idExcluido)) {
            return conflitoDeFerramenta(codigo);
        }
        return new CatalogoConflitoException(
                "Não foi possível salvar a ferramenta devido a um conflito nos dados");
    }
}
