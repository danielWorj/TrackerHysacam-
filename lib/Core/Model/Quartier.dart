

import 'Ville.dart';

class Quartier {
  final int? id;
  final String? nom;
  final Ville? ville;

  const Quartier({
    this.id,
    this.nom,
    this.ville,
  });

  factory Quartier.fromJson(Map<String, dynamic> json) {
    return Quartier(
      id: json['id'] as int?,
      nom: json['nom'] as String?,
      ville: json['ville'] != null
            ? Ville.fromJson(json['ville'] as Map<String, dynamic>)
            : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (nom != null) 'nom': nom,
      if (ville != null) 'ville': ville,
    };
  }

  @override
  String toString() => 'Quartier(id: $id, nom: $nom, ville: $ville)';
}
