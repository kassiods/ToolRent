import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toolrent_app/main.dart';
import 'package:toolrent_app/ui/screens/boas_vindas_screen.dart';
import 'package:toolrent_app/ui/screens/login_screen.dart';

import 'support/fake_auth_repository.dart';

void main() {
  testWidgets('a abertura do app apresenta a marca e o acesso ao login', (
    tester,
  ) async {
    await tester.pumpWidget(ToolRentApp(authRepository: FakeAuthRepository()));
    await tester.pumpAndSettle();

    expect(find.byType(BoasVindasScreen), findsOneWidget);
    expect(find.text('ToolRent', findRichText: true), findsOneWidget);
    expect(
      find.textContaining('tirar a obra do papel.', findRichText: true),
      findsOneWidget,
    );

    final acesso = find.text('Acessar ToolRent');
    await tester.ensureVisible(acesso);
    await tester.pumpAndSettle();
    await tester.tap(acesso);
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.tap(find.text('Voltar'));
    await tester.pumpAndSettle();
    expect(find.byType(BoasVindasScreen), findsOneWidget);
  });

  testWidgets('a página percorre toda a largura sem cortes na ida e na volta', (
    tester,
  ) async {
    await tester.pumpWidget(ToolRentApp(authRepository: FakeAuthRepository()));
    await tester.pumpAndSettle();
    final largura = tester.getSize(find.byType(BoasVindasScreen)).width;
    final login = find.byType(LoginScreen, skipOffstage: false);
    double posicao() => tester.getTopLeft(login).dx / largura;

    await tester.tap(find.text('Entrar'));
    await tester.pump();
    // O primeiro layout da rota é offstage para o cálculo de heróis.
    await tester.pump(const Duration(milliseconds: 1));
    expect(posicao(), closeTo(1, .001));
    for (final abrindo in [true, false]) {
      if (!abrindo) {
        await tester.tap(find.text('Voltar'));
        await tester.pump();
        expect(posicao(), closeTo(0, .001));
      }
      var anterior = posicao();
      for (var quadro = 1; quadro < 25; quadro++) {
        await tester.pump(const Duration(milliseconds: 16));
        final atual = posicao();
        final passo = abrindo ? anterior - atual : atual - anterior;
        expect(passo, inInclusiveRange(0.0, .08));
        anterior = atual;
      }
      expect(anterior, closeTo(abrindo ? 0 : 1, .01));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('o gesto de voltar pode ser cancelado ou concluído', (
    tester,
  ) async {
    await tester.pumpWidget(ToolRentApp(authRepository: FakeAuthRepository()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();

    Future<void> enviar(MethodCall chamada) async {
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        'flutter/backgesture',
        const StandardMethodCodec().encodeMethodCall(chamada),
        (_) {},
      );
    }

    const inicio = MethodCall('startBackGesture', {
      'touchOffset': <double>[5, 300],
      'progress': 0.0,
      'swipeEdge': 0,
    });
    const progresso = MethodCall('updateBackGestureProgress', {
      'touchOffset': <double>[220, 300],
      'progress': 0.6,
      'swipeEdge': 0,
    });
    await enviar(inicio);
    await enviar(progresso);
    await tester.pump();
    await enviar(const MethodCall('cancelBackGesture'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    await enviar(inicio);
    await enviar(progresso);
    await tester.pump();
    final posicaoAoSoltar = tester.getTopLeft(find.byType(LoginScreen)).dx;
    await enviar(const MethodCall('commitBackGesture'));
    await tester.pump();
    expect(
      tester.getTopLeft(find.byType(LoginScreen, skipOffstage: false)).dx,
      closeTo(posicaoAoSoltar, 1),
    );
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(BoasVindasScreen), findsOneWidget);
  });
}
