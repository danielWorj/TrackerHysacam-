

class Poubelle {
  final int? id;
  final String? nom;
  final String? adresse;

  const Poubelle({
    this.id,
    this.nom,
    this.adresse,
  });

  factory Poubelle.fromJson(Map<String, dynamic> json) {
    return Poubelle(
      id: json['id'] as int?,
      nom: json['nom'] as String?,
      adresse: json['adresse'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (nom != null) 'nom': nom,
      if (adresse != null) 'adresse': adresse,
    };
  }

  @override
  String toString() => 'Poubelle(id: $id, nom: $nom, adresse: $adresse)';
}