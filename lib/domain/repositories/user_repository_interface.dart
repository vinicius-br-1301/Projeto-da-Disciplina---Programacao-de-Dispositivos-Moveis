import '../entities/user.dart';

abstract class UserRepositoryInterface {
  Future<List<User>> buscarTodos({int page = 0, int size = 50});
  Future<User> buscarPorId(String id);
  Future<User> criar(User item, {String? senha});
  Future<User> atualizar(String id, User item, {String? senha});
  Future<void> deletar(String id);
}
