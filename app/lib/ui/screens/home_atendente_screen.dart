import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/catalogo_repository.dart';
import '../../data/repositories/cliente_repository.dart';
import '../../data/repositories/disponibilidade_repository.dart';
import '../widgets/botao_sair.dart';
import '../widgets/cartao_acao.dart';
import 'catalogo_screen.dart';
import 'clientes_screen.dart';
import 'disponibilidade_screen.dart';
import 'em_construcao_screen.dart';

/// TT06 / Issue #27 — menu especificado pelo diagrama de atividades
/// em docs/diagramas/sprint-2/atividades-tela-inicial.md.
///
/// UC03, UC04 e UC05 são implementados nesta sprint.
/// UC12 faz parte de UC09 e UC11 e não possui ação independente.
class HomeAtendenteScreen extends StatelessWidget {
  const HomeAtendenteScreen({
    super.key,
    required this.authRepository,
    this.catalogoRepository,
    this.clienteRepository,
    this.disponibilidadeRepository,
  });

  final AuthRepository authRepository;
  final CatalogoRepository? catalogoRepository;
  final ClienteRepository? clienteRepository;
  final DisponibilidadeRepository? disponibilidadeRepository;

  void _abrirCasoDeUso(
    BuildContext context, {
    required String codigoUc,
    required String nomeUc,
    required String sprintPrevista,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EmConstrucaoScreen(
          codigoUc: codigoUc,
          nomeUc: nomeUc,
          sprintPrevista: sprintPrevista,
        ),
      ),
    );
  }

  Widget _acao(
    BuildContext context, {
    required String rotulo,
    required IconData icone,
    required String codigoUc,
    required String nomeUc,
    required String sprintPrevista,
  }) {
    return CartaoAcao(
      rotulo: rotulo,
      icone: icone,
      aoTocar: () => _abrirCasoDeUso(
        context,
        codigoUc: codigoUc,
        nomeUc: nomeUc,
        sprintPrevista: sprintPrevista,
      ),
    );
  }

  Widget _secao(
    BuildContext context, {
    required String titulo,
    required List<Widget> acoes,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: AppTheme.espacoLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(titulo, style: Theme.of(context).textTheme.titleLarge),
          ),
          const SizedBox(height: AppTheme.espacoSm),
          LayoutBuilder(
            builder: (context, constraints) {
              // A largura disponível e a escala de texto determinam as colunas.
              // A altura fica livre para os rótulos quebrarem linha.
              final larguraMinima = MediaQuery.textScalerOf(
                context,
              ).scale(AppTheme.espacoXl * 8);
              final colunas =
                  constraints.maxWidth >= larguraMinima * 2 + AppTheme.espacoMd
                  ? 2
                  : 1;
              final largura =
                  (constraints.maxWidth - (colunas - 1) * AppTheme.espacoMd) /
                  colunas;

              return Wrap(
                spacing: AppTheme.espacoMd,
                runSpacing: AppTheme.espacoSm,
                children: [
                  for (final acao in acoes)
                    SizedBox(width: largura, child: acao),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Atendente'),
        actions: [BotaoSair(authRepository: authRepository)],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.espacoLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Área do Atendente',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppTheme.espacoSm),
            Text(
              'Escolha uma ação para continuar.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            _secao(
              context,
              titulo: 'Cadastros',
              acoes: [
                CartaoAcao(
                  rotulo: 'Clientes',
                  icone: Icons.people_outline,
                  aoTocar: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ClientesScreen(
                        repositorio:
                            clienteRepository ?? ApiClienteRepository(),
                      ),
                    ),
                  ),
                ),
                CartaoAcao(
                  rotulo: 'Ferramentas e categorias',
                  icone: Icons.handyman_outlined,
                  aoTocar: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CatalogoScreen(
                        repositorio:
                            catalogoRepository ?? ApiCatalogoRepository(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            _secao(
              context,
              titulo: 'Disponibilidade e reservas',
              acoes: [
                CartaoAcao(
                  rotulo: 'Consultar disponibilidade',
                  icone: Icons.event_available_outlined,
                  aoTocar: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => DisponibilidadeScreen(
                        repositorio:
                            disponibilidadeRepository ??
                            ApiDisponibilidadeRepository(),
                        catalogo: catalogoRepository ?? ApiCatalogoRepository(),
                      ),
                    ),
                  ),
                ),
                _acao(
                  context,
                  rotulo: 'Analisar reservas',
                  icone: Icons.fact_check_outlined,
                  codigoUc: 'UC08',
                  nomeUc: 'Analisar solicitação de reserva',
                  sprintPrevista: 'Sprint 5',
                ),
              ],
            ),
            _secao(
              context,
              titulo: 'Locação',
              acoes: [
                _acao(
                  context,
                  rotulo: 'Formalizar locação',
                  icone: Icons.assignment_turned_in_outlined,
                  codigoUc: 'UC09',
                  nomeUc: 'Formalizar locação',
                  sprintPrevista: 'Sprint 5',
                ),
                _acao(
                  context,
                  rotulo: 'Registrar retirada',
                  icone: Icons.outbox_outlined,
                  codigoUc: 'UC10',
                  nomeUc: 'Registrar retirada',
                  sprintPrevista: 'Sprint 5',
                ),
                _acao(
                  context,
                  rotulo: 'Registrar devolução',
                  icone: Icons.assignment_return_outlined,
                  codigoUc: 'UC11',
                  nomeUc: 'Registrar devolução e avaliar condição',
                  sprintPrevista: 'Sprint 6',
                ),
                _acao(
                  context,
                  rotulo: 'Registrar pagamento',
                  icone: Icons.payments_outlined,
                  codigoUc: 'UC13',
                  nomeUc: 'Registrar pagamento',
                  sprintPrevista: 'Sprint 6',
                ),
              ],
            ),
            _secao(
              context,
              titulo: 'Apoio',
              acoes: [
                _acao(
                  context,
                  rotulo: 'Manutenções',
                  icone: Icons.build_circle_outlined,
                  codigoUc: 'UC14',
                  nomeUc: 'Gerenciar manutenção',
                  sprintPrevista: 'Sprint 7',
                ),
                _acao(
                  context,
                  rotulo: 'Histórico do cliente',
                  icone: Icons.history,
                  codigoUc: 'UC16',
                  nomeUc: 'Consultar histórico de locações',
                  sprintPrevista: 'Sprint 7',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
