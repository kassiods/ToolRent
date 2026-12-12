import 'package:flutter/material.dart';

import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/catalogo_repository.dart';
import '../widgets/cartao_acao.dart';
import '../widgets/painel_perfil.dart';
import 'catalogo_cliente_screen.dart';
import 'em_construcao_screen.dart';

class HomeClienteScreen extends StatelessWidget {
  const HomeClienteScreen({
    super.key,
    required this.authRepository,
    this.catalogoRepository,
  });

  final AuthRepository authRepository;
  final CatalogoRepository? catalogoRepository;

  void _catalogo(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CatalogoClienteScreen(
          repositorio: catalogoRepository ?? ApiCatalogoRepository(),
        ),
      ),
    );
  }

  void _abrir(BuildContext context, EmConstrucaoScreen tela) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => tela));
  }

  @override
  Widget build(BuildContext context) => PainelPerfil(
    perfil: 'Cliente',
    titulo: 'Área do Cliente',
    descricao: 'Encontre ferramentas e planeje a próxima locação.',
    authRepository: authRepository,
    banner: BannerOficina(
      titulo: 'Encontre a ferramenta para o seu trabalho',
      descricao:
          'Confira a tarifa diária e escolha o período que você precisa.',
      rotulo: 'Explorar catálogo',
      icone: Icons.storefront_outlined,
      aoTocar: () => _catalogo(context),
    ),
    secoes: [
      (
        titulo: 'Comece por aqui',
        acoes: [
          CartaoAcao(
            rotulo: 'Catálogo e preços',
            descricao: 'Busque por nome ou categoria',
            icone: Icons.storefront_outlined,
            aoTocar: () => _catalogo(context),
          ),
          CartaoAcao(
            rotulo: 'Solicitar reserva',
            descricao: 'Escolha um período e envie a solicitação',
            icone: Icons.add_shopping_cart_outlined,
            aoTocar: () => _abrir(
              context,
              const EmConstrucaoScreen(
                codigoUc: 'UC07',
                nomeUc: 'Solicitar reserva',
                sprintPrevista: 'Sprint 5',
              ),
            ),
          ),
        ],
      ),
    ],
  );
}
