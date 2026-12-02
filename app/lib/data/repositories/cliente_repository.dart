import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/cliente.dart';

abstract class ClienteRepository {
  Future<List<Cliente>> buscar(String termo);
  Future<Cliente> salvar({
    String? id,
    required String nome,
    required String documento,
    String? telefone,
    String? email,
    String? endereco,
  });
  Future<Cliente> inativar(String id);
}

class ClienteException implements Exception {
  const ClienteException(this.mensagem, {this.clienteExistente});
  final String mensagem;
  final Cliente? clienteExistente;
}

class ApiClienteRepository implements ClienteRepository {
  ApiClienteRepository({
    http.Client? cliente,
    String? Function()? tokenAtual,
    String? baseUrl,
  }) : _cliente = cliente ?? http.Client(),
       _tokenAtual = tokenAtual ?? _tokenDaSessao,
       _baseUrlFixa = baseUrl;

  final http.Client _cliente;
  final String? Function() _tokenAtual;
  final String? _baseUrlFixa;

  static String? _tokenDaSessao() =>
      Supabase.instance.client.auth.currentSession?.accessToken;

  Future<dynamic> _requisicao(
    String metodo,
    String caminho, {
    Map<String, String>? consulta,
    Map<String, Object?>? dados,
  }) async {
    final token = _tokenAtual();
    if (token == null) {
      throw const ClienteException('Sessão expirada. Entre novamente.');
    }
    final base = _baseUrlFixa ?? dotenv.maybeGet('API_BASE_URL');
    if (base == null || base.isEmpty) {
      throw const ClienteException('Configure o endereço da API.');
    }
    final uri = Uri.parse('$base$caminho').replace(queryParameters: consulta);
    final requisicao = http.Request(metodo, uri)
      ..headers.addAll({
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      });
    if (dados != null) requisicao.body = jsonEncode(dados);
    try {
      final resposta = await http.Response.fromStream(
        await _cliente.send(requisicao),
      );
      if (resposta.statusCode == 401) {
        throw const ClienteException('Sessão expirada. Entre novamente.');
      }
      dynamic corpo;
      try {
        corpo = jsonDecode(resposta.body);
      } on FormatException {
        throw const ClienteException(
          'O servidor retornou uma resposta inválida.',
        );
      }
      if (resposta.statusCode >= 200 && resposta.statusCode < 300) return corpo;
      final erro = corpo is Map<String, dynamic> ? corpo : <String, dynamic>{};
      final existente = erro['clienteExistente'];
      throw ClienteException(
        erro['mensagem'] as String? ?? 'Não foi possível concluir a operação.',
        clienteExistente: existente is Map<String, dynamic>
            ? Cliente.fromJson(existente)
            : null,
      );
    } on http.ClientException {
      throw const ClienteException('Não foi possível conectar ao servidor.');
    }
  }

  @override
  Future<List<Cliente>> buscar(String termo) async {
    final dados =
        await _requisicao('GET', '/api/clientes', consulta: {'busca': termo})
            as List<dynamic>;
    return dados
        .map((item) => Cliente.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Cliente> salvar({
    String? id,
    required String nome,
    required String documento,
    String? telefone,
    String? email,
    String? endereco,
  }) async {
    final dados = await _requisicao(
      id == null ? 'POST' : 'PUT',
      id == null ? '/api/clientes' : '/api/clientes/$id',
      dados: {
        'nome': nome,
        'documento': documento,
        'telefone': telefone,
        'email': email,
        'endereco': endereco,
      },
    );
    return Cliente.fromJson(dados as Map<String, dynamic>);
  }

  @override
  Future<Cliente> inativar(String id) async {
    final dados = await _requisicao('DELETE', '/api/clientes/$id');
    return Cliente.fromJson(dados as Map<String, dynamic>);
  }
}
