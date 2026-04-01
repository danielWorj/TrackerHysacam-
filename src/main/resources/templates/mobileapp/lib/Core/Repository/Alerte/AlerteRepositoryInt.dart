import 'dart:io';

import '../../Model/Alerte.dart';
import '../../Model/RepositoryResult.dart';
import '../../Model/ServerResponse.dart';

abstract interface class AlerteRepositoryInt {
  Future<RepositoryResult<ServerResponse>> creerAlerte({
    required int poubelleId,
    File? imageFile,
  });

  Future<RepositoryResult<List<Alerte>>> getAllAlertes();
  Future<RepositoryResult<Alerte>> getAlerteById(int id);
}