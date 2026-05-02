import '../../Model/Info.dart';
import '../../Model/RepositoryResult.dart';
import '../../Model/ServerResponse.dart';

/// Interface du repository Infos — miroir de HysacamControllerInt (côté /info).
abstract class InfosRepositoryInt {
  /// GET /api/hysacam/info/all
  /// Récupère toutes les infos triées par id décroissant.
  /// Note : le contrôleur Java utilise POST pour cet endpoint.
  Future<RepositoryResult<List<Infos>>> getAllInfos();

  /// GET /api/hysacam/info/add
  /// Crée une nouvelle info.
  Future<RepositoryResult<ServerResponse>> createInfo({
    required String titre,
    required String message,
    required int typeInfoId,
  });
}