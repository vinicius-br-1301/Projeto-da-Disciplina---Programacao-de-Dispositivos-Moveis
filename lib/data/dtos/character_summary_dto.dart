import '../../domain/entities/character.dart';
import '../../domain/entities/character_enums.dart';

/// Item de `GET /api/v1/characters` (CharacterSummaryResponse).
class CharacterSummaryDto {
  final String id;
  final String name;
  final int hitPoints;
  final int armorClass;
  final String type;

  const CharacterSummaryDto({
    required this.id,
    required this.name,
    required this.hitPoints,
    required this.armorClass,
    required this.type,
  });

  factory CharacterSummaryDto.fromJson(Map<String, dynamic> json) {
    return CharacterSummaryDto(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      hitPoints: (json['hitPoints'] as num?)?.toInt() ?? 0,
      armorClass: (json['armorClass'] as num?)?.toInt() ?? 0,
      type: json['type'] as String? ?? 'PLAYER',
    );
  }

  Character toEntity() {
    return Character(
      id: id,
      type: CharacterType.fromApi(type),
      name: name,
      hitPoints: hitPoints,
      currentHitPoints: hitPoints,
      armorClass: armorClass,
      speed: '',
      alignment: CharacterAlignment.TRUE_NEUTRAL,
      proficiencyBonus: 2,
      attributes: Atributos.padrao,
    );
  }
}
