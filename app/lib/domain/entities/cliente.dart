class Cliente {
  const Cliente({
    required this.id,
    required this.nome,
    required this.documento,
    this.telefone,
    this.email,
    this.endereco,
    required this.ativo,
    this.usuarioId,
  });

  final String id;
  final String nome;
  final String documento;
  final String? telefone;
  final String? email;
  final String? endereco;
  final bool ativo;
  final String? usuarioId;

  factory Cliente.fromJson(Map<String, dynamic> dados) => Cliente(
    id: dados['id'] as String,
    nome: dados['nome'] as String,
    documento: dados['documento'] as String,
    telefone: dados['telefone'] as String?,
    email: dados['email'] as String?,
    endereco: dados['endereco'] as String?,
    ativo: dados['ativo'] as bool,
    usuarioId: dados['usuarioId'] as String?,
  );
}
