import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../EndPoints/EndPoints.dart';
import '../../Model/Info.dart';
import '../../Model/RepositoryResult.dart';
import '../../Model/ServerResponse.dart';
import 'InfoRepositoryInt.dart';

class InfosRepositoryImpl implements InfosRepositoryInt {
  static const Duration _timeout = Duration(seconds: 30);

  static const Map<String, String> _jsonHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  // ─── Récupérer toutes les infos ─────────────────────────────────────────────
  // ⚠️  Le contrôleur Java déclare cet endpoint en POST (/info/all).
  @override
  Future<RepositoryResult<List<Infos>>> getAllInfos() async {
    try {
      final response = await http
          .get(
        Uri.parse(Endpoints.getAllInfos),
        headers: _jsonHeaders,
      )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final List<dynamic> jsonList =
        jsonDecode(response.body) as List<dynamic>;
        final infos = jsonList
            .map((e) => Infos.fromJson(e as Map<String, dynamic>))
            .toList();
        return RepositoryResult.ok(infos);
      }
      return RepositoryResult.fail(_parseError(response));
    } on SocketException {
      return RepositoryResult.fail(
          'Impossible de joindre le serveur. Vérifiez votre connexion.');
    } catch (e) {
      return RepositoryResult.fail('Erreur inattendue : $e');
    }
  }

  // ─── Créer une info ─────────────────────────────────────────────────────────
  // ⚠️  Le contrôleur Java déclare cet endpoint en GET avec @RequestParam.
  @override
  Future<RepositoryResult<ServerResponse>> createInfo({
    required String titre,
    required String message,
    required int typeInfoId,
  }) async {
    try {
      final body = jsonEncode({
        'titre':   titre,
        'message': message,
        'id':      typeInfoId, // InfoDTO utilise "id" pour le typeInfo
      });

      // Le contrôleur attend ?info=<json> en GET — on passe le body en query param.
      final uri = Uri.parse(Endpoints.createInfo)
          .replace(queryParameters: {'info': body});

      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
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

  // ─── Helpers privés ─────────────────────────────────────────────────────────

  String _parseError(http.Response response) {
    try {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return json['message'] as String? ??
          'Erreur serveur (${response.statusCode})';
    } catch (_) {
      return 'Erreur serveur (${response.statusCode})';
    }
  }
}