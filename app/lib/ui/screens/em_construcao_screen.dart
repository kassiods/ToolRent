import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../widgets/cartao_acao.dart';

class EmConstrucaoScreen extends StatelessWidget {
  const EmConstrucaoScreen({
    super.key,
    required this.codigoUc,
    required this.nomeUc,
    required this.sprintPrevista,
  });

  final String codigoUc;
  final String nomeUc;
  final String sprintPrevista;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(codigoUc)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.espacoLg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.espacoXl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const IconeEmDestaque(icone: Icons.construction_outlined),
                    const SizedBox(height: AppTheme.espacoMd),
                    Text(
                      'Em preparação',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.laranjaPrincipal,
                      ),
                    ),
                    const SizedBox(height: AppTheme.espacoSm),
                    Text(
                      nomeUc,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    if (ModalRoute.of(context)?.canPop == true) ...[
                      const SizedBox(height: AppTheme.espacoLg),
                      FilledButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        child: const Text('Voltar ao painel'),
                      ),
                    ],
                    const SizedBox(height: AppTheme.espacoSm),
                    Text(
                      'Esta tela está prevista para a $sprintPrevista.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
