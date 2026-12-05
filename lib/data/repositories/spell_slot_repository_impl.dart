import '../../domain/entities/spell_slot.dart';
import '../../domain/repositories/spell_slot_repository_interface.dart';
import '../dtos/spell_slot_dto.dart';
import '../services/spell_slot_service.dart';

class SpellSlotRepositoryImpl implements SpellSlotRepositoryInterface {
  final SpellSlotService _service;
  SpellSlotRepositoryImpl(this._service);

  @override
  Future<List<SpellSlot>> buscarTodos({int page = 0, int size = 50}) async {
    final dtos = await _service.buscarTodos(page: page, size: size);
    return dtos.map((dto) => dto.toEntity()).toList();
  }
  @override
  Future<SpellSlot> buscarPorId(String id) async =>
      (await _service.buscarPorId(id)).toEntity();
  @override
  Future<SpellSlot> criar(SpellSlot item) async =>
      (await _service.criar(SpellSlotDto.fromEntity(item))).toEntity();
  @override
  Future<SpellSlot> atualizar(String id, SpellSlot item) async =>
      (await _service.atualizar(id, SpellSlotDto.fromEntity(item))).toEntity();
  @override
  Future<void> deletar(String id) => _service.deletar(id);
  @override
  Future<void> gastarSlot(String id) => _service.gastarSlot(id);
  @override
  Future<void> recuperar(String id) => _service.recuperar(id);
}
