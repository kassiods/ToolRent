import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/categoria.dart';
import '../../domain/entities/ferramenta.dart';
import '../../domain/enums/situacao_ferramenta.dart';

abstract class CatalogoRepository {
  Future<List<Categoria>> listarCategorias();

  Future<Categoria> cadastrarCategoria({
    required String nome,
    String? descricao,
  });

  Future<Categoria> editarCategoria({
    required String id,
    required String nome,
    String? descricao,
  });

  Future<void> excluirCategoria(String id);

  Future<List<Ferramenta>> listarFerramentas();

  Future<Ferramenta> cadastrarFerramenta({
    required String codigo,
    required String nome,
    String? descricao,
    required String categoriaId,
    required String tarifaDiaria,
    required int quantidade,
  });

  Future<Ferramenta> editarFerramenta({
    required String id,
    required String codigo,
    required String nome,
    String? descricao,
    required String categoriaId,
    required String tarifaDiaria,
    required int quantidade,
  });

  Future<Ferramenta> inativarFerramenta(String id);
}

abstract class CatalogoException implements Exception {
  const CatalogoException(this.mensagem);

  final String mensagem;
}

class CatalogoPermissaoException extends CatalogoException {
  const CatalogoPermissaoException(super.mensagem);
}

class CatalogoDadosInvalidosException extends CatalogoException {
  const CatalogoDadosInvalidosException(super.mensagem);
}

class CatalogoNaoEncontradoException extends CatalogoException {
  const CatalogoNaoEncontradoException(super.mensagem);
}

class CatalogoConflitoException extends CatalogoException {
  const CatalogoConflitoException(super.mensagem);
}

class FalhaCatalogoConexaoException extends CatalogoException {
  const FalhaCatalogoConexaoException()
    : super('Não foi possível conectar ao servidor. Tente novamente.');
}

