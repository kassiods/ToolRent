import '../enums/situacao_ferramenta.dart';
import 'categoria.dart';

class Ferramenta {
  const Ferramenta({
    required this.id,
    required this.codigo,
    required this.nome,
    required this.categoria,
    required this.tarifaDiaria,
    required this.quantidade,
    required this.situacao,
    required this.ativo,
    this.descricao,
  });

  final String id;
  final String codigo;
  final String nome;
  final String? descricao;
  final Categoria categoria;

  /// String preserva a representação monetária; o app não calcula valores.
  final String tarifaDiaria;

  final int quantidade;
  final SituacaoFerramenta situacao;
  final bool ativo;
}
