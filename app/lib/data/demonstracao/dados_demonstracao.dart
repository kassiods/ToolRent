import '../../domain/entities/categoria.dart';
import '../../domain/entities/cliente.dart';
import '../../domain/entities/disponibilidade.dart';
import '../../domain/entities/ferramenta.dart';
import '../../domain/entities/sessao_usuario.dart';
import '../../domain/entities/usuario.dart';
import '../../domain/enums/perfil_usuario.dart';
import '../../domain/enums/situacao_ferramenta.dart';
import '../repositories/auth_repository.dart';
import '../repositories/catalogo_repository.dart';
import '../repositories/cliente_repository.dart';
import '../repositories/disponibilidade_repository.dart';
import '../repositories/usuario_repository.dart';

const demonstracaoHabilitada = bool.fromEnvironment('TOOLRENT_DEMO');

/// Identifica uma navegação local. Nenhuma sessão autenticada é emitida.
class AuthDemonstracao implements AuthRepository {
  const AuthDemonstracao();

  @override
  Future<SessaoUsuario> entrar(String email, String senha) async =>
      throw const CredencialInvalidaException();

  @override
  Future<void> sair() async {}
}

class CatalogoDemonstracao
    implements CatalogoRepository, DisponibilidadeRepository {
  static const _perfuracao = Categoria(id: '1', nome: 'Perfuração');
  static const _corte = Categoria(id: '2', nome: 'Corte');

  final _categorias = {
    for (final item in [_perfuracao, _corte]) item.id: item,
  };
  final _ferramentas = {
    '1': const Ferramenta(
      id: '1',
      codigo: 'DEMO-01',
      nome: 'Furadeira de impacto',
      descricao: 'Ferramenta de demonstração para perfuração em alvenaria.',
      categoria: _perfuracao,
      tarifaDiaria: '65.00',
      quantidade: 4,
      situacao: SituacaoFerramenta.disponivel,
      ativo: true,
    ),
    '2': const Ferramenta(
      id: '2',
      codigo: 'DEMO-02',
      nome: 'Serra circular',
      categoria: _corte,
      tarifaDiaria: '85.00',
      quantidade: 2,
      situacao: SituacaoFerramenta.emManutencao,
      ativo: true,
    ),
  };
  int _sequencia = 2;

  @override
  Future<List<Categoria>> listarCategorias() async =>
      _categorias.values.toList();

  @override
  Future<List<Ferramenta>> listarFerramentas() async =>
      _ferramentas.values.toList();

  @override
  Future<Categoria> cadastrarCategoria({
    required String nome,
    String? descricao,
  }) =>
      editarCategoria(id: '${++_sequencia}', nome: nome, descricao: descricao);

  @override
  Future<Categoria> editarCategoria({
    required String id,
    required String nome,
    String? descricao,
  }) async {
    final categoria = Categoria(id: id, nome: nome, descricao: descricao);
    _categorias[id] = categoria;
    _ferramentas.updateAll(
      (_, item) => item.categoria.id == id
          ? _copiarFerramenta(item, categoria: categoria)
          : item,
    );
    return categoria;
  }

  @override
  Future<void> excluirCategoria(String id) async {
    if (_ferramentas.values.any((item) => item.categoria.id == id)) {
      throw const CatalogoConflitoException('Há ferramentas nesta categoria.');
    }
    _categorias.remove(id);
  }

  @override
  Future<Ferramenta> cadastrarFerramenta({
    required String codigo,
    required String nome,
    String? descricao,
    required String categoriaId,
    required String tarifaDiaria,
    required int quantidade,
  }) => editarFerramenta(
    id: '${++_sequencia}',
    codigo: codigo,
    nome: nome,
    descricao: descricao,
    categoriaId: categoriaId,
    tarifaDiaria: tarifaDiaria,
    quantidade: quantidade,
  );

  @override
  Future<Ferramenta> editarFerramenta({
    required String id,
    required String codigo,
    required String nome,
    String? descricao,
    required String categoriaId,
    required String tarifaDiaria,
    required int quantidade,
  }) async {
    final categoria = _categorias[categoriaId];
    if (categoria == null) {
      throw const CatalogoDadosInvalidosException('Selecione uma categoria.');
    }
    if (_ferramentas.values.any(
      (item) => item.id != id && item.codigo == codigo,
    )) {
      throw const CatalogoConflitoException('O código já está em uso.');
    }
    final anterior = _ferramentas[id];
    return _ferramentas[id] = Ferramenta(
      id: id,
      codigo: codigo,
      nome: nome,
      descricao: descricao,
      categoria: categoria,
      tarifaDiaria: tarifaDiaria,
      quantidade: quantidade,
      situacao: anterior?.situacao ?? SituacaoFerramenta.disponivel,
      ativo: anterior?.ativo ?? true,
    );
  }

  Ferramenta _copiarFerramenta(
    Ferramenta item, {
    Categoria? categoria,
    bool? ativo,
  }) => Ferramenta(
    id: item.id,
    codigo: item.codigo,
    nome: item.nome,
    descricao: item.descricao,
    categoria: categoria ?? item.categoria,
    tarifaDiaria: item.tarifaDiaria,
    quantidade: item.quantidade,
    situacao: ativo == false ? SituacaoFerramenta.inativa : item.situacao,
    ativo: ativo ?? item.ativo,
  );

  @override
  Future<Ferramenta> inativarFerramenta(String id) async {
    final item = _ferramentas[id];
    if (item == null) {
      throw const CatalogoNaoEncontradoException('Ferramenta não encontrada.');
    }
    return _ferramentas[id] = _copiarFerramenta(item, ativo: false);
  }

  @override
  Future<Disponibilidade> consultar({
    required String ferramentaId,
    required DateTime inicio,
    required DateTime fim,
  }) async {
    final item = _ferramentas[ferramentaId];
    if (item == null || !item.ativo) {
      throw const DisponibilidadeException('Ferramenta indisponível.');
    }
    final livre = item.situacao == SituacaoFerramenta.disponivel;
    return Disponibilidade(
      ferramentaId: item.id,
      quantidadeTotal: item.quantidade,
      quantidadeDisponivel: livre ? item.quantidade : 0,
      motivo: livre ? null : 'Ferramenta em manutenção (demonstração).',
    );
  }
}

