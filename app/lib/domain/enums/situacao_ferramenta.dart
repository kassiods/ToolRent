enum SituacaoFerramenta {
  disponivel('DISPONIVEL'),
  emManutencao('EM_MANUTENCAO'),
  inativa('INATIVA');

  const SituacaoFerramenta(this.codigo);

  final String codigo;

  static SituacaoFerramenta fromApi(String valor) {
    for (final situacao in values) {
      if (situacao.codigo == valor) return situacao;
    }
    throw FormatException('Situação de ferramenta desconhecida: $valor');
  }
}
