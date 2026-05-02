/// Correspond à l'entité Java TypeInfo.
/// niveau : 1 = Alerte max (orange), 2 = Sensibilisation (vert), 3 = Autres (bleu)
class TypeInfo {
  final int? id;
  final String? nom;
  final int? niveau;

  const TypeInfo({
    this.id,
    this.nom,
    this.niveau,
  });

  factory TypeInfo.fromJson(Map<String, dynamic> json) {
    return TypeInfo(
      id:     json['id']     as int?,
      nom:    json['nom']    as String?,
      niveau: json['niveau'] as int?,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id     != null) 'id':     id,
    if (nom    != null) 'nom':    nom,
    if (niveau != null) 'niveau': niveau,
  };

  /// Retourne la couleur associée au niveau (comme commentaire Java).
  String get couleur {
    switch (niveau) {
      case 1:  return 'orange'; // Alerte max
      case 2:  return 'vert';   // Sensibilisation
      case 3:  return 'bleu';   // Autres
      default: return 'gris';
    }
  }

  @override
  String toString() => 'TypeInfo(id: $id, nom: $nom, niveau: $niveau)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is TypeInfo && other.id == id);

  @override
  int get hashCode => id.hashCode;
}