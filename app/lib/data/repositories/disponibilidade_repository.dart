import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/disponibilidade.dart';

/// UC05 — consulta de disponibilidade por período.
///
/// Única porta de rede do fluxo: a tela nunca chama HTTP direto.
abstract class DisponibilidadeRepository {
  Future<Disponibilidade> consultar({
    required String ferramentaId,
    required DateTime inicio,
    required DateTime fim,
  });
}

class DisponibilidadeException implements Exception {
  const DisponibilidadeException(this.mensagem);

  final String mensagem;
}

class ApiDisponibilidadeRepository implements DisponibilidadeRepository {
  ApiDisponibilidadeRepository({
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

  @override
  Future<Disponibilidade> consultar({
    required String ferramentaId,
    required DateTime inicio,
    required DateTime fim,
  }) async {
    final token = _tokenAtual();
    if (token == null) {
      throw const DisponibilidadeException('Sessão expirada. Entre novamente.');
    }
    final base = _baseUrlFixa ?? dotenv.maybeGet('API_BASE_URL');
    if (base == null || base.trim().isEmpty) {
      throw const DisponibilidadeException('Configure o endereço da API.');
    }

    // A API recebe timestamps ISO-8601 com fuso; o app envia em UTC.
    final uri = Uri.parse('$base/api/disponibilidade').replace(
      queryParameters: {
        'ferramentaId': ferramentaId,
        'inicio': inicio.toUtc().toIso8601String(),
        'fim': fim.toUtc().toIso8601String(),
      },
    );

    try {
      final resposta = await _cliente.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      if (resposta.statusCode == 401) {
        throw const DisponibilidadeException(
          'Sessão expirada. Entre novamente.',
        );
      }
      if (resposta.statusCode == 200) {
        return Disponibilidade.fromJson(
          jsonDecode(resposta.body) as Map<String, dynamic>,
        );
      }
      throw DisponibilidadeException(
        _mensagem(resposta.body) ??
            'Não foi possível consultar a disponibilidade.',
      );
    } on http.ClientException {
      throw const DisponibilidadeException(
        'Não foi possível conectar ao servidor. Tente novamente.',
      );
    }
  }

  String? _mensagem(String corpo) {
    try {
      final dados = jsonDecode(corpo) as Map<String, dynamic>;
      return dados['mensagem'] as String?;
    } on FormatException {
      return null;
    }
  }
}
