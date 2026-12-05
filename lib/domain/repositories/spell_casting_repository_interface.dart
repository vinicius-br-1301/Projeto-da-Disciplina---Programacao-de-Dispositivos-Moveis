import '../entities/spell_casting.dart';

abstract class SpellCastingRepositoryInterface {
  Future<List<SpellCasting>> buscarTodos({int page = 0, int size = 50});
  Future<SpellCasting> buscarPorId(String id);
  Future<SpellCasting> criar(SpellCasting item);
  Future<SpellCasting> atualizar(String id, SpellCasting item);
  Future<void> deletar(String id);
  Future<void> conjurar(String id, String spellId, int nivelSlot);
  Future<void> recuperarSlots(String id);
}
