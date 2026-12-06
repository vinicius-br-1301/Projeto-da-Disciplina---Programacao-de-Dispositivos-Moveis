import '../entities/character.dart';
import '../entities/character_enums.dart';

abstract class CharacterRepositoryInterface {
  Future<List<Character>> listar({String? keyword});

  Future<Character> buscarPorId(CharacterType type, String id);

  Future<Character> criar(Character character);

  Future<Character> atualizar(Character character);

  Future<void> deletar(CharacterType type, String id);

  Future<Character> aplicarDano(CharacterType type, String id, int amount);

  Future<Character> curar(CharacterType type, String id, int amount);
}
