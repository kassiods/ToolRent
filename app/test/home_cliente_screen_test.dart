import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toolrent_app/ui/screens/em_construcao_screen.dart';
import 'package:toolrent_app/ui/screens/home_cliente_screen.dart';
import 'package:toolrent_app/ui/screens/login_screen.dart';
import 'package:toolrent_app/ui/widgets/cartao_acao.dart';

import 'support/fake_auth_repository.dart';
import 'support/fake_catalogo_repository.dart';
import 'package:toolrent_app/domain/entities/categoria.dart';

void main() {
  group('HomeClienteScreen', () {
    Future<FakeAuthRepository> abrirTelaDoCliente(
      WidgetTester tester, [
      FakeCatalogoRepository? catalogo,
    ]) async {
      final repositorio = FakeAuthRepository();
      await tester.pumpWidget(
        MaterialApp(
          home: HomeClienteScreen(
            authRepository: repositorio,
            catalogoRepository: catalogo ?? FakeCatalogoRepository(),
          ),
        ),
      );
      return repositorio;
    }

    testWidgets('exibe os dois itens do menu do Cliente', (tester) async {
      await abrirTelaDoCliente(tester);

      expect(find.byType(HomeClienteScreen), findsOneWidget);
      expect(find.text('Área do Cliente'), findsOneWidget);
      expect(find.byType(CartaoAcao), findsNWidgets(2));
      expect(find.text('Catálogo e preços'), findsOneWidget);
      expect(find.text('Solicitar reserva'), findsOneWidget);
      expect(find.text('Minhas reservas'), findsNothing);
      expect(find.text('Meus pagamentos'), findsNothing);
    });

    testWidgets('sequência: tocar em Catálogo e preços abre UC06', (
      tester,
    ) async {
      await abrirTelaDoCliente(tester);

      await tester.ensureVisible(find.text('Catálogo e preços'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Catálogo e preços'));
      await tester.pumpAndSettle();

      expect(find.text('Catálogo e preços'), findsOneWidget);
      expect(
        find.text('Nenhuma ferramenta ativa no catálogo.'),
        findsOneWidget,
      );
    });

    testWidgets('combina categoria e busca, limpa filtros e abre os detalhes', (
      tester,
    ) async {
      final catalogo = FakeCatalogoRepository(
        categorias: [
          const Categoria(id: 'a', nome: 'Elétricas'),
          const Categoria(id: 'b', nome: 'Manuais'),
        ],
      );
      await catalogo.cadastrarFerramenta(
        codigo: 'F01',
        nome: 'Furadeira',
        descricao: 'Com controle de velocidade',
        categoriaId: 'a',
        tarifaDiaria: '25.5',
        quantidade: 2,
      );
      await catalogo.cadastrarFerramenta(
        codigo: 'M01',
        nome: 'Martelo',
        categoriaId: 'b',
        tarifaDiaria: '7',
        quantidade: 1,
      );
      await abrirTelaDoCliente(tester, catalogo);
      await tester.ensureVisible(find.text('Catálogo e preços'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Catálogo e preços'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Elétricas'));
      await tester.pumpAndSettle();
      expect(find.text('Martelo'), findsNothing);
      await tester.enterText(find.byType(TextField), 'mart');
      await tester.pumpAndSettle();
      expect(find.text('Nenhuma ferramenta encontrada.'), findsOneWidget);
      await tester.tap(find.text('Limpar filtros'));
      await tester.pumpAndSettle();
      expect(find.text('Martelo'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'FURA');
      await tester.pumpAndSettle();
      expect(find.text('Martelo'), findsNothing);
      await tester.tap(find.text('Furadeira'));
      await tester.pumpAndSettle();
      expect(find.text('F01'), findsOneWidget);
      expect(find.text('Com controle de velocidade'), findsOneWidget);
      expect(find.text(r'R$ 25,50 / dia'), findsOneWidget);
    });

    testWidgets('sequência: tocar em Solicitar reserva abre UC07', (
      tester,
    ) async {
      await abrirTelaDoCliente(tester);

      await tester.ensureVisible(find.text('Solicitar reserva'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Solicitar reserva'));
      await tester.pumpAndSettle();

      expect(find.byType(EmConstrucaoScreen), findsOneWidget);
      expect(find.text('UC07'), findsOneWidget);
      expect(find.textContaining('Sprint 5'), findsOneWidget);
    });

    testWidgets('voltar da tela de espera retorna à tela inicial', (
      tester,
    ) async {
      await abrirTelaDoCliente(tester);

      await tester.ensureVisible(find.text('Catálogo e preços'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Catálogo e preços'));
      await tester.pumpAndSettle();

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(HomeClienteScreen), findsOneWidget);
      expect(find.text('Área do Cliente'), findsOneWidget);
    });

    testWidgets('tocar em Sair desloga e volta para a tela de login', (
      tester,
    ) async {
      final repositorio = await abrirTelaDoCliente(tester);

      await tester.tap(find.byTooltip('Sair'));
      await tester.pumpAndSettle();

      expect(repositorio.chamadasSair, 1);
      expect(find.byType(HomeClienteScreen), findsNothing);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Entrar'), findsOneWidget);
    });
  });
}
