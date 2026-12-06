import 'package:http/http.dart' as http;

import '../dtos/user_dto.dart';
import 'magic_http_service.dart';

class UserService {
  final MagicHttpService _http;
  final MagicHttpService _httpRegistrar;

  UserService({http.Client? client, String endpoint = '/api/users'})
    : _http = MagicHttpService(endpoint, client: client),
      _httpRegistrar = MagicHttpService('$endpoint/registrar', client: client);

  Future<List<UserDto>> buscarTodos({int page = 0, int size = 50}) async {
    final itens = await _http.listar(page: page, size: size);
    return itens.map(UserDto.fromJson).toList();
  }

  Future<UserDto> buscarPorId(String id) async =>
      UserDto.fromJson(await _http.buscar(id));

  Future<UserDto> criar(UserDto dto, {String? senha}) async => UserDto.fromJson(
    await _httpRegistrar.salvar(dto.toRequestJson(senha: senha)),
  );

  Future<UserDto> atualizar(String id, UserDto dto, {String? senha}) async =>
      UserDto.fromJson(
        await _http.salvar(dto.toRequestJson(senha: senha), id: id),
      );

  Future<void> deletar(String id) => _http.deletar(id);
}
