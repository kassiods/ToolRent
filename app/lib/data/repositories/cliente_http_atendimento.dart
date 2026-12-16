import 'dart:async';

import 'package:http/http.dart' as http;

/// Uma conexão reutilizável para os repositórios do painel. O prazo cobre a
/// resposta inteira, inclusive quando o servidor já enviou os cabeçalhos.
class ClienteHttpAtendimento extends http.BaseClient {
  ClienteHttpAtendimento({
    http.Client? cliente,
    this.prazo = const Duration(seconds: 15),
  }) : _cliente = cliente ?? http.Client();

  final http.Client _cliente;
  final Duration prazo;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (request is! http.Request) {
      throw ArgumentError.value(request, 'request', 'Use uma requisição JSON.');
    }
    final abortar = Completer<void>();
    final timer = Timer(prazo, abortar.complete);
    final requisicao =
        http.AbortableRequest(
            request.method,
            request.url,
            abortTrigger: abortar.future,
          )
          ..headers.addAll(request.headers)
          ..bodyBytes = request.bodyBytes
          ..followRedirects = request.followRedirects
          ..maxRedirects = request.maxRedirects
          ..persistentConnection = request.persistentConnection;
    try {
      final resposta = await _cliente.send(requisicao);
      return http.StreamedResponse(
        _acompanharCorpo(resposta.stream, timer),
        resposta.statusCode,
        contentLength: resposta.contentLength,
        headers: resposta.headers,
        request: request,
        isRedirect: resposta.isRedirect,
        persistentConnection: resposta.persistentConnection,
        reasonPhrase: resposta.reasonPhrase,
      );
    } catch (_) {
      timer.cancel();
      rethrow;
    }
  }

  Stream<List<int>> _acompanharCorpo(
    Stream<List<int>> corpo,
    Timer timer,
  ) async* {
    try {
      yield* corpo;
    } finally {
      timer.cancel();
    }
  }

  @override
  void close() => _cliente.close();
}
