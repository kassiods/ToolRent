import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:toolrent_app/core/app_theme.dart';
import 'package:toolrent_app/domain/entities/categoria.dart';
import 'package:toolrent_app/domain/entities/ferramenta.dart';
import 'package:toolrent_app/domain/entities/sessao_usuario.dart';
import 'package:toolrent_app/domain/entities/usuario.dart';
import 'package:toolrent_app/domain/enums/perfil_usuario.dart';
import 'package:toolrent_app/domain/enums/situacao_ferramenta.dart';
import 'package:toolrent_app/main.dart';
import 'package:toolrent_app/ui/screens/home_administrador_screen.dart';
import 'package:toolrent_app/ui/screens/home_atendente_screen.dart';
import 'package:toolrent_app/ui/screens/home_cliente_screen.dart';

import '../test/support/fake_auth_repository.dart';
import '../test/support/fake_catalogo_repository.dart';
import '../test/support/fake_cliente_repository.dart';
import '../test/support/fake_disponibilidade_repository.dart';
import '../test/support/fake_usuario_repository.dart';

Future<void> _tocar(WidgetTester tester, Finder alvo) async {
  await tester.ensureVisible(alvo);
  await tester.pumpAndSettle();
  await tester.tap(alvo);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

Future<void> _abrir(WidgetTester tester, Widget tela) async {
  await tester.pumpWidget(MaterialApp(theme: AppTheme.claro, home: tela));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('boas-vindas, login e painel do cliente', (tester) async {
    final auth = FakeAuthRepository(
      aoEntrar: (email, _) async => SessaoUsuario(
        id: 'cliente-demo',
        nome: 'Cliente fictício',
        email: email,
        perfil: PerfilUsuario.cliente,
      ),
    );
    await tester.pumpWidget(ToolRentApp(authRepository: auth));
    await tester.pumpAndSettle();

    await _tocar(tester, find.text('Acessar ToolRent'));
    expect(find.text('Entre no ToolRent'), findsOneWidget);
    await _tocar(tester, find.byTooltip('Mostrar senha'));
    expect(find.byTooltip('Ocultar senha'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).first,
      'cliente@example.com',
    );
    await tester.enterText(find.byType(TextFormField).last, 'senha-demo');
    await _tocar(tester, find.byKey(const Key('login-entrar')));

    expect(find.text('Área do Cliente'), findsOneWidget);
    await _tocar(tester, find.text('Solicitar reserva'));
    expect(find.text('UC07'), findsOneWidget);
    await _tocar(tester, find.text('Voltar ao painel'));
    await _tocar(tester, find.byTooltip('Sair'));
    expect(auth.chamadasSair, 1);
    expect(find.text('Entre no ToolRent'), findsOneWidget);
  });

  testWidgets('busca no catálogo do cliente e detalhe da ferramenta', (
    tester,
  ) async {
    const categoria = Categoria(id: 'corte', nome: 'Corte');
    await _abrir(
      tester,
      HomeClienteScreen(
        authRepository: FakeAuthRepository(),
        catalogoRepository: FakeCatalogoRepository(
          categorias: const [categoria],
          ferramentas: const [
            Ferramenta(
              id: 'serra',
              codigo: 'SC-014',
              nome: 'Serra circular',
              categoria: categoria,
              tarifaDiaria: '85.00',
              quantidade: 2,
              situacao: SituacaoFerramenta.disponivel,
              ativo: true,
            ),
          ],
        ),
      ),
    );
    await _tocar(tester, find.text('Catálogo e preços'));
    await _tocar(tester, find.widgetWithText(ChoiceChip, 'Corte'));
    await tester.enterText(find.byType(TextField), 'serra');
    await tester.pumpAndSettle();
    await _tocar(tester, find.text('Serra circular'));
    expect(find.text('R\$ 85,00 / dia'), findsOneWidget);
    expect(find.text('SC-014'), findsOneWidget);
  });

  testWidgets('painel do atendente, cadastros e disponibilidade', (
    tester,
  ) async {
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
    await _abrir(
      tester,
      HomeAtendenteScreen(
        authRepository: FakeAuthRepository(),
        clienteRepository: FakeClienteRepository(),
        catalogoRepository: FakeCatalogoRepository(
          categorias: const [categoria],
          ferramentas: const [ferramenta],
        ),
        disponibilidadeRepository: FakeDisponibilidadeRepository(),
      ),
    );
    expect(find.text('Painel do atendente'), findsOneWidget);

    await _tocar(tester, find.text('Clientes'));
    expect(find.text('Cliente Fictício'), findsOneWidget);
    await _tocar(tester, find.text('Novo cliente'));
    expect(find.text('Nome *'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _tocar(tester, find.text('Cliente Fictício'));
    expect(find.text('Editar cliente'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _tocar(tester, find.text('Ferramentas e categorias'));
    expect(find.text('Furadeira · FUR-01'), findsOneWidget);
    await _tocar(tester, find.byKey(const Key('catalogo-novo')));
    expect(find.byKey(const Key('ferramenta-salvar')), findsOneWidget);
    await _tocar(tester, find.text('Cancelar'));
    await _tocar(tester, find.text('Categorias'));
    expect(find.text('Elétricas'), findsOneWidget);
    await _tocar(tester, find.byKey(const Key('catalogo-novo')));
    expect(find.byKey(const Key('categoria-salvar')), findsOneWidget);
    await _tocar(tester, find.text('Cancelar'));
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _tocar(tester, find.text('Consultar disponibilidade'));
    await _tocar(tester, find.byType(DropdownButtonFormField<String>));
    await _tocar(tester, find.text('Furadeira · FUR-01').last);
    await _tocar(tester, find.text('Escolher período'));
    final seletor = find.byType(DateRangePickerDialog);
    expect(seletor, findsOneWidget);
    final contexto = tester.element(seletor);
    final datas = MaterialLocalizations.of(contexto);
    await _tocar(tester, find.byTooltip(datas.inputDateModeButtonLabel));
    final campos = find.descendant(
      of: seletor,
      matching: find.byType(TextField),
    );
    final hoje = DateUtils.dateOnly(DateTime.now());
    await tester.enterText(
      campos.first,
      datas.formatCompactDate(hoje.add(const Duration(days: 1))),
    );
    await tester.enterText(
      campos.last,
      datas.formatCompactDate(hoje.add(const Duration(days: 3))),
    );
    await _tocar(tester, find.text(datas.okButtonLabel));
    await _tocar(tester, find.text('Consultar'));
    expect(
      find.text('2 de 2 unidades disponíveis de Furadeira'),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    for (final (acao, uc) in [
      ('Analisar reservas', 'UC08'),
      ('Formalizar locação', 'UC09'),
      ('Registrar retirada', 'UC10'),
      ('Registrar devolução', 'UC11'),
      ('Registrar pagamento', 'UC13'),
      ('Manutenções', 'UC14'),
      ('Histórico do cliente', 'UC16'),
    ]) {
      await _tocar(tester, find.text(acao));
      expect(find.text(uc), findsOneWidget);
      await _tocar(tester, find.text('Voltar ao painel'));
    }
  });

  testWidgets('painel do administrador e gestão de usuários', (tester) async {
    await _abrir(
      tester,
      HomeAdministradorScreen(
        authRepository: FakeAuthRepository(),
        usuarioRepository: FakeUsuarioRepository(
          usuarios: [
            const Usuario(
              id: 'usuario-demo',
              nome: 'Usuário fictício',
              email: 'usuario@example.com',
              perfil: PerfilUsuario.atendente,
              ativo: true,
            ),
          ],
        ),
      ),
    );
    expect(find.text('Painel do administrador'), findsOneWidget);
    await _tocar(tester, find.text('Usuários e perfis'));
    expect(find.text('Usuário fictício'), findsOneWidget);
    await _tocar(tester, find.byKey(const Key('usuarios-novo')));
    expect(find.byKey(const Key('novo-nome')), findsOneWidget);
    await _tocar(tester, find.text('Cancelar'));
    await _tocar(tester, find.byTooltip('Ações de Usuário fictício'));
    await _tocar(tester, find.text('Editar'));
    expect(find.byKey(const Key('editar-nome')), findsOneWidget);
    await _tocar(tester, find.text('Cancelar'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _tocar(tester, find.text('Relatórios'));
    expect(find.text('UC15'), findsOneWidget);
  });
}
