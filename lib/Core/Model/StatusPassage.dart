class StatusPassage {
  final int? id;
  final String? nom;

  const StatusPassage({
    this.id,
    this.nom,
  });

  factory StatusPassage.fromJson(Map<String, dynamic> json) {
    return StatusPassage(
      id: json['id'] as int?,
      nom: json['nom'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (nom != null) 'nom': nom,
    };
  }

  @override
  String toString() => 'StatusPassage(id: $id, nom: $nom)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is StatusPassage && other.id == id);

  @override
  int get hashCode => id.hashCode;
}