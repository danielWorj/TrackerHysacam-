import 'TypeInfo.dart';

/// Correspond à l'entité Java Infos.
class Infos {
  final int? id;
  final String? titre;
  final String? message;
  final TypeInfo? typeInfo;

  const Infos({
    this.id,
    this.titre,
    this.message,
    this.typeInfo,
  });

  factory Infos.fromJson(Map<String, dynamic> json) {
    return Infos(
      id:      json['id']      as int?,
      titre:   json['titre']   as String?,
      message: json['message'] as String?,
      typeInfo: json['typeInfo'] != null
          ? TypeInfo.fromJson(json['typeInfo'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id       != null) 'id':       id,
    if (titre    != null) 'titre':    titre,
    if (message  != null) 'message':  message,
    if (typeInfo != null) 'typeInfo': typeInfo!.toJson(),
  };

  Infos copyWith({
    int? id,
    String? titre,
    String? message,
    TypeInfo? typeInfo,
  }) {
    return Infos(
      id:       id       ?? this.id,
      titre:    titre    ?? this.titre,
      message:  message  ?? this.message,
      typeInfo: typeInfo ?? this.typeInfo,
    );
  }

  @override
  String toString() =>
      'Infos(id: $id, titre: $titre, typeInfo: ${typeInfo?.nom})';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Infos && other.id == id);

  @override
  int get hashCode => id.hashCode;
}