import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toolrent_app/core/app_theme.dart';
import 'package:toolrent_app/domain/entities/categoria.dart';
import 'package:toolrent_app/domain/entities/ferramenta.dart';
import 'package:toolrent_app/domain/enums/situacao_ferramenta.dart';
import 'package:toolrent_app/ui/screens/catalogo_screen.dart';

import 'support/fake_catalogo_repository.dart';

void main() {
  const categoria = Categoria(id: 'cat-1', nome: 'Elétricas');
  const ferramenta = Ferramenta(
    id: 'tool-1',
    codigo: 'FUR-01',
    nome: 'Furadeira',
    categoria: categoria,
    tarifaDiaria: '25.50',
    quantidade: 2,
    situacao: SituacaoFerramenta.disponivel,
    ativo: true,
  );

  Future<void> abrirTela(
    WidgetTester tester,
    FakeCatalogoRepository repositorio,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.claro,
        home: CatalogoScreen(repositorio: repositorio),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('exibe ferramentas e categorias em abas', (tester) async {
    final repositorio = FakeCatalogoRepository(
      categorias: [categoria],
      ferramentas: [ferramenta],
    );
    await abrirTela(tester, repositorio);

    expect(find.text('Furadeira · FUR-01'), findsOneWidget);
    expect(find.textContaining('Elétricas · R\$ 25.50'), findsOneWidget);

    await tester.tap(find.text('Categorias'));
    await tester.pumpAndSettle();

    expect(find.text('Elétricas'), findsOneWidget);
  });

  testWidgets('confirma inativação sem excluir a ferramenta', (tester) async {
    final repositorio = FakeCatalogoRepository(
      categorias: [categoria],
      ferramentas: [ferramenta],
    );
    await abrirTela(tester, repositorio);

    await tester.tap(find.byTooltip('Ações de Furadeira'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inativar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmar-inativar-ferramenta')));
    await tester.pumpAndSettle();

    expect(repositorio.ultimaFerramentaInativada, 'tool-1');
    expect(find.textContaining('INATIVA'), findsOneWidget);
    expect(find.text('Ferramenta inativada.'), findsOneWidget);
  });

  testWidgets('cadastra categoria pela aba de categorias', (tester) async {
    final repositorio = FakeCatalogoRepository();
    await abrirTela(tester, repositorio);

    await tester.tap(find.text('Categorias'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('catalogo-novo')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('categoria-nome')), 'Manuais');
    await tester.tap(find.byKey(const Key('categoria-salvar')));
    await tester.pumpAndSettle();

    expect(repositorio.ultimoNomeCategoriaCriada, 'Manuais');
    expect(find.text('Manuais'), findsOneWidget);
  });
}
