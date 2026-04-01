import 'package:flutter/foundation.dart';

import '../../Model/Info.dart';
import '../../Repository/Info/InfoRepositoryImpl.dart';
import '../../Repository/Info/InfoRepositoryInt.dart';

/// États possibles de l'écran Infos.
enum InfosState { idle, loading, success, error }

/// Controller (ChangeNotifier) pour l'écran des informations HYSACAM.
/// Fait le lien entre l'UI et le repository.
class InfosController extends ChangeNotifier {
  final InfosRepositoryInt _repository;

  InfosController({InfosRepositoryInt? repository})
      : _repository = repository ?? InfosRepositoryImpl();

  // ─── État ──────────────────────────────────────────────────────────────────

  InfosState _state = InfosState.idle;
  List<Infos> _infos = [];
  String? _errorMessage;

  // ─── Getters ───────────────────────────────────────────────────────────────

  InfosState get state        => _state;
  List<Infos> get infos       => List.unmodifiable(_infos);
  String?     get errorMessage => _errorMessage;

  bool get isLoading => _state == InfosState.loading;
  bool get hasError  => _state == InfosState.error;
  bool get isEmpty   => _state == InfosState.success && _infos.isEmpty;

  // ─── Actions ───────────────────────────────────────────────────────────────

  /// Charge la liste des infos depuis l'API.
  Future<void> loadInfos() async {
    _setState(InfosState.loading);

    final result = await _repository.getAllInfos();

    if (result.success) {
      _infos = result.data!;
      _errorMessage = null;
      _setState(InfosState.success);
    } else {
      _errorMessage = result.error;
      _setState(InfosState.error);
    }
  }

  /// Recharge les infos (alias pratique pour le pull-to-refresh).
  Future<void> refresh() => loadInfos();

  // ─── Helpers privés ────────────────────────────────────────────────────────

  void _setState(InfosState newState) {
    _state = newState;
    notifyListeners();
  }
}