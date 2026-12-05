import '../../domain/entities/spell_slot.dart';
import '../../domain/repositories/spell_slot_repository_interface.dart';
import '../magic_widgets/magic_list_view_model.dart';

class SpellSlotViewModel extends MagicListViewModel<SpellSlot> {
  final SpellSlotRepositoryInterface _repository;
  SpellSlotViewModel(SpellSlotRepositoryInterface repository)
      : _repository = repository, super(repository.buscarTodos);

  Future<SpellSlot> buscarPorId(String id) => _repository.buscarPorId(id);
  Future<bool> salvar(SpellSlot item) => executarAcao(() async {
    if (item.id.isEmpty) {
      await _repository.criar(item);
    } else {
      await _repository.atualizar(item.id, item);
    }
  });
  Future<bool> deletar(String id) => executarAcao(() => _repository.deletar(id));
  Future<bool> gastarSlot(String id) => executarAcao(() => _repository.gastarSlot(id));
  Future<bool> recuperar(String id) => executarAcao(() => _repository.recuperar(id));
}
