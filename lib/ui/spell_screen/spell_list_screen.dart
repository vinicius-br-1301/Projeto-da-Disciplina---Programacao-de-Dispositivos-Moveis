import 'package:flutter/material.dart';
import '../../domain/entities/spell.dart';
import '../magic_widgets/magic_module_screen.dart';
import 'spell_view_model.dart';

class SpellListScreen extends StatelessWidget {
  const SpellListScreen({super.key});
  @override
  Widget build(BuildContext context) => MagicModuleScreen<Spell, SpellViewModel>(
    title: 'magia', searchLabel: 'Buscar magia ou escola', icon: Icons.auto_awesome,
    id: (s) => s.id, name: (s) => s.nome, searchable: (s) => '${s.nome} ${s.school} ${s.level}',
    details: (ctx, s) => [
      Wrap(spacing: 8, children: [Chip(label: Text(s.level == 0 ? 'Truque' : 'Nível ${s.level}')), Chip(label: Text(s.school))]),
      SelectableText('ID: ${s.id}'),
      Text('Tempo: ${s.castTime} • Alcance: ${s.range}'),
      Text('Duração: ${s.duration} • Componentes: ${s.components}'),
      const SizedBox(height: 8),
      Text(s.descricao), const SizedBox(height: 8),
      if (s.indiceComplexidade == null) const Text('Índice de complexidade não informado pela API.')
      else ...[
        Text('Índice de complexidade: ${s.indiceComplexidade!.toStringAsFixed(2)}'),
        // Escala da API não documentada. Barra normalizada somente se o valor vier entre 0 e 1.
        if (s.indiceComplexidade! >= 0 && s.indiceComplexidade! <= 1)
          LinearProgressIndicator(value: s.indiceComplexidade!, semanticsLabel: 'Índice de complexidade'),
      ],
    ],
    edit: _editar, delete: (vm, id) => vm.deletar(id),
  );
  Future<void> _editar(BuildContext context, SpellViewModel vm, Spell? s) async {
    final values = await abrirFormularioMagia(context, s == null ? 'Nova magia' : 'Editar magia', [
      MagicField('nome', 'Nome', initial: s?.nome ?? ''),
      MagicField('descricao', 'Descrição', initial: s?.descricao ?? '', multiline: true),
      MagicField('level', 'Nível (0 a 9)', initial: '${s?.level ?? 0}', number: true,
        validate: (v) { final n = int.tryParse(v); return n == null || n < 0 || n > 9 ? 'Use nível de 0 a 9.' : null; }),
      MagicField('castTime', 'Tempo de conjuração', initial: s?.castTime ?? ''),
      MagicField('range', 'Alcance', initial: s?.range ?? ''),
      MagicField('duration', 'Duração', initial: s?.duration ?? ''),
      MagicField('school', 'Escola', initial: s?.school ?? ''),
      MagicField('components', 'Componentes', initial: s?.components ?? ''),
    ]);
    if (values == null || !context.mounted) return;
    final ok = await vm.salvar(Spell(id: s?.id ?? '', nome: values['nome']!, descricao: values['descricao']!,
      level: int.parse(values['level']!), castTime: values['castTime']!, range: values['range']!,
      duration: values['duration']!, school: values['school']!, components: values['components']!));
    if (context.mounted) feedbackMagia(context, ok, vm.errorMessage);
  }
}
