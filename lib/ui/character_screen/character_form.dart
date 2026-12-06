import 'package:flutter/material.dart';

import '../../domain/entities/character.dart';
import '../../domain/entities/character_enums.dart';
import 'character_view_model.dart';

/// Valores brutos (texto) digitados no formulário de personagem.
///
/// Mantém a tela fina: ela apenas coleta os dados e delega ao
/// `CharacterViewModel` a validação e a montagem da entidade.
class CharacterFormData {
  final CharacterType tipo;

  final String name;
  final String hitPoints;
  final String currentHitPoints;
  final String armorClass;
  final String speed;
  final String proficiencyBonus;

  final String forca;
  final String destreza;
  final String constituicao;
  final String inteligencia;
  final String sabedoria;
  final String carisma;

  final CharacterAlignment alignment;
  final Set<Skill> skills;
  final Set<Ability> savingThrows;

  final CreatureSize size;
  final String monsterType;
  final String subtype;
  final String challengeRating;
  final String xpBase;
  final String actions;

  final String occupation;
  final String description;
  final String reward;
  final bool isHostile;

  final String race;
  final String charClass;
  final String subclass;
  final String level;
  final String money;

  const CharacterFormData({
    required this.tipo,
    required this.name,
    required this.hitPoints,
    required this.currentHitPoints,
    required this.armorClass,
    required this.speed,
    required this.proficiencyBonus,
    required this.forca,
    required this.destreza,
    required this.constituicao,
    required this.inteligencia,
    required this.sabedoria,
    required this.carisma,
    required this.alignment,
    required this.skills,
    required this.savingThrows,
    required this.size,
    required this.monsterType,
    required this.subtype,
    required this.challengeRating,
    required this.xpBase,
    required this.actions,
    required this.occupation,
    required this.description,
    required this.reward,
    required this.isHostile,
    required this.race,
    required this.charClass,
    required this.subclass,
    required this.level,
    required this.money,
  });

  factory CharacterFormData.monster({
    required String name,
    required String hitPoints,
    required String currentHitPoints,
    required String armorClass,
    required String speed,
    required String proficiencyBonus,
    required String forca,
    required String destreza,
    required String constituicao,
    required String inteligencia,
    required String sabedoria,
    required String carisma,
    required CharacterAlignment alignment,
    required Set<Skill> skills,
    required Set<Ability> savingThrows,
    required CreatureSize size,
    required String monsterType,
    String subtype = '',
    String challengeRating = '',
    String xpBase = '',
    String actions = '',
  }) {
    return CharacterFormData(
      tipo: CharacterType.MONSTER,
      name: name,
      hitPoints: hitPoints,
      currentHitPoints: currentHitPoints,
      armorClass: armorClass,
      speed: speed,
      proficiencyBonus: proficiencyBonus,
      forca: forca,
      destreza: destreza,
      constituicao: constituicao,
      inteligencia: inteligencia,
      sabedoria: sabedoria,
      carisma: carisma,
      alignment: alignment,
      skills: skills,
      savingThrows: savingThrows,
      size: size,
      monsterType: monsterType,
      subtype: subtype,
      challengeRating: challengeRating,
      xpBase: xpBase,
      actions: actions,
      occupation: '',
      description: '',
      reward: '',
      isHostile: false,
      race: '',
      charClass: '',
      subclass: '',
      level: '',
      money: '',
    );
  }

  factory CharacterFormData.npc({
    required String name,
    required String hitPoints,
    required String currentHitPoints,
    required String armorClass,
    required String speed,
    required String proficiencyBonus,
    required String forca,
    required String destreza,
    required String constituicao,
    required String inteligencia,
    required String sabedoria,
    required String carisma,
    required CharacterAlignment alignment,
    required Set<Skill> skills,
    required Set<Ability> savingThrows,
    required String occupation,
    String description = '',
    String reward = '',
    bool isHostile = false,
  }) {
    return CharacterFormData(
      tipo: CharacterType.NPC,
      name: name,
      hitPoints: hitPoints,
      currentHitPoints: currentHitPoints,
      armorClass: armorClass,
      speed: speed,
      proficiencyBonus: proficiencyBonus,
      forca: forca,
      destreza: destreza,
      constituicao: constituicao,
      inteligencia: inteligencia,
      sabedoria: sabedoria,
      carisma: carisma,
      alignment: alignment,
      skills: skills,
      savingThrows: savingThrows,
      size: CreatureSize.MEDIUM,
      monsterType: '',
      subtype: '',
      challengeRating: '',
      xpBase: '',
      actions: '',
      occupation: occupation,
      description: description,
      reward: reward,
      isHostile: isHostile,
      race: '',
      charClass: '',
      subclass: '',
      level: '',
      money: '',
    );
  }

