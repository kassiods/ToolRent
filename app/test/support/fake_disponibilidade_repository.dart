import 'package:toolrent_app/data/repositories/disponibilidade_repository.dart';
import 'package:toolrent_app/domain/entities/disponibilidade.dart';

class FakeDisponibilidadeRepository implements DisponibilidadeRepository {
  FakeDisponibilidadeRepository({Disponibilidade? disponibilidade})
    : disponibilidade =
          disponibilidade ??
          const Disponibilidade(
            ferramentaId: 'tool-1',
            quantidadeTotal: 2,
            quantidadeDisponivel: 2,
          );

  Disponibilidade disponibilidade;
  DisponibilidadeException? falha;

  String? ultimaFerramentaId;
  DateTime? ultimoInicio;
  DateTime? ultimoFim;

  @override
  Future<Disponibilidade> consultar({
    required String ferramentaId,
    required DateTime inicio,
    required DateTime fim,
  }) async {
    ultimaFerramentaId = ferramentaId;
    ultimoInicio = inicio;
    ultimoFim = fim;
    if (falha != null) throw falha!;
    return disponibilidade;
  }
}
