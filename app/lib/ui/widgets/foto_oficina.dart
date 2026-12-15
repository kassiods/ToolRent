import 'package:flutter/material.dart';

import '../../core/app_theme.dart';

/// Compartilha uma única imagem decodificada entre acesso e painéis.
class FotoOficina extends StatelessWidget {
  const FotoOficina({super.key, required this.alinhamento});

  final Alignment alinhamento;

  static const _imagem = ResizeImage(
    AssetImage(AppTheme.fotoOficina),
    width: 1152,
    allowUpscaling: false,
  );

  @override
  Widget build(BuildContext context) => Image(
    image: _imagem,
    fit: BoxFit.cover,
    alignment: alinhamento,
    excludeFromSemantics: true,
  );
}
