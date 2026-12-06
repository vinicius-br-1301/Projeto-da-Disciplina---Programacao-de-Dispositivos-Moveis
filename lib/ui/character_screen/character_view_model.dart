import 'package:flutter/foundation.dart';

import '../../data/services/character_service.dart';
import '../../domain/entities/character.dart';
import '../../domain/entities/character_enums.dart';
import '../../domain/repositories/character_repository_interface.dart';
import 'character_form.dart';

class CharacterViewModel extends ChangeNotifier {
  final CharacterRepositoryInterface _repository;

  CharacterViewModel(this._repository);

  List<Character> _characters = [];
  CharacterType? _filtroTipo;
  Character? _selected;

  bool _isLoadingList = false;
  String? _listError;

  bool _isLoadingDetail = false;
  String? _detailError;

  bool _isSaving = false;
  String? _formError;

  bool _isDeleting = false;
  String? _deleteError;

  bool _isAdjustingHp = false;
  String? _adjustHpError;

  final Set<String> _cardsCarregando = <String>{};
  final Set<String> _cardsCarregados = <String>{};
  final Set<String> _cardsComFalha = <String>{};

  final Map<String, int> _tokensCards = <String, int>{};
  int _proximoToken = 0;
  int _tokenLista = 0;
  int _tokenDetalhe = 0;

  List<Character> get characters => List.unmodifiable(_characters);
  CharacterType? get filtroTipo => _filtroTipo;
  Character? get selected => _selected;

  bool get isLoadingList => _isLoadingList;
  String? get listError => _listError;

  bool get isLoadingDetail => _isLoadingDetail;
  String? get detailError => _detailError;

  bool get isSaving => _isSaving;
  String? get formError => _formError;

  bool get isDeleting => _isDeleting;
  String? get deleteError => _deleteError;

  bool get isAdjustingHp => _isAdjustingHp;
  String? get adjustHpError => _adjustHpError;

  bool cardEstaCarregando(String id) => _cardsCarregando.contains(id);

  bool cardTemFalha(String id) => _cardsComFalha.contains(id);

  List<Character> get charactersFiltrados {
    if (_filtroTipo == null) return characters;
    return _characters
        .where((character) => character.type == _filtroTipo)
        .toList();
  }

  void setFiltroTipo(CharacterType? tipo) {
    if (_filtroTipo == tipo) return;
    _filtroTipo = tipo;
    notifyListeners();
  }

  void limparErroLista() {
    if (_listError == null) return;
    _listError = null;
    notifyListeners();
  }

  void limparErroDetalhe() {
    if (_detailError == null) return;
    _detailError = null;
    notifyListeners();
  }

  void limparErroFormulario() {
    if (_formError == null) return;
    _formError = null;
    notifyListeners();
  }

  void limparErroDelete() {
    if (_deleteError == null) return;
    _deleteError = null;
    notifyListeners();
  }

  void limparErroAjusteVida() {
    if (_adjustHpError == null) return;
    _adjustHpError = null;
    notifyListeners();
  }

  void limparSelecao() {
    final precisaNotificar = _selected != null || _isLoadingDetail;
    _tokenDetalhe = ++_proximoToken;
    _selected = null;
    _isLoadingDetail = false;
    if (precisaNotificar) notifyListeners();
  }

  Future<void> carregarPersonagens({String? keyword}) async {
    final token = ++_proximoToken;
    _tokenLista = token;
    _isLoadingList = true;
    _listError = null;
    _limparCardsEmVoo();
    _cardsCarregados.clear();
    _cardsComFalha.clear();
    notifyListeners();

    try {
      final personagens = await _repository.listar(keyword: keyword);
      if (token != _tokenLista) return;
      _characters = personagens;
    } catch (e) {
      if (token != _tokenLista) return;
      _listError = _formatarErro(e);
    } finally {
      if (token == _tokenLista) {
        _isLoadingList = false;
        notifyListeners();
      }
    }
  }

