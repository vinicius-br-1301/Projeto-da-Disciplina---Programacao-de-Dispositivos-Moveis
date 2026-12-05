import 'package:flutter/material.dart';
import '../../domain/entities/spell_casting.dart';
import '../magic_widgets/magic_module_screen.dart';
import 'spell_casting_view_model.dart';

class SpellCastingListScreen extends StatelessWidget {
  const SpellCastingListScreen({super.key});
  @override
  Widget build(BuildContext context) => MagicModuleScreen<SpellCasting, SpellCastingViewModel>(
    title: 'conjuração', searchLabel: 'Buscar personagem ou atributo', icon: Icons.bolt,
    id: (s) => s.id, name: (s) => 'Conjuração • ${s.atributoConj}', searchable: (s) => '${s.characterId} ${s.atributoConj}',
    details: (_, s) => [SelectableText('ID da conjuração: ${s.id}'), Text('Personagem: ${s.characterId}'),
      Text('CD de magias: ${s.cdMagias} • Bônus de ataque: ${s.bonusAtaqueMag}'),
      Text('Magias conhecidas: ${s.magiasConhecidas.isEmpty ? 'Nenhuma' : s.magiasConhecidas.join(', ')}')],
    edit: _editar, delete: (vm, id) => vm.deletar(id),
    actions: (ctx, vm, s) => [
      ActionChip(avatar: const Icon(Icons.bolt, size: 18), label: const Text('Conjurar'),
        onPressed: vm.isLoading ? null : () => _conjurar(ctx, vm, s)),
      ActionChip(avatar: const Icon(Icons.restore, size: 18), label: const Text('Recuperar slots'),
        onPressed: vm.isLoading ? null : () async {
          final ok = await vm.recuperarSlots(s.id);
          if (ctx.mounted) feedbackMagia(ctx, ok, vm.errorMessage);
        }),
    ],
  );
  Future<void> _conjurar(BuildContext context, SpellCastingViewModel vm, SpellCasting s) async {
    final values = await abrirFormularioMagia(context, 'Conjurar magia', [
      MagicField('spellId', 'ID da magia', initial: s.idMagias ?? ''),
      MagicField('nivelSlot', 'Nível do slot (0 a 9)', number: true, initial: '1',
        validate: (v) { final n = int.tryParse(v); return n == null || n < 0 || n > 9 ? 'Use nível de 0 a 9.' : null; }),
    ]);
    if (values == null || !context.mounted) return;
    final ok = await vm.conjurar(s.id, values['spellId']!, int.parse(values['nivelSlot']!));
    if (context.mounted) feedbackMagia(context, ok, vm.errorMessage);
  }
  Future<void> _editar(BuildContext context, SpellCastingViewModel vm, SpellCasting? s) async {
    final values = await abrirFormularioMagia(context, s == null ? 'Nova conjuração' : 'Editar conjuração', [
      MagicField('characterId', 'ID do personagem', initial: s?.characterId ?? ''),
      MagicField('atributoConj', 'Atributo de conjuração', initial: s?.atributoConj ?? ''),
      MagicField('cdMagias', 'CD de magias', initial: '${s?.cdMagias ?? 0}', number: true,
        validate: (v) => (int.tryParse(v) ?? -1) < 0 ? 'Não pode ser negativo.' : null),
      MagicField('bonusAtaqueMag', 'Bônus de ataque mágico', initial: '${s?.bonusAtaqueMag ?? 0}', number: true),
      MagicField('idMagias', 'ID da magia (opcional)', initial: s?.idMagias ?? '', requiredField: false),
      MagicField('magiasConhecidas', 'Magias conhecidas (separadas por vírgula)', initial: s?.magiasConhecidas.join(', ') ?? '', requiredField: false, multiline: true),
    ]);
    if (values == null || !context.mounted) return;
    final ok = await vm.salvar(SpellCasting(id: s?.id ?? '', characterId: values['characterId']!,
      atributoConj: values['atributoConj']!, cdMagias: int.parse(values['cdMagias']!),
      bonusAtaqueMag: int.parse(values['bonusAtaqueMag']!),
      idMagias: values['idMagias']!.isEmpty ? null : values['idMagias'],
      magiasConhecidas: values['magiasConhecidas']!.split(',').map((v) => v.trim()).where((v) => v.isNotEmpty).toList()));
    if (context.mounted) feedbackMagia(context, ok, vm.errorMessage);
  }
}
