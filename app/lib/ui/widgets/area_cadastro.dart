import 'package:flutter/material.dart';

import '../../core/app_theme.dart';

class AreaCadastro extends StatelessWidget {
  const AreaCadastro({
    super.key,
    required this.child,
    this.largura = AppTheme.larguraCadastro,
  });

  final Widget child;
  final double largura;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: largura),
        child: child,
      ),
    ),
  );
}

enum TomSituacao { positivo, neutro, atencao, bloqueio }

class EtiquetaSituacao extends StatelessWidget {
  const EtiquetaSituacao({super.key, required this.rotulo, required this.tom});

  final String rotulo;
  final TomSituacao tom;

  @override
  Widget build(BuildContext context) {
    final (fundo, texto) = switch (tom) {
      TomSituacao.positivo => (AppTheme.fundoSucesso, AppTheme.verdeSucesso),
      TomSituacao.neutro => (AppTheme.fundoClaro, AppTheme.textoSecundario),
      TomSituacao.atencao => (AppTheme.fundoAtencao, AppTheme.textoAtencao),
      TomSituacao.bloqueio => (AppTheme.fundoErro, AppTheme.vermelhoErro),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          rotulo,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: texto,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
