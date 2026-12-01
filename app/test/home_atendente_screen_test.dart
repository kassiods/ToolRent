import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toolrent_app/domain/entities/categoria.dart';
import 'package:toolrent_app/domain/entities/ferramenta.dart';
import 'package:toolrent_app/domain/enums/situacao_ferramenta.dart';
import 'package:toolrent_app/ui/screens/catalogo_screen.dart';
import 'package:toolrent_app/ui/screens/home_atendente_screen.dart';

import 'support/fake_auth_repository.dart';
import 'support/fake_catalogo_repository.dart';

void main() {
  testWidgets('menu do Atendente abre o gerenciamento do catálogo', (
    tester,
  ) async {
    const categoria = Categoria(id: 'cat-1', nome: 'Elétricas');
    final repositorio = FakeCatalogoRepository(
      categorias: [categoria],
      ferramentas: [
        const Ferramenta(
          id: 'tool-1',
          codigo: 'FUR-01',
          nome: 'Furadeira',
          categoria: categoria,
          tarifaDiaria: '25.50',
          quantidade: 2,
          situacao: SituacaoFerramenta.disponivel,
          ativo: true,
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: HomeAtendenteScreen(
          authRepository: FakeAuthRepository(),
          catalogoRepository: repositorio,
        ),
      ),
    );

    await tester.tap(find.text('Ferramentas e categorias'));
    await tester.pumpAndSettle();

    expect(find.byType(CatalogoScreen), findsOneWidget);
    expect(find.text('Furadeira · FUR-01'), findsOneWidget);
  });
}
