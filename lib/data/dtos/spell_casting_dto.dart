import '../../domain/entities/spell_casting.dart';

class SpellCastingDto {
  final String id;
  final String characterId;
  final String atributoConj;
  final int cdMagias;
  final int bonusAtaqueMag;
  final String? idMagias;
  final List<String> magiasConhecidas;

  const SpellCastingDto({
    required this.id,
    required this.characterId,
    required this.atributoConj,
    required this.cdMagias,
    required this.bonusAtaqueMag,
    this.idMagias,
    required this.magiasConhecidas,
  });

  factory SpellCastingDto.fromJson(Map<String, dynamic> json) {
    return SpellCastingDto(
      id: json['id']?.toString() ?? '',
      characterId: json['characterId']?.toString() ?? '',
      atributoConj: json['atributoConj']?.toString() ?? '',
      cdMagias: (json['cdMagias'] as num?)?.toInt() ?? 0,
      bonusAtaqueMag: (json['bonusAtaqueMag'] as num?)?.toInt() ?? 0,
      idMagias: json['idMagias']?.toString(),
      magiasConhecidas: (json['magiasConhecidas'] as List<dynamic>? ?? const []).map((item) => item.toString()).toList(),
    );
  }

  factory SpellCastingDto.fromEntity(SpellCasting entity) {
    return SpellCastingDto(
      id: entity.id,
      characterId: entity.characterId,
      atributoConj: entity.atributoConj,
      cdMagias: entity.cdMagias,
      bonusAtaqueMag: entity.bonusAtaqueMag,
      idMagias: entity.idMagias,
      magiasConhecidas: entity.magiasConhecidas,
    );
  }

  // Contrato de escrita provisório: conferir os RequestDTOs Java.
  Map<String, dynamic> toRequestJson() {
    return {
      'characterId': characterId,
      'atributoConj': atributoConj,
      'cdMagias': cdMagias,
      'bonusAtaqueMag': bonusAtaqueMag,
      if (idMagias != null) 'idMagias': idMagias,
      'magiasConhecidas': magiasConhecidas,
    };
  }

  SpellCasting toEntity() {
    return SpellCasting(
      id: id,
      characterId: characterId,
      atributoConj: atributoConj,
      cdMagias: cdMagias,
      bonusAtaqueMag: bonusAtaqueMag,
      idMagias: idMagias,
      magiasConhecidas: magiasConhecidas,
    );
  }
}
