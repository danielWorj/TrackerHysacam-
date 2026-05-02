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
  final AlerteRepositoryInt _repository;

  AlerteController({AlerteRepositoryInt? repository})
      : _repository = repository ?? AlerteRepositoryImpl();

  // ─── État interne ────────────────────────────────────────────────────────────

  AlerteState _state = AlerteState.idle;
  String? _errorMessage;
  String? _successMessage;
  List<Alerte> _alertes = [];

  // ─── Getters publics ─────────────────────────────────────────────────────────

  AlerteState get state => _state;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  List<Alerte> get alertes => List.unmodifiable(_alertes);

  bool get isLoading => _state == AlerteState.loading;
  bool get hasError => _state == AlerteState.error;

  // ─── Créer une alerte ────────────────────────────────────────────────────────
  // Plus de poubelleId : le backend trouve la poubelle la plus proche via Haversine
  // imageFile est obligatoire : le backend en a besoin pour la détection YOLO + GPS

  Future<bool> creerAlerte({required File imageFile}) async {
    _setState(AlerteState.loading);
    _clearMessages();

    final result = await _repository.creerAlerte(imageFile: imageFile);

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

  Future<void> getAllAlertes() async {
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

  // ─── Supprimer une alerte ────────────────────────────────────────────────────

  Future<bool> deleteAlerte(int id) async {
    _setState(AlerteState.loading);
    _clearMessages();

    final result = await _repository.deleteAlerte(id);

    if (result.success && result.data != null) {
      _alertes.removeWhere((a) => a.id == id); // mise à jour locale immédiate
      _successMessage = result.data!.message;
      _setState(AlerteState.success);
      return true;
    }

    _errorMessage = result.error ?? 'Erreur lors de la suppression.';
    _setState(AlerteState.error);
    return false;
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