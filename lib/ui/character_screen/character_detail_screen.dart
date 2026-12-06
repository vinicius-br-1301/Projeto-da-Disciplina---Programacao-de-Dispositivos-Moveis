import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/character.dart';
import '../../domain/entities/character_enums.dart';
import 'character_routes.dart';
import 'character_view_model.dart';

class CharacterDetailScreen extends StatefulWidget {
  final Character personagemInicial;

  const CharacterDetailScreen({super.key, required this.personagemInicial});

  @override
  State<CharacterDetailScreen> createState() => _CharacterDetailScreenState();
}

class _CharacterDetailScreenState extends State<CharacterDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CharacterViewModel>().carregarDetalhe(
        widget.personagemInicial.type,
        widget.personagemInicial.id,
      );
    });
  }

  Color _corTipo(CharacterType tipo) {
    switch (tipo) {
      case CharacterType.MONSTER:
        return Colors.red;
      case CharacterType.NPC:
        return Colors.orange;
      case CharacterType.PLAYER:
        return Colors.indigo;
    }
  }

  Future<void> _editar(Character personagem) async {
    final resultado = await Navigator.pushNamed(
      context,
      CharacterRoutes.formForType(personagem.type),
      arguments: personagem,
    );
    if (resultado == true && mounted) {
      await context.read<CharacterViewModel>().carregarDetalhe(
        personagem.type,
        personagem.id,
      );
    }
  }

  Future<void> _confirmarExclusao(Character personagem) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Excluir personagem'),
          content: Text(
            'Tem certeza que deseja excluir "${personagem.name}"? '
            'Esta ação não pode ser desfeita.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Excluir',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );

    if (confirmado != true || !mounted) return;

    final viewModel = context.read<CharacterViewModel>();
    final sucesso = await viewModel.deletar(personagem.type, personagem.id);

    if (!mounted) return;

    if (sucesso) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Personagem excluído.')));
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(viewModel.deleteError ?? 'Erro ao excluir.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<int?> _pedirQuantidade(String titulo) async {
    final controller = TextEditingController();
    return showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(titulo),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Quantidade',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final valor = int.tryParse(controller.text.trim());
                if (valor != null && valor > 0) {
                  Navigator.pop(dialogContext, valor);
                }
              },
              child: const Text('Confirmar'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _ajustarVida(Character personagem, bool dano) async {
    final quantidade = await _pedirQuantidade(dano ? 'Aplicar dano' : 'Curar');
    if (quantidade == null || !mounted) return;

    final viewModel = context.read<CharacterViewModel>();
    final sucesso = dano
        ? await viewModel.aplicarDano(
            personagem.type,
            personagem.id,
            quantidade,
          )
        : await viewModel.curar(personagem.type, personagem.id, quantidade);

    if (!mounted) return;

    if (!sucesso) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(viewModel.adjustHpError ?? 'Erro ao atualizar vida.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CharacterViewModel>(
      builder: (context, viewModel, child) {
        final selecionado = viewModel.selected;
        final detalheCarregado =
            selecionado != null &&
            selecionado.id == widget.personagemInicial.id;
        final personagem = detalheCarregado
            ? selecionado
            : widget.personagemInicial;
        final ocupado =
            viewModel.isSaving ||
            viewModel.isDeleting ||
            viewModel.isAdjustingHp;
        final mostrarLoading =
            !detalheCarregado && viewModel.detailError == null;

        return Scaffold(
          appBar: AppBar(
            title: Text(personagem.name),
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                tooltip: 'Editar',
                icon: const Icon(Icons.edit),
                onPressed: !detalheCarregado || ocupado
                    ? null
                    : () => _editar(personagem),
              ),
              IconButton(
                tooltip: 'Excluir',
                icon: const Icon(Icons.delete_outline),
                onPressed: !detalheCarregado || ocupado
                    ? null
                    : () => _confirmarExclusao(personagem),
              ),
            ],
          ),
          body: _corpo(
            viewModel: viewModel,
            personagem: personagem,
            detalheCarregado: detalheCarregado,
            mostrarLoading: mostrarLoading,
            ocupado: ocupado,
          ),
        );
      },
    );
  }

  Widget _corpo({
    required CharacterViewModel viewModel,
    required Character personagem,
    required bool detalheCarregado,
    required bool mostrarLoading,
    required bool ocupado,
  }) {
    if (mostrarLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!detalheCarregado) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_off, size: 48, color: Colors.redAccent),
              const SizedBox(height: 12),
              Text(
                'Não foi possível carregar os detalhes.\n'
                '${viewModel.detailError ?? ''}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => viewModel.carregarDetalhe(
                  widget.personagemInicial.type,
                  widget.personagemInicial.id,
                ),
                icon: const Icon(Icons.refresh),
                label: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    final cor = _corTipo(personagem.type);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Cabecalho(personagem: personagem, cor: cor),
          const SizedBox(height: 16),
          _BarraVida(
            personagem: personagem,
            habilitado: !ocupado,
            onDano: () => _ajustarVida(personagem, true),
            onCurar: () => _ajustarVida(personagem, false),
          ),
          const SizedBox(height: 20),
          _SecaoTitulo(titulo: 'Atributos', icone: Icons.insights_outlined),
          _GradeAtributos(atributos: personagem.attributes),
          const SizedBox(height: 20),
          _SecaoTitulo(titulo: 'Perícias', icone: Icons.auto_awesome_outlined),
          _ListaPericias(character: personagem),
          const SizedBox(height: 20),
          _SecaoTitulo(
            titulo: 'Testes de resistência',
            icone: Icons.verified_outlined,
          ),
          _ListaResistencias(character: personagem),
          const SizedBox(height: 20),
          ..._detalhesEspecificos(personagem, cor),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  List<Widget> _detalhesEspecificos(Character personagem, Color cor) {
    switch (personagem.type) {
      case CharacterType.MONSTER:
        return [
          _SecaoTitulo(
            titulo: 'Detalhes do monstro',
            icone: Icons.cruelty_free,
          ),
          _LinhaInfo(
            pares: [
              ('Tamanho', personagem.size?.label ?? '—'),
              ('Tipo', personagem.monsterType ?? '—'),
            ],
          ),
          _LinhaInfo(
            pares: [
              ('Subtipo', personagem.subtype ?? '—'),
              (
                'Nível de desafio',
                personagem.challengeRating?.toString() ?? '—',
              ),
            ],
          ),
          _LinhaInfo(
            pares: [
              (
                'XP base',
                personagem.xpBase != null ? '${personagem.xpBase}' : '—',
              ),
            ],
          ),
          if (personagem.actions.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Ações',
              style: TextStyle(fontWeight: FontWeight.w600, color: cor),
            ),
            const SizedBox(height: 4),
            ...personagem.actions.map(
              (acao) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• '),
                    Expanded(child: Text(acao)),
                  ],
                ),
              ),
            ),
          ],
        ];
      case CharacterType.NPC:
        return [
          _SecaoTitulo(
            titulo: 'Detalhes do NPC',
            icone: Icons.record_voice_over,
          ),
          _LinhaInfo(pares: [('Ocupação', personagem.occupation ?? '—')]),
          _LinhaInfo(
            pares: [
              ('Hostil', (personagem.isHostile ?? false) ? 'Sim' : 'Não'),
              ('Recompensa', personagem.reward ?? '—'),
            ],
          ),
          if (personagem.description != null &&
              personagem.description!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Descrição',
              style: TextStyle(fontWeight: FontWeight.w600, color: cor),
            ),
            const SizedBox(height: 4),
            Text(personagem.description!),
          ],
        ];
      case CharacterType.PLAYER:
        return [
          _SecaoTitulo(titulo: 'Detalhes do jogador', icone: Icons.person),
          _LinhaInfo(
            pares: [
              ('Raça', personagem.race ?? '—'),
              ('Classe', personagem.charClass ?? '—'),
            ],
          ),
          _LinhaInfo(
            pares: [
              ('Subclasse', personagem.subclass ?? '—'),
              ('Nível', personagem.level != null ? '${personagem.level}' : '—'),
            ],
          ),
          _LinhaInfo(
            pares: [
              (
                'Dinheiro',
                personagem.money != null ? '${personagem.money}' : '—',
              ),
            ],
          ),
        ];
    }
  }
}

