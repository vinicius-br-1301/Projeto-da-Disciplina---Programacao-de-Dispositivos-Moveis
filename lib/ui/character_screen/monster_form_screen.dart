import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/character.dart';
import '../../domain/entities/character_enums.dart';
import 'character_form.dart';
import 'character_view_model.dart';

class MonsterFormScreen extends StatefulWidget {
  final Character? character;

  const MonsterFormScreen({super.key, this.character});

  @override
  State<MonsterFormScreen> createState() => _MonsterFormScreenState();
}

class _MonsterFormScreenState extends State<MonsterFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final CharacterFormControls _comum;
  late final TextEditingController _monsterTypeController;
  late final TextEditingController _subtypeController;
  late final TextEditingController _challengeRatingController;
  late final TextEditingController _xpBaseController;
  late final TextEditingController _actionsController;
  late CreatureSize _size;

  bool get _isEdicao => widget.character != null;

  @override
  void initState() {
    super.initState();
    final personagem = widget.character;

    _comum = CharacterFormControls(personagem);
    _monsterTypeController = TextEditingController(
      text: personagem?.monsterType ?? '',
    );
    _subtypeController = TextEditingController(text: personagem?.subtype ?? '');
    _challengeRatingController = TextEditingController(
      text: personagem?.challengeRating?.toString() ?? '',
    );
    _xpBaseController = TextEditingController(
      text: personagem?.xpBase?.toString() ?? '',
    );
    _actionsController = TextEditingController(
      text: personagem?.actions.join('\n') ?? '',
    );
    _size = personagem?.size ?? CreatureSize.MEDIUM;
  }

  @override
  void dispose() {
    _comum.dispose();
    _monsterTypeController.dispose();
    _subtypeController.dispose();
    _challengeRatingController.dispose();
    _xpBaseController.dispose();
    _actionsController.dispose();
    super.dispose();
  }

  CharacterViewModel get _viewModel => context.read<CharacterViewModel>();

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final data = CharacterFormData.monster(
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
      size: _size,
      monsterType: _monsterTypeController.text,
      subtype: _subtypeController.text,
      challengeRating: _challengeRatingController.text,
      xpBase: _xpBaseController.text,
      actions: _actionsController.text,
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
                ? 'Monstro atualizado com sucesso!'
                : 'Monstro criado com sucesso!',
          ),
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_viewModel.formError ?? 'Erro ao salvar monstro.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.watch<CharacterViewModel>().isSaving;

    return CharacterFormShell(
      titulo: _isEdicao ? 'Editar Monstro' : 'Novo Monstro',
      formKey: _formKey,
      isSaving: isSaving,
      onSave: _salvar,
      labelSalvar: _isEdicao ? 'Salvar Alterações' : 'Criar Monstro',
      children: [
        CamposComunsPersonagem(
          controles: _comum,
          viewModel: _viewModel,
          permiteMultiplasPericias: false,
        ),
        const SizedBox(height: 20),
        const SecaoTitulo(
          titulo: 'Detalhes do monstro',
          icone: Icons.cruelty_free,
        ),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<CreatureSize>(
                initialValue: _size,
                decoration: const InputDecoration(
                  labelText: 'Tamanho *',
                  border: OutlineInputBorder(),
                ),
                items: CreatureSize.values.map((tamanho) {
                  return DropdownMenuItem(
                    value: tamanho,
                    child: Text(tamanho.label),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _size = value);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _monsterTypeController,
                decoration: const InputDecoration(
                  labelText: 'Tipo *',
                  hintText: 'Ex: Morto-vivo',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    _viewModel.validarObrigatorio(value, 'o tipo do monstro'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _subtypeController,
          decoration: const InputDecoration(
            labelText: 'Subtipo',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _challengeRatingController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Nível de desafio',
                  hintText: 'Ex: 2.5',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => _viewModel.validarDecimal(
                  value,
                  'Nível de desafio',
                  positivo: true,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _xpBaseController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'XP base',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    _viewModel.validarInteiro(value, 'XP base', minimo: 0),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _actionsController,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Ações',
            hintText: 'Uma ação por linha (ou separadas por vírgula)',
            border: OutlineInputBorder(),
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }
}
