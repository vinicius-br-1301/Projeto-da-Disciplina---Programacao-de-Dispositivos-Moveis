import 'package:http/http.dart' as http;

import '../dtos/spell_slot_dto.dart';
import 'magic_http_service.dart';

class SpellSlotService {
  final MagicHttpService _http;

  // Rota sugerida, não confirmada: pode ser substituída na construção.
  SpellSlotService({http.Client? client, String endpoint = '/spellslots'})
      : _http = MagicHttpService(endpoint, client: client);

  Future<List<SpellSlotDto>> buscarTodos({int page = 0, int size = 50}) async {
    final itens = await _http.listar(page: page, size: size);
    return itens.map(SpellSlotDto.fromJson).toList();
  }

  Future<SpellSlotDto> buscarPorId(String id) async =>
      SpellSlotDto.fromJson(await _http.buscar(id));

  Future<SpellSlotDto> criar(SpellSlotDto dto) async =>
      SpellSlotDto.fromJson(await _http.salvar(dto.toRequestJson()));

  Future<SpellSlotDto> atualizar(String id, SpellSlotDto dto) async =>
      SpellSlotDto.fromJson(await _http.salvar(dto.toRequestJson(), id: id));

  Future<void> deletar(String id) => _http.deletar(id);
  Future<void> gastarSlot(String id) => _http.acao(id, 'gastar');
  Future<void> recuperar(String id) => _http.acao(id, 'recuperar');
}
