/// Resultado da consulta de disponibilidade (UC05).
///
/// O app só exibe: quem decide se a ferramenta está livre é a API
/// (RN02, RN03 — ADR 0004).
class Disponibilidade {
  const Disponibilidade({
    required this.ferramentaId,
    required this.quantidadeTotal,
    required this.quantidadeDisponivel,
    this.motivo,
  });

  factory Disponibilidade.fromJson(Map<String, dynamic> dados) {
    return Disponibilidade(
      ferramentaId: dados['ferramentaId'] as String,
      quantidadeTotal: dados['quantidadeTotal'] as int,
      quantidadeDisponivel: dados['quantidadeDisponivel'] as int,
      motivo: dados['motivo'] as String?,
    );
  }

  final String ferramentaId;
  final int quantidadeTotal;
  final int quantidadeDisponivel;

  /// Nulo quando há unidade livre; preenchido pela API quando não há.
  final String? motivo;

  bool get temUnidadeLivre => quantidadeDisponivel > 0;
}
