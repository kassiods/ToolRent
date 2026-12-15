import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../data/demonstracao/dados_demonstracao.dart';
import '../../data/repositories/auth_repository.dart';
import '../widgets/cenario_acesso.dart';
import '../widgets/menu_demonstracao.dart';
import 'login_screen.dart';

class BoasVindasScreen extends StatelessWidget {
  const BoasVindasScreen({super.key, required this.authRepository});

  final AuthRepository authRepository;

  void _abrirLogin(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        // As duas telas ocupam a janela inteira com fotografia. Trocar a
        // página diretamente evita compor dois fundos durante a animação.
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (_, _, _) => LoginScreen(authRepository: authRepository),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final largura = MediaQuery.sizeOf(context).width;
    final amplo = largura >= 740;
    final tema = Theme.of(context).textTheme;
    return CenarioAcesso(
      menu: demonstracaoHabilitada ? const MenuDemonstracao() : null,
      acao: OutlinedButton.icon(
        onPressed: () => _abrirLogin(context),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTheme.textoSobreFoto,
          backgroundColor: AppTheme.oficinaEscura.withValues(alpha: .72),
          side: const BorderSide(color: AppTheme.laranjaSobreFoto),
          shape: AppTheme.formatoControle,
        ),
        icon: const Icon(Icons.login, size: 18),
        label: const Text('Entrar'),
      ),
      conteudo: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              child: Text.rich(
                const TextSpan(
                  text: 'Ferramentas para ',
                  children: [
                    TextSpan(
                      text: 'tirar a obra do papel.',
                      style: TextStyle(color: AppTheme.laranjaSobreFoto),
                    ),
                  ],
                ),
                style: tema.headlineLarge?.copyWith(
                  fontSize: amplo ? (largura * .066).clamp(48.0, 72.0) : 43,
                  height: 1,
                  letterSpacing: amplo ? -3 : -1.8,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textoSobreFoto,
                ),
              ),
            ),
            const SizedBox(height: AppTheme.espacoLg),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Text(
                'Consulte o catálogo e solicite uma reserva. Na locadora, '
                'acompanhe a disponibilidade, as retiradas e as devoluções.',
                style: tema.bodyLarge?.copyWith(
                  color: AppTheme.textoSuaveSobreFoto,
                ),
              ),
            ),
            const SizedBox(height: AppTheme.espacoLg),
            FilledButton.icon(
              onPressed: () => _abrirLogin(context),
              style: AppTheme.botaoSobreFoto,
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: const Text('Acessar ToolRent'),
            ),
          ],
        ),
      ),
    );
  }
}
