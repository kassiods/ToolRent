import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/app_theme.dart';

class CenarioAcesso extends StatelessWidget {
  const CenarioAcesso({
    super.key,
    required this.conteudo,
    this.acao,
    this.login = false,
  });

  final Widget conteudo;
  final Widget? acao;
  final bool login;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, limites) {
          final amplo = limites.maxWidth >= 740;
          final lateral = amplo ? AppTheme.espacoXl : AppTheme.espacoLg;
          return Stack(
            fit: StackFit.expand,
            children: [
              _FundoAcesso(login: login, amplo: amplo),
              SafeArea(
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
                                  const MarcaToolRent(sobreFoto: true),
                                  if (acao case final botao?) ...[
                                    const Spacer(),
                                    botao,
                                  ],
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
            ],
          );
        },
      ),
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
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [escuro, login ? AppTheme.oficinaLaranja : escuro],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            right: login && amplo ? MediaQuery.sizeOf(context).width * .16 : 0,
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (area) =>
                  (login
                          ? (amplo
                                ? const LinearGradient(
                                    colors: [Colors.white, Colors.transparent],
                                    stops: [.35, 1],
                                  )
                                : const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [Colors.transparent, Colors.white],
                                    stops: [0, .65],
                                  ))
                          : const LinearGradient(
                              colors: [Colors.white, Colors.white],
                            ))
                      .createShader(area),
              child: Image.asset(
                AppTheme.fotoOficina,
                fit: BoxFit.cover,
                alignment: amplo
                    ? Alignment.centerRight
                    : const Alignment(.5, 0),
                excludeFromSemantics: true,
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: amplo ? Alignment.centerLeft : Alignment.topCenter,
                end: amplo ? Alignment.centerRight : Alignment.bottomCenter,
                colors: login
                    ? [
                        escuro.withValues(alpha: .30),
                        escuro.withValues(alpha: .1),
                      ]
                    : [
                        escuro,
                        escuro.withValues(alpha: amplo ? .8 : .85),
                        escuro.withValues(alpha: .16),
                      ],
                stops: login ? null : [0, amplo ? .35 : .37, .94],
              ),
            ),
          ),
        ],
      ),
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
        Text.rich(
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
      ],
    );
  }
}
