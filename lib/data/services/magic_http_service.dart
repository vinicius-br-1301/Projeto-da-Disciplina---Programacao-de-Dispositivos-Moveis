import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';

// Exclusivo dos quatro módulos. Não altera o ApiConfig da equipe.
class MagicHttpService {
  final String endpoint;
  final http.Client? client;
  MagicHttpService(this.endpoint, {this.client});

  Uri _uri([String? id, String? acao]) => Uri.parse(
    '${ApiConfig.baseUrl}$endpoint'
    '${id == null ? '' : '/${Uri.encodeComponent(id)}'}'
    '${acao == null ? '' : '/$acao'}',
  );

  Future<http.Response> _enviar(String metodo, Uri uri, [Map<String, dynamic>? dados]) async {
    final request = http.Request(metodo, uri)..headers.addAll(ApiConfig.defaultHeaders);
    if (dados != null) request.body = jsonEncode(dados);
    final ownClient = client == null;
    final c = client ?? http.Client();
    try {
      final response = await (() async {
        return http.Response.fromStream(await c.send(request));
      })().timeout(const Duration(seconds: 15));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Falha na API (HTTP ${response.statusCode}).');
      }
      return response;
    } finally {
      if (ownClient) c.close();
    }
  }

  dynamic _json(http.Response response) => jsonDecode(utf8.decode(response.bodyBytes));
  Map<String, dynamic> _objeto(http.Response response) {
    final data = _json(response);
    if (data is! Map<String, dynamic>) throw const FormatException('Resposta de objeto inválida.');
    return data;
  }

  Future<List<Map<String, dynamic>>> listar({int page = 0, int size = 50}) async {
    final uri = _uri().replace(queryParameters: {'page': '$page', 'size': '$size'});
    final data = _json(await _enviar('GET', uri));
    dynamic itens = data;
    if (data is Map<String, dynamic>) itens = data['content'];
    if (itens is! List) throw const FormatException('Lista ou página content esperada.');
    return itens.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }
  Future<Map<String, dynamic>> buscar(String id) async => _objeto(await _enviar('GET', _uri(id)));
  Future<Map<String, dynamic>> salvar(Map<String, dynamic> dados, {String? id}) async =>
      _objeto(await _enviar(id == null ? 'POST' : 'PUT', _uri(id), dados));
  Future<void> deletar(String id) async { await _enviar('DELETE', _uri(id)); }
  // Verificar método, rota e formato dos comandos no Controller Java.
  Future<void> acao(String id, String acao, [Map<String, dynamic>? dados]) async {
    final response = await _enviar('POST', _uri(id, acao), dados);
    if (response.body.isNotEmpty && response.body.trim() == 'false') {
      throw Exception('A operação foi recusada pela API.');
    }
  }
}
