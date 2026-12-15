import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../data/demonstracao/dados_demonstracao.dart';
import '../../domain/enums/perfil_usuario.dart';
import '../screens/home_administrador_screen.dart';
import '../screens/home_atendente_screen.dart';
import '../screens/home_cliente_screen.dart';

class MenuDemonstracao extends StatelessWidget {
  const MenuDemonstracao({super.key});

  void _abrir(BuildContext context, PerfilUsuario perfil) {
    const auth = AuthDemonstracao();
    final painel = switch (perfil) {
      PerfilUsuario.cliente => HomeClienteScreen(
        authRepository: auth,
        catalogoRepository: CatalogoDemonstracao(),
      ),
      PerfilUsuario.atendente => _painelAtendente(auth),
      PerfilUsuario.administrador => HomeAdministradorScreen(
        authRepository: auth,
        usuarioRepository: UsuariosDemonstracao(),
      ),
    };
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => painel));
  }

  Widget _painelAtendente(AuthDemonstracao auth) {
    final catalogo = CatalogoDemonstracao();
    return HomeAtendenteScreen(
      authRepository: auth,
      catalogoRepository: catalogo,
      clienteRepository: ClientesDemonstracao(),
      disponibilidadeRepository: catalogo,
    );
  }

  @override
  Widget build(BuildContext context) => PopupMenuButton<PerfilUsuario>(
    tooltip: 'Testar sem servidor',
    icon: const Icon(Icons.more_vert, color: AppTheme.textoSobreFoto),
    onSelected: (perfil) => _abrir(context, perfil),
    itemBuilder: (_) => const [
      PopupMenuItem(
        value: PerfilUsuario.cliente,
        child: Text('Entrar como cliente'),
      ),
      PopupMenuItem(
        value: PerfilUsuario.atendente,
        child: Text('Entrar como atendente'),
      ),
      PopupMenuItem(
        value: PerfilUsuario.administrador,
        child: Text('Entrar como administrador'),
      ),
    ],
  );
}
