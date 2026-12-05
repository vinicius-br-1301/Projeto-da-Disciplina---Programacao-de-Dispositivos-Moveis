import '../../domain/entities/spell.dart';
import '../../domain/repositories/spell_repository_interface.dart';
import '../magic_widgets/magic_list_view_model.dart';

class SpellViewModel extends MagicListViewModel<Spell> {
  final SpellRepositoryInterface _repository;
  SpellViewModel(SpellRepositoryInterface repository)
      : _repository = repository, super(repository.buscarTodos);

  Future<Spell> buscarPorId(String id) => _repository.buscarPorId(id);
  Future<bool> salvar(Spell item) => executarAcao(() async {
    if (item.id.isEmpty) {
      await _repository.criar(item);
    } else {
      await _repository.atualizar(item.id, item);
    }
  });
  Future<bool> deletar(String id) => executarAcao(() => _repository.deletar(id));
}
