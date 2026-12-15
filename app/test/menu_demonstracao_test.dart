import 'package:flutter_test/flutter_test.dart';
import 'package:toolrent_app/data/demonstracao/dados_demonstracao.dart';
import 'package:toolrent_app/main.dart';

import 'support/fake_auth_repository.dart';

void main() {
  testWidgets('o menu depende da opção de compilação nas duas telas', (
    tester,
  ) async {
    await tester.pumpWidget(ToolRentApp(authRepository: FakeAuthRepository()));
    await tester.pumpAndSettle();
    final menu = find.byTooltip('Testar sem servidor');
    final esperado = demonstracaoHabilitada ? findsOneWidget : findsNothing;
    expect(menu, esperado);
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    expect(menu, esperado);
  });

  testWidgets(
    'os três perfis abrem dados locais e sair devolve ao login',
    (tester) async {
      final authReal = FakeAuthRepository();
      await tester.pumpWidget(ToolRentApp(authRepository: authReal));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Entrar'));
      await tester.pumpAndSettle();

      for (final (perfil, tela, dado) in [
        ('cliente', 'Catálogo e preços', 'Furadeira de impacto'),
        ('atendente', 'Clientes', 'Cliente fictício'),
        ('administrador', 'Usuários e perfis', 'Atendente fictício'),
      ]) {
        await tester.tap(find.byTooltip('Testar sem servidor'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Entrar como $perfil'));
        await tester.pumpAndSettle();
        expect(
          find.text('Demonstração offline · dados fictícios'),
          findsOneWidget,
        );
        final atalho = find.text(tela);
        await tester.ensureVisible(atalho);
        await tester.pumpAndSettle();
        await tester.tap(atalho);
        await tester.pumpAndSettle();
        expect(find.text(dado), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Sair'));
        await tester.pumpAndSettle();
        expect(find.text('Entre no ToolRent'), findsOneWidget);
      }
      expect(authReal.chamadas, 0);
      expect(authReal.chamadasSair, 0);
    },
    skip: !demonstracaoHabilitada,
  );
}
