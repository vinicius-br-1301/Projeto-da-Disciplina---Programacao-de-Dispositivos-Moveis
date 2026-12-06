import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/character.dart';
import '../../domain/entities/character_enums.dart';
import 'character_routes.dart';
import 'character_view_model.dart';

class CharacterListScreen extends StatefulWidget {
  const CharacterListScreen({super.key});

  @override
  State<CharacterListScreen> createState() => _CharacterListScreenState();
}

class _CharacterListScreenState extends State<CharacterListScreen> {
  final TextEditingController _buscaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CharacterViewModel>().carregarPersonagens();
    });
  }

  @override
  void dispose() {
    _buscaController.dispose();
    super.dispose();
  }

  void _buscar() {
    context.read<CharacterViewModel>().carregarPersonagens(
      keyword: _buscaController.text,
    );
  }

  Future<void> _novoPersonagem() async {
    final tipo = await _selecionarTipoPersonagem(context);
    if (tipo == null || !mounted) return;

    await Navigator.pushNamed(context, CharacterRoutes.formForType(tipo));
  }

  void _abrirDetalhe(Character personagem) {
    Navigator.pushNamed(context, CharacterRoutes.detail, arguments: personagem);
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

  IconData _iconeTipo(CharacterType tipo) {
    switch (tipo) {
      case CharacterType.MONSTER:
        return Icons.cruelty_free;
      case CharacterType.NPC:
        return Icons.record_voice_over;
      case CharacterType.PLAYER:
        return Icons.person;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _buscaController,
                    decoration: InputDecoration(
                      labelText: 'Buscar personagem por nome',
                      border: const OutlineInputBorder(),
                      isDense: true,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _buscaController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _buscaController.clear();
                                _buscar();
                                setState(() {});
                              },
                            )
                          : null,
                    ),
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _buscar(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: _buscar,
                  tooltip: 'Buscar / Atualizar',
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
          ),
          _FiltrosTipo(
            onChanged: (tipo) =>
                context.read<CharacterViewModel>().setFiltroTipo(tipo),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Consumer<CharacterViewModel>(
              builder: (context, viewModel, child) {
                final personagens = viewModel.charactersFiltrados;

                if (viewModel.isLoadingList && personagens.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (viewModel.listError != null && personagens.isEmpty) {
                  return _EstadoErro(
                    mensagem: viewModel.listError!,
                    onTentarNovamente: _buscar,
                  );
                }

                if (personagens.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Nenhum personagem encontrado.\n'
                        'Use o botão abaixo para criar o primeiro.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => viewModel.carregarPersonagens(
                    keyword: _buscaController.text,
                  ),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                    itemCount: personagens.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final personagem = personagens[index];
                      return _CharacterCard(
                        key: ValueKey(personagem.id),
                        personagem: personagem,
                        cor: _corTipo(personagem.type),
                        icone: _iconeTipo(personagem.type),
                        onTap: () => _abrirDetalhe(personagem),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _novoPersonagem,
        icon: const Icon(Icons.add),
        label: const Text('Novo Personagem'),
      ),
    );
  }
}

class _FiltrosTipo extends StatelessWidget {
  final ValueChanged<CharacterType?> onChanged;

  const _FiltrosTipo({required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final filtroAtual = context.watch<CharacterViewModel>().filtroTipo;

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('Todos'),
              selected: filtroAtual == null,
              onSelected: (_) => onChanged(null),
            ),
          ),
          ...CharacterType.values.map((tipo) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(tipo.label),
                selected: filtroAtual == tipo,
                onSelected: (_) => onChanged(tipo),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _CharacterCard extends StatefulWidget {
  final Character personagem;
  final Color cor;
  final IconData icone;
  final VoidCallback onTap;

  const _CharacterCard({
    super.key,
    required this.personagem,
    required this.cor,
    required this.icone,
    required this.onTap,
  });

  @override
  State<_CharacterCard> createState() => _CharacterCardState();
}

class _CharacterCardState extends State<_CharacterCard> {
  @override
  void initState() {
    super.initState();
    _agendarDetalhe();
  }

  @override
  void didUpdateWidget(covariant _CharacterCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.personagem.id != widget.personagem.id) {
      _agendarDetalhe();
    }
  }

  void _agendarDetalhe() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CharacterViewModel>().carregarDetalheDoCard(
        widget.personagem,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final personagem = widget.personagem;
    final infoEspecifica = _infoEspecificaDoCard(personagem);
    final vida = personagem.currentHitPoints == personagem.hitPoints
        ? 'HP ${personagem.hitPoints}'
        : 'HP ${personagem.currentHitPoints}/${personagem.hitPoints}';

    return Card(
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: widget.cor.withValues(alpha: 0.15),
                child: Icon(widget.icone, color: widget.cor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      personagem.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$vida • CA ${personagem.armorClass}',
                      style: TextStyle(color: Colors.grey[700], fontSize: 13),
                    ),
                    if (infoEspecifica != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        infoEspecifica,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: widget.cor,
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
        ),
      ),
    );
  }
}

class _EstadoErro extends StatelessWidget {
  final String mensagem;
  final VoidCallback onTentarNovamente;

  const _EstadoErro({required this.mensagem, required this.onTentarNovamente});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 48, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text(
              'Erro ao carregar personagens:\n$mensagem',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onTentarNovamente,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}

Future<CharacterType?> _selecionarTipoPersonagem(BuildContext context) {
  return showModalBottomSheet<CharacterType>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'O que voc� vai criar?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const _TipoTile(
              tipo: CharacterType.MONSTER,
              icone: Icons.cruelty_free,
              cor: Colors.red,
              descricao: 'Criatura para combates e encontros',
            ),
            const _TipoTile(
              tipo: CharacterType.NPC,
              icone: Icons.record_voice_over,
              cor: Colors.orange,
              descricao: 'Figurante, aliado ou inimigo da narrativa',
            ),
            const _TipoTile(
              tipo: CharacterType.PLAYER,
              icone: Icons.person,
              cor: Colors.indigo,
              descricao: 'Personagem controlado por um jogador',
            ),
            const SizedBox(height: 12),
          ],
        ),
      );
    },
  );
}

