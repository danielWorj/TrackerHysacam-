import 'package:flutter/material.dart';

/// Palette de couleurs officielle HYSACAM
/// Toutes les couleurs de l'application sont centralisées ici.
/// Pour modifier une couleur, changez-la uniquement dans ce fichier.
///
abstract class AppColors {
  // ─── Couleurs primaires
  /// Vert principal HYSACAM — headers, boutons actifs, accents
  static const Color primary = Color(0xFF1A5C2A);

  /// Vert moyen — icônes secondaires, textes sur fond clair
  static const Color primaryMedium = Color(0xFF2D8A48);

  /// Vert clair — fonds de badges, surfaces mises en avant
  static const Color primaryLight = Color(0xFFE6F4EB);

  /// Vert bordure — séparateurs, contours de cartes
  static const Color primaryBorder = Color(0xFFB8DFC2);

  // ─── Couleurs secondaires
  /// Orange accent — boutons CTA, badges urgents, statut en attente
  static const Color accent = Color(0xFFE8A020);

  /// Orange foncé — texte sur fond orange clair
  static const Color accentDark = Color(0xFFC25A00);

  /// Orange très clair — fond badge urgent
  static const Color accentLight = Color(0xFFFFF3E0);

  /// Bordure orange clair
  static const Color accentBorder = Color(0xFFF5C07A);

  // ─── Couleurs d'information ───────────────────────────────────────────────────
  /// Bleu info — notification de type info
  static const Color info = Color(0xFF3B8ED0);

  /// Bleu foncé — texte sur fond bleu clair
  static const Color infoDark = Color(0xFF1A5ABC);

  // ─── Couleurs de statut ──────────────────────────────────────────────────────
  /// Vert statut — passage confirmé
  static const Color statusConfirmed = Color(0xFF2D8A48);

  /// Orange statut — passage en attente
  static const Color statusPending = Color(0xFFE8A020);

  // ─── Couleurs neutres ────────────────────────────────────────────────────────
  /// Fond global de l'application
  static const Color background = Color(0xFFF5F7F2);

  /// Surface blanche — cartes, champs de saisie
  static const Color surface = Color(0xFFFFFFFF);

  /// Texte principal
  static const Color textPrimary = Color(0xFF222222);

  /// Texte secondaire — labels, sous-titres
  static const Color textSecondary = Color(0xFF888888);

  /// Texte tertiaire — métadonnées, dates
  static const Color textTertiary = Color(0xFFAAAAAA);

  /// Bordure de carte standard
  static const Color cardBorder = Color(0xFFE0EBE2);

  /// Bordure de carte légère
  static const Color divider = Color(0xFFDDE8E0);

  // ─── Couleurs de la barre de navigation
  /// Fond de la nav bar
  static const Color navBarBackground = Color(0xFFFFFFFF);

  /// Icône nav inactive
  static const Color navIconInactive = Color(0xFFDDE8E0);

  /// Label nav inactive
  static const Color navLabelInactive = Color(0xFF888888);

  // ─── Couleur du header de l'app bar
  static const Color appBarBackground = Color(0xFF1A5C2A);
  static const Color appBarText = Color(0xFFFFFFFF);

  // ─── Logo mark
  static const Color logoMark = Color(0xFFE8A020);

  // Couleur de la page infoscreen
// Niveau 1 — Alerte (orange)
  static const Color infoNiveau1Accent = Color(0xFFFF9800);
  static const Color infoNiveau1Tag    = Color(0xFFE65100);

// Niveau 2 — Sensibilisation (vert)
  static const Color infoNiveau2Accent = Color(0xFF4CAF50);
  static const Color infoNiveau2Tag    = Color(0xFF1B5E20);

// Niveau 3 — Autres (bleu)
  static const Color infoNiveau3Accent = Color(0xFF2196F3);
  static const Color infoNiveau3Tag    = Color(0xFF0D47A1);

}