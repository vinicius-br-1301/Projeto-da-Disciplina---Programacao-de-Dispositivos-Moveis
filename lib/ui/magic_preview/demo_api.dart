import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// Exclusivamente para o preview. Não substitui a API Spring Boot.
class DemoApi {
  int _counter = 100;
  final Map<String, List<Map<String, dynamic>>> _data = {
    'users': [{'id': 'user-1', 'nome': 'Mestre de exemplo', 'email': 'mestre@example.com', 'criadoEm': '2026-11-23T10:00:00'}],
    'spells': [
      {'id': 'spell-1', 'nome': 'Mísseis Mágicos', 'descricao': 'Projéteis mágicos atingem os alvos escolhidos.', 'level': 1, 'castTime': '1 ação', 'range': '36 m', 'duration': 'Instantânea', 'school': 'Evocação', 'components': 'V, S', 'indiceComplexidade': 0.35},
      {'id': 'spell-2', 'nome': 'Bola de Fogo', 'descricao': 'Uma explosão de fogo atinge a área escolhida.', 'level': 3, 'castTime': '1 ação', 'range': '45 m', 'duration': 'Instantânea', 'school': 'Evocação', 'components': 'V, S, M', 'indiceComplexidade': 0.75},
      {'id': 'spell-3', 'nome': 'Luz', 'descricao': 'Um objeto emite luz.', 'level': 0, 'castTime': '1 ação', 'range': 'Toque', 'duration': '1 hora', 'school': 'Evocação', 'components': 'V, M', 'indiceComplexidade': 0.1},
    ],
    'spellcastings': [{'id': 'casting-1', 'characterId': 'personagem-1', 'atributoConj': 'INTELIGENCIA', 'cdMagias': 14, 'bonusAtaqueMag': 6, 'idMagias': 'spell-1', 'magiasConhecidas': ['spell-1', 'spell-2', 'spell-3']}],
    'spellslots': [
      {'id': 'slot-1', 'nivel': 1, 'quantidadeAtual': 3, 'quantidadeMaxima': 4, 'spellCastingId': 'casting-1'},
      {'id': 'slot-2', 'nivel': 3, 'quantidadeAtual': 1, 'quantidadeMaxima': 2, 'spellCastingId': 'casting-1'},
    ],
  };
  late final http.Client client = MockClient(_handle);

  http.Response _response(int status, [Object? value]) => http.Response(
    value == null ? '' : jsonEncode(value), status, headers: {'content-type': 'application/json; charset=utf-8'});

  Future<http.Response> _handle(http.Request request) async {
    final parts = request.url.pathSegments;
    if (parts.isEmpty || !_data.containsKey(parts.first)) return _response(404);
    final collection = parts.first;
    final items = _data[collection]!;
    final id = parts.length > 1 ? parts[1] : null;
    final index = items.indexWhere((item) => item['id'] == id);
    final data = request.body.isEmpty ? <String, dynamic>{} : Map<String, dynamic>.from(jsonDecode(request.body) as Map);
    if (request.method == 'GET') {
      if (id != null) return index < 0 ? _response(404) : _response(200, items[index]);
      final page = int.tryParse(request.url.queryParameters['page'] ?? '') ?? 0;
      final size = int.tryParse(request.url.queryParameters['size'] ?? '') ?? 50;
      return _response(200, {'content': items.skip(page * size).take(size).toList()});
    }
    // Nunca armazenar senha, nem na demonstração.
    data.remove('senha');
    if (request.method == 'POST' && id == null) {
      final created = {...data, 'id': 'demo-${_counter++}', if (collection == 'users') 'criadoEm': DateTime.now().toIso8601String()};
      items.add(created); return _response(201, created);
    }
    if (index < 0) return _response(404);
    final item = items[index];
    if (request.method == 'PUT' && parts.length == 2) {
      items[index] = {...item, ...data, 'id': id}; return _response(200, items[index]);
    }
    if (request.method == 'DELETE' && parts.length == 2) {
      items.removeAt(index); return _response(204);
    }
    if (request.method == 'POST' && parts.length == 3) {
      final action = parts[2];
      if (collection == 'spellslots') {
        final atual = item['quantidadeAtual'] as int;
        if (action == 'gastar') {
          if (atual <= 0) return _response(400);
          item['quantidadeAtual'] = atual - 1;
        } else if (action == 'recuperar') {
          item['quantidadeAtual'] = item['quantidadeMaxima'];
        } else { return _response(404); }
        return _response(204);
      }
      if (collection == 'spellcastings') {
        final slots = _data['spellslots']!.where((s) => s['spellCastingId'] == id);
        if (action == 'recuperar-slots') {
          for (final slot in slots) { slot['quantidadeAtual'] = slot['quantidadeMaxima']; }
          return _response(204);
        }
        if (action == 'conjurar') {
          final spellId = data['spellId']; final level = data['nivelSlot'];
          final spells = _data['spells']!.where((s) => s['id'] == spellId);
          if (spells.isEmpty || !(item['magiasConhecidas'] as List).contains(spellId)) return _response(400);
          final spellLevel = spells.first['level'] as int;
          if (spellLevel == 0) return level == 0 ? _response(204) : _response(400);
          if (level is! int || level < spellLevel || level < 1 || level > 9) return _response(400);
          for (final slot in slots) {
            if (slot['nivel'] == level && (slot['quantidadeAtual'] as int) > 0) {
              slot['quantidadeAtual'] = (slot['quantidadeAtual'] as int) - 1;
              return _response(204);
            }
          }
          return _response(400);
        }
      }
    }
    return _response(404);
  }
}
