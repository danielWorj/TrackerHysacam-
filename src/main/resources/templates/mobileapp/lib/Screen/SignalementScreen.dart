import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../Components/Color/AppColors.dart';
import '../Core/Controller/Alerte/AlerteController.dart';



class SignalementScreen extends StatefulWidget {
  const SignalementScreen({super.key});

  @override
  State<SignalementScreen> createState() => _SignalementScreenState();
}

class _SignalementScreenState extends State<SignalementScreen> {
  // ─── Dépendances ─────────────────────────────────────────────────────────────

  /// Controller branché sur AlerteRepositoryImpl par défaut.
  late final AlerteController _controller;
  final ImagePicker _picker = ImagePicker();

  // ─── État local de l'UI ──────────────────────────────────────────────────────

  File? _selectedMedia;

  // TODO : remplacer par l'id réel de la poubelle sélectionnée par l'usager
  static const int _poubelleId = 2;

  // ─── Cycle de vie ────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _controller = AlerteController();
    _controller.addListener(_onControllerUpdate);
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerUpdate);
    _controller.dispose();
    super.dispose();
  }

  /// Réagit aux changements d'état du controller (loading → success/error).
  void _onControllerUpdate() {
    if (!mounted) return;

    if (_controller.state == AlerteState.success) {
      _showSnackBar(
        message: _controller.successMessage ?? 'Signalement envoyé !',
        isError: false,
      );
      // Réinitialiser le média après envoi réussi
      setState(() => _selectedMedia = null);
      _controller.reset();
    }

    if (_controller.state == AlerteState.error) {
      _showSnackBar(
        message: _controller.errorMessage ?? 'Une erreur est survenue.',
        isError: true,
      );
      _controller.reset();
    }
  }

  // ─── Envoi du signalement ────────────────────────────────────────────────────

  /// Délègue l'envoi à [AlerteController.creerAlerte].
  /// Le controller appelle [AlerteRepositoryInt.creerAlerte] en interne.
  Future<void> _handleSubmit() async {
    await _controller.creerAlerte(
      poubelleId: _poubelleId,
      imageFile: _selectedMedia,
    );
    // Le résultat est géré dans _onControllerUpdate via addListener
  }

  // ─── Gestion des SnackBars ───────────────────────────────────────────────────

  void _showSnackBar({required String message, required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? Colors.red.shade700 : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ─── Gestion permissions caméra ──────────────────────────────────────────────

  Future<void> _handleCamera() async {
    final status = await Permission.camera.status;

    if (status.isGranted) {
      await _pickFromCamera();
    } else if (status.isDenied) {
      final confirmed = await _showPermissionDialog(
        icon: Icons.camera_alt_outlined,
        title: 'Accès à la caméra',
        description:
        'Pour signaler un dépôt sauvage, HYSACAM a besoin d\'accéder '
            'à votre caméra afin de prendre une photo ou une vidéo.',
      );
      if (confirmed == true) {
        final result = await Permission.camera.request();
        if (result.isGranted) {
          await _pickFromCamera();
        } else if (result.isPermanentlyDenied) {
          _showPermanentlyDeniedDialog('caméra');
        }
      }
    } else if (status.isPermanentlyDenied) {
      _showPermanentlyDeniedDialog('caméra');
    }
  }

  // ─── Gestion permissions galerie ─────────────────────────────────────────────

  Future<void> _handleGallery() async {
    final Permission galleryPermission = Permission.photos;
    final status = await galleryPermission.status;

    if (status.isGranted || status.isLimited) {
      await _pickFromGallery();
    } else if (status.isDenied) {
      final confirmed = await _showPermissionDialog(
        icon: Icons.photo_library_outlined,
        title: 'Accès à la galerie',
        description:
        'Pour joindre une photo existante à votre signalement, '
            'HYSACAM a besoin d\'accéder à votre galerie photos.',
      );
      if (confirmed == true) {
        final result = await galleryPermission.request();
        if (result.isGranted || result.isLimited) {
          await _pickFromGallery();
        } else if (result.isPermanentlyDenied) {
          _showPermanentlyDeniedDialog('galerie');
        }
      }
    } else if (status.isPermanentlyDenied) {
      _showPermanentlyDeniedDialog('galerie');
    }
  }

  Future<void> _pickFromCamera() async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1920,
      );
      if (file != null) setState(() => _selectedMedia = File(file.path));
    } catch (_) {}
  }

  Future<void> _pickFromGallery() async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1920,
      );
      if (file != null) setState(() => _selectedMedia = File(file.path));
    } catch (_) {}
  }

  // ─── Dialog permission (thème HYSACAM) ──────────────────────────────────────

  Future<bool?> _showPermissionDialog({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: AppColors.surface,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                    color: AppColors.primaryLight, shape: BoxShape.circle),
                child: Icon(icon, color: AppColors.primary, size: 32),
              ),
              const SizedBox(height: 16),
              // Mini logo
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                        color: AppColors.logoMark,
                        borderRadius: BorderRadius.circular(5)),
                    child: const Center(
                      child: Text('H',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 11)),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text('HYSACAM Alert',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                          letterSpacing: 0.3)),
                ],
              ),
              const SizedBox(height: 12),
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 10),
              Text(description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.5)),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        side: const BorderSide(color: AppColors.divider),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Pas maintenant',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Autoriser',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Dialog refus permanent ──────────────────────────────────────────────────

  void _showPermanentlyDeniedDialog(String ressource) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: AppColors.surface,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                    color: AppColors.accentLight, shape: BoxShape.circle),
                child: const Icon(Icons.lock_outline,
                    color: AppColors.accentDark, size: 32),
              ),
              const SizedBox(height: 16),
              Text(
                'Accès à la $ressource bloqué',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary),
              ),
              const SizedBox(height: 10),
              Text(
                'L\'accès à la $ressource a été refusé définitivement. '
                    'Veuillez l\'activer manuellement dans les Paramètres.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.5),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        side: const BorderSide(color: AppColors.divider),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Annuler',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        openAppSettings();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Paramètres',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Build principal ─────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    // Écoute l'état isLoading du controller pour bloquer les interactions
    final isLoading = _controller.isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const _SignalementHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionRow(
                    title: 'Signaler un dépôt',
                    trailing: 'Priorité IA auto',
                  ),
                  const SizedBox(height: 12),

                  // Zone upload — désactivée pendant l'envoi
                  AbsorbPointer(
                    absorbing: isLoading,
                    child: _UploadZone(
                      selectedMedia: _selectedMedia,
                      onCameraPressed: _handleCamera,
                      onGalleryPressed: _handleGallery,
                      onRemoveMedia: () =>
                          setState(() => _selectedMedia = null),
                    ),
                  ),

                  const SizedBox(height: 12),
                  const _InfoRow(),
                  const SizedBox(height: 14),

                  // Bouton d'envoi — affiche un loader pendant la requête
                  _SubmitButton(
                    hasMedia: _selectedMedia != null,
                    isLoading: isLoading,
                    onPressed: isLoading
                        ? null
                        : (_selectedMedia != null ? _handleSubmit : null),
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

class _SignalementHeader extends StatelessWidget {
  const _SignalementHeader();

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
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                    color: AppColors.logoMark,
                    borderRadius: BorderRadius.circular(8)),
                child: const Center(
                  child: Text('H',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16)),
                ),
              ),
              const SizedBox(width: 8),
              const Text('HYSACAM Alert',
                  style: TextStyle(
                      color: AppColors.appBarText,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      letterSpacing: 0.4)),
            ],
          ),
          const SizedBox(height: 6),
          const Text('Bonjour, Kouam Jean',
              style: TextStyle(
                  color: AppColors.appBarText,
                  fontSize: 13,
                  fontWeight: FontWeight.w400)),
          const SizedBox(height: 2),
          Row(
            children: const [
              Icon(Icons.location_on, color: Colors.white60, size: 13),
              SizedBox(width: 3),
              Text('Akwa, Douala',
                  style: TextStyle(color: Colors.white60, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Section Row ───────────────────────────────────────────────────────────────

class _SectionRow extends StatelessWidget {
  final String title;
  final String trailing;

  const _SectionRow({required this.title, required this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary)),
        Text(trailing,
            style: const TextStyle(
                fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }
}

// ─── Upload Zone ───────────────────────────────────────────────────────────────

class _UploadZone extends StatelessWidget {
  final File? selectedMedia;
  final VoidCallback onCameraPressed;
  final VoidCallback onGalleryPressed;
  final VoidCallback onRemoveMedia;

  const _UploadZone({
    required this.selectedMedia,
    required this.onCameraPressed,
    required this.onGalleryPressed,
    required this.onRemoveMedia,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryMedium, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: selectedMedia != null
          ? _MediaPreview(file: selectedMedia!, onRemove: onRemoveMedia)
          : _UploadPlaceholder(
        onCameraPressed: onCameraPressed,
        onGalleryPressed: onGalleryPressed,
      ),
    );
  }
}

// ─── Upload Placeholder ────────────────────────────────────────────────────────

class _UploadPlaceholder extends StatelessWidget {
  final VoidCallback onCameraPressed;
  final VoidCallback onGalleryPressed;

  const _UploadPlaceholder({
    required this.onCameraPressed,
    required this.onGalleryPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
                color: AppColors.primaryLight, shape: BoxShape.circle),
            child: const Icon(Icons.upload_rounded,
                color: AppColors.primary, size: 26),
          ),
          const SizedBox(height: 10),
          const Text('Photo ou vidéo',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary)),
          const SizedBox(height: 4),
          const Text('des ordures à signaler',
              style: TextStyle(
                  fontSize: 11, color: AppColors.textSecondary)),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _MediaButton(
                icon: Icons.camera_alt_outlined,
                label: 'Caméra',
                onPressed: onCameraPressed,
              ),
              const SizedBox(width: 10),
              _MediaButton(
                icon: Icons.photo_library_outlined,
                label: 'Galerie',
                onPressed: onGalleryPressed,
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: AppColors.accentLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.accentBorder),
                ),
                child: const Text('Urgent',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accentDark)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Media Button ──────────────────────────────────────────────────────────────

class _MediaButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _MediaButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.primaryBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: AppColors.primary),
            const SizedBox(width: 5),
            Text(label,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary)),
          ],
        ),
      ),
    );
  }
}

