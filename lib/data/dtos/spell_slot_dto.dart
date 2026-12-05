import '../../domain/entities/spell_slot.dart';

class SpellSlotDto {
  final String id;
  final int nivel;
  final int quantidadeAtual;
  final int quantidadeMaxima;
  final String? spellCastingId;

  const SpellSlotDto({
    required this.id,
    required this.nivel,
    required this.quantidadeAtual,
    required this.quantidadeMaxima,
    this.spellCastingId,
  });

  factory SpellSlotDto.fromJson(Map<String, dynamic> json) {
    return SpellSlotDto(
      id: json['id']?.toString() ?? '',
      nivel: (json['nivel'] as num?)?.toInt() ?? 0,
      quantidadeAtual: (json['quantidadeAtual'] as num?)?.toInt() ?? 0,
      quantidadeMaxima: (json['quantidadeMaxima'] as num?)?.toInt() ?? 0,
      spellCastingId: json['spellCastingId']?.toString(),
    );
  }

  factory SpellSlotDto.fromEntity(SpellSlot entity) {
    return SpellSlotDto(
      id: entity.id,
      nivel: entity.nivel,
      quantidadeAtual: entity.quantidadeAtual,
      quantidadeMaxima: entity.quantidadeMaxima,
      spellCastingId: entity.spellCastingId,
    );
  }

  // Contrato de escrita provisório: conferir os RequestDTOs Java.
  Map<String, dynamic> toRequestJson() {
    return {
      'nivel': nivel,
      'quantidadeAtual': quantidadeAtual,
      'quantidadeMaxima': quantidadeMaxima,
      if (spellCastingId != null) 'spellCastingId': spellCastingId,
    };
  }

  SpellSlot toEntity() {
    return SpellSlot(
      id: id,
      nivel: nivel,
      quantidadeAtual: quantidadeAtual,
      quantidadeMaxima: quantidadeMaxima,
      spellCastingId: spellCastingId,
    );
  }
}
