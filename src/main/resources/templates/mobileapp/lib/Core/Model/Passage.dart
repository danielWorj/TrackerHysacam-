
import 'Quartier.dart';

class Passage {
  final int? id;
  final DateTime? datePassage;
  final String? status;
  final String? periode;
  final Quartier? quartier;

  const Passage({
    this.id,
    this.datePassage,
    this.status,
    this.periode,
    this.quartier,
  });

  //  Désérialisation JSON → Passage
  factory Passage.fromJson(Map<String, dynamic> json) {
    return Passage(
      id: json['id'] as int?,
      datePassage: _parseDate(json['datePassage']),
      status: json['status'] as String?,
      periode: json['periode'] as String?,
      quartier: json['quartier'] != null
          ? Quartier.fromJson(json['quartier'] as Map<String, dynamic>)
          : null,
    );
  }


  static DateTime? _parseDate(dynamic raw) {
    if (raw == null) return null;

    // Format tableau Jackson : [2026, 3, 12]
    if (raw is List) {
      try {
        return DateTime(
          (raw[0] as int),
          (raw[1] as int),
          (raw[2] as int),
        );
      } catch (_) {
        return null;
      }
    }

    // Format string ISO : "2026-03-12"
    if (raw is String) {
      return DateTime.tryParse(raw);
    }

    return null;
  }

  // Sérialisation Passage → JSON
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (datePassage != null) 'datePassage': _formatDate(datePassage!),
      if (status != null) 'status': status,
      if (periode != null) 'periode': periode,
      if (quartier != null) 'quartier': quartier!.toJson(),
    };
  }

  /// Formate [DateTime] en "yyyy-MM-dd" attendu par Spring @JsonFormat.
  static String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  // ─── Getters utilitaires

  /// Date formatée pour l'affichage UI : "12 mars 2026"
  String get dateFormatee {
    if (datePassage == null) return '—';
    const mois = [
      '', 'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
      'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre',
    ];
    return '${datePassage!.day} ${mois[datePassage!.month]} ${datePassage!.year}';
  }

  /// Jour abrégé pour l'affichage dans le sélecteur de jours : "LUN", "MAR"…
  String get jourAbrege {
    if (datePassage == null) return '—';
    const jours = ['LUN', 'MAR', 'MER', 'JEU', 'VEN', 'SAM', 'DIM'];
    // weekday : 1=lundi … 7=dimanche
    return jours[datePassage!.weekday - 1];
  }

  /// Numéro du jour du mois pour le sélecteur de jours.
  String get numeroDuJour {
    if (datePassage == null) return '—';
    return datePassage!.day.toString();
  }

  /// Retourne true si le passage est prévu aujourd'hui.
  bool get isAujourdhui {
    if (datePassage == null) return false;
    final now = DateTime.now();
    return datePassage!.year == now.year &&
        datePassage!.month == now.month &&
        datePassage!.day == now.day;
  }

  /// Retourne true si le passage est en attente (non encore réalisé).
  bool get isPending => status?.toLowerCase() == 'en cours';

  // ─── copyWith ─────────────────────────────────────────────────────────────
  Passage copyWith({
    int? id,
    DateTime? datePassage,
    String? status,
    String? periode,
    Quartier? quartier,
  }) {
    return Passage(
      id: id ?? this.id,
      datePassage: datePassage ?? this.datePassage,
      status: status ?? this.status,
      periode: periode ?? this.periode,
      quartier: quartier ?? this.quartier,
    );
  }

  @override
  String toString() =>
      'Passage(id: $id, date: ${_formatDate(datePassage ?? DateTime.now())}, '
          'periode: $periode, status: $status, quartier: ${quartier?.nom})';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Passage && other.id == id);

  @override
  int get hashCode => id.hashCode;
}