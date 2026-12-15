import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import 'foto_oficina.dart';

class CenarioAcesso extends StatelessWidget {
  const CenarioAcesso({
    super.key,
    required this.conteudo,
    this.acao,
    this.menu,
    this.login = false,
  });

  final Widget conteudo;
  final Widget? acao;
  final Widget? menu;
  final bool login;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, limites) {
        final amplo = limites.maxWidth >= 740;
        final lateral = amplo ? AppTheme.espacoXl : AppTheme.espacoLg;
        return Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: _FundoAcesso(login: login, amplo: amplo),
            ),
            Scaffold(
              backgroundColor: Colors.transparent,
              body: SafeArea(
                child: LayoutBuilder(
                  builder: (context, area) => SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: lateral),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1200),
                        child: Column(
                          children: [
                            Container(
                              height: 72,
                              decoration: const BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(color: Color(0x33FFE1C5)),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Expanded(
                                    child: MarcaToolRent(sobreFoto: true),
                                  ),
                                  if (acao case final botao?) botao,
                                  if (menu case final opcoes?) opcoes,
                                ],
                              ),
                            ),
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: math.max(0, area.maxHeight - 72),
                              ),
                              child: Align(
                                alignment: login
                                    ? (amplo
                                          ? Alignment.centerRight
                                          : Alignment.center)
                                    : (amplo
                                          ? Alignment.centerLeft
                                          : Alignment.topLeft),
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    0,
                                    amplo ? 48 : 36,
                                    0,
                                    amplo || login ? 40 : 156,
                                  ),
                                  child: conteudo,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _FundoAcesso extends StatelessWidget {
  const _FundoAcesso({required this.login, required this.amplo});

  final bool login;
  final bool amplo;

  @override
  Widget build(BuildContext context) {
    const escuro = AppTheme.oficinaEscura;
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: escuro),
        FotoOficina(
          alinhamento: amplo ? Alignment.centerRight : const Alignment(.5, 0),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: amplo ? Alignment.centerLeft : Alignment.topCenter,
              end: amplo ? Alignment.centerRight : Alignment.bottomCenter,
              colors: login
                  ? (amplo
                        ? [
                            escuro.withValues(alpha: .28),
                            escuro.withValues(alpha: .45),
                            AppTheme.oficinaLaranja,
                          ]
                        : [
                            escuro,
                            escuro.withValues(alpha: .55),
                            escuro.withValues(alpha: .28),
                          ])
                  : [
                      escuro,
                      escuro.withValues(alpha: amplo ? .8 : .85),
                      escuro.withValues(alpha: .16),
                    ],
              stops: login
                  ? [0, amplo ? .48 : .34, 1]
                  : [0, amplo ? .35 : .37, .94],
            ),
          ),
        ),
      ],
    );
  }
}

class MarcaToolRent extends StatelessWidget {
  const MarcaToolRent({super.key, this.sobreFoto = false});

  final bool sobreFoto;

  @override
  Widget build(BuildContext context) {
    final destaque = sobreFoto
        ? AppTheme.laranjaSobreFoto
        : AppTheme.laranjaPrincipal;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: destaque,
            borderRadius: const BorderRadius.all(Radius.circular(10)),
          ),
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(
              Icons.bolt_outlined,
              color: sobreFoto ? AppTheme.oficinaEscura : AppTheme.branco,
            ),
          ),
        ),
        const SizedBox(width: AppTheme.espacoSm),
        Flexible(
          child: Text.rich(
            TextSpan(
              text: 'Tool',
              children: [
                TextSpan(
                  text: 'Rent',
                  style: TextStyle(color: destaque),
                ),
              ],
            ),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: sobreFoto ? AppTheme.textoSobreFoto : AppTheme.texto,
              letterSpacing: -0.9,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
