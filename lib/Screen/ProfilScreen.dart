import 'package:flutter/material.dart';

import '../Components/Color/AppColors.dart';

/// Modèle de données pour une ligne d'options du profil.
class ProfileOption {
  final IconData icon;
  final String label;
  final String? trailing;

  const ProfileOption({
    required this.icon,
    required this.label,
    this.trailing,
  });
}

/// Écran du profil utilisateur.
/// Affiche les informations du compte, les statistiques de participation
/// et les options de paramétrage.
class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  static const List<ProfileOption> _options = [
    ProfileOption(icon: Icons.notifications_outlined, label: 'Notifications', trailing: 'Activées'),
    ProfileOption(icon: Icons.location_on_outlined, label: 'Mon quartier', trailing: 'Akwa'),
    ProfileOption(icon: Icons.history, label: 'Historique des signalements'),
    ProfileOption(icon: Icons.language, label: 'Langue', trailing: 'Français'),
    ProfileOption(icon: Icons.help_outline, label: 'Aide & Support'),
    ProfileOption(icon: Icons.logout, label: 'Se déconnecter'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _ProfilHeader(context: context),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats
                  const _StatsRow(),
                  const SizedBox(height: 20),
                  const Text(
                    'Paramètres',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Options
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Column(
                      children: List.generate(_options.length, (i) {
                        final isLast = i == _options.length - 1;
                        return _OptionTile(
                          option: _options[i],
                          showDivider: !isLast,
                          isDestructive: _options[i].label == 'Se déconnecter',
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: Text(
                      'HYSACAM Alert v1.0.0',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Header ────────────────────────────────────────────────────────────────────

class _ProfilHeader extends StatelessWidget {
  final BuildContext context;
  const _ProfilHeader({required this.context});

  @override
  Widget build(BuildContext _) {
    return Container(
      color: AppColors.appBarBackground,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        left: 16,
        right: 16,
        bottom: 24,
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.logoMark,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text(
                'KJ',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          // Nom & infos
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Kouam Jean',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'kouam.jean@email.com',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Membre depuis janvier 2025',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          // Bouton éditer
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.edit_outlined,
              color: Colors.white,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Stats Row ─────────────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  const _StatsRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(child: _StatCard(value: '12', label: 'Signalements')),
        SizedBox(width: 10),
        Expanded(child: _StatCard(value: '9', label: 'Traités')),
        SizedBox(width: 10),
        Expanded(child: _StatCard(value: '75%', label: 'Taux résolution')),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;

  const _StatCard({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Option Tile ───────────────────────────────────────────────────────────────

class _OptionTile extends StatelessWidget {
  final ProfileOption option;
  final bool showDivider;
  final bool isDestructive;

  const _OptionTile({
    required this.option,
    this.showDivider = true,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? Colors.red : AppColors.textPrimary;

    return Column(
      children: [
        InkWell(
          onTap: () {
            // TODO: implémenter la navigation vers chaque section
          },
          borderRadius: showDivider
              ? BorderRadius.zero
              : const BorderRadius.only(
            bottomLeft: Radius.circular(14),
            bottomRight: Radius.circular(14),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(option.icon, color: isDestructive ? Colors.red : AppColors.primary, size: 20),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    option.label,
                    style: TextStyle(
                      fontSize: 14,
                      color: color,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (option.trailing != null)
                  Text(
                    option.trailing!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                if (!isDestructive) ...[
                  const SizedBox(width: 6),
                  const Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 18),
                ],
              ],
            ),
          ),
        ),
        if (showDivider)
          const Divider(
            height: 1,
            color: AppColors.cardBorder,
            indent: 50,
          ),
      ],
    );
  }
}