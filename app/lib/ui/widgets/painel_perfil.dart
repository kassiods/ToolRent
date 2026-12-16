import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../data/demonstracao/dados_demonstracao.dart';
import '../../data/repositories/auth_repository.dart';
import 'botao_sair.dart';
import 'cartao_acao.dart';
import 'cenario_acesso.dart';
import 'foto_oficina.dart';

class PainelPerfil extends StatelessWidget {
  const PainelPerfil({
    super.key,
    required this.perfil,
    required this.titulo,
    required this.descricao,
    required this.authRepository,
    required this.banner,
    required this.secoes,
  });

  final String perfil;
  final String titulo;
  final String descricao;
  final AuthRepository authRepository;
  final BannerOficina banner;
  final List<({String titulo, List<CartaoAcao> acoes})> secoes;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final lateral =
        MediaQuery.sizeOf(context).width >= 1080 &&
        MediaQuery.textScalerOf(context).scale(16) <= 20;
    return Scaffold(
      appBar: lateral
          ? null
          : AppBar(
              title: const MarcaToolRent(),
              actions: [BotaoSair(authRepository: authRepository)],
            ),
      body: SafeArea(
        child: Row(
          children: [
            if (lateral) _menuLateral(texto),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(
                  lateral ? AppTheme.espacoXl : AppTheme.espacoLg,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppTheme.larguraPainel,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          '$perfil  ›  Visão geral',
                          style: texto.bodySmall?.copyWith(
                            color: AppTheme.textoSecundario,
                          ),
                        ),
                        if (authRepository is AuthDemonstracao) ...[
                          const SizedBox(height: AppTheme.espacoSm),
                          const Text('Demonstração offline · dados fictícios'),
                        ],
                        const SizedBox(height: AppTheme.espacoMd),
                        Semantics(
                          header: true,
                          child: Text(titulo, style: texto.headlineLarge),
                        ),
                        const SizedBox(height: AppTheme.espacoXs),
                        Text(
                          descricao,
                          style: texto.bodyLarge?.copyWith(
                            color: AppTheme.textoSecundario,
                          ),
                        ),
                        const SizedBox(height: AppTheme.espacoLg),
                        banner,
                        for (final secao in secoes) ...[
                          const SizedBox(height: AppTheme.espacoLg),
                          Semantics(
                            header: true,
                            child: Text(secao.titulo, style: texto.titleLarge),
                          ),
                          const SizedBox(height: AppTheme.espacoSm),
                          _GradeAcoes(acoes: secao.acoes),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuLateral(TextTheme texto) => Container(
    width: 238,
    decoration: const BoxDecoration(
      color: AppTheme.branco,
      border: Border(right: BorderSide(color: AppTheme.borda)),
    ),
    child: Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(AppTheme.espacoLg),
          child: Align(alignment: Alignment.centerLeft, child: MarcaToolRent()),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.espacoSm),
            children: [
              const ListTile(
                selected: true,
                selectedTileColor: AppTheme.laranjaSuave,
                leading: Icon(Icons.home_outlined),
                title: Text('Visão geral'),
                shape: AppTheme.formatoControle,
              ),
              ListTile(
                dense: true,
                leading: Icon(banner.icone),
                title: Text(banner.rotulo),
                onTap: banner.aoTocar,
              ),
              for (final secao in secoes) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text(secao.titulo, style: texto.labelMedium),
                ),
                for (final acao in secao.acoes)
                  ListTile(
                    dense: true,
                    leading: Icon(acao.icone),
                    title: Text(acao.rotulo),
                    onTap: acao.aoTocar,
                  ),
              ],
            ],
          ),
        ),
        const Divider(height: 1),
        ListTile(
          title: Text(perfil),
          trailing: BotaoSair(authRepository: authRepository),
        ),
      ],
    ),
  );
}

class _GradeAcoes extends StatelessWidget {
  const _GradeAcoes({required this.acoes});

  final List<CartaoAcao> acoes;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, area) {
      const espaco = AppTheme.espacoMd;
      final minimo = MediaQuery.textScalerOf(context).scale(270);
      final colunas = ((area.maxWidth + espaco) / (minimo + espaco))
          .floor()
          .clamp(1, 3);
      final largura = (area.maxWidth - (colunas - 1) * espaco) / colunas;
      return Wrap(
        spacing: espaco,
        runSpacing: AppTheme.espacoSm,
        children: [
          // O efeito do toque segue animado enquanto a nova página desliza.
          // Repinte apenas o cartão tocado, sem repintar o restante do painel.
          for (final acao in acoes)
            SizedBox(
              width: largura,
              child: RepaintBoundary(child: acao),
            ),
        ],
      );
    },
  );
}

class BannerOficina extends StatelessWidget {
  const BannerOficina({
    super.key,
    required this.titulo,
    required this.descricao,
    required this.rotulo,
    required this.icone,
    required this.aoTocar,
  });

  final String titulo;
  final String descricao;
  final String rotulo;
  final IconData icone;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(17),
    child: Stack(
      children: [
        const Positioned.fill(
          child: FotoOficina(alinhamento: Alignment.centerRight),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.oficinaEscura,
                  AppTheme.oficinaEscura.withValues(alpha: .82),
                  AppTheme.oficinaEscura.withValues(alpha: .32),
                ],
                stops: const [0, .55, 1],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppTheme.espacoLg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 470),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    titulo,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppTheme.textoSobreFoto,
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.espacoSm),
                Text(
                  descricao,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textoSuaveSobreFoto,
                  ),
                ),
                const SizedBox(height: AppTheme.espacoMd),
                RepaintBoundary(
                  child: FilledButton.icon(
                    onPressed: aoTocar,
                    style: AppTheme.botaoSobreFoto,
                    icon: Icon(icone, size: 18),
                    label: Text(rotulo),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
