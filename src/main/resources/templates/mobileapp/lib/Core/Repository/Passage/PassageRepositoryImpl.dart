import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../EndPoints/EndPoints.dart';
import '../../Model/Passage.dart';
import '../../Model/RepositoryResult.dart';
import '../../Model/ServerResponse.dart';
import 'PassageRepositoryInt.dart';

class PassageRepositoryImpl implements PassageRepositoryInt {
  static const Duration _timeout = Duration(seconds: 30);

  static const Map<String, String> _jsonHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  // Récupérer tous les passages

  @override
  Future<RepositoryResult<List<Passage>>> getAllPassages() async {
    try {
      final response = await http
          .get(Uri.parse(Endpoints.getAllPassages), headers: _jsonHeaders)
          .timeout(_timeout);

      if (response.statusCode == 200) {
        print(response.body);
        return RepositoryResult.ok(_parseList(response.body));
      }
      return RepositoryResult.fail(_parseError(response));
    } on SocketException {
      return RepositoryResult.fail(
          'Impossible de joindre le serveur. Vérifiez votre connexion.');
    } catch (e) {
      return RepositoryResult.fail('Erreur inattendue : $e');
    }
  }

  // ─── Récupérer un passage par ID
  @override
  Future<RepositoryResult<Passage>> getPassageById(int id) async {
    try {
      final response = await http
          .get(Uri.parse(Endpoints.getPassageById(id)), headers: _jsonHeaders)
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return RepositoryResult.ok(Passage.fromJson(json));
      }
      return RepositoryResult.fail(_parseError(response));
    } on SocketException {
      return RepositoryResult.fail(
          'Impossible de joindre le serveur. Vérifiez votre connexion.');
    } catch (e) {
      return RepositoryResult.fail('Erreur inattendue : $e');
    }
  }

  // ─── Récupérer les passages par quartier

  @override
  Future<RepositoryResult<List<Passage>>> getPassagesByQuartier(
      int quartierId) async {
    try {
      final response = await http
          .get(
        Uri.parse(Endpoints.getPassagesByQuartier(quartierId)),
        headers: _jsonHeaders,
      )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        return RepositoryResult.ok(_parseList(response.body));
      }
      return RepositoryResult.fail(_parseError(response));
    } on SocketException {
      return RepositoryResult.fail(
          'Impossible de joindre le serveur. Vérifiez votre connexion.');
    } catch (e) {
      return RepositoryResult.fail('Erreur inattendue : $e');
    }
  }

  // ─── Récupérer les passages d'une semaine

  @override
  Future<RepositoryResult<List<Passage>>> getPassagesSemaine(
      DateTime date) async {
    try {
      final response = await http
          .get(
        Uri.parse(Endpoints.getPassagesSemaine(_formatDateIso(date))),
        headers: _jsonHeaders,
      )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        return RepositoryResult.ok(_parseList(response.body));
      }
      return RepositoryResult.fail(_parseError(response));
    } on SocketException {
      return RepositoryResult.fail(
          'Impossible de joindre le serveur. Vérifiez votre connexion.');
    } catch (e) {
      return RepositoryResult.fail('Erreur inattendue : $e');
    }
  }

  // ─── Récupérer les passages d'une date précise ──────────────────────────────

  @override
  Future<RepositoryResult<List<Passage>>> getPassagesByDate(
      DateTime date) async {
    try {
      final response = await http
          .get(
        Uri.parse(Endpoints.getPassagesByDate(_formatDateIso(date))),
        headers: _jsonHeaders,
      )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        return RepositoryResult.ok(_parseList(response.body));
      }
      return RepositoryResult.fail(_parseError(response));
    } on SocketException {
      return RepositoryResult.fail(
          'Impossible de joindre le serveur. Vérifiez votre connexion.');
    } catch (e) {
      return RepositoryResult.fail('Erreur inattendue : $e');
    }
  }

  // ─── Créer un passage ───────────────────────────────────────────────────────

  @override
  Future<RepositoryResult<ServerResponse>> creerPassage({
    required DateTime datePassage,
    required String periode,
    required int quartierId,
    String status = 'En cours',
  }) async {
    try {
      final body = jsonEncode({
        'datePassage': _formatDateIso(datePassage),
        'status': status,
        'periode': periode,
        'quartier': {'id': quartierId},
      });

      final response = await http
          .post(
        Uri.parse(Endpoints.creerPassage),
        headers: _jsonHeaders,
        body: body,
      )
          .timeout(_timeout);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return RepositoryResult.ok(ServerResponse.fromJson(json));
      }
      return RepositoryResult.fail(_parseError(response));
    } on SocketException {
      return RepositoryResult.fail(
          'Impossible de joindre le serveur. Vérifiez votre connexion.');
    } catch (e) {
      return RepositoryResult.fail('Erreur inattendue : $e');
    }
  }

  // Mettre à jour un passage

  @override
  Future<RepositoryResult<Passage>> updatePassage({
    required int id,
    DateTime? datePassage,
    String? status,
    String? periode,
    int? quartierId,
  }) async {
    try {
      final Map<String, dynamic> body = {};
      if (datePassage != null) body['datePassage'] = _formatDateIso(datePassage);
      if (status != null) body['status'] = status;
      if (periode != null) body['periode'] = periode;
      if (quartierId != null) body['quartier'] = {'id': quartierId};

      final response = await http
          .put(
        Uri.parse(Endpoints.updatePassage(id)),
        headers: _jsonHeaders,
        body: jsonEncode(body),
      )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return RepositoryResult.ok(Passage.fromJson(json));
      }
      return RepositoryResult.fail(_parseError(response));
    } on SocketException {
      return RepositoryResult.fail(
          'Impossible de joindre le serveur. Vérifiez votre connexion.');
    } catch (e) {
      return RepositoryResult.fail('Erreur inattendue : $e');
    }
  }

  // Helpers privés

  List<Passage> _parseList(String body) {
    final List<dynamic> jsonList = jsonDecode(body) as List<dynamic>;
    return jsonList
        .map((e) => Passage.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  String _parseError(http.Response response) {
    try {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return json['message'] as String? ??
          'Erreur serveur (${response.statusCode})';
    } catch (_) {
      return 'Erreur serveur (${response.statusCode})';
    }
  }

  String _formatDateIso(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}