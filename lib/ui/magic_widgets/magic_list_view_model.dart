import 'package:flutter/foundation.dart';

class MagicListViewModel<T> extends ChangeNotifier {
  final Future<List<T>> Function({required int page, required int size}) _listar;
  MagicListViewModel(this._listar);
  List<T> _itens = [];
  bool _isLoading = false;
  String? _errorMessage;
  int _page = 0;
  static const int pageSize = 50;
  bool _hasNext = false;
  bool _disposed = false;

  List<T> get itens => List.unmodifiable(_itens);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get page => _page;
  bool get hasNext => _hasNext;

  Future<void> carregar({int page = 0}) async {
    if (_isLoading || _disposed || page < 0) return;
    await _executar(() => _carregar(page));
  }

  Future<void> _carregar(int page) async {
    final itens = await _listar(page: page, size: pageSize);
    _itens = itens;
    _page = page;
    _hasNext = itens.length == pageSize;
  }

  Future<bool> executarAcao(Future<void> Function() acao) async {
    if (_isLoading || _disposed) return false;
    return _executar(() async {
      await acao();
      try {
        await _carregar(_page);
        if (_itens.isEmpty && _page > 0) await _carregar(_page - 1);
      } catch (_) {
        _errorMessage = 'Operação concluída, mas não foi possível atualizar a lista. Recarregue.';
      }
    });
  }

  Future<bool> _executar(Future<void> Function() acao) async {
    _isLoading = true;
    _errorMessage = null;
    if (!_disposed) notifyListeners();
    try {
      await acao();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      if (!_disposed) notifyListeners();
    }
  }
  @override
  void dispose() { _disposed = true; super.dispose(); }
}
