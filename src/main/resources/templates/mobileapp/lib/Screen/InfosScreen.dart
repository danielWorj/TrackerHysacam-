import 'package:flutter/material.dart';

import '../Components/Color/AppColors.dart';
import '../Core/Controller/Info/InfosState.dart';
import '../Core/Model/Info.dart';

/// Écran des notes d'information et communications HYSACAM.
/// Piloté par [InfosController].
class InfosScreen extends StatefulWidget {
  const InfosScreen({super.key});

  @override
  State<InfosScreen> createState() => _InfosScreenState();
}

class _InfosScreenState extends State<InfosScreen> {


  late final InfosController _controller;

  @override
  void initState() {
    super.initState();
    _controller = InfosController();
    _controller.addListener(_onControllerUpdate);
    _controller.loadInfos();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const _InfosHeader(),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_controller.hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
              const SizedBox(height: 16),
              Text(
                _controller.errorMessage ?? 'Une erreur est survenue.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _controller.refresh,
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_controller.isEmpty) {
      return const Center(
        child: Text(
          'Aucune information disponible.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _controller.refresh,
      color: AppColors.primary,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _controller.infos.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _InfoCard(info: _controller.infos[i]),
      ),
    );
  }
}

// ─── Header ────────────────────────────────────────────────────────────────────

class _InfosHeader extends StatelessWidget {
  const _InfosHeader();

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
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Notes d'information",
            style: TextStyle(
              color: AppColors.appBarText,
              fontWeight: FontWeight.w700,
              fontSize: 20,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'HYSACAM communique',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Info Card ─────────────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  final Infos info;

  const _InfoCard({required this.info});

  int get _niveau => info.typeInfo?.niveau ?? 3;

  Color get _accentColor {
    switch (_niveau) {
      case 1:  return AppColors.infoNiveau1Accent;
      case 2:  return AppColors.infoNiveau2Accent;
      case 3:  return AppColors.infoNiveau3Accent;
      default: return AppColors.primary;
    }
  }

  Color get _tagColor {
    switch (_niveau) {
      case 1:  return AppColors.infoNiveau1Tag;
      case 2:  return AppColors.infoNiveau2Tag;
      case 3:  return AppColors.infoNiveau3Tag;
      default: return AppColors.primary;
    }
  }

  String get _tag {
    switch (_niveau) {
      case 1:  return 'ALERTE';
      case 2:  return 'SENSIBILISATION';
      default: return info.typeInfo?.nom?.toUpperCase() ?? 'INFO';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Barre colorée gauche
            Container(
              width: 4,
              decoration: BoxDecoration(
                color: _accentColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14),
                  bottomLeft: Radius.circular(14),
                ),
              ),
            ),
            // Contenu
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _tag,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: _tagColor,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      info.titre ?? '',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      info.message ?? '',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}