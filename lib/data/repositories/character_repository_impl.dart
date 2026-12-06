import '../../domain/entities/character.dart';
import '../../domain/entities/character_enums.dart';
import '../../domain/repositories/character_repository_interface.dart';
import '../dtos/character_request_dto.dart';
import '../services/character_service.dart';

class CharacterRepositoryImpl implements CharacterRepositoryInterface {
  final CharacterService _service;

  CharacterRepositoryImpl(this._service);

  @override
  Future<List<Character>> listar({String? keyword}) async {
    final dtos = await _service.listar(keyword: keyword);
    return dtos.map((dto) => dto.toEntity()).toList();
  }

  @override
  Future<Character> buscarPorId(CharacterType type, String id) async {
    final dto = await _service.buscarPorId(type, id);
    return dto.toEntity();
  }

  @override
  Future<Character> criar(Character character) async {
    final dto = await _service.criar(
      character.type,
      CharacterRequestDto.fromEntity(character),
    );
    return dto.toEntity();
  }

  @override
  Future<Character> atualizar(Character character) async {
    final dto = await _service.atualizar(
      character.type,
      character.id,
      CharacterRequestDto.fromEntity(character),
    );
    return dto.toEntity();
  }

  @override
  Future<void> deletar(CharacterType type, String id) {
    return _service.deletar(type, id);
  }

  @override
  Future<Character> aplicarDano(
    CharacterType type,
    String id,
    int amount,
  ) async {
    final dto = await _service.aplicarDano(type, id, amount);
    return dto.toEntity();
  }

  @override
  Future<Character> curar(CharacterType type, String id, int amount) async {
    final dto = await _service.curar(type, id, amount);
    return dto.toEntity();
  }
}
