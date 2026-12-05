import '../../domain/entities/user.dart';

class UserDto {
  final String id;
  final String nome;
  final String email;
  final DateTime? criadoEm;

  const UserDto({
    required this.id,
    required this.nome,
    required this.email,
    this.criadoEm,
  });

  factory UserDto.fromJson(Map<String, dynamic> json) {
    return UserDto(
      id: json['id']?.toString() ?? '',
      nome: json['nome']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      criadoEm: DateTime.tryParse(json['criadoEm']?.toString() ?? ''),
    );
  }

  factory UserDto.fromEntity(User entity) {
    return UserDto(
      id: entity.id,
      nome: entity.nome,
      email: entity.email,
      criadoEm: entity.criadoEm,
    );
  }

  // Contrato de escrita provisório: conferir os RequestDTOs Java.
  Map<String, dynamic> toRequestJson({String? senha}) {
    return {
      'nome': nome,
      'email': email,
      if (senha != null && senha.isNotEmpty) 'senha': senha,
    };
  }

  User toEntity() {
    return User(
      id: id,
      nome: nome,
      email: email,
      criadoEm: criadoEm,
    );
  }
}
