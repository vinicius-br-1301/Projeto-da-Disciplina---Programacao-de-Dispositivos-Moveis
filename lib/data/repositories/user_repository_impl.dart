import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository_interface.dart';
import '../dtos/user_dto.dart';
import '../services/user_service.dart';

class UserRepositoryImpl implements UserRepositoryInterface {
  final UserService _service;
  UserRepositoryImpl(this._service);

  @override
  Future<List<User>> buscarTodos({int page = 0, int size = 50}) async {
    final dtos = await _service.buscarTodos(page: page, size: size);
    return dtos.map((dto) => dto.toEntity()).toList();
  }
  @override
  Future<User> buscarPorId(String id) async =>
      (await _service.buscarPorId(id)).toEntity();
  @override
  Future<User> criar(User item, {String? senha}) async =>
      (await _service.criar(UserDto.fromEntity(item), senha: senha)).toEntity();
  @override
  Future<User> atualizar(String id, User item, {String? senha}) async =>
      (await _service.atualizar(id, UserDto.fromEntity(item), senha: senha)).toEntity();
  @override
  Future<void> deletar(String id) => _service.deletar(id);
}
