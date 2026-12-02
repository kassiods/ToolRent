import 'package:toolrent_app/data/repositories/cliente_repository.dart';
import 'package:toolrent_app/domain/entities/cliente.dart';

class FakeClienteRepository implements ClienteRepository {
  final clientes = <Cliente>[
    const Cliente(
      id: 'demo-1',
      nome: 'Cliente Fictício',
      documento: 'DEMO-001',
      ativo: true,
    ),
  ];
  String? ultimaBusca;
  ClienteException? falhaAoSalvar;

  @override
  Future<List<Cliente>> buscar(String termo) async {
    ultimaBusca = termo;
    return clientes;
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
    if (falhaAoSalvar != null) throw falhaAoSalvar!;
    final cliente = Cliente(
      id: id ?? 'demo-2',
      nome: nome,
      documento: documento,
      telefone: telefone,
      email: email,
      endereco: endereco,
      ativo: true,
    );
    clientes.removeWhere((item) => item.id == id);
    clientes.add(cliente);
    return cliente;
  }

  @override
  Future<Cliente> inativar(String id) async {
    final atual = clientes.firstWhere((item) => item.id == id);
    final inativo = Cliente(
      id: id,
      nome: atual.nome,
      documento: atual.documento,
      ativo: false,
    );
    clientes[clientes.indexOf(atual)] = inativo;
    return inativo;
  }
}
