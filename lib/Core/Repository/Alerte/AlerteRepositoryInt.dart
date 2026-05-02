import 'dart:io';

import '../../Model/Alerte.dart';
import '../../Model/RepositoryResult.dart';
import '../../Model/ServerResponse.dart';

abstract interface class AlerteRepositoryInt {
  // POST /hysacam/api/alerte/create
  // Pas besoin de poubelleId : le backend trouve la poubelle la plus proche via Haversine
  Future<RepositoryResult<ServerResponse>> creerAlerte({
    required File imageFile,
  });

  // GET /hysacam/api/alerte/all
  Future<RepositoryResult<List<Alerte>>> getAllAlertes();

  // DELETE /hysacam/api/alerte/delete/{id}
  Future<RepositoryResult<ServerResponse>> deleteAlerte(int id);
}