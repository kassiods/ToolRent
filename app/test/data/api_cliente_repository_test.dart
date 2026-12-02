import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:toolrent_app/data/repositories/cliente_repository.dart';

void main() {
  const cliente = {
    'id': 'demo-1',
    'nome': 'Cliente Fictício',
    'documento': 'DEMO-001',
    'ativo': true,
  };

  test('busca encaminha token e texto literal na query', () async {
    final repositorio = ApiClienteRepository(
      baseUrl: 'http://localhost',
      tokenAtual: () => 'token',
      cliente: MockClient((requisicao) async {
        expect(requisicao.headers['Authorization'], 'Bearer token');
        expect(requisicao.url.queryParameters['busca'], 'Nome & DEMO');
        return http.Response(jsonEncode([cliente]), 200);
      }),
    );
    expect((await repositorio.buscar('Nome & DEMO')).single.usuarioId, isNull);
  });

  test('409 preserva o cadastro existente para a tela abrir', () async {
    final repositorio = ApiClienteRepository(
      baseUrl: 'http://localhost',
      tokenAtual: () => 'token',
      cliente: MockClient(
        (requisicao) async => http.Response(
          jsonEncode({
            'mensagem': 'Documento duplicado',
            'clienteExistente': cliente,
          }),
          409,
        ),
      ),
    );
    await expectLater(
      repositorio.salvar(nome: 'Outro', documento: 'DEMO-001'),
      throwsA(
        isA<ClienteException>().having(
          (erro) => erro.clienteExistente?.id,
          'cadastro existente',
          'demo-1',
        ),
      ),
    );
  });

  test('sessão ausente e erros de conexão retornam mensagem', () async {
    final semSessao = ApiClienteRepository(
      baseUrl: 'http://localhost',
      tokenAtual: () => null,
    );
    await expectLater(semSessao.buscar(''), throwsA(isA<ClienteException>()));
    final semConexao = ApiClienteRepository(
      baseUrl: 'http://localhost',
      tokenAtual: () => 'token',
      cliente: MockClient((_) async => throw http.ClientException('offline')),
    );
    await expectLater(semConexao.buscar(''), throwsA(isA<ClienteException>()));
  });
}
