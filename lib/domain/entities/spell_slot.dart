class SpellSlot {
  final String id;
  final int nivel;
  final int quantidadeAtual;
  final int quantidadeMaxima;
  final String? spellCastingId;

  const SpellSlot({
    required this.id,
    required this.nivel,
    required this.quantidadeAtual,
    required this.quantidadeMaxima,
    this.spellCastingId,
  });

  bool get isDisponivel => quantidadeAtual > 0;
}