  Future<Character?> carregarDetalhe(CharacterType type, String id) async {
    final token = ++_proximoToken;
    _tokenDetalhe = token;
    _isLoadingDetail = true;
    _detailError = null;
    _selected = null;
    notifyListeners();

    try {
      final character = await _repository.buscarPorId(type, id);
      if (token != _tokenDetalhe) return null;
      _selected = character;
      _substituirNaLista(character);
      _invalidarCard(character.id);
      _cardsCarregados.add(character.id);
      _cardsComFalha.remove(character.id);
      return character;
    } catch (e) {
      if (token != _tokenDetalhe) return null;
      _detailError = _formatarErro(e);
      return null;
    } finally {
      if (token == _tokenDetalhe) {
        _isLoadingDetail = false;
        notifyListeners();
      }
    }
  }

  Future<void> carregarDetalheDoCard(Character resumo) async {
    final id = resumo.id;
    if (id.isEmpty ||
        _cardsCarregados.contains(id) ||
        _cardsCarregando.contains(id) ||
        _cardsComFalha.contains(id)) {
      return;
    }

    final token = ++_proximoToken;
    _tokensCards[id] = token;
    _cardsCarregando.add(id);
    try {
      final detalhe = await _repository.buscarPorId(resumo.type, id);
      if (_tokensCards[id] != token) return;
      _substituirNaLista(detalhe);
      _cardsCarregados.add(id);
      _cardsComFalha.remove(id);
      if (_selected?.id == detalhe.id) {
        _selected = detalhe;
      }
    } catch (_) {
      if (_tokensCards[id] != token) return;
      _cardsComFalha.add(id);
    } finally {
      if (_tokensCards[id] == token) {
        _cardsCarregando.remove(id);
        _tokensCards.remove(id);
        notifyListeners();
      }
    }
  }

