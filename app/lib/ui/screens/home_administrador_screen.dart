import 'package:flutter/material.dart';

import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/usuario_repository.dart';
import '../widgets/cartao_acao.dart';
import '../widgets/painel_perfil.dart';
import 'em_construcao_screen.dart';
import 'usuarios_screen.dart';

class HomeAdministradorScreen extends StatelessWidget {
  const HomeAdministradorScreen({
    super.key,
    required this.authRepository,
    this.usuarioRepository,
  });

  final AuthRepository authRepository;
  final UsuarioRepository? usuarioRepository;

  void _relatorios(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => const EmConstrucaoScreen(
        codigoUc: 'UC15',
        nomeUc: 'Consultar relatórios',
        sprintPrevista: 'Sprint 7',
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => PainelPerfil(
    perfil: 'Administrador',
    titulo: 'Painel do administrador',
    descricao: 'Gerencie contas e acompanhe os resultados da locadora.',
    authRepository: authRepository,
    banner: BannerOficina(
      titulo: 'Administração do ToolRent',
      descricao:
          'Veja onde consultar locações, receitas e as ferramentas mais locadas.',
      rotulo: 'Consultar relatórios',
      icone: Icons.bar_chart_outlined,
      aoTocar: () => _relatorios(context),
    ),
    secoes: [
      (
        titulo: 'Administração',
        acoes: [
          CartaoAcao(
            rotulo: 'Usuários e perfis',
            descricao: 'Contas e permissões',
            icone: Icons.manage_accounts_outlined,
            aoTocar: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => UsuariosScreen(
                  repositorio: usuarioRepository ?? ApiUsuarioRepository(),
                ),
              ),
            ),
          ),
          CartaoAcao(
            rotulo: 'Relatórios',
            descricao: 'Locações, receitas e ferramentas',
            icone: Icons.bar_chart_outlined,
            aoTocar: () => _relatorios(context),
          ),
        ],
      ),
    ],
  );
}
