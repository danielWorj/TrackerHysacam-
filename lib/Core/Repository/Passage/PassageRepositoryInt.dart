

import '../../Model/Passage.dart';
import '../../Model/RepositoryResult.dart';
import '../../Model/ServerResponse.dart';

abstract interface class PassageRepositoryInt {

  Future<RepositoryResult<List<Passage>>> getAllPassages();

  Future<RepositoryResult<Passage>> getPassageById(int id);

  Future<RepositoryResult<List<Passage>>> getPassagesByQuartier(int quartierId);

  Future<RepositoryResult<List<Passage>>> getPassagesSemaine(DateTime date);

  Future<RepositoryResult<List<Passage>>> getPassagesByDate(DateTime date);

  Future<RepositoryResult<ServerResponse>> creerPassage({
    required DateTime datePassage,
    required String periode,
    required int quartierId,
    String status = 'En cours',
  });

  Future<RepositoryResult<Passage>> updatePassage({
    required int id,
    DateTime? datePassage,
    String? status,
    String? periode,
    int? quartierId,
  });
}