class _Cabecalho extends StatelessWidget {
  final Character personagem;
  final Color cor;

  const _Cabecalho({required this.personagem, required this.cor});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: cor.withValues(alpha: 0.08),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: cor,
                  child: const Icon(Icons.shield, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    personagem.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: cor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    personagem.type.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 20,
              runSpacing: 12,
              children: [
                _InfoItem(
                  icone: Icons.shield_outlined,
                  label: 'Classe de armadura',
                  valor: '${personagem.armorClass}',
                ),
                _InfoItem(
                  icone: Icons.directions_run,
                  label: 'Deslocamento',
                  valor: personagem.speed,
                ),
                _InfoItem(
                  icone: Icons.explore_outlined,
                  label: 'Alinhamento',
                  valor: personagem.alignment.label,
                ),
                _InfoItem(
                  icone: Icons.workspace_premium_outlined,
                  label: 'Proficiência',
                  valor: '+${personagem.proficiencyBonus}',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icone;
  final String label;
  final String valor;

  const _InfoItem({
    required this.icone,
    required this.label,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, size: 18, color: Colors.grey[700]),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            ),
            Text(valor, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }
}

class _BarraVida extends StatelessWidget {
  final Character personagem;
  final bool habilitado;
  final VoidCallback onDano;
  final VoidCallback onCurar;

  const _BarraVida({
    required this.personagem,
    required this.habilitado,
    required this.onDano,
    required this.onCurar,
  });

  @override
  Widget build(BuildContext context) {
    final total = personagem.hitPoints;
    final atual = personagem.currentHitPoints.clamp(0, total);
    final fracao = total > 0 ? atual / total : 0.0;
    final cor = fracao > 0.5
        ? Colors.green
        : fracao > 0.25
        ? Colors.orange
        : Colors.red;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.favorite, color: Colors.red),
                const SizedBox(width: 8),
                const Text(
                  'Pontos de vida',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Text(
                  '$atual / $total',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: fracao,
                minHeight: 12,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(cor),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: habilitado ? onDano : null,
                    icon: const Icon(Icons.remove_circle_outline),
                    label: const Text('Dano'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: habilitado ? onCurar : null,
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('Cura'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GradeAtributos extends StatelessWidget {
  final Atributos atributos;

  const _GradeAtributos({required this.atributos});

  @override
  Widget build(BuildContext context) {
    final entradas = <(Ability, String, int)>[
      (Ability.STRENGTH, 'Força', atributos.forca),
      (Ability.DEXTERITY, 'Destreza', atributos.destreza),
      (Ability.CONSTITUTION, 'Constituição', atributos.constituicao),
      (Ability.INTELLIGENCE, 'Inteligência', atributos.inteligencia),
      (Ability.WISDOM, 'Sabedoria', atributos.sabedoria),
      (Ability.CHARISMA, 'Carisma', atributos.carisma),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final colunas = constraints.maxWidth >= 480 ? 3 : 2;
        final largura = (constraints.maxWidth - (colunas - 1) * 10) / colunas;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: entradas.map((entrada) {
            final modificador = atributos.modificador(entrada.$1);
            return SizedBox(
              width: largura,
              child: Card(
                elevation: 0,
                color: Theme.of(context).colorScheme.primaryContainer
                    .withValues(alpha: 0.4),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    children: [
                      Text(
                        entrada.$2,
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${entrada.$3}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        modificador >= 0 ? '+$modificador' : '$modificador',
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _ListaPericias extends StatelessWidget {
  final Character character;

  const _ListaPericias({required this.character});

  @override
  Widget build(BuildContext context) {
    if (character.skills.isEmpty) {
      return const Text('Nenhuma perícia registrada.');
    }

    return Column(
      children: character.skills.entries.map((entry) {
        return ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            entry.value.proficient ? Icons.star : Icons.star_border,
            color: entry.value.proficient ? Colors.amber[700] : Colors.grey,
          ),
          title: Text(entry.key.label),
          trailing: Text(
            '${entry.value.value}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        );
      }).toList(),
    );
  }
}

class _ListaResistencias extends StatelessWidget {
  final Character character;

  const _ListaResistencias({required this.character});

  @override
  Widget build(BuildContext context) {
    if (character.savingThrows.isEmpty) {
      return const Text('Nenhum teste de resistência registrado.');
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: character.savingThrows.entries.map((entry) {
        final info = entry.value;
        return Chip(
          avatar: Icon(
            info.proficient ? Icons.verified : Icons.verified_outlined,
            size: 18,
            color: info.proficient ? Colors.green : Colors.grey,
          ),
          label: Text('${entry.key.label}: ${info.value}'),
        );
      }).toList(),
    );
  }
}

class _SecaoTitulo extends StatelessWidget {
  final String titulo;
  final IconData icone;

  const _SecaoTitulo({required this.titulo, required this.icone});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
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

class _LinhaInfo extends StatelessWidget {
  final List<(String, String)> pares;

  const _LinhaInfo({required this.pares});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: pares.map((par) {
          return Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  par.$1,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                Text(
                  par.$2,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
