import '../../domain/entities/spell.dart';
import '../../domain/repositories/spell_repository_interface.dart';
import '../dtos/spell_dto.dart';
import '../services/spell_service.dart';

class SpellRepositoryImpl implements SpellRepositoryInterface {
  final SpellService _service;
  SpellRepositoryImpl(this._service);

  @override
  Future<List<Spell>> buscarTodos({int page = 0, int size = 50}) async {
    final dtos = await _service.buscarTodos(page: page, size: size);
    return dtos.map((dto) => dto.toEntity()).toList();
  }
  @override
  Future<Spell> buscarPorId(String id) async =>
      (await _service.buscarPorId(id)).toEntity();
  @override
  Future<Spell> criar(Spell item) async =>
      (await _service.criar(SpellDto.fromEntity(item))).toEntity();
  @override
  Future<Spell> atualizar(String id, Spell item) async =>
      (await _service.atualizar(id, SpellDto.fromEntity(item))).toEntity();
  @override
  Future<void> deletar(String id) => _service.deletar(id);
}
