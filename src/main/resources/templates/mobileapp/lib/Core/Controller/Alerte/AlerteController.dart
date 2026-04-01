import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../Model/Alerte.dart';
import '../../Repository/Alerte/AlerteRepositoryImpl.dart';
import '../../Repository/Alerte/AlerteRepositoryInt.dart';


/// États possibles du controller.
enum AlerteState {
  idle,     // repos — aucune opération en cours
  loading,  // requête en cours
  success,  // dernière opération réussie
  error,    // dernière opération échouée
}

class AlerteController extends ChangeNotifier {
  /// Dépendance sur l'INTERFACE — jamais sur l'implémentation concrète.
  final AlerteRepositoryInt _repository;

  /// Par défaut, injecte [AlerteRepositoryImpl] (implémentation HTTP réelle).
  /// En test, passer un mock : `AlerteController(repository: MockAlerteRepository())`.
  AlerteController({AlerteRepositoryInt? repository})
      : _repository = repository ?? AlerteRepositoryImpl();

  // ─── État interne ────────────────────────────────────────────────────────────

  AlerteState _state = AlerteState.idle;
  String? _errorMessage;
  String? _successMessage;

  List<Alerte> _alertes = [];
  Alerte? _selectedAlerte;

  // ─── Getters publics ─────────────────────────────────────────────────────────

  AlerteState get state => _state;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  List<Alerte> get alertes => List.unmodifiable(_alertes);
  Alerte? get selectedAlerte => _selectedAlerte;

  bool get isLoading => _state == AlerteState.loading;
  bool get hasError => _state == AlerteState.error;

  // ─── Créer une alerte ────────────────────────────────────────────────────────

  /// Envoie un signalement via [AlerteRepositoryInt.creerAlerte].
  /// Retourne `true` si l'opération a réussi.
  Future<bool> creerAlerte({
    required int poubelleId,
    File? imageFile,
  }) async {
    _setState(AlerteState.loading);
    _clearMessages();

    final result = await _repository.creerAlerte(
      poubelleId: poubelleId,
      imageFile: imageFile,
    );

    if (result.success && result.data != null) {
      _successMessage = result.data!.message;
      _setState(AlerteState.success);
      return true;
    }

    _errorMessage = result.error ?? 'Une erreur est survenue.';
    _setState(AlerteState.error);
    return false;
  }

  // ─── Charger toutes les alertes ──────────────────────────────────────────────

  /// Charge la liste via [AlerteRepositoryInt.getAllAlertes].
  Future<void> loadAllAlertes() async {
    _setState(AlerteState.loading);
    _clearMessages();

    final result = await _repository.getAllAlertes();

    if (result.success && result.data != null) {
      _alertes = result.data!;
      _setState(AlerteState.success);
      return;
    }

    _errorMessage = result.error ?? 'Impossible de charger les alertes.';
    _setState(AlerteState.error);
  }

  // ─── Charger une alerte par ID ───────────────────────────────────────────────

  /// Charge le détail via [AlerteRepositoryInt.getAlerteById].
  Future<void> loadAlerteById(int id) async {
    _setState(AlerteState.loading);
    _clearMessages();

    final result = await _repository.getAlerteById(id);

    if (result.success && result.data != null) {
      _selectedAlerte = result.data;
      _setState(AlerteState.success);
      return;
    }

    _errorMessage = result.error ?? 'Alerte introuvable.';
    _setState(AlerteState.error);
  }

  // ─── Reset ───────────────────────────────────────────────────────────────────

  void reset() {
    _setState(AlerteState.idle);
    _clearMessages();
  }

  // ─── Helpers privés ──────────────────────────────────────────────────────────

  void _setState(AlerteState newState) {
    _state = newState;
    notifyListeners();
  }

  void _clearMessages() {
    _errorMessage = null;
    _successMessage = null;
  }
}