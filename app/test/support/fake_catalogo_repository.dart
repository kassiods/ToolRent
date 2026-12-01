import 'package:toolrent_app/data/repositories/catalogo_repository.dart';
import 'package:toolrent_app/domain/entities/categoria.dart';
import 'package:toolrent_app/domain/entities/ferramenta.dart';
import 'package:toolrent_app/domain/enums/situacao_ferramenta.dart';

class FakeCatalogoRepository implements CatalogoRepository {
  FakeCatalogoRepository({
    List<Categoria>? categorias,
    List<Ferramenta>? ferramentas,
  }) : categorias = categorias ?? <Categoria>[],
       ferramentas = ferramentas ?? <Ferramenta>[];

  final List<Categoria> categorias;
  final List<Ferramenta> ferramentas;

  String? ultimaFerramentaInativada;
  String? ultimaCategoriaExcluida;
  String? ultimoNomeCategoriaCriada;

  @override
  Future<List<Categoria>> listarCategorias() async =>
      List<Categoria>.unmodifiable(categorias);

  @override
  Future<Categoria> cadastrarCategoria({
    required String nome,
    String? descricao,
  }) async {
    ultimoNomeCategoriaCriada = nome;
    final categoria = Categoria(
      id: 'cat-${categorias.length + 1}',
      nome: nome,
      descricao: descricao,
    );
    categorias.add(categoria);
    return categoria;
  }

  @override
  Future<Categoria> editarCategoria({
    required String id,
    required String nome,
    String? descricao,
  }) async {
    final categoria = Categoria(id: id, nome: nome, descricao: descricao);
    categorias[categorias.indexWhere((item) => item.id == id)] = categoria;
    return categoria;
  }

  @override
  Future<void> excluirCategoria(String id) async {
    ultimaCategoriaExcluida = id;
    categorias.removeWhere((categoria) => categoria.id == id);
  }

  @override
  Future<List<Ferramenta>> listarFerramentas() async =>
      List<Ferramenta>.unmodifiable(ferramentas);

  @override
  Future<Ferramenta> cadastrarFerramenta({
    required String codigo,
    required String nome,
    String? descricao,
    required String categoriaId,
    required String tarifaDiaria,
    required int quantidade,
  }) async {
    final ferramenta = Ferramenta(
      id: 'tool-${ferramentas.length + 1}',
      codigo: codigo,
      nome: nome,
      descricao: descricao,
      categoria: categorias.firstWhere(
        (categoria) => categoria.id == categoriaId,
      ),
      tarifaDiaria: tarifaDiaria,
      quantidade: quantidade,
      situacao: SituacaoFerramenta.disponivel,
      ativo: true,
    );
    ferramentas.add(ferramenta);
    return ferramenta;
  }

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
    final indice = ferramentas.indexWhere((ferramenta) => ferramenta.id == id);
    final anterior = ferramentas[indice];
    final ferramenta = Ferramenta(
      id: id,
      codigo: codigo,
      nome: nome,
      descricao: descricao,
      categoria: categorias.firstWhere(
        (categoria) => categoria.id == categoriaId,
      ),
      tarifaDiaria: tarifaDiaria,
      quantidade: quantidade,
      situacao: anterior.situacao,
      ativo: anterior.ativo,
    );
    ferramentas[indice] = ferramenta;
    return ferramenta;
  }

  @override
  Future<Ferramenta> inativarFerramenta(String id) async {
    ultimaFerramentaInativada = id;
    final indice = ferramentas.indexWhere((ferramenta) => ferramenta.id == id);
    final ferramenta = ferramentas[indice];
    final inativa = Ferramenta(
      id: ferramenta.id,
      codigo: ferramenta.codigo,
      nome: ferramenta.nome,
      descricao: ferramenta.descricao,
      categoria: ferramenta.categoria,
      tarifaDiaria: ferramenta.tarifaDiaria,
      quantidade: ferramenta.quantidade,
      situacao: ferramenta.situacao,
      ativo: false,
    );
    ferramentas[indice] = inativa;
    return inativa;
  }
}
