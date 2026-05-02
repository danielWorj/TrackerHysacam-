import 'package:flutter/foundation.dart';

import '../../Model/Passage.dart';
import '../../Repository/Passage/PassageRepositoryImpl.dart';
import '../../Repository/Passage/PassageRepositoryInt.dart';


/// États possibles du PassageController.
enum PassageState { idle, loading, success, error }

/// Controller de l'entité [Passage].
///
/// Dépend de [PassageRepositoryInt] (interface) et non de l'implémentation
/// concrète — ce qui permet de :
///   - Injecter un mock en test sans modifier le controller ni l'UI
///   - Swapper l'implémentation (cache local, etc.) sans aucun impact
///
/// ─── Utilisation sans Provider ────────────────────────────────────────────────
/// ```dart
/// // Production — injecte PassageRepositoryImpl par défaut
/// final ctrl = PassageController();
///
/// // Test — injecte un mock
/// final ctrl = PassageController(repository: MockPassageRepository());
/// ```
///
/// ─── Utilisation avec Provider ────────────────────────────────────────────────
/// ```dart
/// ChangeNotifierProvider(create: (_) => PassageController()..loadPassagesSemaine(DateTime.now()))
/// ```
class PassageController extends ChangeNotifier {
  /// Dépendance sur l'INTERFACE — jamais sur l'implémentation concrète.
  final PassageRepositoryInt _repository;

  /// Par défaut, injecte [PassageRepositoryImpl] (HTTP réel).
  /// En test : `PassageController(repository: MockPassageRepository())`.
  PassageController({PassageRepositoryInt? repository})
      : _repository = repository ?? PassageRepositoryImpl();

  // ─── État interne ────────────────────────────────────────────────────────────

  PassageState _state = PassageState.idle;
  String? _errorMessage;
  String? _successMessage;

  /// Passages chargés — filtrés et exposés à l'UI via les getters.
  List<Passage> _passages = [];

  /// Passage sélectionné pour la vue détail.
  Passage? _selectedPassage;

  // ─── Getters publics ─────────────────────────────────────────────────────────

  PassageState get state => _state;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  List<Passage> get passages => List.unmodifiable(_passages);
  Passage? get selectedPassage => _selectedPassage;

  bool get isLoading => _state == PassageState.loading;
  bool get hasError => _state == PassageState.error;

  // ─── Filtrage côté client ────────────────────────────────────────────────────

  /// Retourne les passages d'un jour précis depuis [_passages].
  List<Passage> passagesDuJour(DateTime date) {
    return _passages.where((p) {
      if (p.datePassage == null) return false;
      return p.datePassage!.year == date.year &&
          p.datePassage!.month == date.month &&
          p.datePassage!.day == date.day;
    }).toList()
      ..sort(_sortByPeriode);
  }

  /// Retourne les passages de la semaine ISO contenant [date].
  List<Passage> passagesDeLaSemaine(DateTime date) {
    final lundi = _lundiDeLaSemaine(date);
    final dimanche = lundi.add(const Duration(days: 6));
    return _passages.where((p) {
      if (p.datePassage == null) return false;
      final d = p.datePassage!;
      return !d.isBefore(lundi) && !d.isAfter(dimanche);
    }).toList()
      ..sort((a, b) => (a.datePassage ?? DateTime.now())
          .compareTo(b.datePassage ?? DateTime.now()));
  }

  /// Retourne les jours distincts ayant au moins un passage dans la semaine de [date].
  /// Utilisé pour construire le sélecteur de jours dans [PassagesScreen].
  List<DateTime> joursAvecPassage(DateTime date) {
    final semaine = passagesDeLaSemaine(date);
    final Set<String> vus = {};
    final List<DateTime> jours = [];
    for (final p in semaine) {
      if (p.datePassage == null) continue;
      final key =
          '${p.datePassage!.year}-${p.datePassage!.month}-${p.datePassage!.day}';
      if (!vus.contains(key)) {
        vus.add(key);
        jours.add(p.datePassage!);
      }
    }
    jours.sort((a, b) => a.compareTo(b));
    return jours;
  }

  /// Retourne le prochain passage à venir pour un [quartierId] donné.
  Passage? prochainPassage(int quartierId) {
    final now = DateTime.now();
    final futurs = _passages.where((p) {
      if (p.datePassage == null) return false;
      if (p.quartier?.id != quartierId) return false;
      return p.datePassage!.isAfter(now) || p.isAujourdhui;
    }).toList()
      ..sort((a, b) => (a.datePassage ?? now).compareTo(b.datePassage ?? now));
    return futurs.isEmpty ? null : futurs.first;
  }

  // ─── Chargements réseau ──────────────────────────────────────────────────────

