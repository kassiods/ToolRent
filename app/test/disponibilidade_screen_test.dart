import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toolrent_app/data/repositories/disponibilidade_repository.dart';
import 'package:toolrent_app/domain/entities/categoria.dart';
import 'package:toolrent_app/domain/entities/disponibilidade.dart';
import 'package:toolrent_app/domain/entities/ferramenta.dart';
import 'package:toolrent_app/domain/enums/situacao_ferramenta.dart';
import 'package:toolrent_app/ui/screens/disponibilidade_screen.dart';
import 'package:toolrent_app/ui/screens/home_atendente_screen.dart';

import 'support/fake_auth_repository.dart';
import 'support/fake_catalogo_repository.dart';
import 'support/fake_disponibilidade_repository.dart';

const _categoria = Categoria(id: 'cat-1', nome: 'Elétricas');

const _furadeira = Ferramenta(
  id: 'tool-1',
  codigo: 'FUR-01',
  nome: 'Furadeira',
  categoria: _categoria,
  tarifaDiaria: '25.50',
  quantidade: 2,
  situacao: SituacaoFerramenta.disponivel,
  ativo: true,
);

Widget _tela({
  required FakeDisponibilidadeRepository disponibilidade,
  DateTimeRange? periodo,
}) {
  final catalogo = FakeCatalogoRepository(
    categorias: const [_categoria],
    ferramentas: const [_furadeira],
  );
  return MaterialApp(
    home: DisponibilidadeScreen(
      repositorio: disponibilidade,
      catalogo: catalogo,
      selecionarPeriodo: (_, _) async =>
          periodo ??
          DateTimeRange(
            start: DateTime(2026, 12, 10),
            end: DateTime(2026, 12, 20),
          ),
    ),
  );
}

Future<void> _consultar(
  WidgetTester tester,
  FakeDisponibilidadeRepository disponibilidade,
) async {
  await tester.pumpWidget(_tela(disponibilidade: disponibilidade));
  await tester.pumpAndSettle();
  await tester.tap(find.byType(DropdownButtonFormField<String>));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Furadeira · FUR-01').last);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Escolher período'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Consultar'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('consulta envia ferramenta e período e exibe a quantidade', (
    tester,
  ) async {
    final disponibilidade = FakeDisponibilidadeRepository();

    await _consultar(tester, disponibilidade);

    expect(disponibilidade.ultimaFerramentaId, 'tool-1');
    expect(disponibilidade.ultimoInicio, DateTime(2026, 12, 10));
    expect(disponibilidade.ultimoFim, DateTime(2026, 12, 20));
    expect(
      find.text('2 de 2 unidades disponíveis de Furadeira'),
      findsOneWidget,
    );
  });

  testWidgets('sem unidade livre a tela mostra o motivo informado pela API', (
    tester,
  ) async {
    final disponibilidade = FakeDisponibilidadeRepository(
      disponibilidade: const Disponibilidade(
        ferramentaId: 'tool-1',
        quantidadeTotal: 2,
        quantidadeDisponivel: 0,
        motivo:
            'Nenhuma unidade disponível no período: '
            '1 em locação e 1 em reserva aprovada, de 2 no total.',
      ),
    );

    await _consultar(tester, disponibilidade);

    expect(find.text('0 de 2 unidades disponíveis de Furadeira'), findsOneWidget);
    expect(
      find.textContaining('1 em locação e 1 em reserva aprovada'),
      findsOneWidget,
    );
  });

  testWidgets('erro da API é exibido e não vira resultado', (tester) async {
    final disponibilidade = FakeDisponibilidadeRepository()
      ..falha = const DisponibilidadeException(
        'A data inicial deve ser anterior à final',
      );

    await _consultar(tester, disponibilidade);

    expect(find.text('A data inicial deve ser anterior à final'), findsOneWidget);
    expect(find.textContaining('unidades disponíveis'), findsNothing);
  });

  testWidgets('menu do Atendente abre a consulta de disponibilidade', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomeAtendenteScreen(
          authRepository: FakeAuthRepository(),
          catalogoRepository: FakeCatalogoRepository(
            categorias: const [_categoria],
            ferramentas: const [_furadeira],
          ),
          disponibilidadeRepository: FakeDisponibilidadeRepository(),
        ),
      ),
    );

    await tester.tap(find.text('Consultar disponibilidade'));
    await tester.pumpAndSettle();

    expect(find.byType(DisponibilidadeScreen), findsOneWidget);
    expect(find.text('Ferramenta'), findsOneWidget);
  });
}
