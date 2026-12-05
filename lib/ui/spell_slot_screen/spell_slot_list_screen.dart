import 'package:flutter/material.dart';
import '../../domain/entities/spell_slot.dart';
import '../magic_widgets/magic_module_screen.dart';
import 'spell_slot_view_model.dart';

class SpellSlotListScreen extends StatelessWidget {
  const SpellSlotListScreen({super.key});
  @override
  Widget build(BuildContext context) => MagicModuleScreen<SpellSlot, SpellSlotViewModel>(
    title: 'slot', searchLabel: 'Buscar nível ou conjuração', icon: Icons.layers_outlined,
    id: (s) => s.id, name: (s) => 'Slot de nível ${s.nivel}', searchable: (s) => '${s.nivel} ${s.spellCastingId ?? ''}',
    details: (_, s) => [
      if (s.spellCastingId != null) Text('Conjuração: ${s.spellCastingId}'),
      Text('${s.quantidadeAtual} de ${s.quantidadeMaxima} disponíveis'), const SizedBox(height: 8),
      LinearProgressIndicator(value: s.quantidadeMaxima <= 0 ? 0.0 : (s.quantidadeAtual / s.quantidadeMaxima).clamp(0.0, 1.0).toDouble(),
        semanticsLabel: 'Slots disponíveis', semanticsValue: '${s.quantidadeAtual} de ${s.quantidadeMaxima}'),
      Text(s.isDisponivel ? 'Disponível' : 'Esgotado'),
    ],
    edit: _editar, delete: (vm, id) => vm.deletar(id),
    actions: (ctx, vm, s) => [
      ActionChip(avatar: const Icon(Icons.remove_circle_outline, size: 18), label: const Text('Gastar slot'),
        onPressed: vm.isLoading || !s.isDisponivel ? null : () async {
          final ok = await vm.gastarSlot(s.id);
          if (ctx.mounted) feedbackMagia(ctx, ok, vm.errorMessage);
        }),
      ActionChip(avatar: const Icon(Icons.restore, size: 18), label: const Text('Recuperar'),
        onPressed: vm.isLoading || s.quantidadeAtual >= s.quantidadeMaxima ? null : () async {
          final ok = await vm.recuperar(s.id);
          if (ctx.mounted) feedbackMagia(ctx, ok, vm.errorMessage);
        }),
    ],
  );
  Future<void> _editar(BuildContext context, SpellSlotViewModel vm, SpellSlot? s) async {
    final values = await abrirFormularioMagia(context, s == null ? 'Novo slot' : 'Editar slot', [
      MagicField('nivel', 'Nível (1 a 9)', initial: '${s?.nivel ?? 1}', number: true,
        validate: (v) { final n = int.tryParse(v); return n == null || n < 1 || n > 9 ? 'Use nível de 1 a 9.' : null; }),
      MagicField('quantidadeAtual', 'Quantidade atual', initial: '${s?.quantidadeAtual ?? 0}', number: true,
        validate: (v) => (int.tryParse(v) ?? -1) < 0 ? 'Não pode ser negativa.' : null),
      MagicField('quantidadeMaxima', 'Quantidade máxima', initial: '${s?.quantidadeMaxima ?? 0}', number: true,
        validate: (v) => (int.tryParse(v) ?? -1) < 0 ? 'Não pode ser negativa.' : null),
      MagicField('spellCastingId', 'ID da conjuração (opcional)', initial: s?.spellCastingId ?? '', requiredField: false),
    ], validate: (v) => int.parse(v['quantidadeAtual']!) > int.parse(v['quantidadeMaxima']!) ? 'Quantidade atual não pode superar a máxima.' : null);
    if (values == null || !context.mounted) return;
    final ok = await vm.salvar(SpellSlot(id: s?.id ?? '', nivel: int.parse(values['nivel']!),
      quantidadeAtual: int.parse(values['quantidadeAtual']!), quantidadeMaxima: int.parse(values['quantidadeMaxima']!),
      spellCastingId: values['spellCastingId']!.isEmpty ? null : values['spellCastingId']));
    if (context.mounted) feedbackMagia(context, ok, vm.errorMessage);
  }
}
