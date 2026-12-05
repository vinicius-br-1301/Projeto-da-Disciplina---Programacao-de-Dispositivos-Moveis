import '../entities/spell_slot.dart';

abstract class SpellSlotRepositoryInterface {
  Future<List<SpellSlot>> buscarTodos({int page = 0, int size = 50});
  Future<SpellSlot> buscarPorId(String id);
  Future<SpellSlot> criar(SpellSlot item);
  Future<SpellSlot> atualizar(String id, SpellSlot item);
  Future<void> deletar(String id);
  Future<void> gastarSlot(String id);
  Future<void> recuperar(String id);
}
