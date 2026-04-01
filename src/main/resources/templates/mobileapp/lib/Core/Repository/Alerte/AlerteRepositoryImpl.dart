import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import '../../EndPoints/EndPoints.dart';
import '../../Model/Alerte.dart';
import '../../Model/RepositoryResult.dart';
import '../../Model/ServerResponse.dart';
import 'AlerteRepositoryInt.dart';

class AlerteRepositoryImpl implements AlerteRepositoryInt {
  static const Duration _timeout = Duration(seconds: 30);
  static const Map<String, String> _jsonHeaders = {'Accept': 'application/json'};

  @override
  Future<RepositoryResult<ServerResponse>> creerAlerte({
    required int poubelleId,
    File? imageFile,
  }) async {
    try {
      final uri = Uri.parse(Endpoints.creerAlerte);
      final request = http.MultipartRequest('POST', uri);
      request.headers.addAll(_jsonHeaders);
      print("l id de la poubelle :$poubelleId");
      request.files.add(
        http.MultipartFile.fromString(
          'alerteDTO',
          jsonEncode({'poubelle': poubelleId}),
          contentType: MediaType('application', 'json'),
        ),
      );

      if (imageFile != null) {
        final mimeType = lookupMimeType(imageFile.path) ?? 'application/octet-stream';
        final mimeParts = mimeType.split('/');
        final extension = imageFile.path.split('.').last;
        final uniqueFileName = 'alerte_${DateTime.now().millisecondsSinceEpoch}.$extension';

        request.files.add(
          await http.MultipartFile.fromPath(
            'file',
            imageFile.path,
            filename: uniqueFileName,
            contentType: MediaType(mimeParts[0], mimeParts[1]),
          ),
        );
      }

      final response = await http.Response.fromStream(await request.send().timeout(_timeout));

      if (response.statusCode == 200) {
        return RepositoryResult.ok(ServerResponse.fromJson(jsonDecode(response.body)));
      }
      return RepositoryResult.fail(_parseError(response));
    } on SocketException {
      return RepositoryResult.fail('Impossible de joindre le serveur. Vérifiez votre connexion.');
    } catch (e) {
      return RepositoryResult.fail('Erreur inattendue : $e');
    }
  }

  @override
  Future<RepositoryResult<List<Alerte>>> getAllAlertes() async {
    try {
      final response = await http
          .get(Uri.parse(Endpoints.getAllAlertes), headers: _jsonHeaders)
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        return RepositoryResult.ok(
          jsonList.map((e) => Alerte.fromJson(e as Map<String, dynamic>)).toList(),
        );
      }
      return RepositoryResult.fail(_parseError(response));
    } on SocketException {
      return RepositoryResult.fail('Impossible de joindre le serveur. Vérifiez votre connexion.');
    } catch (e) {
      return RepositoryResult.fail('Erreur inattendue : $e');
    }
  }

  @override
  Future<RepositoryResult<Alerte>> getAlerteById(int id) async {
    try {
      final response = await http
          .get(Uri.parse(Endpoints.getAlerteById(id)), headers: _jsonHeaders)
          .timeout(_timeout);

      if (response.statusCode == 200) {
        return RepositoryResult.ok(Alerte.fromJson(jsonDecode(response.body)));
      }
      return RepositoryResult.fail(_parseError(response));
    } on SocketException {
      return RepositoryResult.fail('Impossible de joindre le serveur. Vérifiez votre connexion.');
    } catch (e) {
      return RepositoryResult.fail('Erreur inattendue : $e');
    }
  }

  String _parseError(http.Response response) {
    try {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return json['message'] as String? ?? 'Erreur serveur (${response.statusCode})';
    } catch (_) {
      return 'Erreur serveur (${response.statusCode})';
    }
  }
}