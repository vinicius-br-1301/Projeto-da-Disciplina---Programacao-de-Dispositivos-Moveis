import '../../domain/entities/character.dart';
import '../../domain/entities/character_enums.dart';

/// Constrói o corpo de `POST`/`PUT` no formato exato de cada record do
/// backend: `MonsterRequest`, `NPCRequest` e `PlayerCharacterRequest`.
class CharacterRequestDto {
  final Character character;

  const CharacterRequestDto(this.character);

  factory CharacterRequestDto.fromEntity(Character character) {
    return CharacterRequestDto(character);
  }

  Map<String, dynamic> toRequestJson() {
    final json = <String, dynamic>{
      'name': character.name,
      'hitPoints': character.hitPoints,
      'currentHitPoints': character.currentHitPoints,
      'armorClass': character.armorClass,
      'speed': character.speed,
      'alignment': character.alignment.name,
      'proficiencyBonus': character.proficiencyBonus,
      'attributes': character.attributes.toJson(),
      'skills': character.skillProficiencies.map((skill) => skill.name).toList(),
      'savingThrows':
          character.saveProficiencies.map((ability) => ability.name).toList(),
    };

    switch (character.type) {
      case CharacterType.MONSTER:
        json['size'] = (character.size ?? CreatureSize.MEDIUM).name;
        json['monsterType'] = character.monsterType ?? '';
        json['subtype'] = character.subtype;
        json['challengeRating'] = character.challengeRating;
        json['xpBase'] = character.xpBase;
        json['actions'] = character.actions;
        break;
      case CharacterType.NPC:
        json['occupation'] = character.occupation ?? '';
        json['description'] = character.description;
        json['isHostile'] = character.isHostile;
        json['reward'] = character.reward;
        break;
      case CharacterType.PLAYER:
        json['race'] = character.race ?? '';
        json['charClass'] = character.charClass ?? '';
        json['subclass'] = character.subclass;
        json['level'] = character.level;
        json['money'] = character.money;
        break;
    }

    return json;
  }
}