class ApiCatalogoRepository implements CatalogoRepository {
  ApiCatalogoRepository({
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
  Future<List<Categoria>> listarCategorias() {
    return _executar((base, headers) async {
      final resposta = await _cliente.get(
        Uri.parse('$base/api/categorias'),
        headers: headers,
      );
      if (resposta.statusCode == 200) {
        return (jsonDecode(resposta.body) as List<dynamic>)
            .map((item) => _lerCategoria(item as Map<String, dynamic>))
            .toList();
      }
      throw _erro(resposta);
    });
  }

  @override
  Future<Categoria> cadastrarCategoria({
    required String nome,
    String? descricao,
  }) {
    return _salvarCategoria('POST', '/api/categorias', {
      'nome': nome,
      'descricao': descricao,
    });
  }

  @override
  Future<Categoria> editarCategoria({
    required String id,
    required String nome,
    String? descricao,
  }) {
    return _salvarCategoria('PUT', '/api/categorias/$id', {
      'nome': nome,
      'descricao': descricao,
    });
  }

  Future<Categoria> _salvarCategoria(
    String metodo,
    String caminho,
    Map<String, Object?> dados,
  ) {
    return _executar((base, headers) async {
      final resposta = metodo == 'POST'
          ? await _cliente.post(
              Uri.parse('$base$caminho'),
              headers: headers,
              body: jsonEncode(dados),
            )
          : await _cliente.put(
              Uri.parse('$base$caminho'),
              headers: headers,
              body: jsonEncode(dados),
            );
      if (resposta.statusCode == (metodo == 'POST' ? 201 : 200)) {
        return _lerCategoria(jsonDecode(resposta.body) as Map<String, dynamic>);
      }
      throw _erro(resposta);
    });
  }

  @override
  Future<void> excluirCategoria(String id) {
    return _executar((base, headers) async {
      final resposta = await _cliente.delete(
        Uri.parse('$base/api/categorias/$id'),
        headers: headers,
      );
      if (resposta.statusCode != 204) throw _erro(resposta);
    });
  }

  @override
  Future<List<Ferramenta>> listarFerramentas() {
    return _executar((base, headers) async {
      final resposta = await _cliente.get(
        Uri.parse('$base/api/ferramentas'),
        headers: headers,
      );
      if (resposta.statusCode == 200) {
        return (jsonDecode(utf8.decode(resposta.bodyBytes)) as List<dynamic>)
            .map((item) => _lerFerramenta(item as Map<String, dynamic>))
            .toList();
      }
      throw _erro(resposta);
    });
  }

  @override
  Future<Ferramenta> cadastrarFerramenta({
    required String codigo,
    required String nome,
    String? descricao,
    required String categoriaId,
    required String tarifaDiaria,
    required int quantidade,
  }) {
    return _salvarFerramenta('POST', '/api/ferramentas', {
      'codigo': codigo,
      'nome': nome,
      'descricao': descricao,
      'categoriaId': categoriaId,
      'tarifaDiaria': tarifaDiaria,
      'quantidade': quantidade,
    });
  }

  @override
  Future<Ferramenta> editarFerramenta({
    required String id,
    required String codigo,
    required String nome,
    String? descricao,
    required String categoriaId,
    required String tarifaDiaria,
    required int quantidade,
  }) {
    return _salvarFerramenta('PUT', '/api/ferramentas/$id', {
      'codigo': codigo,
      'nome': nome,
      'descricao': descricao,
      'categoriaId': categoriaId,
      'tarifaDiaria': tarifaDiaria,
      'quantidade': quantidade,
    });
  }

  Future<Ferramenta> _salvarFerramenta(
    String metodo,
    String caminho,
    Map<String, Object?> dados,
  ) {
    return _executar((base, headers) async {
      final resposta = metodo == 'POST'
          ? await _cliente.post(
              Uri.parse('$base$caminho'),
              headers: headers,
              body: jsonEncode(dados),
            )
          : await _cliente.put(
              Uri.parse('$base$caminho'),
              headers: headers,
              body: jsonEncode(dados),
            );
      if (resposta.statusCode == (metodo == 'POST' ? 201 : 200)) {
        return _lerFerramenta(
          jsonDecode(resposta.body) as Map<String, dynamic>,
        );
      }
      throw _erro(resposta);
    });
  }

  @override
  Future<Ferramenta> inativarFerramenta(String id) {
    return _executar((base, headers) async {
      final resposta = await _cliente.delete(
        Uri.parse('$base/api/ferramentas/$id'),
        headers: headers,
      );
      if (resposta.statusCode == 200) {
        return _lerFerramenta(
          jsonDecode(resposta.body) as Map<String, dynamic>,
        );
      }
      throw _erro(resposta);
    });
  }

  Future<T> _executar<T>(
    Future<T> Function(String base, Map<String, String> headers) acao,
  ) async {
    final base = _baseUrlFixa ?? dotenv.maybeGet('API_BASE_URL');
    if (base == null || base.trim().isEmpty) {
      throw const FalhaCatalogoConexaoException();
    }
    final token = _tokenAtual();
    if (token == null) {
      throw const CatalogoPermissaoException(
        'Sessão expirada. Entre novamente.',
      );
    }
    try {
      return await acao(base, {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      });
    } on http.ClientException {
      throw const FalhaCatalogoConexaoException();
    }
  }

  Never _erro(http.Response resposta) {
    final mensagem = _lerMensagem(resposta.body);
    switch (resposta.statusCode) {
      case 400:
        throw CatalogoDadosInvalidosException(mensagem ?? 'Dados inválidos.');
      case 401:
        throw const CatalogoPermissaoException(
          'Sessão expirada. Entre novamente.',
        );
      case 403:
        throw CatalogoPermissaoException(mensagem ?? 'Acesso negado.');
      case 404:
        throw CatalogoNaoEncontradoException(
          mensagem ?? 'Registro não encontrado.',
        );
      case 409:
        throw CatalogoConflitoException(mensagem ?? 'Conflito no catálogo.');
      default:
        throw const FalhaCatalogoConexaoException();
    }
  }

  Categoria _lerCategoria(Map<String, dynamic> dados) => Categoria(
    id: dados['id'] as String,
    nome: dados['nome'] as String,
    descricao: dados['descricao'] as String?,
  );

  Ferramenta _lerFerramenta(Map<String, dynamic> dados) => Ferramenta(
    id: dados['id'] as String,
    codigo: dados['codigo'] as String,
    nome: dados['nome'] as String,
    descricao: dados['descricao'] as String?,
    categoria: _lerCategoria(dados['categoria'] as Map<String, dynamic>),
    tarifaDiaria: (dados['tarifaDiaria'] as num).toString(),
    quantidade: dados['quantidade'] as int,
    situacao: SituacaoFerramenta.fromApi(dados['situacao'] as String),
    ativo: dados['ativo'] as bool,
  );

  String? _lerMensagem(String corpo) {
    try {
      final dados = jsonDecode(corpo) as Map<String, dynamic>;
      return dados['mensagem'] as String?;
    } on FormatException {
      return null;
    }
  }
}
