

import 'Poubelle.dart';

class Alerte {
  final int? id;
  final String? url;
  final String? status;
  final Poubelle? poubelle;

  const Alerte({
    this.id,
    this.url,
    this.status,
    this.poubelle,
  });

  // ─── Désérialisation JSON → Alerte
  /// Construit un [Alerte] depuis la réponse JSON du serveur Spring Boot.
  factory Alerte.fromJson(Map<String, dynamic> json) {
    return Alerte(
      id: json['id'] as int?,
      url: json['url'] as String?,
      status: json['status'] as String?,
      poubelle: json['poubelle'] != null
          ? Poubelle.fromJson(json['poubelle'] as Map<String, dynamic>)
          : null,
    );
  }

  // ─── Sérialisation Alerte → JSON
  /// Produit le JSON envoyé au serveur (uniquement les champs non null).
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (url != null) 'url': url,
      if (status != null) 'status': status,
      if (poubelle != null) 'poubelle': poubelle!.toJson(),
    };
  }

  // ─── copyWith ───────────────────────────────────────────────────────────────
  Alerte copyWith({
    int? id,
    String? url,
    String? status,
    Poubelle? poubelle,
  }) {
    return Alerte(
      id: id ?? this.id,
      url: url ?? this.url,
      status: status ?? this.status,
      poubelle: poubelle ?? this.poubelle,
    );
  }

  @override
  String toString() =>
      'Alerte(id: $id, status: $status, url: $url, poubelle: $poubelle)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Alerte && other.id == id);

  @override
  int get hashCode => id.hashCode;
}