  /// Charge tous les passages via [PassageRepositoryInt.getAllPassages].
  Future<void> loadAllPassages() async {
    _setState(PassageState.loading);
    _clearMessages();

    final result = await _repository.getAllPassages();

    if (result.success && result.data != null) {
      _passages = result.data!;
      _setState(PassageState.success);
      return;
    }
    _errorMessage = result.error ?? 'Impossible de charger les passages.';
    _setState(PassageState.error);
  }

  /// Charge les passages de la semaine de [date] via [PassageRepositoryInt.getPassagesSemaine].
  /// Fallback automatique sur [getAllPassages] si l'endpoint n'existe pas.
  Future<void> loadPassagesSemaine(DateTime date) async {
    _setState(PassageState.loading);
    _clearMessages();

    final result = await _repository.getPassagesSemaine(date);

    if (result.success && result.data != null) {
      _passages = result.data!;
      _setState(PassageState.success);
      return;
    }

    // Fallback : charger tout et filtrer côté client
    final allResult = await _repository.getAllPassages();
    if (allResult.success && allResult.data != null) {
      _passages = allResult.data!;
      _setState(PassageState.success);
      return;
    }
    _errorMessage = allResult.error ?? 'Impossible de charger les passages.';
    _setState(PassageState.error);
  }

  /// Charge les passages d'un quartier via [PassageRepositoryInt.getPassagesByQuartier].
  Future<void> loadPassagesByQuartier(int quartierId) async {
    _setState(PassageState.loading);
    _clearMessages();

    final result = await _repository.getPassagesByQuartier(quartierId);

    if (result.success && result.data != null) {
      _passages = result.data!;
      _setState(PassageState.success);
      return;
    }
    _errorMessage =
        result.error ?? 'Impossible de charger les passages du quartier.';
    _setState(PassageState.error);
  }

  /// Charge le détail d'un passage via [PassageRepositoryInt.getPassageById].
  Future<void> loadPassageById(int id) async {
    _setState(PassageState.loading);
    _clearMessages();

    final result = await _repository.getPassageById(id);

    if (result.success && result.data != null) {
      _selectedPassage = result.data;
      _setState(PassageState.success);
      return;
    }
    _errorMessage = result.error ?? 'Passage introuvable.';
    _setState(PassageState.error);
  }

  /// Crée un passage via [PassageRepositoryInt.creerPassage].
  /// Retourne `true` si la création a réussi.
  Future<bool> creerPassage({
    required DateTime datePassage,
    required String periode,
    required int quartierId,
    String status = 'En cours',
  }) async {
    _setState(PassageState.loading);
    _clearMessages();

    final result = await _repository.creerPassage(
      datePassage: datePassage,
      periode: periode,
      quartierId: quartierId,
      status: status,
    );

    if (result.success && result.data != null) {
      _successMessage = result.data!.message;
      _setState(PassageState.success);
      return true;
    }
    _errorMessage = result.error ?? 'Erreur lors de la création.';
    _setState(PassageState.error);
    return false;
  }

  /// Met à jour un passage via [PassageRepositoryInt.updatePassage].
  /// Met à jour la liste locale sans recharger depuis le serveur.
  /// Retourne le [Passage] mis à jour, ou null en cas d'erreur.
  Future<Passage?> updatePassage({
    required int id,
    DateTime? datePassage,
    String? status,
    String? periode,
    int? quartierId,
  }) async {
    _setState(PassageState.loading);
    _clearMessages();

    final result = await _repository.updatePassage(
      id: id,
      datePassage: datePassage,
      status: status,
      periode: periode,
      quartierId: quartierId,
    );

    if (result.success && result.data != null) {
      final index = _passages.indexWhere((p) => p.id == id);
      if (index != -1) _passages[index] = result.data!;
      _successMessage = 'Passage mis à jour.';
      _setState(PassageState.success);
      return result.data;
    }
    _errorMessage = result.error ?? 'Erreur lors de la mise à jour.';
    _setState(PassageState.error);
    return null;
  }

  // ─── Reset ───────────────────────────────────────────────────────────────────

  void reset() {
    _setState(PassageState.idle);
    _clearMessages();
  }

  // ─── Helpers privés ──────────────────────────────────────────────────────────

  void _setState(PassageState newState) {
    _state = newState;
    notifyListeners();
  }

  void _clearMessages() {
    _errorMessage = null;
    _successMessage = null;
  }

  int _sortByPeriode(Passage a, Passage b) {
    const ordre = {'matin': 0, 'après-midi': 1, 'apres-midi': 1};
    final aOrdre = ordre[a.periode?.toLowerCase() ?? ''] ?? 99;
    final bOrdre = ordre[b.periode?.toLowerCase() ?? ''] ?? 99;
    return aOrdre.compareTo(bOrdre);
  }

  DateTime _lundiDeLaSemaine(DateTime date) =>
      date.subtract(Duration(days: date.weekday - 1));
}