  factory CharacterFormData.player({
    required String name,
    required String hitPoints,
    required String currentHitPoints,
    required String armorClass,
    required String speed,
    required String proficiencyBonus,
    required String forca,
    required String destreza,
    required String constituicao,
    required String inteligencia,
    required String sabedoria,
    required String carisma,
    required CharacterAlignment alignment,
    required Set<Skill> skills,
    required Set<Ability> savingThrows,
    required String race,
    required String charClass,
    String subclass = '',
    required String level,
    String money = '',
  }) {
    return CharacterFormData(
      tipo: CharacterType.PLAYER,
      name: name,
      hitPoints: hitPoints,
      currentHitPoints: currentHitPoints,
      armorClass: armorClass,
      speed: speed,
      proficiencyBonus: proficiencyBonus,
      forca: forca,
      destreza: destreza,
      constituicao: constituicao,
      inteligencia: inteligencia,
      sabedoria: sabedoria,
      carisma: carisma,
      alignment: alignment,
      skills: skills,
      savingThrows: savingThrows,
      size: CreatureSize.MEDIUM,
      monsterType: '',
      subtype: '',
      challengeRating: '',
      xpBase: '',
      actions: '',
      occupation: '',
      description: '',
      reward: '',
      isHostile: false,
      race: race,
      charClass: charClass,
      subclass: subclass,
      level: level,
      money: money,
    );
  }
}

class CharacterFormControls {
  final TextEditingController name = TextEditingController();
  final TextEditingController hitPoints = TextEditingController();
  final TextEditingController currentHitPoints = TextEditingController();
  final TextEditingController armorClass = TextEditingController();
  final TextEditingController speed = TextEditingController();
  final TextEditingController proficiencyBonus = TextEditingController();

  final TextEditingController forca = TextEditingController();
  final TextEditingController destreza = TextEditingController();
  final TextEditingController constituicao = TextEditingController();
  final TextEditingController inteligencia = TextEditingController();
  final TextEditingController sabedoria = TextEditingController();
  final TextEditingController carisma = TextEditingController();

  late CharacterAlignment alignment;
  late Set<Skill> skills;
  late Set<Ability> savingThrows;

  CharacterFormControls(Character? personagem) {
    final atributos = personagem?.attributes ?? Atributos.padrao;

    name.text = personagem?.name ?? '';
    hitPoints.text = (personagem?.hitPoints ?? 10).toString();
    currentHitPoints.text = personagem != null
        ? personagem.currentHitPoints.toString()
        : '';
    armorClass.text = (personagem?.armorClass ?? 10).toString();
    speed.text = personagem?.speed ?? '9m';
    proficiencyBonus.text = (personagem?.proficiencyBonus ?? 2).toString();

    forca.text = atributos.forca.toString();
    destreza.text = atributos.destreza.toString();
    constituicao.text = atributos.constituicao.toString();
    inteligencia.text = atributos.inteligencia.toString();
    sabedoria.text = atributos.sabedoria.toString();
    carisma.text = atributos.carisma.toString();

    alignment = personagem?.alignment ?? CharacterAlignment.TRUE_NEUTRAL;
    skills = personagem?.skillProficiencies ?? <Skill>{};
    savingThrows = personagem?.saveProficiencies ?? <Ability>{};
  }

  void dispose() {
    name.dispose();
    hitPoints.dispose();
    currentHitPoints.dispose();
    armorClass.dispose();
    speed.dispose();
    proficiencyBonus.dispose();

    forca.dispose();
    destreza.dispose();
    constituicao.dispose();
    inteligencia.dispose();
    sabedoria.dispose();
    carisma.dispose();
  }
}

class CharacterFormShell extends StatelessWidget {
  final String titulo;
  final GlobalKey<FormState> formKey;
  final List<Widget> children;
  final bool isSaving;
  final VoidCallback onSave;
  final String labelSalvar;

