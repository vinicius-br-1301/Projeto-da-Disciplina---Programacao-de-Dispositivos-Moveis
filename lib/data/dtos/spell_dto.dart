import '../../domain/entities/spell.dart';

class SpellDto {
  final String id;
  final String nome;
  final String descricao;
  final int level;
  final String castTime;
  final String range;
  final String duration;
  final String school;
  final String components;
  final double? indiceComplexidade;

  const SpellDto({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.level,
    required this.castTime,
    required this.range,
    required this.duration,
    required this.school,
    required this.components,
    this.indiceComplexidade,
  });

  factory SpellDto.fromJson(Map<String, dynamic> json) {
    return SpellDto(
      id: json['id']?.toString() ?? '',
      nome: json['nome']?.toString() ?? '',
      descricao: json['descricao']?.toString() ?? '',
      level: (json['level'] as num?)?.toInt() ?? 0,
      castTime: json['castTime']?.toString() ?? '',
      range: json['range']?.toString() ?? '',
      duration: json['duration']?.toString() ?? '',
      school: json['school']?.toString() ?? '',
      components: json['components']?.toString() ?? '',
      indiceComplexidade: (json['indiceComplexidade'] as num?)?.toDouble(),
    );
  }

  factory SpellDto.fromEntity(Spell entity) {
    return SpellDto(
      id: entity.id,
      nome: entity.nome,
      descricao: entity.descricao,
      level: entity.level,
      castTime: entity.castTime,
      range: entity.range,
      duration: entity.duration,
      school: entity.school,
      components: entity.components,
      indiceComplexidade: entity.indiceComplexidade,
    );
  }

  // Contrato de escrita provisório: conferir os RequestDTOs Java.
  Map<String, dynamic> toRequestJson() {
    return {
      'nome': nome,
      'descricao': descricao,
      'level': level,
      'castTime': castTime,
      'range': range,
      'duration': duration,
      'school': school,
      'components': components,
    };
  }

  Spell toEntity() {
    return Spell(
      id: id,
      nome: nome,
      descricao: descricao,
      level: level,
      castTime: castTime,
      range: range,
      duration: duration,
      school: school,
      components: components,
      indiceComplexidade: indiceComplexidade,
    );
  }
}
