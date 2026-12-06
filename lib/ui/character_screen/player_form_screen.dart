import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/character.dart';
import '../../domain/entities/character_enums.dart';
import 'character_form.dart';
import 'character_view_model.dart';

class PlayerFormScreen extends StatefulWidget {
  final Character? character;

  const PlayerFormScreen({super.key, this.character});

  @override
  State<PlayerFormScreen> createState() => _PlayerFormScreenState();
}

class _PlayerFormScreenState extends State<PlayerFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final CharacterFormControls _comum;
  late final TextEditingController _raceController;
  late final TextEditingController _charClassController;
  late final TextEditingController _subclassController;
  late final TextEditingController _levelController;
  late final TextEditingController _moneyController;

  bool get _isEdicao => widget.character != null;

  @override
  void initState() {
    super.initState();
    final personagem = widget.character;

    _comum = CharacterFormControls(personagem);
    _raceController = TextEditingController(text: personagem?.race ?? '');
    _charClassController = TextEditingController(
      text: personagem?.charClass ?? '',
    );
    _subclassController = TextEditingController(
      text: personagem?.subclass ?? '',
    );
    _levelController = TextEditingController(
      text: (personagem?.level ?? 1).toString(),
    );
    _moneyController = TextEditingController(
      text: personagem?.money?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _comum.dispose();
    _raceController.dispose();
    _charClassController.dispose();
    _subclassController.dispose();
    _levelController.dispose();
    _moneyController.dispose();
    super.dispose();
  }

  CharacterViewModel get _viewModel => context.read<CharacterViewModel>();

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final data = CharacterFormData.player(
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
      race: _raceController.text,
      charClass: _charClassController.text,
      subclass: _subclassController.text,
      level: _levelController.text,
      money: _moneyController.text,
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
                ? 'Jogador atualizado com sucesso!'
                : 'Jogador criado com sucesso!',
          ),
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_viewModel.formError ?? 'Erro ao salvar jogador.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.watch<CharacterViewModel>().isSaving;

    return CharacterFormShell(
      titulo: _isEdicao ? 'Editar Jogador' : 'Novo Jogador',
      formKey: _formKey,
      isSaving: isSaving,
      onSave: _salvar,
      labelSalvar: _isEdicao ? 'Salvar Alterações' : 'Criar Jogador',
      children: [
        CamposComunsPersonagem(
          controles: _comum,
          viewModel: _viewModel,
          permiteMultiplasPericias: true,
        ),
        const SizedBox(height: 20),
        const SecaoTitulo(titulo: 'Detalhes do jogador', icone: Icons.person),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _raceController,
                decoration: const InputDecoration(
                  labelText: 'Raça *',
                  hintText: 'Ex: Elfo',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    _viewModel.validarObrigatorio(value, 'a raça'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _charClassController,
                decoration: const InputDecoration(
                  labelText: 'Classe *',
                  hintText: 'Ex: Mago',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    _viewModel.validarObrigatorio(value, 'a classe'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _subclassController,
          decoration: const InputDecoration(
            labelText: 'Subclasse',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _levelController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Nível *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => _viewModel.validarInteiro(
                  value,
                  'Nível',
                  minimo: 1,
                  maximo: 20,
                  obrigatorio: true,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _moneyController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Dinheiro',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => _viewModel.validarDecimal(
                  value,
                  'Dinheiro',
                  positivo: true,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
