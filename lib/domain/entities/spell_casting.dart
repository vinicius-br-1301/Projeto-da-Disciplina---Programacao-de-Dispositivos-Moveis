class SpellCasting {
  final String id;
  final String characterId;
  final String atributoConj;
  final int cdMagias;
  final int bonusAtaqueMag;
  final String? idMagias;
  final List<String> magiasConhecidas;

  const SpellCasting({
    required this.id,
    required this.characterId,
    required this.atributoConj,
    required this.cdMagias,
    required this.bonusAtaqueMag,
    this.idMagias,
    required this.magiasConhecidas,
  });
}
