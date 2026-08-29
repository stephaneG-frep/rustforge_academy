import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../domain/models/app_settings.dart';
import '../../../shared/widgets/kit.dart';
import '../../progress/presentation/progress_controller.dart';
import 'settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final settingsController = ref.read(settingsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionLabel('Apparence'),
          SectionCard(
            child: Column(
              children: [
                _ThemeOption(
                  label: 'Thème système',
                  selected: settings.themeMode == ThemeMode.system,
                  onTap: () => settingsController.setThemeMode(ThemeMode.system),
                ),
                const Divider(height: 20),
                _ThemeOption(
                  label: 'Thème clair',
                  selected: settings.themeMode == ThemeMode.light,
                  onTap: () => settingsController.setThemeMode(ThemeMode.light),
                ),
                const Divider(height: 20),
                _ThemeOption(
                  label: 'Thème sombre',
                  selected: settings.themeMode == ThemeMode.dark,
                  onTap: () => settingsController.setThemeMode(ThemeMode.dark),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionLabel('Accessibilité'),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Taille du texte'),
                    Text('${(settings.textScale * 100).round()}%'),
                  ],
                ),
                Slider(
                  value: settings.textScale,
                  min: AppSettings.minTextScale,
                  max: AppSettings.maxTextScale,
                  divisions: 9,
                  onChanged: settingsController.setTextScale,
                ),
                const Divider(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Animations activées'),
                  value: settings.animationsEnabled,
                  onChanged: settingsController.setAnimationsEnabled,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionLabel('Données'),
          SectionCard(
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.refresh_rounded),
                  title: const Text('Réinitialiser la progression'),
                  subtitle: const Text('Leçons, exercices, favoris et projets terminés'),
                  onTap: () async {
                    final confirmed = await confirmDialog(
                      context,
                      title: 'Réinitialiser la progression ?',
                      message: 'Toutes vos leçons terminées, résultats d\'exercices, favoris et projets réalisés seront définitivement effacés.',
                      confirmLabel: 'Réinitialiser',
                    );
                    if (confirmed) {
                      await ref.read(progressControllerProvider.notifier).resetProgress();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Progression réinitialisée.')));
                      }
                    }
                  },
                ),
                const Divider(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.delete_forever_rounded),
                  title: const Text('Réinitialisation complète'),
                  subtitle: const Text('Progression et réglages, retour à zéro'),
                  onTap: () async {
                    final confirmed = await confirmDialog(
                      context,
                      title: 'Tout réinitialiser ?',
                      message: 'Cette action efface définitivement toutes les données locales de l\'application (progression et réglages). Elle est irréversible.',
                      confirmLabel: 'Tout effacer',
                    );
                    if (confirmed) {
                      await ref.read(progressControllerProvider.notifier).resetProgress();
                      await settingsController.resetToDefaults();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Application réinitialisée.')));
                      }
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionLabel('À propos'),
          const SectionCard(child: _AboutTile()),
        ],
      ),
    );
  }
}

class _AboutTile extends StatelessWidget {
  const _AboutTile();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snapshot) {
        final version = snapshot.data?.version ?? '1.0.0';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('RustForge Academy', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('Version $version', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Text(
              'Apprendre Rust de zéro à expert, entièrement hors ligne. Aucune donnée n\'est envoyée à un serveur : tout reste sur votre appareil.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        );
      },
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
        ],
      ),
    );
  }
}
