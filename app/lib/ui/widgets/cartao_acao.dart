import 'package:flutter/material.dart';

import '../../core/app_theme.dart';

class CartaoAcao extends StatelessWidget {
  const CartaoAcao({
    super.key,
    required this.rotulo,
    required this.icone,
    required this.aoTocar,
    this.descricao,
  });

  final String rotulo;
  final IconData icone;
  final VoidCallback aoTocar;
  final String? descricao;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.raioBorda),
        onTap: aoTocar,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.espacoMd),
          child: Row(
            children: [
              IconeEmDestaque(icone: icone),
              const SizedBox(width: AppTheme.espacoMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rotulo,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (descricao case final texto?)
                      Text(
                        texto,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textoSecundario,
                        ),
                      ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class IconeEmDestaque extends StatelessWidget {
  const IconeEmDestaque({super.key, required this.icone});

  final IconData icone;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppTheme.laranjaSuave,
      borderRadius: BorderRadius.all(Radius.circular(10)),
    ),
    child: SizedBox(
      width: 40,
      height: 40,
      child: Icon(icone, size: 21, color: AppTheme.laranjaPrincipal),
    ),
  );
}
