import 'package:http/http.dart' as http;

import '../dtos/spell_casting_dto.dart';
import 'magic_http_service.dart';

class SpellCastingService {
  final MagicHttpService _http;

  // Rota sugerida, não confirmada: pode ser substituída na construção.
  SpellCastingService({http.Client? client, String endpoint = '/spellcastings'})
      : _http = MagicHttpService(endpoint, client: client);

  Future<List<SpellCastingDto>> buscarTodos({int page = 0, int size = 50}) async {
    final itens = await _http.listar(page: page, size: size);
    return itens.map(SpellCastingDto.fromJson).toList();
  }

  Future<SpellCastingDto> buscarPorId(String id) async =>
      SpellCastingDto.fromJson(await _http.buscar(id));

  Future<SpellCastingDto> criar(SpellCastingDto dto) async =>
      SpellCastingDto.fromJson(await _http.salvar(dto.toRequestJson()));

  Future<SpellCastingDto> atualizar(String id, SpellCastingDto dto) async =>
      SpellCastingDto.fromJson(await _http.salvar(dto.toRequestJson(), id: id));

  Future<void> deletar(String id) => _http.deletar(id);
  Future<void> conjurar(String id, String spellId, int nivelSlot) =>
      _http.acao(id, 'conjurar', {'spellId': spellId, 'nivelSlot': nivelSlot});
  Future<void> recuperarSlots(String id) => _http.acao(id, 'recuperar-slots');
}
