class Spell {
  final String id;
  final String nome;
  final String descricao;
  final int level;
  final String castTime;
  final String range;
  final String duration;
  final String school;
  final String components;
  final double? indiceComplexidade;

  const Spell({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.level,
    required this.castTime,
    required this.range,
    required this.duration,
    required this.school,
    required this.components,
    this.indiceComplexidade,
  });
}
