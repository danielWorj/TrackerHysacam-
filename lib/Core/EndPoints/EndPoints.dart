abstract class Endpoints {
  //  Configuration de base

  /// URL de base du serveur Spring Boot.
  static const String _baseUrl = 'http://10.0.2.2:8080';

  /// Préfixe commun à tous les endpoints de l'API REST.
  static const String _api = '$_baseUrl/api/hysacam';

  // ─── Module Hysacam ─────────────────────────────────────────────────────────
  static const String _hysacam = '$_api';
  static const String _ville = '$_api/ville';

  // Alertes
  static const String _alerteapi ='$_api/alerte';
  static const String creerAlerte = '$_alerteapi/create';
  static const String getAllAlertes = '$_alerteapi/all';
  static String getAlerteById(int id) => '$_alerteapi/alerte/$id';
  static String deleteAlerte(int id) => '$_alerteapi/delete/$id';

  // Infos  →  mappés sur HysacamControllerImpl (/api/hysacam/info/*)
  static const String _infoapi ='$_hysacam/ville/info';
  static const String getAllInfos    = '$_infoapi/all';
  static const String createInfo     = '$_infoapi/add';

  // ─── Module Quartier / Passage ──────────────────────────────────────────────
  static const String _quartier = '$_ville/quartier';
  static const String _passage  = '$_api/passage';

  static const String getAllPassages = '$_passage/all';
  static String getPassageById(int id)               => '$_passage/$id';
  static String getPassagesByQuartier(int quartierId) => '$_passage/quartier/$quartierId';
  static String getPassagesSemaine(String dateIso)   => '$_passage/semaine?date=$dateIso';
  static String getPassagesByDate(String dateIso)    => '$_passage/date/$dateIso';
  static const String creerPassage = '$_passage';
  static String updatePassage(int id) => '$_passage/$id';



  // ─── Helpers ────────────────────────────────────────────────────────────────

  /// Construit l'URL complète pour afficher une image serveur.
  /// Ex : [imageUrl("photo.jpg")] → "http://10.0.2.2:8080/api/hysacam/images/photo.jpg"
  static String imageUrl(String fileName) => '$_hysacam/images/$fileName';
}