import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toolrent_app/data/repositories/cliente_repository.dart';
import 'package:toolrent_app/ui/screens/clientes_screen.dart';
import 'package:toolrent_app/ui/screens/home_atendente_screen.dart';

import 'support/fake_auth_repository.dart';
import 'support/fake_cliente_repository.dart';

void main() {
  testWidgets(
    'menu do Atendente abre clientes e encaminha busca por documento',
    (tester) async {
      final repositorio = FakeClienteRepository();
      await tester.pumpWidget(
        MaterialApp(
          home: HomeAtendenteScreen(
            authRepository: FakeAuthRepository(),
            clienteRepository: repositorio,
          ),
        ),
      );
      await tester.tap(find.text('Clientes'));
      await tester.pumpAndSettle();
      expect(find.byType(ClientesScreen), findsOneWidget);
      expect(find.text('Cliente Fictício'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'DEMO-001');
      await tester.tap(find.byTooltip('Buscar clientes'));
      await tester.pumpAndSettle();
      expect(repositorio.ultimaBusca, 'DEMO-001');
    },
  );

  testWidgets(
    'documento duplicado oferece abrir e editar o cadastro existente',
    (tester) async {
      final repositorio = FakeClienteRepository();
      repositorio.falhaAoSalvar = ClienteException(
        'Documento já cadastrado.',
        clienteExistente: repositorio.clientes.first,
      );
      await tester.pumpWidget(
        MaterialApp(home: ClientesScreen(repositorio: repositorio)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Novo cliente'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'Outro');
      await tester.enterText(find.byType(TextField).at(1), 'DEMO-001');
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();
      expect(find.text('Documento já cadastrado.'), findsOneWidget);
      await tester.tap(find.text('Abrir cadastro existente'));
      await tester.pumpAndSettle();
      expect(find.text('Editar cliente'), findsOneWidget);
      expect(find.text('Cliente Fictício'), findsOneWidget);
      repositorio.falhaAoSalvar = null;
      await tester.enterText(
        find.byType(TextField).at(0),
        'Nome Fictício Editado',
      );
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();
      expect(repositorio.clientes, hasLength(1));
      expect(find.text('Nome Fictício Editado'), findsOneWidget);
    },
  );

  testWidgets('inativar confirma e mantém cliente na listagem', (tester) async {
    final repositorio = FakeClienteRepository();
    await tester.pumpWidget(
      MaterialApp(home: ClientesScreen(repositorio: repositorio)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Inativar Cliente Fictício'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inativar'));
    await tester.pumpAndSettle();
    expect(find.text('Cliente Fictício'), findsOneWidget);
    expect(find.text('DEMO-001 · Inativo'), findsOneWidget);
  });
}