// ─── Media Preview ─────────────────────────────────────────────────────────────

class _MediaPreview extends StatelessWidget {
  final File file;
  final VoidCallback onRemove;

  const _MediaPreview({required this.file, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AspectRatio(
          aspectRatio: 4 / 3,
          child: Image.file(file, fit: BoxFit.cover, width: double.infinity),
        ),
        // Overlay bas — statut photo
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withOpacity(0.55)],
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 16),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text('Photo prête à envoyer',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                ),
                GestureDetector(
                  onTap: onRemove,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle),
                    child: const Icon(Icons.close,
                        color: Colors.white, size: 14),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Bouton "Changer" en haut à droite
        Positioned(
          top: 10,
          right: 10,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.45),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.refresh, color: Colors.white, size: 13),
                  SizedBox(width: 4),
                  Text('Changer',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Info Row ──────────────────────────────────────────────────────────────────

class _InfoRow extends StatelessWidget {
  const _InfoRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(
          child: _InfoCard(
              label: 'Localisation',
              value: 'GPS activé ✓',
              valueColor: AppColors.primary),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _InfoCard(
              label: 'Mes alertes',
              value: '3 en cours',
              valueColor: AppColors.accent),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _InfoCard({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: valueColor)),
        ],
      ),
    );
  }
}

// ─── Submit Button ─────────────────────────────────────────────────────────────

class _SubmitButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool hasMedia;
  final bool isLoading;

  const _SubmitButton({
    required this.onPressed,
    required this.hasMedia,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: hasMedia && !isLoading
              ? AppColors.accent
              : AppColors.divider,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
        child: isLoading
            ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 2.5,
          ),
        )
            : Text(
          hasMedia
              ? 'Envoyer le signalement'
              : 'Ajoutez une photo d\'abord',
          style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2),
        ),
      ),
    );
  }
}