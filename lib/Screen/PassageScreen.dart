import 'package:flutter/material.dart';

import '../Components/Color/AppColors.dart';
import '../Core/Controller/Passage/PassageController.dart';
import '../Core/Model/Passage.dart';


class PassagesScreen extends StatefulWidget {
  const PassagesScreen({super.key});

  @override
  State<PassagesScreen> createState() => _PassagesScreenState();
}

class _PassagesScreenState extends State<PassagesScreen> {
  // TODO : remplacer par l'id réel du quartier de l'usager connecté
  static const int _quartierId = 1;

  late final PassageController _controller;
  DateTime _semaineCourante = DateTime.now();
  DateTime _jourSelectionne = DateTime.now();

  @override
  void initState() {
    super.initState();
    _controller = PassageController();
    _controller.addListener(_onControllerUpdate);
    // Charger la semaine dès l'ouverture de l'écran
    _controller.loadPassagesSemaine(_semaineCourante);
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerUpdate);
    _controller.dispose();
    super.dispose();
  }

  void _onControllerUpdate() {
    if (mounted) setState(() {});
  }

  // ─── Navigation semaine ──────────────────────────────────────────────────────

  void _semainePrecedente() {
    _semaineCourante =
        _semaineCourante.subtract(const Duration(days: 7));
    _jourSelectionne = _semaineCourante;
    _controller.loadPassagesSemaine(_semaineCourante);
  }

  void _semaineSuivante() {
    _semaineCourante = _semaineCourante.add(const Duration(days: 7));
    _jourSelectionne = _semaineCourante;
    _controller.loadPassagesSemaine(_semaineCourante);
  }

  // ─── Label semaine ───────────────────────────────────────────────────────────

  String get _labelSemaine {
    final lundi = _lundiDeLaSemaine(_semaineCourante);
    const mois = [
      '', 'janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin',
      'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.',
    ];
    return 'Semaine du ${lundi.day} ${mois[lundi.month]}';
  }

  DateTime _lundiDeLaSemaine(DateTime date) =>
      date.subtract(Duration(days: date.weekday - 1));

  // ─── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final jours = _controller.joursAvecPassage(_semaineCourante);
    final passagesDuJour = _controller.passagesDuJour(_jourSelectionne);
    final prochain = _controller.prochainPassage(_quartierId);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _PassagesHeader(labelSemaine: _labelSemaine),
          Expanded(
            child: _controller.isLoading
                ? const _LoadingView()
                : _controller.hasError
                ? _ErrorView(
              message: _controller.errorMessage ?? 'Erreur',
              onRetry: () =>
                  _controller.loadPassagesSemaine(_semaineCourante),
            )
                : _PassagesContent(
              jours: jours,
              jourSelectionne: _jourSelectionne,
              passagesDuJour: passagesDuJour,
              prochainPassage: prochain,
              semaineCourante: _semaineCourante,
              onJourSelected: (d) =>
                  setState(() => _jourSelectionne = d),
              onPrecedente: _semainePrecedente,
              onSuivante: _semaineSuivante,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Header ────────────────────────────────────────────────────────────────────

class _PassagesHeader extends StatelessWidget {
  final String labelSemaine;
  const _PassagesHeader({required this.labelSemaine});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.appBarBackground,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        left: 16,
        right: 16,
        bottom: 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Passages HYSACAM',
            style: TextStyle(
              color: AppColors.appBarText,
              fontWeight: FontWeight.w700,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Akwa  •  $labelSemaine',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

// ─── Contenu principal ─────────────────────────────────────────────────────────

class _PassagesContent extends StatelessWidget {
  final List<DateTime> jours;
  final DateTime jourSelectionne;
  final List<Passage> passagesDuJour;
  final Passage? prochainPassage;
  final DateTime semaineCourante;
  final ValueChanged<DateTime> onJourSelected;
  final VoidCallback onPrecedente;
  final VoidCallback onSuivante;

  const _PassagesContent({
    required this.jours,
    required this.jourSelectionne,
    required this.passagesDuJour,
    required this.prochainPassage,
    required this.semaineCourante,
    required this.onJourSelected,
    required this.onPrecedente,
    required this.onSuivante,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Navigation semaine
          _WeekNavigator(
            onPrecedente: onPrecedente,
            onSuivante: onSuivante,
          ),
          const SizedBox(height: 12),
          // Sélecteur de jours dynamique
          jours.isEmpty
              ? const _EmptyWeekView()
              : _DaySelector(
            jours: jours,
            jourSelectionne: jourSelectionne,
            onSelected: onJourSelected,
          ),
          const SizedBox(height: 12),
          // Liste des passages du jour sélectionné
          if (passagesDuJour.isEmpty && jours.isNotEmpty)
            const _NoPaassageView()
          else
            ...passagesDuJour.map(
                  (p) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _PassageCard(passage: p),
              ),
            ),
          const SizedBox(height: 4),
          // Banner prochain passage
          if (prochainPassage != null)
            _NextPassageBanner(passage: prochainPassage!),
        ],
      ),
    );
  }
}

// ─── Navigation semaine ────────────────────────────────────────────────────────

class _WeekNavigator extends StatelessWidget {
  final VoidCallback onPrecedente;
  final VoidCallback onSuivante;

  const _WeekNavigator({
    required this.onPrecedente,
    required this.onSuivante,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _NavButton(icon: Icons.chevron_left, onPressed: onPrecedente),
        const Text(
          'Changer de semaine',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        _NavButton(icon: Icons.chevron_right, onPressed: onSuivante),
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _NavButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.divider),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
    );
  }
}

// ─── Day Selector ──────────────────────────────────────────────────────────────

class _DaySelector extends StatelessWidget {
  final List<DateTime> jours;
  final DateTime jourSelectionne;
  final ValueChanged<DateTime> onSelected;

  const _DaySelector({
    required this.jours,
    required this.jourSelectionne,
    required this.onSelected,
  });

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(jours.length, (i) {
        final jour = jours[i];
        final isActive = _isSameDay(jour, jourSelectionne);
        const joursAbr = ['LUN', 'MAR', 'MER', 'JEU', 'VEN', 'SAM', 'DIM'];

        return Expanded(
          child: GestureDetector(
            onTap: () => onSelected(jour),
            child: Container(
              margin: EdgeInsets.only(right: i < jours.length - 1 ? 6 : 0),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: isActive ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isActive ? AppColors.primary : AppColors.divider,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    joursAbr[jour.weekday - 1],
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: isActive
                          ? Colors.white70
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    jour.day.toString(),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isActive ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

// ─── Passage Card ──────────────────────────────────────────────────────────────

class _PassageCard extends StatelessWidget {
  final Passage passage;

  const _PassageCard({required this.passage});

  /// Retourne "Matin" → "07h00–12h00", "Après-midi" → "12h00–18h00"
  String get _plageHoraire {
    final p = passage.periode?.toLowerCase() ?? '';
    if (p.contains('matin')) return '07h00 – 12h00';
    if (p.contains('après') || p.contains('apres')) return '12h00 – 18h00';
    return passage.periode ?? '—';
  }

  @override
  Widget build(BuildContext context) {
    final isPending = passage.isPending;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          // Badge période
          Container(
            width: 56,
            padding:
            const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            decoration: BoxDecoration(
              color: isPending ? AppColors.accentLight : AppColors.primaryLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                Icon(
                  isPending ? Icons.schedule : Icons.check_circle_outline,
                  size: 16,
                  color: isPending
                      ? AppColors.accentDark
                      : AppColors.primary,
                ),
                const SizedBox(height: 4),
                Text(
                  passage.periode?.split(' ').first.toUpperCase() ?? '—',
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    color: isPending
                        ? AppColors.accentDark
                        : AppColors.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Infos passage
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  passage.quartier?.nom ?? 'Quartier inconnu',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _plageHoraire,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                // ← Correction : on utilise statusLabel (String?) au lieu de status (StatusPassage?)
                if (passage.statusLabel != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    passage.statusLabel!,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: isPending
                          ? AppColors.accent
                          : AppColors.primaryMedium,
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Indicateur statut
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: isPending
                  ? AppColors.statusPending
                  : AppColors.statusConfirmed,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Next Passage Banner ───────────────────────────────────────────────────────

class _NextPassageBanner extends StatelessWidget {
  final Passage passage;
  const _NextPassageBanner({required this.passage});

  @override
  Widget build(BuildContext context) {
    final isAujourdhui = passage.isAujourdhui;
    final label = isAujourdhui
        ? "Aujourd'hui"
        : "Demain" ;

    final heure = passage.periode?.toLowerCase().contains('matin') == true
        ? 'avant 07h00'
        : 'avant 12h00';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Prochain passage chez vous',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$label — ${passage.periode ?? ""}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Pensez à sortir vos poubelles $heure',
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.primaryMedium,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Vues d'état ───────────────────────────────────────────────────────────────

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppColors.primary),
          SizedBox(height: 16),
          Text('Chargement des passages…',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, color: AppColors.textSecondary, size: 48),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Réessayer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyWeekView extends StatelessWidget {
  const _EmptyWeekView();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: const Center(
        child: Text(
          'Aucun passage prévu cette semaine',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
      ),
    );
  }
}

class _NoPaassageView extends StatelessWidget {
  const _NoPaassageView();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Center(
        child: Text(
          'Aucun passage ce jour',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
      ),
    );
  }
}