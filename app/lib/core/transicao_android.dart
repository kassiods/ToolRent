import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Desloca a rota de entrada sobre a rota anterior, que fica parada.
class TransicaoAndroid extends PageTransitionsBuilder {
  const TransicaoAndroid();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 400);

  @override
  Duration get reverseTransitionDuration => transitionDuration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return _Transicao(rota: route, animacao: animation, child: child);
  }
}

class _Transicao extends StatefulWidget {
  const _Transicao({
    required this.rota,
    required this.animacao,
    required this.child,
  });

  final PageRoute<dynamic> rota;
  final Animation<double> animacao;
  final Widget child;

  @override
  State<_Transicao> createState() => _TransicaoState();
}

class _TransicaoState extends State<_Transicao> with WidgetsBindingObserver {
  double? _progressoAoSoltar;
  int _sentidoDoGesto = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  bool handleStartBackGesture(PredictiveBackEvent event) {
    final rota = widget.rota;
    if (event.isButtonEvent || !rota.isCurrent || !rota.popGestureEnabled) {
      return false;
    }
    _progressoAoSoltar = null;
    _sentidoDoGesto = event.swipeEdge == SwipeEdge.left ? 1 : -1;
    rota.handleStartBackGesture(progress: 1 - event.progress);
    return true;
  }

  @override
  void handleUpdateBackGestureProgress(PredictiveBackEvent event) {
    widget.rota.handleUpdateBackGestureProgress(progress: 1 - event.progress);
  }

  @override
  void handleCommitBackGesture() {
    // O Navigator reinicia o controlador em 1 antes de animar a saída.
    // Ancore o primeiro quadro na posição em que o dedo soltou a página.
    _progressoAoSoltar = widget.animacao.value;
    widget.rota.handleCommitBackGesture();
  }

  @override
  void handleCancelBackGesture() => widget.rota.handleCancelBackGesture();

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    final sentidoEmNavegacao = Directionality.of(context) == TextDirection.rtl
        ? -1
        : 1;
    return AnimatedBuilder(
      animation: widget.animacao,
      child: widget.child,
      builder: (context, child) {
        final valor = widget.animacao.value;
        final gesto = widget.rota.popGestureInProgress;
        final aoSoltar = _progressoAoSoltar;
        // Nos dois extremos a página deve estar inteiramente dentro ou fora.
        // O gesto acompanha o dedo até o usuário confirmar a saída.
        const curva = Cubic(.35, 0, .50, 1);
        final progresso = aoSoltar != null
            ? curva.transform(valor) * aoSoltar
            : (gesto ? valor : curva.transform(valor));
        final sentido = gesto || aoSoltar != null
            ? _sentidoDoGesto
            : sentidoEmNavegacao;
        return FractionalTranslation(
          translation: Offset(sentido * (1 - progresso), 0),
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              child!,
              // Sombra estreita sem blur nem opacidade sobre a tela inteira.
              Positioned(
                top: 0,
                bottom: 0,
                width: 18,
                left: sentido == 1 ? -18 : null,
                right: sentido == -1 ? -18 : null,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: sentido == 1
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      end: sentido == 1
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      colors: const [Color(0x00281710), Color(0x22281710)],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
