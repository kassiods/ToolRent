import 'package:flutter/material.dart';

import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/catalogo_repository.dart';
import '../../data/repositories/cliente_http_atendimento.dart';
import '../../data/repositories/cliente_repository.dart';
import '../../data/repositories/disponibilidade_repository.dart';
import '../widgets/cartao_acao.dart';
import '../widgets/painel_perfil.dart';
import 'catalogo_screen.dart';
import 'clientes_screen.dart';
import 'disponibilidade_screen.dart';
import 'em_construcao_screen.dart';

class HomeAtendenteScreen extends StatefulWidget {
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

  @override
  State<HomeAtendenteScreen> createState() => _HomeAtendenteScreenState();
}

class _HomeAtendenteScreenState extends State<HomeAtendenteScreen> {
  ClienteHttpAtendimento? _clienteHttp;
  ClienteHttpAtendimento get _transporte =>
      _clienteHttp ??= ClienteHttpAtendimento();

  CatalogoRepository get _catalogo =>
      widget.catalogoRepository ?? ApiCatalogoRepository(cliente: _transporte);

  @override
  void dispose() {
    _clienteHttp?.close();
    super.dispose();
  }

  CartaoAcao _acao(
    BuildContext context, {
    required String rotulo,
    required IconData icone,
    required String codigoUc,
    required String nomeUc,
    required String sprintPrevista,
  }) => CartaoAcao(
    rotulo: rotulo,
    icone: icone,
    aoTocar: () => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EmConstrucaoScreen(
          codigoUc: codigoUc,
          nomeUc: nomeUc,
          sprintPrevista: sprintPrevista,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => PainelPerfil(
    perfil: 'Atendente',
    titulo: 'Painel do atendente',
    descricao: 'Acompanhe o balcão e acesse os cadastros da locadora.',
    authRepository: widget.authRepository,
    banner: BannerOficina(
      titulo: 'Operação da locadora',
      descricao:
          'Confira quantas ferramentas estão livres no período escolhido.',
      rotulo: 'Consultar disponibilidade',
      icone: Icons.event_available_outlined,
      aoTocar: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => DisponibilidadeScreen(
            repositorio:
                widget.disponibilidadeRepository ??
                ApiDisponibilidadeRepository(cliente: _transporte),
            catalogo: _catalogo,
          ),
        ),
      ),
    ),
    secoes: [
      (
        titulo: 'Acesso rápido',
        acoes: [
          CartaoAcao(
            rotulo: 'Ferramentas e categorias',
            descricao: 'Ferramentas, tarifas e categorias',
            icone: Icons.handyman_outlined,
            aoTocar: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CatalogoScreen(repositorio: _catalogo),
              ),
            ),
          ),
          CartaoAcao(
            rotulo: 'Clientes',
            descricao: 'Cadastros e contatos',
            icone: Icons.people_outline,
            aoTocar: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ClientesScreen(
                  repositorio:
                      widget.clienteRepository ??
                      ApiClienteRepository(cliente: _transporte),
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
      (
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
      (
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
  );
}
