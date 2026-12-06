import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';

typedef JsonMap = Map<String, dynamic>;

class MagicHttpService {
  final String endpoint;
  final http.Client? client;

  MagicHttpService(this.endpoint, {this.client});

  Uri _uri([String? id, String? acao]) => Uri.parse(
    '${ApiConfig.baseUrl}$endpoint'
    '${id == null ? '' : '/${Uri.encodeComponent(id)}'}'
    '${acao == null ? '' : '/$acao'}',
  );

  Future<http.Response> _enviar(
    String metodo,
    Uri uri, [
    JsonMap? dados,
  ]) async {
    final request = http.Request(metodo, uri)
      ..headers.addAll(ApiConfig.defaultHeaders);
    if (dados != null) request.body = jsonEncode(dados);

    final ownClient = client == null;
    final c = client ?? http.Client();
    try {
      final response = await (() async {
        return http.Response.fromStream(await c.send(request));
      })().timeout(const Duration(seconds: 15));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final detalhe = utf8
            .decode(response.bodyBytes, allowMalformed: true)
            .trim();
        throw Exception(
          'Falha na API (HTTP ${response.statusCode})'
          '${detalhe.isEmpty ? '.' : ': $detalhe'}',
        );
      }
      return response;
    } finally {
      if (ownClient) c.close();
    }
  }

  dynamic _json(http.Response response) =>
      jsonDecode(utf8.decode(response.bodyBytes));

  JsonMap _objeto(http.Response response) {
    final data = _json(response);
    if (data is! JsonMap) {
      throw const FormatException('Resposta de objeto inválida.');
    }
    return data;
  }

  Future<List<JsonMap>> listar({int page = 0, int size = 50}) async {
    final uri = _uri().replace(
      queryParameters: {'page': '$page', 'size': '$size'},
    );
    final data = _json(await _enviar('GET', uri));
    dynamic itens = data;

    if (data is JsonMap) {
      if (data['content'] is List) {
        itens = data['content'];
      } else if (data['_embedded'] is Map) {
        final embedded = data['_embedded'] as Map;
        itens = embedded.values.firstWhere(
          (v) => v is List,
          orElse: () => const [],
        );
      } else if (data.containsKey('_links') || data.isEmpty) {
        // CollectionModel vazio do Spring HATEOAS não envia "_embedded".
        itens = const [];
      }
    }

    if (itens is! List) {
      throw const FormatException('Lista ou página content esperada.');
    }
    return itens.map((item) => JsonMap.from(item as Map)).toList();
  }

  Future<JsonMap> buscar(String id) async =>
      _objeto(await _enviar('GET', _uri(id)));

  Future<JsonMap> salvar(JsonMap dados, {String? id}) async =>
      _objeto(await _enviar(id == null ? 'POST' : 'PUT', _uri(id), dados));

  Future<void> deletar(String id) async {
    await _enviar('DELETE', _uri(id));
  }

  Future<void> acao(String id, String acao, [JsonMap? dados]) async {
    final response = await _enviar('POST', _uri(id, acao), dados);
    if (response.body.isNotEmpty && response.body.trim() == 'false') {
      throw Exception('A operação foi recusada pela API.');
    }
  }
}