class ClientesDemonstracao implements ClienteRepository {
  final _clientes = {
    '1': const Cliente(
      id: '1',
      nome: 'Cliente fictício',
      documento: 'DEMO-001',
      ativo: true,
    ),
  };
  int _sequencia = 1;

  @override
  Future<List<Cliente>> buscar(String termo) async {
    final busca = termo.trim().toLowerCase();
    return _clientes.values
        .where(
          (item) =>
              item.nome.toLowerCase().contains(busca) ||
              item.documento.toLowerCase().contains(busca),
        )
        .toList();
  }

  @override
  Future<Cliente> salvar({
    String? id,
    required String nome,
    required String documento,
    String? telefone,
    String? email,
    String? endereco,
  }) async {
    for (final item in _clientes.values) {
      if (item.id != id && item.documento == documento) {
        throw ClienteException(
          'Documento já cadastrado.',
          clienteExistente: item,
        );
      }
    }
    final chave = id ?? '${++_sequencia}';
    return _clientes[chave] = Cliente(
      id: chave,
      nome: nome,
      documento: documento,
      telefone: telefone,
      email: email,
      endereco: endereco,
      ativo: _clientes[chave]?.ativo ?? true,
    );
  }

  @override
  Future<Cliente> inativar(String id) async {
    final item = _clientes[id]!;
    return _clientes[id] = Cliente(
      id: id,
      nome: item.nome,
      documento: item.documento,
      telefone: item.telefone,
      email: item.email,
      endereco: item.endereco,
      ativo: false,
    );
  }
}

class UsuariosDemonstracao implements UsuarioRepository {
  final _usuarios = {
    '1': const Usuario(
      id: '1',
      nome: 'Atendente fictício',
      email: 'atendente@example.com',
      perfil: PerfilUsuario.atendente,
      ativo: true,
    ),
  };
  int _sequencia = 1;

  @override
  Future<List<Usuario>> listar() async => _usuarios.values.toList();

  @override
  Future<Usuario> cadastrar({
    required String nome,
    required String email,
    required PerfilUsuario perfil,
    required String senha,
  }) async {
    if (_usuarios.values.any(
      (item) => item.email.toLowerCase() == email.toLowerCase(),
    )) {
      throw const EmailJaCadastradoException('E-mail já cadastrado.');
    }
    final id = '${++_sequencia}';
    return _usuarios[id] = Usuario(
      id: id,
      nome: nome,
      email: email,
      perfil: perfil,
      ativo: true,
    );
  }

  @override
  Future<Usuario> editar({
    required String id,
    required String nome,
    required PerfilUsuario perfil,
  }) async {
    final item = _usuarios[id]!;
    return _usuarios[id] = Usuario(
      id: id,
      nome: nome,
      email: item.email,
      perfil: perfil,
      ativo: item.ativo,
    );
  }

  @override
  Future<Usuario> inativar(String id) async {
    final item = _usuarios[id]!;
    return _usuarios[id] = Usuario(
      id: id,
      nome: item.nome,
      email: item.email,
      perfil: item.perfil,
      ativo: false,
    );
  }
}
