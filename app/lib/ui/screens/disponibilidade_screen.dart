import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../widgets/area_cadastro.dart';
import '../widgets/cartao_acao.dart';
import '../../data/repositories/catalogo_repository.dart';
import '../../data/repositories/disponibilidade_repository.dart';
import '../../domain/entities/disponibilidade.dart';
import '../../domain/entities/ferramenta.dart';

/// US05 / UC05 — consulta de disponibilidade por período.
///
/// Especificada por `docs/diagramas/sprint-4/sequencia-uc05.md`: a tela envia
/// ferramenta e período, exibe o que a API devolver e não calcula nada.
class DisponibilidadeScreen extends StatefulWidget {
  const DisponibilidadeScreen({
    super.key,
    required this.repositorio,
    required this.catalogo,
    this.selecionarPeriodo,
  });

  final DisponibilidadeRepository repositorio;
  final CatalogoRepository catalogo;

  /// Seam de UI: por padrão abre o seletor de datas do Material; os testes
  /// injetam um período fixo.
  final Future<DateTimeRange?> Function(BuildContext, DateTimeRange?)?
  selecionarPeriodo;

  @override
  State<DisponibilidadeScreen> createState() => _DisponibilidadeScreenState();
}

class _DisponibilidadeScreenState extends State<DisponibilidadeScreen> {
  List<Ferramenta> _ferramentas = [];
  String? _ferramentaId;
  DateTimeRange? _periodo;
  Disponibilidade? _resultado;
  String? _erro;
  bool _carregando = true;
  bool _consultando = false;

  @override
  void initState() {
    super.initState();
    _carregarFerramentas();
  }

  Future<void> _carregarFerramentas() async {
    try {
      final ferramentas = await widget.catalogo.listarFerramentas();
      if (!mounted) return;
      setState(() {
        _ferramentas = ferramentas.where((item) => item.ativo).toList();
        _carregando = false;
      });
    } on CatalogoException catch (erro) {
      if (!mounted) return;
      setState(() {
        _erro = erro.mensagem;
        _carregando = false;
      });
    }
  }

  Future<void> _escolherPeriodo() async {
    final hoje = DateUtils.dateOnly(DateTime.now());
    final seletor = widget.selecionarPeriodo;
    final escolhido = seletor != null
        ? await seletor(context, _periodo)
        : await showDateRangePicker(
            context: context,
            firstDate: hoje,
            lastDate: DateTime(hoje.year + 2, hoje.month, hoje.day),
            initialDateRange: _periodo,
            helpText: 'Período da consulta',
          );
    if (escolhido == null || !mounted) return;
    setState(() {
      _periodo = escolhido;
      _resultado = null;
      _erro = null;
    });
  }

  Future<void> _consultar() async {
    final ferramentaId = _ferramentaId;
    final periodo = _periodo;
    if (ferramentaId == null || periodo == null) return;

    setState(() {
      _consultando = true;
      _resultado = null;
      _erro = null;
    });
    try {
      final resultado = await widget.repositorio.consultar(
        ferramentaId: ferramentaId,
        inicio: periodo.start,
        fim: periodo.end,
      );
      if (!mounted) return;
      setState(() => _resultado = resultado);
    } on DisponibilidadeException catch (erro) {
      if (!mounted) return;
      setState(() => _erro = erro.mensagem);
    } finally {
      if (mounted) setState(() => _consultando = false);
    }
  }

  static String _formatarData(DateTime data) {
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    return '$dia/$mes/${data.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Consultar disponibilidade')),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : AreaCadastro(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppTheme.espacoLg),
                child: LayoutBuilder(
                  builder: (context, area) {
                    final formulario = Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppTheme.espacoMd),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Ferramenta e período',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: AppTheme.espacoMd),
                            _escolhaDaFerramenta(context),
                            const SizedBox(height: AppTheme.espacoMd),
                            _escolhaDoPeriodo(context),
                            const SizedBox(height: AppTheme.espacoLg),
                            FilledButton.icon(
                              onPressed: _consultando ? null : _consultar,
                              icon: const Icon(Icons.search),
                              label: Text(
                                _consultando ? 'Consultando…' : 'Consultar',
                              ),
                            ),
                            if (_erro != null) ...[
                              const SizedBox(height: AppTheme.espacoLg),
                              Text(
                                _erro!,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ],
                            if (_resultado != null) ...[
                              const SizedBox(height: AppTheme.espacoLg),
                              _CartaoResultado(
                                ferramenta: _ferramentaSelecionada,
                                resultado: _resultado!,
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                    final orientacao = Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppTheme.espacoMd),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Como interpretar',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppTheme.espacoSm),
                            const Text(
                              'A consulta mostra as unidades livres no período. '
                              'Locações, reservas aprovadas e manutenções podem bloquear unidades.',
                            ),
                          ],
                        ),
                      ),
                    );
                    if (area.maxWidth < 680) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          formulario,
                          const SizedBox(height: AppTheme.espacoMd),
                          orientacao,
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: formulario),
                        const SizedBox(width: AppTheme.espacoMd),
                        Expanded(flex: 2, child: orientacao),
                      ],
                    );
                  },
                ),
              ),
            ),
    );
  }

  Ferramenta? get _ferramentaSelecionada {
    for (final ferramenta in _ferramentas) {
      if (ferramenta.id == _ferramentaId) return ferramenta;
    }
    return null;
  }

  Widget _escolhaDaFerramenta(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: _ferramentaId,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Ferramenta'),
      items: [
        for (final ferramenta in _ferramentas)
          DropdownMenuItem(
            value: ferramenta.id,
            child: Text('${ferramenta.nome} · ${ferramenta.codigo}'),
          ),
      ],
      onChanged: _consultando
          ? null
          : (valor) => setState(() {
              _ferramentaId = valor;
              _resultado = null;
              _erro = null;
            }),
      hint: const Text('Selecione a ferramenta'),
    );
  }

  Widget _escolhaDoPeriodo(BuildContext context) {
    final periodo = _periodo;
    return OutlinedButton.icon(
      onPressed: _consultando ? null : _escolherPeriodo,
      icon: const Icon(Icons.date_range_outlined),
      label: Text(
        periodo == null
            ? 'Escolher período'
            : '${_formatarData(periodo.start)} a ${_formatarData(periodo.end)}',
      ),
    );
  }
}

class _CartaoResultado extends StatelessWidget {
  const _CartaoResultado({required this.ferramenta, required this.resultado});

  final Ferramenta? ferramenta;
  final Disponibilidade resultado;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final nome = ferramenta == null ? '' : ' de ${ferramenta!.nome}';
    final livre = resultado.quantidadeDisponivel > 0;
    return Card(
      color: livre ? AppTheme.fundoSucesso : AppTheme.fundoAtencao,
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.espacoLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconeEmDestaque(
              icone: livre
                  ? Icons.check_circle_outline
                  : Icons.event_busy_outlined,
            ),
            const SizedBox(height: AppTheme.espacoSm),
            Text(
              '${resultado.quantidadeDisponivel} de '
              '${resultado.quantidadeTotal} unidades disponíveis$nome',
              style: tema.textTheme.titleMedium,
            ),
            if (resultado.motivo != null) ...[
              const SizedBox(height: AppTheme.espacoSm),
              Text(
                resultado.motivo!,
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: livre ? AppTheme.verdeSucesso : AppTheme.textoAtencao,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
