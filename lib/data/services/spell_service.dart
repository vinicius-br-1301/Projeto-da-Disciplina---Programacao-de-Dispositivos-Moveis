import 'package:http/http.dart' as http;

import '../dtos/spell_dto.dart';
import 'magic_http_service.dart';

class SpellService {
  final MagicHttpService _http;

  // Rota sugerida, não confirmada: pode ser substituída na construção.
  SpellService({http.Client? client, String endpoint = '/spells'})
      : _http = MagicHttpService(endpoint, client: client);

  Future<List<SpellDto>> buscarTodos({int page = 0, int size = 50}) async {
    final itens = await _http.listar(page: page, size: size);
    return itens.map(SpellDto.fromJson).toList();
  }

  Future<SpellDto> buscarPorId(String id) async =>
      SpellDto.fromJson(await _http.buscar(id));

  Future<SpellDto> criar(SpellDto dto) async =>
      SpellDto.fromJson(await _http.salvar(dto.toRequestJson()));

  Future<SpellDto> atualizar(String id, SpellDto dto) async =>
      SpellDto.fromJson(await _http.salvar(dto.toRequestJson(), id: id));

  Future<void> deletar(String id) => _http.deletar(id);
}
