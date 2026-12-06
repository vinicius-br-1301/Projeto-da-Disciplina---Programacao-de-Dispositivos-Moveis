import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/character.dart';
import '../../domain/entities/character_enums.dart';
import 'character_form.dart';
import 'character_view_model.dart';

class NpcFormScreen extends StatefulWidget {
  final Character? character;

  const NpcFormScreen({super.key, this.character});

  @override
  State<NpcFormScreen> createState() => _NpcFormScreenState();
}

class _NpcFormScreenState extends State<NpcFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final CharacterFormControls _comum;
  late final TextEditingController _occupationController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _rewardController;
  late bool _isHostile;

  bool get _isEdicao => widget.character != null;

  @override
  void initState() {
    super.initState();
    final personagem = widget.character;

    _comum = CharacterFormControls(personagem);
    _occupationController = TextEditingController(
      text: personagem?.occupation ?? '',
    );
    _descriptionController = TextEditingController(
      text: personagem?.description ?? '',
    );
    _rewardController = TextEditingController(text: personagem?.reward ?? '');
    _isHostile = personagem?.isHostile ?? false;
  }

  @override
  void dispose() {
    _comum.dispose();
    _occupationController.dispose();
    _descriptionController.dispose();
    _rewardController.dispose();
    super.dispose();
  }

  CharacterViewModel get _viewModel => context.read<CharacterViewModel>();

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final data = CharacterFormData.npc(
      name: _comum.name.text,
      hitPoints: _comum.hitPoints.text,
      currentHitPoints: _comum.currentHitPoints.text,
      armorClass: _comum.armorClass.text,
      speed: _comum.speed.text,
      proficiencyBonus: _comum.proficiencyBonus.text,
      forca: _comum.forca.text,
      destreza: _comum.destreza.text,
      constituicao: _comum.constituicao.text,
      inteligencia: _comum.inteligencia.text,
      sabedoria: _comum.sabedoria.text,
      carisma: _comum.carisma.text,
      alignment: _comum.alignment,
      skills: Set<Skill>.from(_comum.skills),
      savingThrows: Set<Ability>.from(_comum.savingThrows),
      occupation: _occupationController.text,
      description: _descriptionController.text,
      reward: _rewardController.text,
      isHostile: _isHostile,
    );

    final sucesso = await _viewModel.salvarFormulario(
      data,
      idEdicao: widget.character?.id,
    );

    if (!mounted) return;

    if (sucesso) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEdicao
                ? 'NPC atualizado com sucesso!'
                : 'NPC criado com sucesso!',
          ),
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_viewModel.formError ?? 'Erro ao salvar NPC.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.watch<CharacterViewModel>().isSaving;

    return CharacterFormShell(
      titulo: _isEdicao ? 'Editar NPC' : 'Novo NPC',
      formKey: _formKey,
      isSaving: isSaving,
      onSave: _salvar,
      labelSalvar: _isEdicao ? 'Salvar Alterações' : 'Criar NPC',
      children: [
        CamposComunsPersonagem(
          controles: _comum,
          viewModel: _viewModel,
          permiteMultiplasPericias: false,
        ),
        const SizedBox(height: 20),
        const SecaoTitulo(
          titulo: 'Detalhes do NPC',
          icone: Icons.record_voice_over,
        ),
        TextFormField(
          controller: _occupationController,
          decoration: const InputDecoration(
            labelText: 'Ocupação *',
            hintText: 'Ex: Ferreiro, Taverneiro',
            border: OutlineInputBorder(),
          ),
          validator: (value) =>
              _viewModel.validarObrigatorio(value, 'a ocupação'),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _descriptionController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Descrição',
            border: OutlineInputBorder(),
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _rewardController,
          decoration: const InputDecoration(
            labelText: 'Recompensa',
            border: OutlineInputBorder(),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Hostil'),
          subtitle: const Text('Este NPC é hostil ao grupo?'),
          secondary: Icon(
            _isHostile ? Icons.gpp_bad : Icons.gpp_good,
            color: _isHostile ? Colors.red : Colors.green,
          ),
          value: _isHostile,
          onChanged: (value) => setState(() => _isHostile = value),
        ),
      ],
    );
  }
}
