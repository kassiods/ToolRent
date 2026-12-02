package br.edu.toolrent.api.service;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.dao.DuplicateKeyException;

import br.edu.toolrent.api.domain.Cliente;
import br.edu.toolrent.api.domain.PerfilUsuario;
import br.edu.toolrent.api.domain.Usuario;
import br.edu.toolrent.api.repository.ClienteRepository;

@ExtendWith(MockitoExtension.class)
class ClienteServiceTest {
    private final UUID auth = UUID.randomUUID();
    private final UUID id = UUID.randomUUID();
    @Mock private UsuarioService usuarios;
    @Mock private ClienteRepository clientes;
    @InjectMocks private ClienteService service;

    @BeforeEach
    void autenticar() {
        Usuario usuario = new Usuario();
        usuario.setPerfil(PerfilUsuario.ATENDENTE);
        when(usuarios.carregarSessao(auth)).thenReturn(usuario);
    }

    private Cliente cliente() {
        return new Cliente(id, "Cliente Fictício", "DEMO-001", null, null, null,
                true, null, null);
    }

    @Test
    void cadastroDeBalcaoNaoExigeUsuario() {
        when(clientes.buscarPorDocumento("DEMO-001")).thenReturn(Optional.empty());
        when(clientes.inserir(any())).thenAnswer(invocacao -> invocacao.getArgument(0));
        Cliente salvo = service.cadastrar(auth, " Cliente Fictício ", " DEMO-001 ",
                null, null, null);
        assertThat(salvo.getNome()).isEqualTo("Cliente Fictício");
        assertThat(salvo.getUsuario()).isNull();
        assertThat(salvo.isAtivo()).isTrue();
    }

    @Test
    void dadosObrigatoriosAusentesNaoSalvam() {
        assertThatThrownBy(() -> service.cadastrar(auth, " ", "DOC", null, null, null))
                .isInstanceOf(ClienteDadosInvalidosException.class);
        assertThatThrownBy(() -> service.cadastrar(auth, "Nome", null, null, null, null))
                .isInstanceOf(ClienteDadosInvalidosException.class);
        verifyNoInteractions(clientes);
    }

    @Test
    void duplicadoInformaCadastroExistente() {
        Cliente existente = cliente();
        when(clientes.buscarPorDocumento("DEMO-001")).thenReturn(Optional.of(existente));
        assertThatThrownBy(() -> service.cadastrar(auth, "Outro", "DEMO-001", null, null, null))
                .isInstanceOfSatisfying(DocumentoJaCadastradoException.class,
                        erro -> assertThat(erro.getCliente()).isSameAs(existente));
        verify(clientes, never()).inserir(any());
    }

    @Test
    void duplicadoConcorrenteTambemInformaCadastro() {
        when(clientes.buscarPorDocumento("DEMO-001"))
                .thenReturn(Optional.empty(), Optional.of(cliente()));
        when(clientes.inserir(any())).thenThrow(new DuplicateKeyException("concorrente"));
        assertThatThrownBy(() -> service.cadastrar(auth, "Nome", "DEMO-001", null, null, null))
                .isInstanceOf(DocumentoJaCadastradoException.class);
    }

    @Test
    void edicaoMantemDocumentoDoProprioCliente() {
        Cliente existente = cliente();
        when(clientes.buscarPorId(id)).thenReturn(Optional.of(existente));
        when(clientes.buscarPorDocumento("DEMO-001")).thenReturn(Optional.of(existente));
        when(clientes.editar(eq(id), any())).thenReturn(Optional.of(existente));
        assertThat(service.editar(auth, id, "Nome editado", "DEMO-001",
                null, null, null)).isSameAs(existente);
    }

    @Test
    void edicaoNaoSobrescreveDocumentoDeOutroCliente() {
        when(clientes.buscarPorId(id)).thenReturn(Optional.of(cliente()));
        Cliente outro = cliente();
        outro.setId(UUID.randomUUID());
        when(clientes.buscarPorDocumento("DEMO-001")).thenReturn(Optional.of(outro));
        assertThatThrownBy(() -> service.editar(auth, id, "Nome", "DEMO-001", null, null, null))
                .isInstanceOf(DocumentoJaCadastradoException.class);
        verify(clientes, never()).editar(any(), any());
    }

    @Test
    void buscaEncaminhaNomeOuDocumentoSemFiltrarInativos() {
        Cliente inativo = cliente();
        inativo.setAtivo(false);
        when(clientes.buscar("DEMO")).thenReturn(List.of(inativo));
        assertThat(service.buscar(auth, " DEMO ")).containsExactly(inativo);
        service.buscar(auth, null);
        verify(clientes).buscar("");
    }

    @Test
    void inativacaoPreservaRegistroEHistorico() {
        Cliente inativo = cliente();
        inativo.setAtivo(false);
        when(clientes.inativar(id)).thenReturn(Optional.of(inativo));
        assertThat(service.inativar(auth, id).isAtivo()).isFalse();
        verify(clientes).inativar(id);
    }

    @Test
    void inexistenteRetornaErroNaConsultaEdicaoEInativacao() {
        when(clientes.buscarPorId(id)).thenReturn(Optional.empty());
        when(clientes.inativar(id)).thenReturn(Optional.empty());
        assertThatThrownBy(() -> service.buscarPorId(auth, id))
                .isInstanceOf(ClienteNaoEncontradoException.class);
        assertThatThrownBy(() -> service.editar(auth, id, "Nome", "DOC", null, null, null))
                .isInstanceOf(ClienteNaoEncontradoException.class);
        assertThatThrownBy(() -> service.inativar(auth, id))
                .isInstanceOf(ClienteNaoEncontradoException.class);
    }

    @Test
    void todosOsPerfisInsuficientesSaoBarradosAntesDoBanco() {
        for (PerfilUsuario perfil : List.of(PerfilUsuario.CLIENTE, PerfilUsuario.ADMINISTRADOR)) {
            Usuario usuario = new Usuario();
            usuario.setPerfil(perfil);
            when(usuarios.carregarSessao(auth)).thenReturn(usuario);
            assertThatThrownBy(() -> service.buscar(auth, ""))
                    .isInstanceOf(GestaoClientesNaoPermitidaException.class);
            assertThatThrownBy(() -> service.buscarPorId(auth, id))
                    .isInstanceOf(GestaoClientesNaoPermitidaException.class);
            assertThatThrownBy(() -> service.cadastrar(auth, "Nome", "DOC", null, null, null))
                    .isInstanceOf(GestaoClientesNaoPermitidaException.class);
            assertThatThrownBy(() -> service.editar(auth, id, "Nome", "DOC", null, null, null))
                    .isInstanceOf(GestaoClientesNaoPermitidaException.class);
            assertThatThrownBy(() -> service.inativar(auth, id))
                    .isInstanceOf(GestaoClientesNaoPermitidaException.class);
        }
        verifyNoInteractions(clientes);
    }
}
