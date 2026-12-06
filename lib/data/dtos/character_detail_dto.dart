import '../../domain/entities/character.dart';
import '../../domain/entities/character_enums.dart';

/// Detalhe de `GET/POST/PUT /api/v1/{monsters|npcs|player-characters}`.
/// O corpo do Spring HATEOAS traz os campos no topo e um `_links`, que é
/// ignorado aqui.
class CharacterDetailDto {
  final Character entity;

  const CharacterDetailDto(this.entity);

  factory CharacterDetailDto.fromJson(
    Map<String, dynamic> json,
    CharacterType type,
  ) {
    return CharacterDetailDto(
      Character(
        id: json['id']?.toString() ?? '',
        type: type,
        name: json['name'] as String? ?? '',
        hitPoints: (json['hitPoints'] as num?)?.toInt() ?? 0,
        currentHitPoints: (json['currentHitPoints'] as num?)?.toInt() ?? 0,
        armorClass: (json['armorClass'] as num?)?.toInt() ?? 0,
        speed: json['speed'] as String? ?? '',
        alignment: CharacterAlignment.fromApi(json['alignment'] as String?),
        proficiencyBonus: (json['proficiencyBonus'] as num?)?.toInt() ?? 2,
        attributes: Atributos.fromJson(
          json['attributes'] is Map
              ? Map<String, dynamic>.from(json['attributes'] as Map)
              : null,
        ),
        skills: _parseSkills(json['skills']),
        savingThrows: _parseSavingThrows(json['savingThrows']),
        size: CreatureSize.tryFromApi(json['size'] as String?),
        monsterType: json['monsterType'] as String?,
        subtype: json['subtype'] as String?,
        challengeRating: (json['challengeRating'] as num?)?.toDouble(),
        xpBase: (json['xpBase'] as num?)?.toInt(),
        actions: (json['actions'] as List?)
                ?.map((item) => item.toString())
                .toList() ??
            const [],
        occupation: json['occupation'] as String?,
        description: json['description'] as String?,
        isHostile: json['isHostile'] as bool?,
        reward: json['reward'] as String?,
        race: json['race'] as String?,
        charClass: json['charClass'] as String?,
        subclass: json['subclass'] as String?,
        level: (json['level'] as num?)?.toInt(),
        money: (json['money'] as num?)?.toDouble(),
      ),
    );
  }

  Character toEntity() => entity;

  static Map<Skill, SkillInfo> _parseSkills(dynamic raw) {
    if (raw is! Map) return const {};
    final result = <Skill, SkillInfo>{};
    raw.forEach((key, value) {
      final skill = Skill.tryFromApi(key.toString());
      if (skill != null && value is Map) {
        result[skill] = SkillInfo.fromJson(Map<String, dynamic>.from(value));
      }
    });
    return result;
  }

  static Map<Ability, SaveInfo> _parseSavingThrows(dynamic raw) {
    if (raw is! Map) return const {};
    final result = <Ability, SaveInfo>{};
    raw.forEach((key, value) {
      final ability = Ability.tryFromApi(key.toString());
      if (ability != null && value is Map) {
        result[ability] = SaveInfo.fromJson(Map<String, dynamic>.from(value));
      }
    });
    return result;
  }
}