  Future<bool> criar(Character character) async {
    _isSaving = true;
    _formError = null;
    notifyListeners();

    try {
      final criado = await _repository.criar(character);
      _characters = [criado, ..._characters];
      _selected = criado;
      _invalidarCard(criado.id);
      _cardsCarregados.add(criado.id);
      _cardsComFalha.remove(criado.id);
      return true;
    } catch (e) {
      _formError = _formatarErro(e);
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> atualizar(Character character) async {
    _isSaving = true;
    _formError = null;
    notifyListeners();

    try {
      final atualizado = await _repository.atualizar(character);
      _invalidarCard(atualizado.id);
      _substituirNaLista(atualizado);
      _selected = atualizado;
      _cardsCarregados.add(atualizado.id);
      _cardsComFalha.remove(atualizado.id);
      return true;
    } catch (e) {
      _formError = _formatarErro(e);
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> salvarFormulario(
    CharacterFormData data, {
    String? idEdicao,
  }) async {
    final erro = validarFormulario(data);
    if (erro != null) {
      _formError = erro;
      notifyListeners();
      return false;
    }

    final personagem = montarPersonagem(data, id: idEdicao ?? '');
    return idEdicao == null ? criar(personagem) : atualizar(personagem);
  }

  Future<bool> deletar(CharacterType type, String id) async {
    _isDeleting = true;
    _deleteError = null;
    notifyListeners();

    try {
      await _repository.deletar(type, id);
      _characters = _characters.where((c) => c.id != id).toList();
      _invalidarCard(id);
      _cardsCarregados.remove(id);
      _cardsComFalha.remove(id);
      if (_selected?.id == id) {
        _selected = null;
      }
      return true;
    } catch (e) {
      _deleteError = _formatarErro(e);
      return false;
    } finally {
      _isDeleting = false;
      notifyListeners();
    }
  }

  Future<bool> aplicarDano(CharacterType type, String id, int amount) {
    return _executarAcao(() => _repository.aplicarDano(type, id, amount));
  }

  Future<bool> curar(CharacterType type, String id, int amount) {
    return _executarAcao(() => _repository.curar(type, id, amount));
  }

  Future<bool> _executarAcao(Future<Character> Function() acao) async {
    _isAdjustingHp = true;
    _adjustHpError = null;
    notifyListeners();

    try {
      final atualizado = await acao();
      _invalidarCard(atualizado.id);
      _substituirNaLista(atualizado);
      _cardsCarregados.add(atualizado.id);
      _cardsComFalha.remove(atualizado.id);
      if (_selected?.id == atualizado.id) {
        _selected = atualizado;
      }
      return true;
    } catch (e) {
      _adjustHpError = _formatarErro(e);
      return false;
    } finally {
      _isAdjustingHp = false;
      notifyListeners();
    }
  }

  String? validarObrigatorio(String? valor, String campo) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return 'Informe $campo.';
    if (campo == 'o nome' && texto.length > 100) {
      return 'O nome deve ter no máximo 100 caracteres.';
    }
    return null;
  }

  String? validarInteiro(
    String? valor,
    String campo, {
    int? minimo,
    int? maximo,
    bool obrigatorio = false,
  }) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) {
      return obrigatorio ? 'Informe $campo.' : null;
    }

    final numero = int.tryParse(texto);
    if (numero == null) return 'Informe um número inteiro para $campo.';
    if (minimo != null && numero < minimo) {
      return '$campo deve ser maior ou igual a $minimo.';
    }
    if (maximo != null && numero > maximo) {
      return '$campo deve ser menor ou igual a $maximo.';
    }
    return null;
  }

  String? validarDecimal(String? valor, String campo, {bool positivo = false}) {
    final texto = valor?.trim().replaceAll(',', '.') ?? '';
    if (texto.isEmpty) return null;

    final numero = double.tryParse(texto);
    if (numero == null) return 'Informe um número válido para $campo.';
    if (positivo && numero <= 0) {
      return '$campo deve ser maior que zero.';
    }
    return null;
  }

  String? validarFormulario(CharacterFormData data) {
    final erros = <String?>[
      validarObrigatorio(data.name, 'o nome'),
      validarInteiro(
        data.hitPoints,
        'Pontos de vida',
        minimo: 1,
        obrigatorio: true,
      ),
      validarInteiro(data.currentHitPoints, 'Vida atual', minimo: 0),
      validarInteiro(
        data.armorClass,
        'Classe de armadura',
        minimo: 0,
        obrigatorio: true,
      ),
      validarObrigatorio(data.speed, 'o deslocamento'),
      validarInteiro(
        data.proficiencyBonus,
        'Bônus de proficiência',
        minimo: 2,
        maximo: 9,
      ),
      validarInteiro(data.forca, 'Força', minimo: 1, obrigatorio: true),
      validarInteiro(data.destreza, 'Destreza', minimo: 1, obrigatorio: true),
      validarInteiro(
        data.constituicao,
        'Constituição',
        minimo: 1,
        obrigatorio: true,
      ),
      validarInteiro(
        data.inteligencia,
        'Inteligência',
        minimo: 1,
        obrigatorio: true,
      ),
      validarInteiro(data.sabedoria, 'Sabedoria', minimo: 1, obrigatorio: true),
      validarInteiro(data.carisma, 'Carisma', minimo: 1, obrigatorio: true),
    ];

    if (data.tipo != CharacterType.PLAYER && data.skills.length > 1) {
      erros.add('Monstros e NPCs podem ter no máximo 1 perícia.');
    }

    switch (data.tipo) {
      case CharacterType.MONSTER:
        erros.addAll([
          validarObrigatorio(data.monsterType, 'o tipo do monstro'),
          validarDecimal(
            data.challengeRating,
            'Nível de desafio',
            positivo: true,
          ),
          validarInteiro(data.xpBase, 'XP base', minimo: 0),
        ]);
        break;
      case CharacterType.NPC:
        erros.add(validarObrigatorio(data.occupation, 'a ocupação'));
        break;
      case CharacterType.PLAYER:
        erros.addAll([
          validarObrigatorio(data.race, 'a raça'),
          validarObrigatorio(data.charClass, 'a classe'),
          validarInteiro(
            data.level,
            'Nível',
            minimo: 1,
            maximo: 20,
            obrigatorio: true,
          ),
          validarDecimal(data.money, 'Dinheiro', positivo: true),
        ]);
        break;
    }

    for (final erro in erros) {
      if (erro != null) return erro;
    }
    return null;
  }

  Character montarPersonagem(CharacterFormData data, {String id = ''}) {
    final hitPoints = _inteiroValor(data.hitPoints, 0);
    final hpAtualTexto = data.currentHitPoints.trim();
    final currentHitPoints = hpAtualTexto.isEmpty
        ? hitPoints
        : _inteiroValor(hpAtualTexto, hitPoints);

    final attributes = Atributos(
      forca: _inteiroValor(data.forca, 10),
      destreza: _inteiroValor(data.destreza, 10),
      constituicao: _inteiroValor(data.constituicao, 10),
      inteligencia: _inteiroValor(data.inteligencia, 10),
      sabedoria: _inteiroValor(data.sabedoria, 10),
      carisma: _inteiroValor(data.carisma, 10),
    );

    final skills = <Skill, SkillInfo>{
      for (final skill in data.skills)
        skill: const SkillInfo(value: 0, proficient: true),
    };
    final savingThrows = <Ability, SaveInfo>{
      for (final ability in data.savingThrows)
        ability: const SaveInfo(value: 0, proficient: true),
    };

    return Character(
      id: id,
      type: data.tipo,
      name: data.name.trim(),
      hitPoints: hitPoints,
      currentHitPoints: currentHitPoints,
      armorClass: _inteiroValor(data.armorClass, 0),
      speed: data.speed.trim(),
      alignment: data.alignment,
      proficiencyBonus: _inteiroValor(data.proficiencyBonus, 2),
      attributes: attributes,
      skills: skills,
      savingThrows: savingThrows,
      size: data.tipo == CharacterType.MONSTER ? data.size : null,
      monsterType: data.tipo == CharacterType.MONSTER
          ? data.monsterType.trim()
          : null,
      subtype: data.tipo == CharacterType.MONSTER
          ? _textoOpcional(data.subtype)
          : null,
      challengeRating: data.tipo == CharacterType.MONSTER
          ? _decimalValor(data.challengeRating)
          : null,
      xpBase: data.tipo == CharacterType.MONSTER
          ? _inteiroOpcionalValor(data.xpBase)
          : null,
      actions: data.tipo == CharacterType.MONSTER
          ? _listaDeAcoes(data.actions)
          : const [],
      occupation: data.tipo == CharacterType.NPC
          ? data.occupation.trim()
          : null,
      description: data.tipo == CharacterType.NPC
          ? _textoOpcional(data.description)
          : null,
      isHostile: data.tipo == CharacterType.NPC ? data.isHostile : null,
      reward: data.tipo == CharacterType.NPC
          ? _textoOpcional(data.reward)
          : null,
      race: data.tipo == CharacterType.PLAYER ? data.race.trim() : null,
      charClass: data.tipo == CharacterType.PLAYER
          ? data.charClass.trim()
          : null,
      subclass: data.tipo == CharacterType.PLAYER
          ? _textoOpcional(data.subclass)
          : null,
      level: data.tipo == CharacterType.PLAYER
          ? _inteiroValor(data.level, 1)
          : null,
      money: data.tipo == CharacterType.PLAYER
          ? _decimalValor(data.money)
          : null,
    );
  }

  void _limparCardsEmVoo() {
    _tokensCards.clear();
    _cardsCarregando.clear();
  }

  void _invalidarCard(String id) {
    _tokensCards.remove(id);
    _cardsCarregando.remove(id);
  }

  void _substituirNaLista(Character atualizado) {
    final index = _characters.indexWhere((c) => c.id == atualizado.id);
    if (index != -1) {
      final novaLista = List<Character>.from(_characters);
      novaLista[index] = atualizado;
      _characters = novaLista;
    }
  }

  int _inteiroValor(String texto, int fallback) {
    return int.tryParse(texto.trim()) ?? fallback;
  }

  int? _inteiroOpcionalValor(String texto) {
    final valor = texto.trim();
    return valor.isEmpty ? null : int.tryParse(valor);
  }

  double? _decimalValor(String texto) {
    final valor = texto.trim().replaceAll(',', '.');
    return valor.isEmpty ? null : double.tryParse(valor);
  }

  String? _textoOpcional(String texto) {
    final valor = texto.trim();
    return valor.isEmpty ? null : valor;
  }

  List<String> _listaDeAcoes(String texto) {
    return texto
        .split(RegExp(r'[\n,]'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  String _formatarErro(Object e) {
    if (e is CharacterApiException) return e.toString();
    return e.toString().replaceFirst('Exception: ', '');
  }
}
