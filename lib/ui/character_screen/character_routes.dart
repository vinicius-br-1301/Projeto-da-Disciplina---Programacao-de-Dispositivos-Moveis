import '../../domain/entities/character_enums.dart';

abstract final class CharacterRoutes {
  static const String detail = '/character-detail';
  static const String monsterForm = '/character-form/monster';
  static const String npcForm = '/character-form/npc';
  static const String playerForm = '/character-form/player';

  static String formForType(CharacterType tipo) {
    switch (tipo) {
      case CharacterType.MONSTER:
        return monsterForm;
      case CharacterType.NPC:
        return npcForm;
      case CharacterType.PLAYER:
        return playerForm;
    }
  }
}