  const CharacterFormShell({
    super.key,
    required this.titulo,
    required this.formKey,
    required this.children,
    required this.isSaving,
    required this.onSave,
    required this.labelSalvar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(titulo),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...children,
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: isSaving ? null : onSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save),
                label: Text(
                  labelSalvar,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CamposComunsPersonagem extends StatefulWidget {
  final CharacterFormControls controles;
  final CharacterViewModel viewModel;
  final bool permiteMultiplasPericias;

  const CamposComunsPersonagem({
    super.key,
    required this.controles,
    required this.viewModel,
    required this.permiteMultiplasPericias,
  });

  @override
  State<CamposComunsPersonagem> createState() => _CamposComunsPersonagemState();
}

class _CamposComunsPersonagemState extends State<CamposComunsPersonagem> {
  CharacterFormControls get _controles => widget.controles;
  CharacterViewModel get _viewModel => widget.viewModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SecaoTitulo(titulo: 'Dados básicos', icone: Icons.badge_outlined),
        TextFormField(
          controller: _controles.name,
          maxLength: 100,
          decoration: const InputDecoration(
            labelText: 'Nome *',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.title),
          ),
          validator: (value) => _viewModel.validarObrigatorio(value, 'o nome'),
        ),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _controles.hitPoints,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Pontos de vida *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.favorite),
                ),
                validator: (value) => _viewModel.validarInteiro(
                  value,
                  'Pontos de vida',
                  minimo: 1,
                  obrigatorio: true,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _controles.currentHitPoints,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Vida atual',
                  hintText: 'Padrão: total',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.favorite_border),
                ),
                validator: (value) =>
                    _viewModel.validarInteiro(value, 'Vida atual', minimo: 0),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _controles.armorClass,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Classe de armadura *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.shield_outlined),
                ),
                validator: (value) => _viewModel.validarInteiro(
                  value,
                  'Classe de armadura',
                  minimo: 0,
                  obrigatorio: true,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _controles.proficiencyBonus,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Bônus de proficiência *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.workspace_premium_outlined),
                ),
                validator: (value) => _viewModel.validarInteiro(
                  value,
                  'Bônus de proficiência',
                  minimo: 2,
                  maximo: 9,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _controles.speed,
          decoration: const InputDecoration(
            labelText: 'Deslocamento *',
            hintText: 'Ex: 9m, 30 pés',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.directions_run),
          ),
          validator: (value) =>
              _viewModel.validarObrigatorio(value, 'o deslocamento'),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<CharacterAlignment>(
          initialValue: _controles.alignment,
          decoration: const InputDecoration(
            labelText: 'Alinhamento *',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.explore_outlined),
          ),
          items: CharacterAlignment.values.map((alinhamento) {
            return DropdownMenuItem(
              value: alinhamento,
              child: Text(alinhamento.label),
            );
          }).toList(),
          onChanged: (value) {
            if (value == null) return;
            setState(() => _controles.alignment = value);
          },
        ),
        const SizedBox(height: 20),
        const SecaoTitulo(titulo: 'Atributos', icone: Icons.insights_outlined),
        LinhaAtributos(
          esquerda: CampoAtributo(
            controller: _controles.forca,
            label: 'Força',
            viewModel: _viewModel,
          ),
          direita: CampoAtributo(
            controller: _controles.destreza,
            label: 'Destreza',
            viewModel: _viewModel,
          ),
        ),
        LinhaAtributos(
          esquerda: CampoAtributo(
            controller: _controles.constituicao,
            label: 'Constituição',
            viewModel: _viewModel,
          ),
          direita: CampoAtributo(
            controller: _controles.inteligencia,
            label: 'Inteligência',
            viewModel: _viewModel,
          ),
        ),
        LinhaAtributos(
          esquerda: CampoAtributo(
            controller: _controles.sabedoria,
            label: 'Sabedoria',
            viewModel: _viewModel,
          ),
          direita: CampoAtributo(
            controller: _controles.carisma,
            label: 'Carisma',
            viewModel: _viewModel,
          ),
        ),
        const SizedBox(height: 20),
        const SecaoTitulo(
          titulo: 'Perícias',
          icone: Icons.auto_awesome_outlined,
        ),
        Text(
          widget.permiteMultiplasPericias
              ? 'Selecione as perícias em que o personagem é proficiente.'
              : 'Monstros e NPCs podem ter no máximo 1 perícia.',
          style: TextStyle(color: Colors.grey[700], fontSize: 13),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: Skill.values.map((skill) {
            final selecionada = _controles.skills.contains(skill);

            if (widget.permiteMultiplasPericias) {
              return FilterChip(
                label: Text(skill.label),
                selected: selecionada,
                onSelected: (selecionado) {
                  setState(() {
                    if (selecionado) {
                      _controles.skills.add(skill);
                    } else {
                      _controles.skills.remove(skill);
                    }
                  });
                },
              );
            }

            return ChoiceChip(
              label: Text(skill.label),
              selected: selecionada,
              onSelected: (selecionado) {
                setState(() {
                  _controles.skills.clear();
                  if (selecionado) _controles.skills.add(skill);
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        const SecaoTitulo(
          titulo: 'Testes de resistência',
          icone: Icons.verified_outlined,
        ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: Ability.values.map((ability) {
            return FilterChip(
              label: Text(ability.label),
              selected: _controles.savingThrows.contains(ability),
              onSelected: (selecionado) {
                setState(() {
                  if (selecionado) {
                    _controles.savingThrows.add(ability);
                  } else {
                    _controles.savingThrows.remove(ability);
                  }
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}

class CampoAtributo extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final CharacterViewModel viewModel;

  const CampoAtributo({
    super.key,
    required this.controller,
    required this.label,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, child) {
        final valor = int.tryParse(value.text.trim()) ?? 10;
        final modificador = ((valor - 10) / 2).floor();
        final modificadorTexto = modificador >= 0
            ? '+$modificador'
            : modificador.toString();

        return TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.casino_outlined),
            suffixText: 'mod',
            helperText: 'Mod: $modificadorTexto',
          ),
          validator: (value) => viewModel.validarInteiro(
            value,
            label,
            minimo: 1,
            obrigatorio: true,
          ),
        );
      },
    );
  }
}

class SecaoTitulo extends StatelessWidget {
  final String titulo;
  final IconData icone;

  const SecaoTitulo({super.key, required this.titulo, required this.icone});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icone, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Text(
            titulo,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class LinhaAtributos extends StatelessWidget {
  final Widget esquerda;
  final Widget direita;

  const LinhaAtributos({
    super.key,
    required this.esquerda,
    required this.direita,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: esquerda),
          const SizedBox(width: 12),
          Expanded(child: direita),
        ],
      ),
    );
  }
}
