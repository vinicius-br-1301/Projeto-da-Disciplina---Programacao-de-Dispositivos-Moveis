import '../entities/spell.dart';

abstract class SpellRepositoryInterface {
  Future<List<Spell>> buscarTodos({int page = 0, int size = 50});
  Future<Spell> buscarPorId(String id);
  Future<Spell> criar(Spell item);
  Future<Spell> atualizar(String id, Spell item);
  Future<void> deletar(String id);
}
