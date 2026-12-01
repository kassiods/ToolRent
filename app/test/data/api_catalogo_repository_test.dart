import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:toolrent_app/data/repositories/catalogo_repository.dart';

void main() {
  const base = 'https://api.teste';
  const token = 'jwt-de-teste';

  http.Response resposta(int status, Object dados) => http.Response(
    jsonEncode(dados),
    status,
    headers: {'content-type': 'application/json'},
  );

  ApiCatalogoRepository repositorio(MockClient cliente) =>
      ApiCatalogoRepository(
        cliente: cliente,
        tokenAtual: () => token,
        baseUrl: base,
      );

  test('lista ferramentas autenticada e preserva tarifa como texto', () async {
    late http.Request capturada;
    final cliente = MockClient((request) async {
      capturada = request;
      return resposta(200, [
        {
          'id': 'tool-1',
          'codigo': 'FUR-01',
          'nome': 'Furadeira',
          'categoria': {'id': 'cat-1', 'nome': 'Elétricas'},
          'tarifaDiaria': 25.50,
          'quantidade': 2,
          'situacao': 'DISPONIVEL',
          'ativo': true,
        },
      ]);
    });

    final ferramentas = await repositorio(cliente).listarFerramentas();

    expect(capturada.url.toString(), '$base/api/ferramentas');
    expect(capturada.headers['Authorization'], 'Bearer $token');
    expect(ferramentas.single.tarifaDiaria, '25.5');
    expect(ferramentas.single.categoria.nome, 'Elétricas');
  });

  test('envia tarifa como string decimal e lê a ferramenta criada', () async {
    late http.Request capturada;
    final cliente = MockClient((request) async {
      capturada = request;
      return resposta(201, {
        'id': 'tool-1',
        'codigo': 'FUR-01',
        'nome': 'Furadeira',
        'categoria': {'id': 'cat-1', 'nome': 'Elétricas'},
        'tarifaDiaria': 25.50,
        'quantidade': 2,
        'situacao': 'DISPONIVEL',
        'ativo': true,
      });
    });

    final ferramenta = await repositorio(cliente).cadastrarFerramenta(
      codigo: 'FUR-01',
      nome: 'Furadeira',
      categoriaId: 'cat-1',
      tarifaDiaria: '25.50',
      quantidade: 2,
    );

    final corpo = jsonDecode(capturada.body) as Map<String, dynamic>;
    expect(capturada.method, 'POST');
    expect(corpo['tarifaDiaria'], '25.50');
    expect(ferramenta.ativo, isTrue);
  });

  test('conflito de código vira erro com mensagem da API', () async {
    final cliente = MockClient(
      (_) async => resposta(409, {
        'mensagem': 'Já existe uma ferramenta com o código informado',
      }),
    );

    await expectLater(
      () => repositorio(cliente).cadastrarFerramenta(
        codigo: 'FUR-01',
        nome: 'Furadeira',
        categoriaId: 'cat-1',
        tarifaDiaria: '25.50',
        quantidade: 1,
      ),
      throwsA(
        isA<CatalogoConflitoException>().having(
          (erro) => erro.mensagem,
          'mensagem',
          contains('código'),
        ),
      ),
    );
  });
}
