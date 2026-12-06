import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/entities/character_enums.dart';
import '../dtos/character_detail_dto.dart';
import '../dtos/character_request_dto.dart';
import '../dtos/character_summary_dto.dart';
import 'api_config.dart';

class CharacterApiException implements Exception {
  final String message;
  final String? details;
  final int? statusCode;

  const CharacterApiException(this.message, {this.details, this.statusCode});

  @override
  String toString() {
    final detalhes = details?.trim();
    if (detalhes != null && detalhes.isNotEmpty && detalhes != message) {
      return '$message\n$detalhes';
    }
    return message;
  }
}

class CharacterService {
  final http.Client _client;
  final bool _ownClient;
  final Duration timeout;

  CharacterService({
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client(),
       _ownClient = client == null;

  static const String _prefixo = '/api/v1';

  String get _base => '${ApiConfig.baseUrl}$_prefixo';

  Map<String, String> get _headers => {
    ...ApiConfig.defaultHeaders,
    'Accept': 'application/json',
  };

  String _endpoint(CharacterType type) => '$_base/${type.endpoint}';

  Uri _uriComId(CharacterType type, String id) =>
      Uri.parse('${_endpoint(type)}/${Uri.encodeComponent(id)}');

  void dispose() {
    if (_ownClient) _client.close();
  }

  Future<List<CharacterSummaryDto>> listar({String? keyword}) async {
    final termo = keyword?.trim() ?? '';
    final uri = termo.isEmpty
        ? Uri.parse('$_base/characters')
        : Uri.parse('$_base/characters/search')
              .replace(queryParameters: {'keyword': termo});

    final response = await _enviar(() => _client.get(uri, headers: _headers));

    if (response.statusCode == 200) {
      final decoded = _decodificarJson(response);
      if (decoded is! List) {
        throw CharacterApiException(
          'Formato de resposta inesperado ao listar personagens.',
          statusCode: response.statusCode,
        );
      }

      return decoded.map((item) {
        if (item is! Map) {
          throw CharacterApiException(
            'Item inválido recebido ao listar personagens.',
            statusCode: response.statusCode,
          );
        }
        return CharacterSummaryDto.fromJson(Map<String, dynamic>.from(item));
      }).toList();
    }

    throw _erroResposta('listar personagens', response);
  }

  Future<CharacterDetailDto> buscarPorId(CharacterType type, String id) async {
    final response = await _enviar(
      () => _client.get(_uriComId(type, id), headers: _headers),
    );

    if (response.statusCode == 200) {
      return CharacterDetailDto.fromJson(_decodificarObjeto(response), type);
    }

    throw _erroResposta('buscar personagem', response);
  }

  Future<CharacterDetailDto> criar(
    CharacterType type,
    CharacterRequestDto dto,
  ) async {
    final response = await _enviar(
      () => _client.post(
        Uri.parse(_endpoint(type)),
        headers: _headers,
        body: jsonEncode(dto.toRequestJson()),
      ),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return CharacterDetailDto.fromJson(_decodificarObjeto(response), type);
    }

    throw _erroResposta('criar personagem', response);
  }

  Future<CharacterDetailDto> atualizar(
    CharacterType type,
    String id,
    CharacterRequestDto dto,
  ) async {
    final response = await _enviar(
      () => _client.put(
        _uriComId(type, id),
        headers: _headers,
        body: jsonEncode(dto.toRequestJson()),
      ),
    );

    if (response.statusCode == 200) {
      return CharacterDetailDto.fromJson(_decodificarObjeto(response), type);
    }

    throw _erroResposta('atualizar personagem', response);
  }

  Future<void> deletar(CharacterType type, String id) async {
    final response = await _enviar(
      () => _client.delete(_uriComId(type, id), headers: _headers),
    );

    if (response.statusCode != 204 && response.statusCode != 200) {
      throw _erroResposta('remover personagem', response);
    }
  }

  Future<CharacterDetailDto> aplicarDano(
    CharacterType type,
    String id,
    int amount,
  ) {
    return _executarAcao(type, id, 'damage', amount);
  }

  Future<CharacterDetailDto> curar(CharacterType type, String id, int amount) {
    return _executarAcao(type, id, 'heal', amount);
  }

  Future<CharacterDetailDto> _executarAcao(
    CharacterType type,
    String id,
    String acao,
    int amount,
  ) async {
    final uri = Uri.parse('${_endpoint(type)}/${Uri.encodeComponent(id)}/$acao')
        .replace(queryParameters: {'amount': amount.toString()});

    final response = await _enviar(() => _client.post(uri, headers: _headers));

    if (response.statusCode == 200) {
      return CharacterDetailDto.fromJson(_decodificarObjeto(response), type);
    }

    throw _erroResposta(
      acao == 'damage' ? 'aplicar dano' : 'curar personagem',
      response,
    );
  }

  Future<http.Response> _enviar(Future<http.Response> Function() acao) async {
    try {
      return await acao().timeout(timeout);
    } on TimeoutException {
      throw const CharacterApiException(
        'Tempo de conexão esgotado. Verifique se o servidor está ativo.',
      );
    } on http.ClientException catch (e) {
      throw CharacterApiException(
        'Não foi possível conectar ao servidor. '
        'Verifique sua conexão e se a API está em execução.',
        details: e.message,
      );
    } on CharacterApiException {
      rethrow;
    } on FormatException catch (e) {
      throw CharacterApiException(
        'A resposta da API não pôde ser interpretada.',
        details: e.message,
      );
    } catch (e) {
      throw CharacterApiException(
        'Falha inesperada na comunicação com o servidor.',
        details: e.toString(),
      );
    }
  }

  String _corpoDaResposta(http.Response response) {
    try {
      return utf8.decode(response.bodyBytes);
    } on FormatException {
      return latin1.decode(response.bodyBytes);
    }
  }

  dynamic _decodificarJson(http.Response response) {
    final corpo = _corpoDaResposta(response).trim();
    if (corpo.isEmpty) {
      throw CharacterApiException(
        'A API retornou uma resposta vazia.',
        statusCode: response.statusCode,
      );
    }

    try {
      return jsonDecode(corpo);
    } on FormatException {
      throw CharacterApiException(
        'A resposta da API não é um JSON válido.',
        statusCode: response.statusCode,
      );
    }
  }

  Map<String, dynamic> _decodificarObjeto(http.Response response) {
    final decoded = _decodificarJson(response);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) return Map<String, dynamic>.from(decoded);

    throw CharacterApiException(
      'Formato de resposta inesperado da API.',
      statusCode: response.statusCode,
    );
  }

  CharacterApiException _erroResposta(String acao, http.Response response) {
    return CharacterApiException(
      'Erro ao $acao (HTTP ${response.statusCode}).',
      details: _mensagemErro(response),
      statusCode: response.statusCode,
    );
  }

  String _mensagemErro(http.Response response) {
    final corpo = _corpoDaResposta(response).trim();
    if (corpo.isEmpty) return 'A API não retornou detalhes do erro.';

    dynamic body;
    try {
      body = jsonDecode(corpo);
    } catch (_) {
      return corpo;
    }

    if (body is Map) {
      final partes = <String>[];
      final message = body['message']?.toString();
      final details = body['details']?.toString();

      if (message != null && message.trim().isNotEmpty) {
        partes.add(message.trim());
      }
      if (details != null && details.trim().isNotEmpty) {
        partes.add(details.trim());
      }

      final fieldErrors = body['fieldErrors'];
      if (fieldErrors is Map && fieldErrors.isNotEmpty) {
        partes.add(
          fieldErrors.entries
              .map((entry) => '${entry.key}: ${entry.value}')
              .join('\n'),
        );
      }

      if (partes.isNotEmpty) {
        return partes.toSet().join('\n');
      }
    }

    return corpo;
  }
}
