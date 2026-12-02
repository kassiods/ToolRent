package br.edu.toolrent.api.service;

import java.util.List;
import java.util.UUID;

import org.springframework.dao.DuplicateKeyException;
import org.springframework.stereotype.Service;

import br.edu.toolrent.api.domain.Cliente;
import br.edu.toolrent.api.domain.PerfilUsuario;
import br.edu.toolrent.api.repository.ClienteRepository;

@Service
public class ClienteService {

    private final UsuarioService usuarios;
    private final ClienteRepository clientes;

    public ClienteService(UsuarioService usuarios, ClienteRepository clientes) {
        this.usuarios = usuarios;
        this.clientes = clientes;
    }

    public List<Cliente> buscar(UUID authUserId, String termo) {
        exigirAtendente(authUserId);
        return clientes.buscar(termo == null ? "" : termo.strip());
    }

    public Cliente buscarPorId(UUID authUserId, UUID id) {
        exigirAtendente(authUserId);
        return clientes.buscarPorId(id)
                .orElseThrow(() -> new ClienteNaoEncontradoException(id));
    }

    public Cliente cadastrar(UUID authUserId, String nome, String documento,
                             String telefone, String email, String endereco) {
        exigirAtendente(authUserId);
        Cliente dados = validar(nome, documento, telefone, email, endereco);
        verificarDocumento(dados.getDocumento(), null);
        try {
            return clientes.inserir(dados);
        } catch (DuplicateKeyException excecao) {
            // A constraint também protege dois cadastros concorrentes.
            verificarDocumento(dados.getDocumento(), null);
            throw excecao;
        }
    }

    public Cliente editar(UUID authUserId, UUID id, String nome, String documento,
                          String telefone, String email, String endereco) {
        buscarPorId(authUserId, id);
        Cliente dados = validar(nome, documento, telefone, email, endereco);
        verificarDocumento(dados.getDocumento(), id);
        try {
            return clientes.editar(id, dados)
                    .orElseThrow(() -> new ClienteNaoEncontradoException(id));
        } catch (DuplicateKeyException excecao) {
            verificarDocumento(dados.getDocumento(), id);
            throw excecao;
        }
    }

    public Cliente inativar(UUID authUserId, UUID id) {
        exigirAtendente(authUserId);
        // RN11: nenhuma exclusão física, inclusive quando já existe histórico.
        return clientes.inativar(id)
                .orElseThrow(() -> new ClienteNaoEncontradoException(id));
    }

    private void exigirAtendente(UUID authUserId) {
        if (usuarios.carregarSessao(authUserId).getPerfil() != PerfilUsuario.ATENDENTE) {
            throw new GestaoClientesNaoPermitidaException();
        }
    }

    private void verificarDocumento(String documento, UUID idAtual) {
        clientes.buscarPorDocumento(documento)
                .filter(cliente -> !cliente.getId().equals(idAtual))
                .ifPresent(cliente -> {
                    throw new DocumentoJaCadastradoException(cliente);
                });
    }

    private static Cliente validar(String nome, String documento, String telefone,
                                   String email, String endereco) {
        if (nome == null || nome.isBlank() || documento == null || documento.isBlank()) {
            throw new ClienteDadosInvalidosException("Informe o nome e o documento do cliente.");
        }
        return new Cliente(null, nome.strip(), documento.strip(), telefone, email,
                endereco, true, null, null);
    }
}
