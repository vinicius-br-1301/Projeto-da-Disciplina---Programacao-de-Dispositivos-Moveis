// ignore_for_file: constant_identifier_names

T _enumByName<T extends Enum>(List<T> values, String? name, T fallback) {
  if (name == null) return fallback;
  for (final value in values) {
    if (value.name == name) return value;
  }
  return fallback;
}

T? _enumByNameOrNull<T extends Enum>(List<T> values, String? name) {
  if (name == null) return null;
  for (final value in values) {
    if (value.name == name) return value;
  }
  return null;
}

/// Tipo do personagem, alinhado ao `type` retornado por
/// `GET /api/v1/characters` e aos endpoints por subtipo.
enum CharacterType {
  MONSTER,
  NPC,
  PLAYER;

  String get label {
    switch (this) {
      case CharacterType.MONSTER:
        return 'Monstro';
      case CharacterType.NPC:
        return 'NPC';
      case CharacterType.PLAYER:
        return 'Jogador';
    }
  }

  /// Segmento usado na URL: `/api/v1/{endpoint}/{id}`.
  String get endpoint {
    switch (this) {
      case CharacterType.MONSTER:
        return 'monsters';
      case CharacterType.NPC:
        return 'npcs';
      case CharacterType.PLAYER:
        return 'player-characters';
    }
  }

  static CharacterType fromApi(String? value) {
    switch (value?.toUpperCase()) {
      case 'MONSTER':
        return CharacterType.MONSTER;
      case 'NPC':
        return CharacterType.NPC;
      case 'PLAYER':
      case 'PLAYER_CHARACTER':
        return CharacterType.PLAYER;
      default:
        return CharacterType.PLAYER;
    }
  }
}

/// Espelha `br.ifg.urt.shieldnoterpgbox.model.vo.Alignment`.
enum CharacterAlignment {
  LAWFUL_GOOD,
  NEUTRAL_GOOD,
  CHAOTIC_GOOD,
  LAWFUL_NEUTRAL,
  TRUE_NEUTRAL,
  CHAOTIC_NEUTRAL,
  LAWFUL_EVIL,
  NEUTRAL_EVIL,
  CHAOTIC_EVIL;

  String get label {
    switch (this) {
      case CharacterAlignment.LAWFUL_GOOD:
        return 'Leal e Bom';
      case CharacterAlignment.NEUTRAL_GOOD:
        return 'Neutro e Bom';
      case CharacterAlignment.CHAOTIC_GOOD:
        return 'Caótico e Bom';
      case CharacterAlignment.LAWFUL_NEUTRAL:
        return 'Leal e Neutro';
      case CharacterAlignment.TRUE_NEUTRAL:
        return 'Neutro Absoluto';
      case CharacterAlignment.CHAOTIC_NEUTRAL:
        return 'Caótico e Neutro';
      case CharacterAlignment.LAWFUL_EVIL:
        return 'Leal e Mau';
      case CharacterAlignment.NEUTRAL_EVIL:
        return 'Neutro e Mau';
      case CharacterAlignment.CHAOTIC_EVIL:
        return 'Caótico e Mau';
    }
  }

  static CharacterAlignment fromApi(String? name) =>
      _enumByName(values, name, CharacterAlignment.TRUE_NEUTRAL);
}

/// Espelha `br.ifg.urt.shieldnoterpgbox.model.vo.Size`.
enum CreatureSize {
  TINY,
  SMALL,
  MEDIUM,
  LARGE,
  HUGE,
  GARGANTUAN;

  String get label {
    switch (this) {
      case CreatureSize.TINY:
        return 'Minúsculo';
      case CreatureSize.SMALL:
        return 'Pequeno';
      case CreatureSize.MEDIUM:
        return 'Médio';
      case CreatureSize.LARGE:
        return 'Grande';
      case CreatureSize.HUGE:
        return 'Enorme';
      case CreatureSize.GARGANTUAN:
        return 'Colossal';
    }
  }

  static CreatureSize fromApi(String? name) =>
      _enumByName(values, name, CreatureSize.MEDIUM);

  static CreatureSize? tryFromApi(String? name) =>
      _enumByNameOrNull(values, name);
}

/// Espelha `br.ifg.urt.shieldnoterpgbox.model.vo.Ability`.
enum Ability {
  STRENGTH,
  DEXTERITY,
  CONSTITUTION,
  INTELLIGENCE,
  WISDOM,
  CHARISMA;

  String get label {
    switch (this) {
      case Ability.STRENGTH:
        return 'Força';
      case Ability.DEXTERITY:
        return 'Destreza';
      case Ability.CONSTITUTION:
        return 'Constituição';
      case Ability.INTELLIGENCE:
        return 'Inteligência';
      case Ability.WISDOM:
        return 'Sabedoria';
      case Ability.CHARISMA:
        return 'Carisma';
    }
  }

  static Ability? tryFromApi(String? name) => _enumByNameOrNull(values, name);
}

/// Espelha `br.ifg.urt.shieldnoterpgbox.model.vo.Skill`.
enum Skill {
  ATHLETICS,
  STEALTH,
  PERCEPTION,
  ARCANA,
  INTIMIDATION;

  String get label {
    switch (this) {
      case Skill.ATHLETICS:
        return 'Atletismo';
      case Skill.STEALTH:
        return 'Furtividade';
      case Skill.PERCEPTION:
        return 'Percepção';
      case Skill.ARCANA:
        return 'Arcanismo';
      case Skill.INTIMIDATION:
        return 'Intimidação';
    }
  }

  static Skill? tryFromApi(String? name) => _enumByNameOrNull(values, name);
}