class _TipoTile extends StatelessWidget {
  final CharacterType tipo;
  final IconData icone;
  final Color cor;
  final String descricao;

  const _TipoTile({
    required this.tipo,
    required this.icone,
    required this.cor,
    required this.descricao,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: cor.withValues(alpha: 0.15),
        child: Icon(icone, color: cor),
      ),
      title: Text(tipo.label, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(descricao),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.pop(context, tipo),
    );
  }
}

class CharacterCardInfo {
  static String? especifico(Character personagem) {
    return _infoEspecificaDoCard(personagem);
  }
}

String? _infoEspecificaDoCard(Character personagem) {
  final partes = switch (personagem.type) {
    CharacterType.MONSTER => _infoMonstro(personagem),
    CharacterType.NPC => _infoNpc(personagem),
    CharacterType.PLAYER => _infoJogador(personagem),
  };
  if (partes.isEmpty) return null;
  return partes.join(' • ');
}

List<String> _infoMonstro(Character personagem) {
  final partes = <String>[];
  final tipo = personagem.monsterType?.trim();
  if (tipo != null && tipo.isNotEmpty) partes.add(tipo);
  if (personagem.size != null) partes.add(personagem.size!.label);
  if (personagem.challengeRating != null) {
    partes.add('ND ${_formatarNumero(personagem.challengeRating!)}');
  }
  return partes;
}

List<String> _infoNpc(Character personagem) {
  final partes = <String>[];
  final ocupacao = personagem.occupation?.trim();
  if (ocupacao != null && ocupacao.isNotEmpty) partes.add(ocupacao);
  if (personagem.isHostile == true) partes.add('Hostil');
  return partes;
}

List<String> _infoJogador(Character personagem) {
  final partes = <String>[];
  final raca = personagem.race?.trim();
  final classe = personagem.charClass?.trim();
  if (raca != null && raca.isNotEmpty) partes.add(raca);
  if (classe != null && classe.isNotEmpty) partes.add(classe);
  if (personagem.level != null) partes.add('Nível ${personagem.level}');
  return partes;
}

String _formatarNumero(double valor) {
  if (valor == valor.roundToDouble()) return valor.toInt().toString();
  return valor.toString();
}
