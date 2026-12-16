import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:toolrent_app/data/repositories/cliente_http_atendimento.dart';

void main() {
  final url = Uri.https('toolrent.example', '/api/clientes');

  test('preserva a requisição JSON usando o mesmo transporte', () async {
    final requisicoes = <http.Request>[];
    final cliente = ClienteHttpAtendimento(
      cliente: MockClient((request) async {
        requisicoes.add(request);
        return http.Response('{"ok":true}', 200);
      }),
    );
    addTearDown(cliente.close);

    final resposta = await cliente.post(
      url,
      headers: {'Authorization': 'Bearer ficticio'},
      body: '{"nome":"Cliente"}',
    );
    await cliente.get(url);

    expect(resposta.body, '{"ok":true}');
    expect(requisicoes.map((request) => request.method), ['POST', 'GET']);
    expect(requisicoes.first.body, '{"nome":"Cliente"}');
    expect(requisicoes.first.headers['Authorization'], 'Bearer ficticio');
    expect(requisicoes.first.url, url);
  });

  test('o prazo também interrompe a leitura após os cabeçalhos', () async {
    final cliente = ClienteHttpAtendimento(
      cliente: _RespostaPendente(),
      prazo: const Duration(milliseconds: 20),
    );
    addTearDown(cliente.close);
    await expectLater(
      cliente.get(url),
      throwsA(isA<http.RequestAbortedException>()),
    );
  });
}

class _RespostaPendente extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final abortavel = request as http.AbortableRequest;
    final stream = StreamController<List<int>>();
    unawaited(
      abortavel.abortTrigger!.then((_) {
        stream.addError(http.RequestAbortedException(request.url));
        return stream.close();
      }),
    );
    return http.StreamedResponse(stream.stream, 200);
  }
}
