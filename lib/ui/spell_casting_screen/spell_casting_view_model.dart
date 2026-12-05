import '../../domain/entities/spell_casting.dart';
import '../../domain/repositories/spell_casting_repository_interface.dart';
import '../magic_widgets/magic_list_view_model.dart';

class SpellCastingViewModel extends MagicListViewModel<SpellCasting> {
  final SpellCastingRepositoryInterface _repository;
  SpellCastingViewModel(SpellCastingRepositoryInterface repository)
      : _repository = repository, super(repository.buscarTodos);

  Future<SpellCasting> buscarPorId(String id) => _repository.buscarPorId(id);
  Future<bool> salvar(SpellCasting item) => executarAcao(() async {
    if (item.id.isEmpty) {
      await _repository.criar(item);
    } else {
      await _repository.atualizar(item.id, item);
    }
  });
  Future<bool> deletar(String id) => executarAcao(() => _repository.deletar(id));
  Future<bool> conjurar(String id, String spellId, int nivelSlot) =>
      executarAcao(() => _repository.conjurar(id, spellId, nivelSlot));
  Future<bool> recuperarSlots(String id) =>
      executarAcao(() => _repository.recuperarSlots(id));
}
