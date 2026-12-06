import 'character_enums.dart';

/// Valores de proficiência calculados pela API para uma perícia.
class SkillInfo {
  final int value;
  final bool proficient;

  const SkillInfo({required this.value, required this.proficient});

  factory SkillInfo.fromJson(Map<String, dynamic> json) {
    return SkillInfo(
      value: (json['value'] as num?)?.toInt() ?? 0,
      proficient: json['proficient'] as bool? ?? false,
    );
  }
}

/// Valores de proficiência calculados pela API para um teste de resistência.
class SaveInfo {
  final int value;
  final bool proficient;

  const SaveInfo({required this.value, required this.proficient});

  factory SaveInfo.fromJson(Map<String, dynamic> json) {
    return SaveInfo(
      value: (json['value'] as num?)?.toInt() ?? 0,
      proficient: json['proficient'] as bool? ?? false,
    );
  }
}

/// Atributos base (força, destreza, ...), espelhando `Atributo` da API.
class Atributos {
  final int forca;
  final int destreza;
  final int constituicao;
  final int inteligencia;
  final int sabedoria;
  final int carisma;

  const Atributos({
    required this.forca,
    required this.destreza,
    required this.constituicao,
    required this.inteligencia,
    required this.sabedoria,
    required this.carisma,
  });

  static const Atributos padrao = Atributos(
    forca: 10,
    destreza: 10,
    constituicao: 10,
    inteligencia: 10,
    sabedoria: 10,
    carisma: 10,
  );

  int score(Ability ability) {
    switch (ability) {
      case Ability.STRENGTH:
        return forca;
      case Ability.DEXTERITY:
        return destreza;
      case Ability.CONSTITUTION:
        return constituicao;
      case Ability.INTELLIGENCE:
        return inteligencia;
      case Ability.WISDOM:
        return sabedoria;
      case Ability.CHARISMA:
        return carisma;
    }
  }

  int modificador(Ability ability) => ((score(ability) - 10) / 2).floor();

  Map<String, dynamic> toJson() {
    return {
      'forca': forca,
      'destreza': destreza,
      'constituicao': constituicao,
      'inteligencia': inteligencia,
      'sabedoria': sabedoria,
      'carisma': carisma,
    };
  }

  factory Atributos.fromJson(Map<String, dynamic>? json) {
    if (json == null) return padrao;
    int ler(String key) => (json[key] as num?)?.toInt() ?? 10;
    return Atributos(
      forca: ler('forca'),
      destreza: ler('destreza'),
      constituicao: ler('constituicao'),
      inteligencia: ler('inteligencia'),
      sabedoria: ler('sabedoria'),
      carisma: ler('carisma'),
    );
  }
}

/// Entidade única de personagem. Monstros, NPCs e personagens de jogador
/// compartilham os campos comuns; os campos específicos ficam nulos quando
/// não se aplicam ao [type].
class Character {
  final String id;
  final CharacterType type;
  final String name;
  final int hitPoints;
  final int currentHitPoints;
  final int armorClass;
  final String speed;
  final CharacterAlignment alignment;
  final int proficiencyBonus;
  final Atributos attributes;

  /// Perícias com os valores calculados pela API (quando vindos do detalhe).
  final Map<Skill, SkillInfo> skills;

  /// Testes de resistência com os valores calculados pela API.
  final Map<Ability, SaveInfo> savingThrows;

  // Monstro
  final CreatureSize? size;
  final String? monsterType;
  final String? subtype;
  final double? challengeRating;
  final int? xpBase;
  final List<String> actions;

  // NPC
  final String? occupation;
  final String? description;
  final bool? isHostile;
  final String? reward;

  // Jogador
  final String? race;
  final String? charClass;
  final String? subclass;
  final int? level;
  final double? money;

  const Character({
    required this.id,
    required this.type,
    required this.name,
    required this.hitPoints,
    required this.currentHitPoints,
    required this.armorClass,
    required this.speed,
    required this.alignment,
    required this.proficiencyBonus,
    required this.attributes,
    this.skills = const {},
    this.savingThrows = const {},
    this.size,
    this.monsterType,
    this.subtype,
    this.challengeRating,
    this.xpBase,
    this.actions = const [],
    this.occupation,
    this.description,
    this.isHostile,
    this.reward,
    this.race,
    this.charClass,
    this.subclass,
    this.level,
    this.money,
  });

  /// Perícias em que o personagem é proficiente.
  Set<Skill> get skillProficiencies => skills.entries
      .where((entry) => entry.value.proficient)
      .map((entry) => entry.key)
      .toSet();

  /// Testes de resistência em que o personagem é proficiente.
  Set<Ability> get saveProficiencies => savingThrows.entries
      .where((entry) => entry.value.proficient)
      .map((entry) => entry.key)
      .toSet();

  Character copyWith({
    String? id,
    CharacterType? type,
    String? name,
    int? hitPoints,
    int? currentHitPoints,
    int? armorClass,
    String? speed,
    CharacterAlignment? alignment,
    int? proficiencyBonus,
    Atributos? attributes,
    Map<Skill, SkillInfo>? skills,
    Map<Ability, SaveInfo>? savingThrows,
    CreatureSize? size,
    String? monsterType,
    String? subtype,
    double? challengeRating,
    int? xpBase,
    List<String>? actions,
    String? occupation,
    String? description,
    bool? isHostile,
    String? reward,
    String? race,
    String? charClass,
    String? subclass,
    int? level,
    double? money,
  }) {
    return Character(
      id: id ?? this.id,
      type: type ?? this.type,
      name: name ?? this.name,
      hitPoints: hitPoints ?? this.hitPoints,
      currentHitPoints: currentHitPoints ?? this.currentHitPoints,
      armorClass: armorClass ?? this.armorClass,
      speed: speed ?? this.speed,
      alignment: alignment ?? this.alignment,
      proficiencyBonus: proficiencyBonus ?? this.proficiencyBonus,
      attributes: attributes ?? this.attributes,
      skills: skills ?? this.skills,
      savingThrows: savingThrows ?? this.savingThrows,
      size: size ?? this.size,
      monsterType: monsterType ?? this.monsterType,
      subtype: subtype ?? this.subtype,
      challengeRating: challengeRating ?? this.challengeRating,
      xpBase: xpBase ?? this.xpBase,
      actions: actions ?? this.actions,
      occupation: occupation ?? this.occupation,
      description: description ?? this.description,
      isHostile: isHostile ?? this.isHostile,
      reward: reward ?? this.reward,
      race: race ?? this.race,
      charClass: charClass ?? this.charClass,
      subclass: subclass ?? this.subclass,
      level: level ?? this.level,
      money: money ?? this.money,
    );
  }
}
