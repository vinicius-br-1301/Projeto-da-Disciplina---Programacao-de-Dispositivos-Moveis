import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository_interface.dart';
import '../magic_widgets/magic_list_view_model.dart';

class UserViewModel extends MagicListViewModel<User> {
  final UserRepositoryInterface _repository;
  UserViewModel(UserRepositoryInterface repository)
      : _repository = repository, super(repository.buscarTodos);

  Future<User> buscarPorId(String id) => _repository.buscarPorId(id);
  Future<bool> salvar(User item, {String? senha}) => executarAcao(() async {
    if (item.id.isEmpty) {
      await _repository.criar(item, senha: senha);
    } else {
      await _repository.atualizar(item.id, item, senha: senha);
    }
  });
  Future<bool> deletar(String id) => executarAcao(() => _repository.deletar(id));
}
