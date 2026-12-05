import '../../domain/entities/spell_casting.dart';
import '../../domain/repositories/spell_casting_repository_interface.dart';
import '../dtos/spell_casting_dto.dart';
import '../services/spell_casting_service.dart';

class SpellCastingRepositoryImpl implements SpellCastingRepositoryInterface {
  final SpellCastingService _service;
  SpellCastingRepositoryImpl(this._service);

  @override
  Future<List<SpellCasting>> buscarTodos({int page = 0, int size = 50}) async {
    final dtos = await _service.buscarTodos(page: page, size: size);
    return dtos.map((dto) => dto.toEntity()).toList();
  }
  @override
  Future<SpellCasting> buscarPorId(String id) async =>
      (await _service.buscarPorId(id)).toEntity();
  @override
  Future<SpellCasting> criar(SpellCasting item) async =>
      (await _service.criar(SpellCastingDto.fromEntity(item))).toEntity();
  @override
  Future<SpellCasting> atualizar(String id, SpellCasting item) async =>
      (await _service.atualizar(id, SpellCastingDto.fromEntity(item))).toEntity();
  @override
  Future<void> deletar(String id) => _service.deletar(id);
  @override
  Future<void> conjurar(String id, String spellId, int nivelSlot) =>
      _service.conjurar(id, spellId, nivelSlot);
  @override
  Future<void> recuperarSlots(String id) => _service.recuperarSlots(id);
}
